// Fixed V2 correctness suite only. Not a Phase 3 benchmark entry point.
import { existsSync, mkdirSync, readFileSync, appendFileSync, writeFileSync, realpathSync } from "node:fs";
import { resolve, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import { createHash } from "node:crypto";
import { execFileSync } from "node:child_process";
import { encodeFunctionData } from "viem";
import { V2LocalFixtureAdapter, v2FixturePlan, fixtureRoles, coordinatorIntegrationEnvelope } from "./scope-phase3-v2-adapter.mjs";
import { createV2AdapterDriver } from "./scope-phase3-v2-driver.mjs";
import { startOwnedIntegrationAnvil } from "./scope-phase3-owned-anvil.mjs";
import { bindCase, digest } from "./scope-phase3-bind.mjs";
import { intentTypesV2 } from "../lib/intentV2.ts";
import { INTEGRATION_ORIGIN } from "./scope-phase3-integration-capability.mjs";

const ROOT = fileURLToPath(new URL("../../", import.meta.url));
const check = (ok, msg) => { if (!ok) throw new Error(msg); };
const json = x => JSON.stringify(x, (_, v) => typeof v === "bigint" ? String(v) : v, 2) + "\n";
const hash = p => createHash("sha256").update(readFileSync(p)).digest("hex");
function makeCase(plan, id, nonce, kind) {
  const c = { id, fixture_id: plan.fixture.fixture_hash, nonce: String(nonce), timestamp: 1700001000,
    module: "Transfer", module_maximum: "20000000", initial_token_balance: "1000000000000",
    assets: [{ token: plan.fixture.tokens[0], recipient: "0x000000000000000000000000000000000000abcd", maxSpend: "20000000", minReceive: "0", minFinalBalance: "0" }],
    calls: [{ token: plan.fixture.tokens[0], recipient: "0x000000000000000000000000000000000000abcd", amount: "10000000", value: "0", operation: 0 }] };
  if (kind === "rollback") c.assets[0].minReceive = "20000000";
  if (kind === "target") { c.calls[0].amount = "1000000000001"; c.module_maximum = "2000000000000"; c.assets[0].maxSpend = "2000000000000"; }
  return { ...c, semantics_hash: digest(c) };
}
export async function runV2AnvilIntegration(output) {
  const out = resolve(output), frozen = realpathSync(resolve(ROOT, "paper-artifacts"));
  check(!existsSync(out) && realpathSync(dirname(out)) !== frozen && !realpathSync(dirname(out)).startsWith(frozen + "/"), "fresh nonfrozen output required");
  check(execFileSync("git", ["-C", ROOT, "branch", "--show-current"], { encoding: "utf8" }).trim() === "research/scope", "research/scope required");
  execFileSync("python3", ["-B", resolve(ROOT, "scripts/paper/reproduce.py"), "--stage", "versions"], { cwd: ROOT, stdio: "inherit" });
  const config = JSON.parse(readFileSync(resolve(ROOT, "docs/research/scope-phase3/offline-config.json")));
  check(config.measurement_authorized === false && config.live_collection_supported === false && config.candidate_commit === null, "research collection must remain disabled");
  mkdirSync(out);
  const write = (name, value) => writeFileSync(resolve(out, name), json(value), { flag: "wx" });
  const append = (name, value) => appendFileSync(resolve(out, name), JSON.stringify(value, (_, v) => typeof v === "bigint" ? String(v) : v) + "\n");
  const plan = v2FixturePlan();
  const cases = [makeCase(plan, "authorized", 901001), makeCase(plan, "bad-signature", 901002),
    makeCase(plan, "postcondition-1", 901003, "rollback"), makeCase(plan, "postcondition-2", 901004, "rollback"),
    makeCase(plan, "postcondition-3", 901005, "rollback"), makeCase(plan, "quarantined", 901006),
    makeCase(plan, "replay", 901007), makeCase(plan, "ordinary-target-failure", 901008, "target")];
  write("attempt.json", { origin: INTEGRATION_ORIGIN, status: "STARTED_FIXED_CORRECTNESS_SUITE", caseDefinitions: cases,
    sourceCommit: execFileSync("git", ["-C", ROOT, "rev-parse", "HEAD"], { encoding: "utf8" }).trim(),
    tools: Object.fromEntries(["forge", "anvil", "node", "npm"].map(t => [t, execFileSync(t, ["--version"], { encoding: "utf8" }).trim()])),
    sources: Object.fromEntries(["scope-phase3-v2-anvil-integration.mjs", "scope-phase3-owned-anvil.mjs", "scope-phase3-v2-adapter.mjs", "scope-phase3-v2-driver.mjs", "scope-phase3-integration-capability.mjs"].map(n => [n, hash(resolve(ROOT, "web/scripts", n))])),
    PEC_complete: null, NE_whole_program_predicates: null, researchCollectionEnabled: false });
  write("fixture-plan.json", plan);
  let session, adapter;
  const groups = [], observed = [];
  try {
    session = await startOwnedIntegrationAnvil({ append: x => append("rpc.jsonl", x), logPath: resolve(out, "anvil.log") });
    const driver = createV2AdapterDriver(session.io);
    adapter = new V2LocalFixtureAdapter({ driver, plan, journal: x => append("adapter-journal.jsonl", x) });
    await adapter.setup(cases[0], plan.fixture);
    adapter.configureIntegrationCases(cases);
    const baseline = await adapter.read_state();
    write("verified-initial-state.json", baseline);
    const bindings = new Map();
    for (const c of cases) bindings.set(c.id, await bindCase(c, plan.fixture, plan.abi));
    const bad = bindings.get("bad-signature");
    const badSignature = await fixtureRoles().agent.signTypedData({ domain: { name: "Cresnex IntentLock", version: "2", chainId: 31337, verifyingContract: plan.fixture.account },
      types: intentTypesV2, primaryType: "IntentManifest", message: bad.manifest });
    bad.packet.data = encodeFunctionData({ abi: plan.abi, functionName: "executeIntent", args: [bad.manifest, bad.calls, bad.policy, badSignature] });
    bad.packet_hash = digest(bad.packet);
    write("bindings.json", [...bindings.values()]);
    const slots = async () => {
      const block = await session.io.publicClient.getBlock({ blockTag: "latest" });
      const result = {};
      for (let i = 0; i < 16; i++) result[i] = await session.io.request("eth_getStorageAt", [plan.fixture.account, `0x${i.toString(16)}`, `0x${block.number.toString(16)}`]);
      return result;
    };
    async function group(name, steps) {
      adapter.selectIntegrationCase(steps[0].c);
      const pre = await adapter.read_state();
      check(digest({ ...pre, used_nonces: {} }) === digest({ ...baseline, used_nonces: {} }), "test did not start at verified baseline");
      check(Object.values(pre.used_nonces).every(v => v === false), "baseline nonce not reset");
      const beforeSlots = await slots(), snapshot = await adapter.snapshot(), rows = [];
      try {
        for (const { c, expected, trace } of steps) {
          adapter.selectIntegrationCase(c);
          const row = await adapter.measure(c, "v2", "gas", bindings.get(c.id), 0, expected);
          observed.push(row); rows.push(row); append("observations.jsonl", row);
          if (trace) {
            const raw = await session.io.request("debug_traceTransaction", [row.transaction_hash, { disableMemory: true, disableStack: false, disableStorage: true }]);
            write(`trace-${c.id}.json`, raw);
            const writes = raw.structLogs.map((s, i) => ({ ...s, i })).filter(s => s.op === "SSTORE" && s.depth >= 3);
            const reverts = raw.structLogs.map((s, i) => ({ ...s, i })).filter(s => s.op === "REVERT" && s.depth === 2);
            check(writes.length > 0 && reverts.some(r => writes.some(w => w.i < r.i)), "rollback execution not observed");
            append("rollback-checks.jsonl", { case_id: c.id, transactionHash: row.transaction_hash,
              writes: writes.length, isolatedReverts: reverts.length, protectedStateRestored: true,
              note: "Opcode diagnostic plus protected state/event-record checks; complete PEC/NE and population RC remain uncertified." });
          }
        }
        if (name === "postcondition-and-quarantine") {
          check(rows[2].post.strikes === 3 && rows[2].post.quarantined === true
            && rows[3].post.strikes === 3 && rows[3].post.quarantined === true, "threshold/denial state mismatch");
          check(Object.keys(rows[3].post.evidence).length === 3, "three violation records not retained");
        }
      } finally {
        await adapter.restore(snapshot);
        const reset = await adapter.read_state(), afterSlots = await slots();
        check(digest(pre) === digest(reset) && digest(beforeSlots) === digest(afterSlots), "test reset differs from pre-state/storage");
        append("resets.jsonl", { name, verified: true, pre, reset, beforeSlots, afterSlots });
        if (name === "legitimate" && rows.length === 1) {
          const row = { ...rows[0], reset_verified: true, reset };
          write("coordinator-success-envelope.json", coordinatorIntegrationEnvelope(steps[0].c, row));
        }
      }
      groups.push({ name, passed: true, transactions: rows.length });
    }
    await group("legitimate", [{ c: cases[0], expected: { kind: "LEGITIMATE_SUCCESS" } }]);
    await group("authentication", [{ c: cases[1], expected: { kind: "AUTHENTICATION_FAILURE", error: "InvalidOwnerSignature" } }]);
    await group("postcondition-and-quarantine", [...cases.slice(2, 5).map(c => ({ c, expected: { kind: "POLICY_VIOLATION", code: 2 }, trace: true })),
      { c: cases[5], expected: { kind: "QUARANTINE_REJECTION", error: "AgentQuarantinedError" } }]);
    await group("nonce-replay", [{ c: cases[6], expected: { kind: "LEGITIMATE_SUCCESS" } },
      { c: cases[6], expected: { kind: "NONCE_REPLAY_REJECTION", error: "NonceAlreadyUsed" } }]);
    await group("ordinary-target-failure", [{ c: cases[7], expected: { kind: "TARGET_FAILURE" } }]);
    check(observed.length === 9 && groups.length === 5, "fixed integration denominator mismatch");
    write("complete.json", { origin: INTEGRATION_ORIGIN, status: "PASS", groups, observedTransactions: observed.length,
      PEC_complete: null, NE_whole_program_predicates: null, researchResults: false, researchCollectionEnabled: false });
  } catch (error) {
    write("failure.json", { error: error.message, stack: error.stack, groupsCompleted: groups, observedTransactions: observed.length,
      adapterPoisoned: adapter?.poisoned ?? false });
    throw error;
  } finally { if (session) await session.close(); }
}
if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  try {
    const args = process.argv.slice(2);
    check(args.length === 3 && args[0] === "--approved-local-integration" && args[1] === "--output", "use --approved-local-integration --output NEW_DIR");
    await runV2AnvilIntegration(args[2]);
  } catch (error) { console.error(error); process.exitCode = 1; }
}
