import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { decodeFunctionData, encodeFunctionData, encodeErrorResult } from "viem";
import { prepareBaselinePlan, checkBaselinePlan, verifyBaselineBindings, ABI_NAMES } from "./scope-phase3-baseline-plan.mjs";
import { digest } from "./scope-phase3-bind.mjs";

const plan = await prepareBaselinePlan();
const abi = arm => JSON.parse(readFileSync(new URL(`../../contracts/out/${ABI_NAMES[arm]}.sol/${ABI_NAMES[arm]}.json`, import.meta.url))).abi;
function seal(p) {
  for (const c of p.contexts) c.context_hash = digest(Object.fromEntries(Object.entries(c).filter(([k]) => k !== "context_hash")));
  for (const pair of p.pairs) pair.context_hash = p.contexts.find(c => c.id === pair.context_id).context_hash;
  p.plan_hash = digest(Object.fromEntries(Object.entries(p).filter(([k]) => k !== "plan_hash")));
  return p;
}
test("deterministic complete offline plan has explicit N/A denominators", async () => {
  assert.deepEqual(await prepareBaselinePlan(), plan);
  assert.deepEqual(plan.expected_denominators, { contexts: 32, pairs: 192, conditional_pairs: 88, na_pairs: 104 });
  assert.equal(plan.live_collection_supported, false); assert.equal(plan.measurement_authorized, false);
  assert.equal(plan.primary_endpoint_eligible, false);
});
test("all supported ABI/signature bindings verify with zero submissions", async () => {
  const result = await verifyBaselineBindings(plan);
  assert.equal(result.verified_steps, 120); assert.equal(result.submitted_transactions, 0);
});
test("same inner transfer bytes across A/B/C/D; outer signed calls intentionally differ", () => {
  const c = plan.contexts.find(c => c.id === "legitimate/c0");
  assert.equal(new Set(Object.values(c.arms).map(a => a.steps[0].inner_hash)).size, 1);
  assert.equal(new Set(Object.values(c.arms).map(a => a.steps[0].packet.data)).size, 4);
  assert.ok(plan.pairs.filter(p => p.status !== "N/A").every(p => !p.full_transaction_equivalent && !p.security_policy_equivalent));
});
test("nonce/block setup alignment is explicit and unsupported security state is not fabricated", () => {
  for (const arm of ["A", "B", "C", "D"]) {
    const f = plan.fixtures[arm]; assert.equal(f.transactions.length, 18); assert.equal(f.owner_outer_nonce, 18);
    assert.deepEqual(f.initial_block, { number: 18, timestamp: 1700000018 });
    assert.equal(f.transactions[17].kind, arm === "D" ? "REGISTER_AGENT" : "EXCLUDED_SETUP_NONCE_PADDING");
    assert.equal(Object.keys(f.runtimeHashes).length, arm === "D" ? 10 : 9);
  }
  assert.equal(plan.contexts.find(c => c.id === "postcondition/c0").arms.A.steps, null);
  assert.equal(plan.contexts.find(c => c.id === "precondition/c0").arms.A.status, "N/A");
});
test("paired order is balanced and generated nonces are distinct except intentional replay", () => {
  for (const cohort of new Set(plan.contexts.map(c => c.cohort))) for (const pair of ["AB", "AC", "AD", "BC", "BD", "CD"]) {
    const rows = plan.pairs.filter(p => p.context_id.startsWith(cohort + "/") && p.arms.join("") === pair);
    assert.equal(rows.filter(p => p.order[0] === pair[0]).length, 2);
  }
  const nonces = plan.contexts.flatMap(c => c.inputs.filter(i => i.action !== "exact_replay").map(i => i.nonce));
  assert.equal(new Set(nonces).size, nonces.length);
});
test("non-equivalent precondition and ordinary-failure comparisons remain N/A", () => {
  const status = id => plan.pairs.find(p => p.id === id).status;
  assert.equal(status("precondition/c0/BC"), "PLANNED_CONDITIONAL_ACTION_PAIR");
  assert.equal(status("precondition/c0/BD"), "N/A");
  assert.equal(status("target_failure/c0/AD"), "N/A");
  assert.equal(status("quarantine/c0/AD"), "N/A");
});
test("replay uses identical packet and signature, with next-block timing", () => {
  for (const arm of ["A", "B", "C", "D"]) {
    const steps = plan.contexts.find(c => c.id === "replay/c0").arms[arm].steps;
    assert.deepEqual(steps[0].packet, steps[1].packet);
    assert.equal(steps[0].nonce, steps[1].nonce);
    assert.equal(steps[1].timestamp, steps[0].timestamp + 1);
    assert.ok(steps[1].expected_error_data);
  }
});
test("postcondition binding really signs the failing minimum-output condition", () => {
  const c = plan.contexts.find(c => c.id === "postcondition/c0"), step = c.arms.D.steps[0];
  const { args } = decodeFunctionData({ abi: abi("D"), data: step.packet.data });
  assert.equal(args[2].assets[0].minReceive, BigInt(step.amount) + 1n);
  assert.equal(step.expected.violation_code, 2);
});
test("plan, eligibility and compiler-pin tampering fail closed", () => {
  let p = structuredClone(plan); p.contexts[0].inputs[0].amount = "0";
  assert.throws(() => checkBaselinePlan(p), /integrity/);
  p = structuredClone(plan); p.pairs.find(p => p.status === "N/A").status = "PLANNED_CONDITIONAL_ACTION_PAIR"; seal(p);
  assert.throws(() => checkBaselinePlan(p), /eligibility/);
  p = structuredClone(plan); p.fixtures.A.runtimeHashes[p.fixtures.A.account] = "0x" + "00".repeat(32); seal(p);
  assert.throws(() => checkBaselinePlan(p), /fixture pins/);
});
test("re-signed-looking altered nonce cannot pass independent binding verification", async () => {
  const p = structuredClone(plan), step = p.contexts[0].arms.A.steps[0], a = abi("A");
  const decoded = decodeFunctionData({ abi: a, data: step.packet.data });
  decoded.args[3] += 1n;
  step.packet.data = encodeFunctionData({ abi: a, functionName: decoded.functionName, args: decoded.args }); step.packet_hash = digest(step.packet); seal(p);
  await assert.rejects(verifyBaselineBindings(p), /authorization identity/);
});
test("bad signatures are real recoverable wrong-owner signatures; specified error bytes are ABI-derived", async () => {
  const result = await verifyBaselineBindings(plan);
  assert.equal(result.verified_steps, 120);
  const step = plan.contexts.find(c => c.id === "authentication/c0").arms.D.steps[0];
  assert.equal(step.expected_error_data, encodeErrorResult({ abi: abi("D"), errorName: "InvalidOwnerSignature" }));
});
test("unsupported context counts cannot expand the preparation into a benchmark schedule", async () => {
  await assert.rejects(prepareBaselinePlan({ contexts: 200 }), /two or four/);
});
