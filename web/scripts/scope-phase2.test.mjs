import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync, mkdtempSync, symlinkSync } from "node:fs";
import os from "node:os";
import { resolve } from "node:path";
import { keccak256, encodeAbiParameters, parseAbiParameters, encodeFunctionData } from "viem";
import { hashPolicyV2, hashCallsV2 } from "../lib/intentV2.ts";
import { analyzeTrace, sourceIndex } from "./scope-phase2-trace.mjs";
import { normalizedPolicy, extractPredicates, extractTransactionPredicates, jaccard, overlapMatrix } from "./scope-phase2-predicates.mjs";
import { preparePlan, outputGuard, collectSmoke } from "./scope-phase2-run.mjs";
import { validateSmokeOutcome, stable } from "./scope-phase2-security.mjs";
import { describeFrames } from "./scope-phase2-smoke-report.mjs";
import { predicateOpcode, sourceModel, classifySource } from "./scope-phase2-source-attribution.mjs";

const protocol = JSON.parse(readFileSync(new URL("../../docs/research/scope-phase2-protocol.json", import.meta.url)));
const rootCode = "0xf100", childCode = "0x600000";
const site = (pc, category, extra = {}) => ({ pc, category, sourceFile: "fixture.sol", sourceId: 0, sourceRange: [0, 1], reviewId: "TEST_ONLY", ...extra });
function envelope() {
  return {
    structLogs: [
      { depth: 1, pc: 0, op: "CALL", gas: 1000, gasCost: 510 },
      { depth: 2, pc: 0, op: "PUSH1", gas: 500, gasCost: 3 },
      { depth: 2, pc: 2, op: "STOP", gas: 497, gasCost: 0 },
      { depth: 1, pc: 1, op: "STOP", gas: 987, gasCost: 0 },
    ],
    frames: [{ start: 0, end: 3, bytecode: rootCode, codeHash: keccak256(rootCode) },
      { start: 1, end: 2, bytecode: childCode, codeHash: keccak256(childCode) }],
    mapping: { id: "SYNTHETIC_TEST_ONLY", attributionComplete: true, entriesComplete: true, predicatesComplete: true,
      codes: [{ bytecode: rootCode, codeHash: keccak256(rootCode), sourceMap: "0:1:0;0:1:0", sites: [site(0, "policy"), site(1, "other")] },
        { bytecode: childCode, codeHash: keccak256(childCode), sourceMap: "0:1:0;0:1:0", sites: [site(0, "workload"), site(2, "workload")] }] },
    receipt: { gasUsed: 21013, effectiveGasPrice: "1000000000" }, intrinsicGas: 21000, refundApplied: 0,
  };
}

