// Fixed independent A/B/C conformance tests. Never executes paired research.
import { readFileSync, writeFileSync, appendFileSync, mkdirSync, existsSync, realpathSync } from "node:fs";
import { resolve, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import { execFileSync } from "node:child_process";
import { createHash } from "node:crypto";
import { startOwnedIntegrationAnvil } from "./scope-phase3-owned-anvil.mjs";
import { createV2AdapterDriver } from "./scope-phase3-v2-driver.mjs";
import { ABCConformanceAdapter } from "./scope-phase3-abc-adapter.mjs";
import { checkBaselinePlan, verifyBaselineBindings } from "./scope-phase3-baseline-plan.mjs";
import { INTEGRATION_ORIGIN } from "./scope-phase3-integration-capability.mjs";
import { digest } from "./scope-phase3-bind.mjs";

const ROOT = fileURLToPath(new URL("../../", import.meta.url));
const check = (ok, msg) => { if (!ok) throw new Error(msg); };
const json = x => JSON.stringify(x, (_, v) => typeof v === "bigint" ? String(v) : v, 2) + "\n";
const sha = p => createHash("sha256").update(readFileSync(p)).digest("hex");
export async function runABCConformance(path) {
  check(execFileSync("git", ["-C", ROOT, "branch", "--show-current"], { encoding: "utf8" }).trim() === "research/scope", "research/scope required");
  execFileSync("python3", ["-B", resolve(ROOT, "scripts/paper/reproduce.py"), "--stage", "versions"], { cwd: ROOT, stdio: "inherit" });
  for (const name of ["scope-phase3/offline-config.json", "scope-baseline-preparation/config.json"]) {
    const c = JSON.parse(readFileSync(resolve(ROOT, "docs/research", name)));
    check(c.measurement_authorized === false && c.live_collection_supported === false && c.candidate_commit === null, "research collection must remain disabled");
  }
  const out = resolve(path), frozen = realpathSync(resolve(ROOT, "paper-artifacts"));
  check(!existsSync(out) && !realpathSync(dirname(out)).startsWith(frozen + "/") && realpathSync(dirname(out)) !== frozen, "fresh nonfrozen output required");
  const planPath = resolve(ROOT, "docs/research/scope-baseline-preparation/plan.json"), plan = checkBaselinePlan(JSON.parse(readFileSync(planPath)));
  const proof = await verifyBaselineBindings(plan);
  mkdirSync(out);
  const write = (name, value) => writeFileSync(resolve(out, name), json(value), { flag: "wx" });
  const append = (name, value) => appendFileSync(resolve(out, name), JSON.stringify(value, (_, v) => typeof v === "bigint" ? String(v) : v) + "\n");
  const sources = ["scope-phase3-abc-adapter.mjs", "scope-phase3-abc-conformance.mjs", "scope-phase3-owned-anvil.mjs", "scope-phase3-v2-driver.mjs", "scope-phase3-baseline-plan.mjs", "scope-phase3-integration-capability.mjs"];
  write("attempt.json", { origin: INTEGRATION_ORIGIN, purpose: "ABC_FIXED_CONFORMANCE_NOT_COMPARATIVE_COLLECTION", plan_hash: plan.plan_hash,
    plan_sha256: sha(planPath), sourceCommit: execFileSync("git", ["-C", ROOT, "rev-parse", "HEAD"], { encoding: "utf8" }).trim(),
    sources: Object.fromEntries(sources.map(n => [n, sha(resolve(ROOT, "web/scripts", n))])),
    baselineSources: Object.fromEntries(["SignatureOnlyAccount", "SpendLimitGuardAccount", "PathAndSpendGuardAccount"].map(n => [n, sha(resolve(ROOT, `contracts/src/baselines/${n}.sol`))])),
    tools: Object.fromEntries(["forge", "anvil", "node", "npm"].map(n => [n, execFileSync(n, ["--version"], { encoding: "utf8" }).trim()])),
    bindingVerification: proof, selected_contexts: "context index 0 only", PEC_complete: null, NE_whole_program_predicates: null,
    comparative_collection_enabled: false });
  const summaries = [];
  let observations = 0, na = 0;
  try {
    for (const arm of ["A", "B", "C"]) {
      const armDir = resolve(out, arm); mkdirSync(armDir);
      const session = await startOwnedIntegrationAnvil({ logPath: resolve(armDir, "anvil.log"), append: x => append(`${arm}/rpc.jsonl`, x) });
      try {
        const adapter = new ABCConformanceAdapter({ arm, plan, driver: createV2AdapterDriver(session.io), journal: x => append(`${arm}/journal.jsonl`, x) });
        const baseline = await adapter.setup(); write(`${arm}/verified-initial-state.json`, baseline);
        write(`${arm}/fixture.json`, plan.fixtures[arm]);
        let observed = 0, groups = 0;
        for (const context of plan.contexts.filter(c => c.context === 0)) {
          const cell = context.arms[arm];
          if (cell.status === "N/A") { na++; append("na-slots.jsonl", { arm, context_id: context.id, status: "N/A", reason: cell.reason, observations: null }); continue; }
          const pre = await adapter.read_state(); check(digest(pre) === digest(baseline), "cohort did not start at verified reset baseline");
          const id = await adapter.snapshot();
          let failed = null;
          try {
            for (let i = 0; i < cell.steps.length; i++) {
              const row = await adapter.observe(context, i);
              observed++; observations++;
              append("observations.jsonl", row);
            }
          } catch (error) { failed = error; append("errors.jsonl", { arm, context_id: context.id, error: error.message, observed, observations }); }
          finally {
            try {
              const reset = await adapter.restore(id);
              check(digest(reset) === digest(pre) && digest(reset) === digest(baseline), "cohort reset mismatch");
              append("resets.jsonl", { arm, context_id: context.id, verified: true, pre, reset });
            } catch (resetError) {
              append("errors.jsonl", { arm, context_id: context.id, stage: "RESET", error: resetError.message });
              if (failed) throw new AggregateError([failed, resetError], "trial and reset failed");
              throw resetError;
            }
          }
          if (failed) throw failed;
          groups++;
        }
        summaries.push({ arm, status: "PASS", supported_cohorts: groups, observed_transactions: observed, expected_transactions: arm === "A" ? 5 : 6 });
        check(observed === (arm === "A" ? 5 : 6), "arm denominator mismatch");
      } finally { await session.close(); }
    }
    check(observations === 17 && na === 10 && summaries.length === 3, "fixed conformance denominator mismatch");
    write("complete.json", { origin: INTEGRATION_ORIGIN, status: "PASS", baselines: summaries,
      diagnostic_transactions: observations, na_arm_cohort_slots: na, new_research_measurements: 0,
      comparative_collection_enabled: false, PEC_complete: null, NE_whole_program_predicates: null });
  } catch (error) {
    write("failure.json", { error: error.message, stack: error.stack, completed: summaries, diagnostic_transactions: observations, na });
    throw error;
  }
}
if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  try {
    const args = process.argv.slice(2);
    check(args.length === 3 && args[0] === "--approved-abc-conformance" && args[1] === "--output", "use --approved-abc-conformance --output NEW_DIR");
    await runABCConformance(args[2]);
  } catch (error) { console.error(error); process.exitCode = 1; }
}
