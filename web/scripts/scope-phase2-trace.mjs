// Offline trace accounting. No RPC, deployment, counters or production edits.
import { keccak256 } from "viem";
import { buildPcSourceTable } from "./paper-trace-provenance.mjs";
import { createHash } from "node:crypto";
import { readFileSync, writeFileSync } from "node:fs";
import { resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { outputGuard } from "./scope-phase2-run.mjs";

function check(ok, message) { if (!ok) throw new Error(message); }
function gas(value) {
  check(typeof value === "string" || (typeof value === "number" && Number.isSafeInteger(value)) || typeof value === "bigint", "invalid gas quantity");
  const result = BigInt(value);
  check(result >= 0n, "negative gas");
  return result;
}
const eth = wei => `${wei / 10n ** 18n}.${(wei % 10n ** 18n).toString().padStart(18, "0")}`;

export function sourceIndex(bytecode, sourceMap) {
  return buildPcSourceTable({ bytecode, sourceMap });
}

// Each frame's bytecode/hash and PC rules come from a separately reviewed mapping.
// No mapping is inferred merely because a source line was executed.
export function analyzeTrace({ structLogs, frames, mapping, receipt, intrinsicGas, refundApplied, transactionHash }) {
  check(Array.isArray(structLogs) && structLogs.length > 0, "empty trace");
  const rules = new Map();
  for (const code of mapping?.codes ?? []) {
    check(keccak256(code.bytecode) === code.codeHash, "mapping bytecode hash mismatch");
    check(!rules.has(code.codeHash), "duplicate code mapping");
    const pcs = new Map(sourceIndex(code.bytecode, code.sourceMap).map(x => [x.pc, x]));
    const indexed = new Map();
    for (const site of code.sites) {
      check(pcs.has(site.pc) && !indexed.has(site.pc), "invalid/duplicate mapped PC");
      check(site.sourceFile && site.sourceRange && site.reviewId, "unreviewed site");
      const src = pcs.get(site.pc);
      check(src.fileId === site.sourceId && src.start >= site.sourceRange[0]
        && src.start + src.length <= site.sourceRange[0] + site.sourceRange[1], "source-map range mismatch");
      check(["policy", "policy_support", "authorization", "workload", "containment", "other"].includes(site.category), "unknown category");
      if (site.entry) check(["internal-jump", "external-dispatch"].includes(site.entry.kind), "unsupported entry evidence");
      indexed.set(site.pc, site);
    }
    rules.set(code.codeHash, indexed);
  }
  const frameByStart = new Map();
  for (const frame of frames) {
    check(!frameByStart.has(frame.start) && Number.isInteger(frame.start) && Number.isInteger(frame.end), "duplicate/invalid frame");
    check(frame.start >= 0 && frame.end >= frame.start && frame.end < structLogs.length, "frame bounds");
    check(keccak256(frame.bytecode) === frame.codeHash, "frame bytecode hash mismatch");
    frameByStart.set(frame.start, frame);
  }
  const categories = {}, entries = {}, predicates = {};
  let unmapped = 0, uncertainEntries = 0, unknownPredicates = 0;
  const frameResult = new Map();
  function walk(start) {
    const frame = frameByStart.get(start);
    check(frame, "missing frame descriptor");
    const depth = structLogs[start].depth;
    const dispatched = new Set();
    let total = 0n;
    for (let i = start; i <= frame.end; i++) {
      const originalIndex = i;
      const step = structLogs[i];
      check(step.depth === depth, "unmatched frame depth");
      const next = structLogs[i + 1];
      let opaqueCall = false;
      let cost;
      if (next && i < frame.end && next.depth === depth + 1) {
        check(["CALL", "STATICCALL", "DELEGATECALL", "CALLCODE", "CREATE", "CREATE2"].includes(step.op), "unexpected child frame");
        const child = frameByStart.get(i + 1);
        check(child && child.end < frame.end, "missing child/resume frame");
        const childCost = walk(i + 1);
        const resume = structLogs[child.end + 1];
        check(resume.depth === depth, "missing parent resume");
        cost = gas(step.gas) - gas(resume.gas) - childCost;
        total += childCost;
        i = child.end;
      } else if (i < frame.end) {
        check(next.depth === depth, "incomplete frame");
        cost = gas(step.gas) - gas(next.gas);
        opaqueCall = ["CALL", "STATICCALL", "DELEGATECALL", "CALLCODE", "CREATE", "CREATE2"].includes(step.op);
      } else {
        check(["STOP", "RETURN", "REVERT", "SELFDESTRUCT"].includes(step.op), "unsupported exceptional/terminal trace");
        cost = gas(step.gasCost);
      }
      check(cost >= 0n, "negative exclusive cost (stipend/exception requires explicit support)");
      total += cost;
      const site = rules.get(frame.codeHash)?.get(step.pc);
      // Precompile/empty-code calls can have no child steps. Their cost cannot
      // silently become policy-only gas merely because CALL maps to a validator.
      const category = opaqueCall ? "unassigned" : site?.category ?? "unassigned";
      categories[category] = (categories[category] ?? 0n) + cost;
      if (!site || opaqueCall) unmapped++;
      if (site?.entry) {
        const previous = structLogs[originalIndex - 1];
        const valid = site.entry.kind === "external-dispatch"
          ? frame.selector === site.entry.selector && frame.dispatchVerified === true
            && frame.dispatchEntryPc === step.pc && !dispatched.has(site.entry.function)
          : step.op === "JUMPDEST" && previous?.op === "JUMP" && previous.depth === depth && site.entry.jumpPc === previous.pc;
        if (valid) {
          entries[site.entry.function] = (entries[site.entry.function] ?? 0) + 1;
          dispatched.add(site.entry.function);
        }
        else uncertainEntries++;
      }
      if (site?.predicate) {
        if (step.op === "JUMPI" && site.predicate.unit === "atomic-condition" && site.predicate.reviewId) {
          predicates[site.predicate.id] = (predicates[site.predicate.id] ?? 0) + 1;
        } else unknownPredicates++;
      }
    }
    frameResult.set(start, total);
    return total;
  }
  const root = frameByStart.get(0);
  check(root && root.end === structLogs.length - 1, "root frame must cover trace");
  const gross = walk(0);
  check(frameResult.size === frames.length, "unvisited frame descriptors");
  const intrinsic = gas(intrinsicGas), refund = gas(refundApplied), used = gas(receipt.gasUsed);
  check(refund <= (gross + intrinsic) / 5n, "Cancun refund cap exceeded");
  check(gross + intrinsic - refund === used, "receipt reconciliation failed");
  const complete = mapping?.attributionComplete === true && unmapped === 0;
  const policyGas = complete ? (categories.policy ?? 0n) : null;
  const price = receipt.effectiveGasPrice == null ? null : gas(receipt.effectiveGasPrice);
  return {
    status: complete ? "MAPPED_OFFLINE_TRACE" : "INCOMPLETE_MAPPING",
    transactionHash: transactionHash ?? null,
    traceSha256: createHash("sha256").update(JSON.stringify(structLogs)).digest("hex"),
    mappingId: mapping?.id ?? null,
    PEC: { policyGas: policyGas?.toString() ?? null, grossPolicySupportGas: categories.policy_support?.toString() ?? null,
      allocatedPolicyWei: policyGas !== null && price !== null ? (policyGas * price).toString() : null,
      allocatedPolicyETH: policyGas !== null && price !== null ? eth(policyGas * price) : null,
      note: "Gross exclusive policy opcode allocation; not a separate billed fee. Refunds apply at transaction level." },
    receiptTransactionGas: used.toString(), totalTransactionFeeWei: price === null ? null : (used * price).toString(),
    intrinsicGas: intrinsic.toString(), refundApplied: refund.toString(), grossExecutionGas: gross.toString(),
    categories: Object.fromEntries(Object.entries(categories).map(([k, v]) => [k, v.toString()])),
    NE: { unit: "dynamic-stage-entry", byFunction: entries,
      total: complete && mapping?.entriesComplete === true && uncertainEntries === 0 ? Object.values(entries).reduce((a, b) => a + b, 0) : null,
      unresolvedEntrySites: uncertainEntries, completenessAsserted: mapping?.entriesComplete === true },
    internalPredicateChecks: { byPredicate: predicates,
      total: complete && mapping?.predicatesComplete === true && unknownPredicates === 0 ? Object.values(predicates).reduce((a, b) => a + b, 0) : null,
      unresolvedSites: unknownPredicates, completenessAsserted: mapping?.predicatesComplete === true },
    unassignedSteps: unmapped,
  };
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  try {
    const args = process.argv.slice(2), input = args[args.indexOf("--input") + 1], output = args[args.indexOf("--output") + 1];
    check(args.includes("--input") && args.includes("--output"), "--input ENVELOPE --output NEW_FILE required");
    const result = analyzeTrace(JSON.parse(readFileSync(input, "utf8")));
    writeFileSync(outputGuard(output), JSON.stringify(result, null, 2) + "\n", { flag: "wx" });
  } catch (e) { console.error(e.message); process.exitCode = 1; }
}
