// Additional offline validation of the approved six-trial smoke. No RPC calls.
import { readFileSync, writeFileSync } from "node:fs";
import { resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { createHash } from "node:crypto";
import { decodeFunctionData } from "viem";
import { extractPredicates, overlapMatrix } from "./scope-phase2-predicates.mjs";
import { loadTraceProvenanceContext, resolveTraceStage, sourceEntryInValidateOutcomes } from "./paper-trace-provenance.mjs";

const ROOT = fileURLToPath(new URL("../../", import.meta.url));
const check = (ok, message) => { if (!ok) throw new Error(message); };
const readRows = p => readFileSync(p, "utf8").trim().split("\n").map(x => JSON.parse(x));
const hash = bytes => createHash("sha256").update(bytes).digest("hex");
const num = x => BigInt(x);

export function describeFrames(logs, rootAddress) {
  const frames = [], stack = [];
  for (let i = 0; i < logs.length; i++) {
    const step = logs[i];
    while (stack.length && stack.at(-1).depth > step.depth) stack.pop().end = i - 1;
    if (!stack.length || stack.at(-1).depth < step.depth) {
      const caller = logs[i - 1];
      check(i === 0 || ["CALL", "STATICCALL", "DELEGATECALL", "CALLCODE"].includes(caller.op), "unsupported frame creation");
      const frame = { id: frames.length, parent: stack.at(-1)?.id ?? null, start: i, depth: step.depth,
        address: i === 0 ? rootAddress.toLowerCase() : `0x${num(caller.stack.at(-2)).toString(16).padStart(40, "0")}`,
        callPc: caller?.pc ?? null, selector: null, directGas: 0n };
      frames.push(frame); stack.push(frame);
    }
    const frame = stack.at(-1);
    if (step.op === "CALLDATALOAD" && step.stack.at(-1) === "0x0" && logs[i + 1]?.depth === step.depth && !frame.selector) {
      frame.selector = `0x${num(logs[i + 1].stack.at(-1)).toString(16).padStart(64, "0").slice(0, 8)}`;
    }
    step.frameId = frame.id;
  }
  while (stack.length) stack.pop().end = logs.length - 1;
  for (const frame of frames) {
    const last = logs[frame.end];
    check(["STOP", "RETURN", "REVERT", "SELFDESTRUCT"].includes(last.op), "unsupported exceptional frame");
    frame.grossGas = num(logs[frame.start].gas) - num(last.gas) + num(last.gasCost);
  }
  let sum = 0n;
  for (let i = 0; i < logs.length; i++) {
    const step = logs[i], frame = frames[step.frameId], next = logs[i + 1];
    let cost;
    if (next && next.depth > step.depth) {
      const child = frames[next.frameId], resume = logs[child.end + 1];
      check(resume?.depth === step.depth, "missing caller resume");
      cost = num(step.gas) - num(resume.gas) - child.grossGas;
    } else if (i < frame.end) cost = num(step.gas) - num(next.gas);
    else cost = num(step.gasCost);
    check(cost >= 0n, "negative exclusive gas");
    frame.directGas += cost; sum += cost;
  }
  check(sum === frames[0].grossGas, "nested exclusive costs do not reconcile with root gas delta");
  return frames;
}

function summarize(profileDir, latencyDir) {
  const profile = readRows(resolve(profileDir, "observations.jsonl"));
  const latency = readRows(resolve(latencyDir, "observations.jsonl"));
  const resets = [...readRows(resolve(profileDir, "resets.jsonl")), ...readRows(resolve(latencyDir, "resets.jsonl"))];
  check(profile.length === 6 && latency.length === 6 && resets.length === 12, "six trials per collection required");
  check(resets.every(r => r.stateEqual && r.evidenceClearedByReset !== false), "reset validation failed");
  check([...profile, ...latency].every(r => r.security.validation.status === "VERIFIED"), "security validation failed");
  const dArtifact = JSON.parse(readFileSync(resolve(ROOT, "contracts/out/CresnexIntentLockAccountV2.sol/CresnexIntentLockAccountV2.json")));
  const validator = JSON.parse(readFileSync(resolve(ROOT, "contracts/out/Phase4PolicyValidator.sol/Phase4PolicyValidator.json")));
  const methods = new Map(Object.entries(validator.methodIdentifiers).map(([signature, selector]) => [`0x${selector}`, signature.split("(")[0]]));
  const pcContext = loadTraceProvenanceContext();
  const source = readFileSync(resolve(ROOT, "contracts/src/CresnexIntentLockAccountV2.sol"));
  const conditions = [], trials = [];
  for (const row of profile) {
    const twin = latency.find(r => r.key === row.key);
    check(twin && row.runtime === twin.runtime && row.receipt.gasUsed === twin.receipt.gasUsed, "profile/latency mismatch");
    const logs = structuredClone(row.trace.structLogs), frames = describeFrames(logs, row.receipt.to);
    const declared = row.baseline === "D" ? decodeFunctionData({ abi: dArtifact.abi, data: row.callData }) : null;
    let predicateSet = { status: "INCOMPLETE", instanceId: `${row.scenario_id}/${row.baseline}`, reason: "A/B/C do not expose a V2 policy" };
    if (declared) {
      const [manifest, calls, policy] = declared.args;
      predicateSet = extractPredicates({ policy, manifest, calls, instanceId: `${row.scenario_id}/${row.baseline}` });
    }
    conditions.push(predicateSet);
    const counts = {}, categories = { knownExternalPolicyGas: 0n, policyChildSupportGas: 0n, unassignedGrossGas: 0n };
    const policyFrames = [];
    for (const frame of frames) {
      const stage = methods.get(frame.selector);
      const caller = frame.parent === null ? null : frames[frame.parent];
      if (row.baseline === "D" && stage && caller?.address === row.receipt.to.toLowerCase()) {
        frame.policyStage = stage;
        counts[stage] = (counts[stage] ?? 0) + 1;
        policyFrames.push({ stage, address: frame.address, selector: frame.selector, callPc: frame.callPc, frameStart: frame.start, frameEnd: frame.end,
          directGas: frame.directGas.toString(), grossSubtreeGas: frame.grossGas.toString() });
      }
      let ancestor = frame.parent === null ? null : frames[frame.parent];
      while (ancestor && !ancestor.policyStage) ancestor = ancestor.parent === null ? null : frames[ancestor.parent];
      if (frame.policyStage) categories.knownExternalPolicyGas += frame.directGas;
      else if (ancestor) categories.policyChildSupportGas += frame.directGas;
      else categories.unassignedGrossGas += frame.directGas;
    }
    const bytes = row.callData.slice(2).match(/../g) ?? [];
    const intrinsic = 21000n + bytes.reduce((a, b) => a + (b === "00" ? 4n : 16n), 0n);
    const gross = frames[0].grossGas, refundCounter = num(logs.at(-1).refund);
    const refund = refundCounter < (gross + intrinsic) / 5n ? refundCounter : (gross + intrinsic) / 5n;
    check(gross + intrinsic - refund === num(row.receipt.gasUsed), "gross/intrinsic/refund receipt reconciliation");
    check(Object.values(categories).reduce((a, b) => a + b, 0n) === gross, "gas categories double-count");
    let rollbackTrace = null;
    if (row.scenario_id === "PILOT-05") {
      const traversed = resolveTraceStage({ structLogs: logs, context: pcContext, expectedDepth: 2 });
      const terminal = logs.findLastIndex(x => x.depth === 2 && x.op === "REVERT");
      const candidate = logs.slice(0, terminal).map((s, i) => ({ s, i, source: pcContext.pcMap.get(s.pc) }))
        .filter(x => x.s.depth === 2 && sourceEntryInValidateOutcomes(x.source, pcContext)).at(-1);
      check(traversed.traceStage === "_validateOutcomes" && candidate, "missing failure-associated outcome trace");
      const snippet = source.subarray(candidate.source.start, candidate.source.start + candidate.source.length).toString();
      check(snippet.includes("MinOutputNotMet"), "postcondition failure source mismatch");
      rollbackTrace = { stage: traversed.traceStage, failurePc: candidate.s.pc, snippet,
        innerRevertIndex: terminal, storedViolationCode: row.security.stored.violationRecord.code };
    }
    trials.push({ key: row.key, scenario: row.scenario_id, baseline: row.baseline,
      transactionGas: row.receipt.gasUsed, latencyTransactionGas: twin.receipt.gasUsed,
      latencyMs: twin.executionTimeMs, pollingIntervalMs: twin.pollingInterval,
      grossExecutionGas: gross.toString(), intrinsicGas: intrinsic.toString(), refundApplied: refund.toString(),
      gasCategories: Object.fromEntries(Object.entries(categories).map(([k, v]) => [k, v.toString()])),
      PEC: { completePolicyGas: null, partialExternalValidatorGas: categories.knownExternalPolicyGas.toString(),
        limitation: "Internal/stateful/outcome attribution uncertified. All remaining execution gas is explicitly unassigned." },
      NE: { observedExternalPolicyEntries: counts, observedExternalPolicyEntryCount: Object.values(counts).reduce((a, b) => a + b, 0),
        completePolicyEvaluationCount: null, internalPredicateInvocationCount: null,
        limitation: "Counts from actual external frame dispatch selectors. Compiler artifacts lack certified internal entries/atomic-predicate sites." },
      policyFrames, predicateSet, securityProfile: row.security.validation, securityLatency: twin.security.validation,
      rollbackTrace, rawSelectorPredicatesAnomaly: row.predicates.status !== predicateSet.status });
  }
  return { status: "TWELVE_SMOKE_TRIALS_ONLY_NO_PUBLICATION_OR_SCOPE_CLAIM", trials,
    PO: overlapMatrix(conditions), declaredPredicateSets: conditions,
    security: { verifiedTrials: 12, resetComparisonsPassed: 12,
      retainedViolationTrials: [...profile, ...latency].filter(r => r.security.retainedBeforeReset?.storedViolationMatchesEvent).length,
      postconditionRollbackTrials: [...profile, ...latency].filter(r => r.security.validation.rollbackExercised).length,
      limitation: "Six concepts/path cells repeated across modes, not twelve independent scenarios; no quarantine-threshold or replay attack trial." },
    rawHashes: Object.fromEntries([profileDir, latencyDir].flatMap(d => ["observations.jsonl", "resets.jsonl", "attempt.json", "complete.json"].map(n => {
      const path = resolve(d, n); return [path, hash(readFileSync(path))];
    }))),
    anomalies: ["Swap builder fields were not recognized by collector PO extraction. Corrected only in this offline derived report by decoding recorded calldata; raw records remain intact.",
      "Complete PEC/internal NE/predicate counts remain unavailable; reported external-stage gas/counts are partial observations, not substituted complete metrics.",
      "One repetition per cell and no warmups; EL includes the recorded receipt polling interval and is local RPC latency, not consensus latency."] };
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const args = process.argv.slice(2), get = f => args[args.indexOf(f) + 1];
  try {
    check(["--profile", "--latency", "--output"].every(f => args.includes(f)), "--profile --latency --output required");
    const report = summarize(get("--profile"), get("--latency"));
    writeFileSync(get("--output"), JSON.stringify(report, null, 2) + "\n", { flag: "wx" });
  } catch (e) { console.error(e.message); process.exitCode = 1; }
}