test("exclusive nested CALL gas excludes forwarded gas and charges child once", () => {
  const r = analyzeTrace(envelope());
  assert.equal(r.grossExecutionGas, "13"); assert.equal(r.PEC.policyGas, "10");
  assert.equal(r.categories.workload, "3"); assert.equal(r.totalTransactionFeeWei, "21013000000000");
});
test("offline frame reconstruction independently matches nested gas oracle", () => {
  const logs = envelope().structLogs;
  logs[0].stack = ["0x01", "0x100"];
  const frames = describeFrames(logs, "0x0000000000000000000000000000000000000002");
  assert.equal(frames[0].grossGas, 13n);
  assert.equal(frames[0].directGas, 10n);
  assert.equal(frames[1].directGas, 3n);
  assert.equal(frames.reduce((a, f) => a + f.directGas, 0n), 13n);
});
test("refund is transaction-level, not silently assigned to policy", () => {
  const e = envelope(); e.refundApplied = 2; e.receipt.gasUsed -= 2;
  const r = analyzeTrace(e); assert.equal(r.PEC.policyGas, "10"); assert.equal(r.receiptTransactionGas, "21011");
});
test("missing price stays missing, not a synthetic ETH fee", () => {
  const e = envelope(); delete e.receipt.effectiveGasPrice;
  assert.equal(analyzeTrace(e).PEC.allocatedPolicyWei, null);
});
test("receipt mismatch, exceptional frame, wrong bytecode and source map are refused", () => {
  for (const mutate of [e => e.receipt.gasUsed++, e => e.structLogs[3].op = "INVALID",
    e => e.frames[0].codeHash = keccak256("0x00"), e => e.mapping.codes[0].sites[0].sourceId = 9,
    e => e.frames.pop(), e => e.refundApplied = 50000]) {
    const e = envelope(); mutate(e); assert.throws(() => analyzeTrace(e));
  }
});
test("unassigned PCs invalidate policy gas and complete NE/predicate totals", () => {
  const e = envelope(); e.mapping.codes[0].sites = [];
  const r = analyzeTrace(e); assert.equal(r.PEC.policyGas, null); assert.equal(r.NE.total, null);
  assert.equal(r.internalPredicateChecks.total, null);
});
test("opaque/no-child CALL is not silently charged as policy-only gas", () => {
  const e = envelope();
  e.structLogs = [e.structLogs[0], e.structLogs[3]];
  e.frames = [{ ...e.frames[0], end: 1 }];
  const r = analyzeTrace(e);
  assert.equal(r.PEC.policyGas, null); assert.equal(r.categories.unassigned, "13");
});
test("dynamic entry count is distinct from predicate checks and source-line hits", () => {
  const code = "0x565b5700";
  const e = { structLogs: [
    { depth: 1, pc: 0, op: "JUMP", gas: 100, gasCost: 8 },
    { depth: 1, pc: 1, op: "JUMPDEST", gas: 92, gasCost: 1 },
    { depth: 1, pc: 2, op: "JUMPI", gas: 91, gasCost: 10 },
    { depth: 1, pc: 3, op: "STOP", gas: 81, gasCost: 0 }],
    frames: [{ start: 0, end: 3, bytecode: code, codeHash: keccak256(code) }],
    mapping: { attributionComplete: true, entriesComplete: true, predicatesComplete: true, codes: [{ bytecode: code,
      codeHash: keccak256(code), sourceMap: "0:1:0;0:1:0;0:1:0;0:1:0", sites: [site(0, "policy"),
        site(1, "policy", { entry: { function: "validateCalls", kind: "internal-jump", jumpPc: 0 } }),
        site(2, "policy", { predicate: { id: "amount<=max", unit: "atomic-condition", reviewId: "TEST" } }), site(3, "policy")] }] },
    receipt: { gasUsed: 21019 }, intrinsicGas: 21000, refundApplied: 0 };
  const r = analyzeTrace(e); assert.equal(r.NE.total, 1); assert.equal(r.internalPredicateChecks.total, 1);
  const repeated = structuredClone(e);
  repeated.structLogs.splice(3, 0, { depth: 1, pc: 2, op: "JUMPI", gas: 81, gasCost: 10 });
  repeated.structLogs[4].gas = 71;
  repeated.frames[0].end = 4; repeated.receipt.gasUsed = 21029;
  assert.equal(analyzeTrace(repeated).NE.total, 1);
  assert.equal(analyzeTrace(repeated).internalPredicateChecks.total, 2);
  delete e.mapping.codes[0].sites[1].entry;
  assert.equal(analyzeTrace(e).NE.total, 0); // Multiple hits to the source range are never function counts.
});
test("security readbacks require retained evidence, asset equality and correct containment transitions", () => {
  const pre = { balances: { D: { usdc: 100n }, allowed: { usdc: 0n } }, routerAllowance: 0n,
    unauthorizedAllowance: 0n, nonceUsed: false, agentOuterNonce: 0,
    agent: { registered: true, strikes: 0n, quarantined: false }, threshold: 3n };
  const post = structuredClone(pre); post.nonceUsed = true; post.agentOuterNonce = 1; post.agent.strikes = 1n;
  const sample = { row: { scenario_id: "PILOT-05", baseline: "D" }, pre, post, receiptStatus: "success",
    signals: { intentViolation: true, intentExecuted: false, intentViolationEvent: { code: 2 } },
    stored: { storedViolation: true, storedViolationMatchesEvent: true } };
  assert.equal(validateSmokeOutcome(sample).rollbackExercised, true);
  for (const change of [x => x.post.balances.D.usdc--, x => x.stored.storedViolation = false,
    x => x.post.agent.strikes = 0n, x => x.post.agent.quarantined = true,
    x => x.post.routerAllowance = 1n, x => x.post.nonceUsed = false]) {
    const copy = structuredClone(sample); change(copy); assert.throws(() => validateSmokeOutcome(copy));
  }
  assert.notEqual(stable(pre), stable(post));
});
test("ambiguous entry and compound predicate mapping remain unresolved", () => {
  const e = envelope(); e.mapping.codes[0].sites[0].entry = { function: "validateCalls", kind: "internal-jump", jumpPc: 999 };
  e.mapping.codes[1].sites[0].predicate = { id: "compound", unit: "source-line" };
  const r = analyzeTrace(e); assert.equal(r.NE.total, null); assert.equal(r.internalPredicateChecks.total, null);
});
test("existing source mapper handles PUSH immediate PC widths", () => {
  assert.deepEqual(sourceIndex(childCode, "0:1:0;0:1:0").map(p => p.pc), [0, 2]);
});
const address = n => `0x${n.toString(16).padStart(40, "0")}`;
function input(module = 3) {
  const raw = { module, assets: [{ token: address(1), recipient: address(2), maxSpend: "100", minReceive: "0", minFinalBalance: "0" }],
    allowances: [], nativeConstraint: { maxSpend: "0", minFinalBalance: "0" }, moduleData: "0x" };
  if (module === 0) raw.moduleData = encodeAbiParameters(parseAbiParameters("address,address,uint256,bool,address,bytes4"), [address(1), address(2), 100n, false, address(1), "0xa9059cbb"]);
  if (module === 1) raw.moduleData = encodeAbiParameters(parseAbiParameters("address,address,address,address"), [address(4), address(1), address(3), address(2)]);
  if (module === 2) raw.moduleData = encodeAbiParameters(parseAbiParameters("address,address,uint256,bool"), [address(1), address(5), 100n, false]);
  const policy = normalizedPolicy(raw), calls = [{ target: address(1), value: 0n, data: "0x", operation: 0 }];
  return { instanceId: "policy-1", policy: raw, calls,
    manifest: { policyHash: hashPolicyV2(policy), callsHash: hashCallsV2(calls) } };
}
test("explicit declared condition sets support four modules without authorization atoms", () => {
  for (const moduleId of [0, 1, 2, 3]) {
    const r = extractPredicates(input(moduleId)); assert.equal(r.status, "COMPLETE_DEFINED_LITERAL_FIELD_SET");
    assert.ok(r.atoms.length >= 6); assert.ok(!r.atoms.some(s => s.includes("nonce")));
  }
});
test("predicate equality normalizes order, duplicate atoms and address case", () => {
  const a = input(), b = input(); b.instanceId = "policy-2";
  b.policy.assets.push({ ...b.policy.assets[0] });
  b.manifest.policyHash = hashPolicyV2(normalizedPolicy(b.policy));
  assert.deepEqual(extractPredicates(a).atoms, extractPredicates(b).atoms);
  assert.equal(jaccard(["A", "B"], ["B", "C"]), 1 / 3);
  assert.equal(jaccard(["A"], ["A", "A"]), 1); assert.equal(jaccard(["A"], ["B"]), 0); assert.equal(jaccard([], []), null);
});
test("literal thresholds and identity bindings remain distinct", () => {
  const a = input(), b = input(); b.policy.assets[0].maxSpend = "99"; b.policy.assets[0].recipient = address(9);
  b.manifest.policyHash = hashPolicyV2(normalizedPolicy(b.policy));
  assert.ok(jaccard(extractPredicates(a).atoms, extractPredicates(b).atoms) < 1);
});
test("collector supports advanced fields and rejects mutated executed calls", () => {
  const x = input(1);
  const advanced = { policy: x.policy, manifest: x.manifest, signedCalls: x.calls, executedCalls: x.calls };
  assert.deepEqual(extractTransactionPredicates(advanced, "advanced").atoms, extractPredicates(x).atoms);
  const changed = { ...advanced, executedCalls: [{ ...x.calls[0], value: 1n }] };
  assert.equal(extractTransactionPredicates(changed, "changed").status, "INCOMPLETE");
});
test("collector decodes submitted calldata, including the recorded advanced swap", () => {
  const abi = JSON.parse(readFileSync(new URL("../../contracts/out/CresnexIntentLockAccountV2.sol/CresnexIntentLockAccountV2.json", import.meta.url))).abi;
  const x = input(1), policy = normalizedPolicy(x.policy);
  const manifest = { ...x.manifest, version: 2, account: address(7), owner: address(8), agent: address(9), chainId: 31337n,
    nonce: 1n, validAfter: 0, validUntil: 100, allowBatch: false, evidenceMode: 1 };
  const calldata = encodeFunctionData({ abi, functionName: "executeIntent", args: [manifest, x.calls, policy, "0x"] });
  const result = extractTransactionPredicates({ calldata, calls: [], policy: {} }, "submitted", abi);
  assert.equal(result.status, "COMPLETE_DEFINED_LITERAL_FIELD_SET");
  assert.deepEqual(result.atoms, extractPredicates(x).atoms);
  const raw = readFileSync(new URL("../../docs/research/scope-smoke-validation/raw-profile/observations.jsonl", import.meta.url), "utf8")
    .trim().split("\n").map(JSON.parse).find(r => r.scenario_id === "PILOT-05");
  assert.equal(extractTransactionPredicates({ calldata: raw.callData }, "recorded-swap", abi).status, "COMPLETE_DEFINED_LITERAL_FIELD_SET");
});
test("three distinct predicate sets have hand-checked nontrivial Jaccard values", () => {
  const inputs = [input(), input(), input()];
  inputs[1].policy.assets[0].maxSpend = "99";
  inputs[2].policy.assets[0].maxSpend = "99"; inputs[2].policy.assets[0].recipient = address(9);
  const sets = inputs.map((x, i) => {
    x.instanceId = `distinct-${i}`; x.manifest.policyHash = hashPolicyV2(normalizedPolicy(x.policy));
    return extractPredicates(x);
  });
  assert.equal(jaccard(sets[0].atoms, sets[1].atoms), 5 / 7);
  assert.equal(jaccard(sets[1].atoms, sets[2].atoms), 5 / 7);
  assert.equal(jaccard(sets[0].atoms, sets[2].atoms), 1 / 2);
  assert.ok(Math.abs(overlapMatrix(sets).mean - 9 / 14) < 1e-12);
});
test("source attribution requires unique AST ownership and comparison opcode evidence", () => {
  const model = sourceModel({ nodeType: "FunctionDefinition", name: "_validateOutcomes", src: "0:100:0",
    body: { nodeType: "Block", statements: [{ nodeType: "BinaryOperation", id: 7, src: "20:5:0", operator: "<", typeDescriptions: { typeString: "bool" } }] } }, "fixture.sol");
  assert.equal(classifySource({ start: 20, length: 5, fileId: 0 }, model).category, "policy_source");
  assert.equal(classifySource({ start: 0, length: 1, fileId: -1 }, model).category, "unassigned");
  assert.equal(predicateOpcode("<", "LT"), true);
  assert.equal(predicateOpcode("!=", "EQ"), true);
  assert.equal(predicateOpcode("<", "JUMPI"), false);
  assert.equal(predicateOpcode("!=", "ISZERO"), false);
});
test("unsupported/trailing module data and mismatched policy/call binding are incomplete", () => {
  for (const mutate of [x => x.policy.module = 9, x => x.policy.moduleData = "0x01",
    x => x.manifest.policyHash = `0x${"00".repeat(32)}`, x => x.calls[0].value = 1n]) {
    const x = input(); mutate(x); assert.equal(extractPredicates(x).status, "INCOMPLETE");
  }
});
test("overlap excludes repeats, incomplete policies and cross-module pairs", () => {
  const a = extractPredicates(input()), b = extractPredicates({ ...input(), instanceId: "p2" });
  const r = overlapMatrix([a, a, b, { instanceId: "missing", status: "INCOMPLETE" }]);
  assert.equal(r.eligiblePairs, 1); assert.equal(r.excludedPairs, 2); assert.equal(r.mean, 1);
  assert.equal(overlapMatrix([]).mean, null);
  assert.throws(() => overlapMatrix([a, { ...a, atoms: [] }]));
});
test("offline plan is deterministic, excludes N/A and separates warmups", () => {
  const a = preparePlan(protocol), b = preparePlan(protocol);
  assert.deepEqual(a, b); assert.equal(a.measured_trials, 180); assert.equal(a.warmup_trials, 30);
  assert.equal(preparePlan(protocol, { smoke: true }).measured_trials, 6);
  assert.throws(() => preparePlan({ ...protocol, cells: [["PILOT-10", "A"]] }));
});
test("output protections reject existing paths and frozen/symlink destinations", () => {
  const root = mkdtempSync(resolve(os.tmpdir(), "scope-test-"));
  assert.throws(() => outputGuard(root));
  const frozen = resolve(new URL("../../paper-artifacts/", import.meta.url).pathname);
  assert.throws(() => outputGuard(resolve(frozen, "new-scope-output")));
  symlinkSync(frozen, resolve(root, "alias"));
  assert.throws(() => outputGuard(resolve(root, "alias", "new-output")));
});
test("collection cannot start without separate approval", async () => {
  await assert.rejects(collectSmoke({ mode: "latency", protocol, target: "/tmp/unused-scope", approval: false }), /approval/);
});
