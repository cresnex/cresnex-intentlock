// Pure adapter integrity/classification tests. No process or socket is created.
import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { ABCConformanceAdapter, classifyABC } from "./scope-phase3-abc-adapter.mjs";
import { registerOwnedIntegrationDriver, INTEGRATION_ORIGIN } from "./scope-phase3-integration-capability.mjs";

const plan = JSON.parse(readFileSync(new URL("../../docs/research/scope-baseline-preparation/plan.json", import.meta.url)));
function mockDriver(changes = {}) {
  return registerOwnedIntegrationDriver({ origin: INTEGRATION_ORIGIN, endpoint: "http://127.0.0.1:18545", publicClient: {}, ...changes });
}
test("supported success/rejection categories remain distinct", () => {
  for (const a of ["A", "B", "C"]) {
    assert.equal(classifyABC(a, "authorized_transfer", "success", null), "LEGITIMATE");
    assert.equal(classifyABC(a, "bad_signature", "reverted", "InvalidAuthorization"), "AUTHENTICATION_REJECTION");
    assert.equal(classifyABC(a, "exact_replay", "reverted", "InvalidAuthorization"), "REPLAY_REJECTION");
    assert.equal(classifyABC(a, "insufficient_token_balance", "reverted", a === "B" ? "ERC20InsufficientBalance" : "ExecutionFailed"), "ORDINARY_TARGET_FAILURE");
  }
  assert.equal(classifyABC("B", "overspend", "reverted", "SpendExceeded"), "PRECONDITION_REJECTION");
  assert.equal(classifyABC("C", "overspend", "reverted", "PathRejected"), "PRECONDITION_REJECTION");
});
test("wrong status/error and unsupported enforcement are unresolved, never guessed", () => {
  for (const args of [["A", "overspend", "success", null], ["B", "bad_signature", "success", null],
    ["C", "overspend", "reverted", "ExecutionFailed"], ["C", "insufficient_receive", "reverted", "PathRejected"],
    ["A", "exact_replay", "reverted", "ExecutionFailed"]]) assert.throws(() => classifyABC(...args), /incorrect/);
});
test("unregistered live metadata cannot instantiate an adapter", () => {
  assert.throws(() => new ABCConformanceAdapter({ arm: "A", plan, driver: { origin: INTEGRATION_ORIGIN } }), /owned integration driver/);
  assert.throws(() => new ABCConformanceAdapter({ arm: "D", plan, driver: mockDriver() }), /ABC only/);
});
test("unsafe endpoints fail before any driver method", () => {
  for (const endpoint of ["http://0.0.0.0:18545", "http://example.invalid:8545", "https://127.0.0.1:18545", "http://127.0.0.1:18545/?fork=x"]) {
    assert.throws(() => new ABCConformanceAdapter({ arm: "A", plan, driver: mockDriver({ endpoint }) }), /unsafe endpoint/);
  }
});
test("chain/client misconfiguration fails before state reads", async () => {
  const adapter = new ABCConformanceAdapter({ arm: "A", plan, driver: mockDriver({ publicClient: { getChainId: async () => 1 } }) });
  await assert.rejects(adapter.verifyEnvironment(), /incorrect chain\/client/);
});
test("actual fork metadata is rejected", async () => {
  const adapter = new ABCConformanceAdapter({ arm: "B", plan, driver: mockDriver({ publicClient: { getChainId: async () => 31337 },
    request: async m => m === "web3_clientVersion" ? "anvil/v1.7.1" : { hardFork: "Cancun", environment: { chainId: 31337 }, forkConfig: { forkUrl: "https://example.invalid" } } }) });
  await assert.rejects(adapter.verifyEnvironment(), /fork\/configuration/);
});
test("mismatched runtime code and owner are independently rejected", async () => {
  for (const fault of ["code", "owner"]) {
    const fixture = plan.fixtures.C;
    const runtime = JSON.parse(readFileSync(new URL("../../docs/research/scope-abc-anvil-conformance-20261027/attempt-001/C/fixture.json", import.meta.url)));
    assert.deepEqual(runtime.runtimeHashes, fixture.runtimeHashes);
    const driver = mockDriver({ publicClient: { getChainId: async () => 31337,
      getCode: async () => "0x00", readContract: async () => fixture.agent },
      request: async m => m === "web3_clientVersion" ? "anvil/v1.7.1" : { hardFork: "Cancun", environment: { chainId: 31337 }, forkConfig: { forkUrl: null } } });
    const adapter = new ABCConformanceAdapter({ arm: "C", plan, driver });
    if (fault === "owner") {
      // Use the pinned compiler runtimes, not a truthy code-verification flag.
      const v2 = await import("./scope-phase3-v2-adapter.mjs");
      const { ABI_NAMES, baselineFixtures } = await import("./scope-phase3-baseline-plan.mjs");
      const a = JSON.parse(readFileSync(new URL(`../../contracts/out/${ABI_NAMES.C}.sol/${ABI_NAMES.C}.json`, import.meta.url)));
      const names = {};
      const walk = x => { if (x && typeof x === "object") { if (x.mutability === "immutable") names[x.id] = x.name; for (const v of Object.values(x)) if (v && typeof v === "object") walk(v); } };
      walk(a.ast);
      const { padHex } = await import("viem");
      const code = v2.expectedRuntime(a, names, { owner: padHex(fixture.owner, { size: 32 }) });
      const tokenCode = v2.v2FixturePlan().runtimes[fixture.tokens[0]];
      assert.deepEqual(baselineFixtures().C.runtimeHashes, fixture.runtimeHashes);
      driver.publicClient.getCode = async ({ address }) => address === fixture.account ? code : tokenCode;
    }
    await assert.rejects(adapter.verifyEnvironment(), fault === "code" ? /runtime mismatch/ : /owner mismatch/);
  }
});
test("failed reset poisons the session and retains its failure", async () => {
  const events = [], adapter = new ABCConformanceAdapter({ arm: "A", plan, driver: mockDriver({ request: async () => false }), journal: e => events.push(e) });
  adapter.snapshots.set("0x1", { marker: "pre" });
  await assert.rejects(adapter.restore("0x1"), /reset RPC failed/);
  assert.equal(adapter.poisoned, true); assert.equal(events[0].status, "RESET_FAILED_NOT_RETRIED");
  await assert.rejects(adapter.restore("0x1"), /unknown\/consumed/);
});
test("inconsistent reset readback is rejected even if RPC says true", async () => {
  const adapter = new ABCConformanceAdapter({ arm: "A", plan, driver: mockDriver({ request: async () => true }) });
  adapter.snapshots.set("0x1", { marker: "pre" }); adapter.read_state = async () => ({ marker: "changed" });
  await assert.rejects(adapter.restore("0x1"), /reset state mismatch/);
  assert.equal(adapter.poisoned, true);
});
test("uninitialized snapshots and undeclared contexts cannot execute", async () => {
  const adapter = new ABCConformanceAdapter({ arm: "A", plan, driver: mockDriver() });
  await assert.rejects(adapter.snapshot(), /uninitialized/);
  await assert.rejects(adapter.observe({ id: "unknown" }, 0), /unregistered/);
});
