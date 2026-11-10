// Default is offline preparation. Collection requires a separate explicit flag.
import { readFileSync, existsSync, mkdirSync, writeFileSync, appendFileSync, openSync, fsyncSync, closeSync, realpathSync } from "node:fs";
import { resolve, relative, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import { execFileSync } from "node:child_process";
import { createHash } from "node:crypto";
import os from "node:os";
import { createWalletClient, http } from "viem";
import { buildPilotPlan, validatePilotPlan } from "./paper-scenario-plan.mjs";
import { startAnvil, stopAnvil, loadArtifacts, roles, deployFixture, verifyFixture } from "./paper-fixture-preflight.mjs";
import { buildPilotTransaction, prepareMeasuredOuterTransaction, sendPreparedMeasuredTransaction } from "./paper-measured-transaction-executor.mjs";
import { applyPilotPrerequisites } from "./paper-prerequisite-preflight.mjs";
import { extractTransactionPredicates } from "./scope-phase2-predicates.mjs";
import { captureSmokeState, observeSmokeSecurity, stable } from "./scope-phase2-security.mjs";
import { verifyStoredViolation } from "./paper-evidence.mjs";

const ROOT = fileURLToPath(new URL("../../", import.meta.url));
const DEFAULT_PROTOCOL = resolve(ROOT, "docs/research/scope-phase2-protocol.json");
const stringify = x => JSON.stringify(x, (_, v) => typeof v === "bigint" ? v.toString() : v, 2) + "\n";
const sha = bytes => createHash("sha256").update(bytes).digest("hex");
function check(ok, message) { if (!ok) throw new Error(message); }
const git = (...args) => execFileSync("git", ["-C", ROOT, ...args], { encoding: "utf8" }).trim();

export function preparePlan(protocol, { smoke = false } = {}) {
  const plan = buildPilotPlan();
  validatePilotPlan(plan);
  check(protocol.protocol_id === "scope-phase2-offline-v1", "unknown protocol");
  check(Number.isInteger(protocol.warmups_per_cell) && protocol.warmups_per_cell >= 0
    && Number.isInteger(protocol.repetitions_per_cell) && protocol.repetitions_per_cell > 0, "invalid repetitions");
  const keys = protocol.cells.map(c => c.join("/"));
  check(new Set(keys).size === keys.length && keys.length > 0, "duplicate/empty cells");
  const cells = keys.map(key => {
    const row = plan.find(r => `${r.scenario_id}/${r.baseline}` === key);
    check(row?.applicability === "APPLICABLE", "unknown/N/A cell");
    return row;
  });
  const schedule = [];
  for (const [phase, count] of [["WARMUP", smoke ? 0 : protocol.warmups_per_cell], ["MEASURED", smoke ? 1 : protocol.repetitions_per_cell]]) {
    const block = [];
    for (let repetition = 1; repetition <= count; repetition++) for (const row of cells) {
      const key = `${row.scenario_id}/${row.baseline}/${phase}/${repetition}`;
      block.push({ key, phase, repetition, row,
        order: sha(`${protocol.order_seed}:${key}`) });
    }
    schedule.push(...block.sort((a, b) => a.order.localeCompare(b.order)));
  }
  return { dataset_role: "PHASE2_MICROBENCH", protocol_id: protocol.protocol_id, smoke,
    measured_trials: schedule.filter(s => s.phase === "MEASURED").length,
    warmup_trials: schedule.filter(s => s.phase === "WARMUP").length, schedule };
}

export function outputGuard(path) {
  const target = resolve(path), frozen = resolve(ROOT, "paper-artifacts");
  check(!existsSync(target), "refusing existing output/attempt");
  // Lexical guard plus realpath of parent prevents symlink traversal.
  const rel = relative(frozen, target);
  check(rel.startsWith("..") || rel.startsWith("/"), "cannot write frozen artifacts");
  const actual = resolve(realpathSync(dirname(target)), target.split("/").at(-1));
  const actualRel = relative(realpathSync(frozen), actual);
  check(actualRel.startsWith("..") || actualRel.startsWith("/"), "symlink enters frozen artifacts");
  return target;
}

async function rpcCall(rpc, method, params = []) {
  const response = await fetch(rpc, { method: "POST", headers: { "content-type": "application/json" },
    body: JSON.stringify({ jsonrpc: "2.0", id: 1, method, params }) });
  const body = await response.json();
  check(!body.error, `${method}: ${JSON.stringify(body.error)}`);
  return body.result;
}

function durable(path, text, append = false) {
  if (append) appendFileSync(path, text); else writeFileSync(path, text, { flag: "wx" });
  const fd = openSync(path, "r");
  try { fsyncSync(fd); } finally { closeSync(fd); }
}

export async function collectSmoke({ mode, protocol, protocolHash, target, approval }) {
  check(approval === true, "separate measurement approval flag required");
  check(["profile", "latency"].includes(mode), "unknown collection mode");
  check(git("branch", "--show-current") === "research/scope", "research/scope required");
  execFileSync("python3", ["-B", resolve(ROOT, "scripts/paper/reproduce.py"), "--stage", "versions"], { cwd: ROOT });
  const output = outputGuard(target);
  const preparedPlan = preparePlan(protocol, { smoke: true });
  mkdirSync(output, { recursive: false });
  durable(resolve(output, "attempt.json"), stringify({ status: "STARTED_NO_RETRY", mode,
    sourceCommit: git("rev-parse", "HEAD"), worktree: git("status", "--porcelain"), protocolHash,
    analyzerHashes: Object.fromEntries(["scope-phase2-run.mjs", "scope-phase2-trace.mjs", "scope-phase2-predicates.mjs", "scope-phase2-security.mjs"].map(n => [n, sha(readFileSync(resolve(ROOT, "web/scripts", n)))])),
    tools: Object.fromEntries(["forge", "cast", "anvil", "node", "npm"].map(t => [t, execFileSync(t, ["--version"], { encoding: "utf8" }).trim()])),
    cpu: os.cpus()[0]?.model, os: `${os.platform()} ${os.release()}`, load: os.loadavg(),
    polling: "existing fixture publicClient defaults; inspect recorded client pollingInterval", plan: preparedPlan }));
  durable(resolve(output, "observations.jsonl"), "");
  durable(resolve(output, "resets.jsonl"), "");
  const artifacts = loadArtifacts(), accountRoles = roles();
  const anvil = await startAnvil({ stepsTracing: mode === "profile" });
  try {
    const { publicClient, chain, rpc } = anvil;
    const ownerWallet = createWalletClient({ account: accountRoles.owner, chain, transport: http(rpc) });
    const agentWallet = createWalletClient({ account: accountRoles.agent, chain, transport: http(rpc) });
    const fixture = await deployFixture({ walletClient: ownerWallet, publicClient, artifacts, accountRoles });
    await verifyFixture({ publicClient, artifacts, fixture, accountRoles });
    for (const trial of preparedPlan.schedule) {
      const snapshot = await rpcCall(rpc, "evm_snapshot");
      const transaction = await buildPilotTransaction({ row: trial.row, fixture, artifacts, accountRoles, publicClient });
      const context = { row: trial.row, transaction, fixture, artifacts, accountRoles, publicClient };
      const isolationBefore = await captureSmokeState(context);
      let security = null, result = null;
      try {
        const prereq = await applyPilotPrerequisites({ row: trial.row, measuredTransaction: transaction,
          fixture, artifacts, accountRoles, publicClient, ownerWallet, agentWallet, rpc });
        const pre = await captureSmokeState(context);
        await rpcCall(rpc, "evm_setNextBlockTimestamp", [trial.row.measured_timestamp]);
        const prepared = await prepareMeasuredOuterTransaction({ transaction, account: accountRoles.agent, publicClient });
        result = await sendPreparedMeasuredTransaction({ rpc, publicClient, prepared });
        // All profiling/readback is after the timing boundary. Profile timing is not EL.
        const post = await captureSmokeState(context);
        security = await observeSmokeSecurity({ ...context, pre, post, receipt: result.receipt });
        if (security.signals?.intentViolation) {
          const retained = await verifyStoredViolation({ publicClient, account: fixture.D, abi: artifacts.D.abi, event: security.signals.intentViolationEvent });
          check(retained.storedViolation && retained.storedViolationMatchesEvent, "violation evidence did not persist within trial");
          security.retainedBeforeReset = retained;
        }
        const runtime = await publicClient.getCode({ address: transaction.to });
        const trace = mode === "profile" ? await rpcCall(rpc, "debug_traceTransaction", [result.transactionHash,
          { disableStorage: true, disableMemory: true, disableStack: false }]) : null;
        const predicates = extractTransactionPredicates(transaction, `${trial.row.scenario_id}/${trial.row.baseline}`, artifacts[trial.row.baseline].abi);
        const record = { dataset_role: "PHASE2_MICROBENCH", key: trial.key, phase: trial.phase, mode, protocolHash,
          scenario_id: trial.row.scenario_id, baseline: trial.row.baseline, receipt: result.receipt,
          transactionHash: result.transactionHash, executionTimeNs: mode === "latency" ? result.executionTimeNs : null,
          executionTimeMs: mode === "latency" ? result.executionTimeMs : null, runtime,
          pollingInterval: publicClient.pollingInterval, excludedPrerequisiteTransactions: prereq.excludedTransactions,
          predicates, trace, security, callData: transaction.calldata,
          policyAttribution: { status: "MISSING_REVIEWED_PC_AND_FRAME_MAPPING" },
          limitations: "Six-trial smoke only; observed state subset and evidence readbacks; no full-corpus estimate." };
        durable(resolve(output, "observations.jsonl"), stringify(record).replace(/\n\s*/g, "") + "\n", true);
      } catch (error) {
        durable(resolve(output, "failure.json"), stringify({ key: trial.key, error: error.message, result, security }));
        throw error;
      } finally {
        check(await rpcCall(rpc, "evm_revert", [snapshot]) === true, "reset failed");
        const isolationAfter = await captureSmokeState(context);
        const stateEqual = stable(isolationBefore) === stable(isolationAfter);
        let evidenceClearedByReset = null;
        if (security?.signals?.intentViolation) {
          const record = await verifyStoredViolation({ publicClient, account: fixture.D, abi: artifacts.D.abi, event: security.signals.intentViolationEvent });
          evidenceClearedByReset = !record.storedViolation;
        }
        durable(resolve(output, "resets.jsonl"), stringify({ key: trial.key, stateEqual, evidenceClearedByReset, before: isolationBefore, after: isolationAfter }).replace(/\n\s*/g, "") + "\n", true);
        check(stateEqual && evidenceClearedByReset !== false, "isolation state/evidence reset mismatch");
      }
    }
    durable(resolve(output, "complete.json"), stringify({ status: "COMPLETE_SMOKE_ONLY", trials: preparedPlan.measured_trials }));
  } finally { await stopAnvil(anvil.child); }
}

async function main() {
  const args = process.argv.slice(2);
  const value = flag => { const i = args.indexOf(flag); return i < 0 ? null : args[i + 1]; };
  const protocolPath = resolve(value("--protocol") ?? DEFAULT_PROTOCOL);
  const bytes = readFileSync(protocolPath), protocol = JSON.parse(bytes);
  const target = value("--output");
  check(target, "--output NEW_DIRECTORY is required");
  if (args.includes("--collect")) {
    check(args.includes("--smoke"), "only smoke collection is implemented; full benchmark not enabled");
    await collectSmoke({ mode: value("--collect"), protocol, protocolHash: sha(bytes), target,
      approval: args.includes("--execute-approved-measurements") });
  } else {
    check(args.includes("--prepare"), "use --prepare (offline) or separately approved --collect MODE --smoke");
    check(git("branch", "--show-current") === "research/scope", "research/scope required");
    const output = outputGuard(target);
    const plan = preparePlan(protocol, { smoke: args.includes("--smoke") });
    mkdirSync(output);
    durable(resolve(output, "plan.json"), stringify({ ...plan, protocolHash: sha(bytes), execution: "NOT_EXECUTED" }));
    console.log(`Prepared ${plan.measured_trials} measured / ${plan.warmup_trials} warmup trials; no RPC or transactions.`);
  }
}
if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  main().catch(e => { console.error(e.message); process.exitCode = 1; });
}
