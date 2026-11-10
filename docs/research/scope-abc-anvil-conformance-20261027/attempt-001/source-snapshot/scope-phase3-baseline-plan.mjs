// Offline A/B/C/D preparation. No provider, process, socket or submission.
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { encodeAbiParameters, encodeDeployData, encodeFunctionData, decodeFunctionData, hashMessage,
  hashTypedData, keccak256, padHex, encodeErrorResult, recoverAddress } from "viem";
import { digest } from "./scope-phase3-bind.mjs";
import { v2FixturePlan, expectedRuntime, fixtureRoles } from "./scope-phase3-v2-adapter.mjs";
import { buildPilotPlan, validatePilotPlan } from "./paper-scenario-plan.mjs";
import { buildSimplePilotTransaction } from "./paper-transaction-builders.mjs";
import { hashCallsV2, hashPolicyV2, intentTypesV2 } from "../lib/intentV2.ts";

const ROOT = fileURLToPath(new URL("../../", import.meta.url));
const check = (ok, msg) => { if (!ok) throw new Error(msg); };
const load = path => JSON.parse(readFileSync(resolve(ROOT, path), "utf8"));
const normalize = x => JSON.parse(JSON.stringify(x, (_, v) => typeof v === "bigint" ? String(v) : v));
const OUTCOME_RULES = load("docs/research/scope-baseline-preparation/outcome-rules.json");
export const PLAN_ORIGIN = "GENERATED_UNEXECUTED_ABCD_PLAN";
export const ABI_NAMES = { A: "SignatureOnlyAccount", B: "SpendLimitGuardAccount", C: "PathAndSpendGuardAccount", D: "CresnexIntentLockAccountV2" };
export const AUTH_SCOPES = {
  A: ["chain", "account", "agent", "nonce", "expiry"],
  B: ["chain", "account", "agent", "token", "maximum", "nonce", "expiry"],
  C: ["chain", "account", "agent", "target", "selector", "maximum", "nonce", "expiry"],
  D: ["chain", "account", "owner", "agent", "version", "callsHash", "policyHash", "nonce", "validity", "batch", "evidenceMode"]
};
const artifact = name => load(`contracts/out/${name}.sol/${name}.json`);
function immutableNames(node, names = {}) {
  if (Array.isArray(node)) for (const x of node) immutableNames(x, names);
  else if (node && typeof node === "object") {
    if (node.nodeType === "VariableDeclaration" && node.mutability === "immutable") names[node.id] = node.name;
    for (const x of Object.values(node)) if (x && typeof x === "object") immutableNames(x, names);
  }
  return names;
}
export function baselineFixtures() {
  const v2 = v2FixturePlan(), result = {};
  for (const arm of ["A", "B", "C", "D"]) {
    const a = artifact(ABI_NAMES[arm]);
    check(a.metadata.compiler.version === v2.compiler, "baseline compiler pin mismatch");
    const transactions = structuredClone(v2.transactions), runtimeHashes = { ...v2.runtimeHashes };
    if (arm !== "D") {
      transactions[0] = { nonce: 0, kind: `DEPLOY_${arm}`, expectedAddress: v2.fixture.account,
        data: encodeDeployData({ abi: a.abi, bytecode: a.bytecode.object, args: [v2.fixture.owner] }) };
      // Preserve owner nonce and block-height equivalence without changing code.
      transactions[17] = { nonce: 17, kind: "EXCLUDED_SETUP_NONCE_PADDING", to: v2.fixture.owner, data: "0x" };
      runtimeHashes[v2.fixture.account] = keccak256(expectedRuntime(a, immutableNames(a.ast), { owner: padHex(v2.fixture.owner, { size: 32 }) }));
      delete runtimeHashes[v2.validator];
    }
    const body = { arm, account: v2.fixture.account, owner: v2.fixture.owner, agent: v2.fixture.agent,
      tokens: v2.fixture.tokens, chain: { id: 31337, host: "127.0.0.1", hardfork: "cancun", fork: null },
      transactions, runtimeHashes, abi_hash: digest(a.abi), compiler: v2.compiler,
      initial_block: { number: 18, timestamp: 1700000018 }, owner_outer_nonce: 18, agent_outer_nonce: 0,
      initial_token_balance: "1000000000000", native: { owner: String(10n ** 22n), agent: String(10n ** 22n), account: "0" },
      authorization_scope: AUTH_SCOPES[arm], containment_supported: arm === "D", evidence_supported: arm === "D",
      live_adapter_readiness: arm === "D" ? "VERIFIED_V2_INTEGRATION_ONLY_RESEARCH_DISABLED" : "OFFLINE_BINDING_ONLY_LIVE_ADAPTER_REQUIRED",
      live_collection_supported: false };
    result[arm] = { ...body, fixture_hash: digest(body) };
  }
  return result;
}
function expectation(cohort, arm, action) {
  if (["evidence", "quarantine"].includes(cohort) && arm !== "D") return null;
  const values = OUTCOME_RULES.actions[action]?.[arm];
  check(values, "unsupported expected outcome");
  const rule = Object.fromEntries(OUTCOME_RULES.fields.map((field, i) => [field, values[i]]));
  const { kind, receipt, intent_nonce, balances, error, violation_code: code } = rule;
  return { kind, receipt, intent_nonce, balances,
    allowances: "unchanged", native: "owner/account unchanged; agent minus actual fee", error, violation_code: code,
    strikes: arm === "D" ? code ? "increment_one" : "preserve" : null,
    quarantine: arm === "D" ? code ? "threshold" : "preserve" : null,
    evidence: arm === "D" ? code ? "append_matching_record_preserve_prior" : "preserve" : null,
    rollback_required: arm === "D" && code === 2, reject_as_attack: kind === "POLICY_VIOLATION" || kind === "PRECONDITION_REJECTION" };
}
function offlineHashClient(arm, abi, fixture) {
  return { async readContract({ address, functionName, args }) {
    if (functionName === "hashCalls") return hashCallsV2(args[0]);
    if (functionName === "hashPolicy") return hashPolicyV2(args[0]);
    if (functionName === "hashIntent") return hashTypedData({ domain: { name: "Cresnex IntentLock", version: "2", chainId: 31337, verifyingContract: fixture.D }, types: intentTypesV2, primaryType: "IntentManifest", message: args[0] });
    check(functionName === "authorizationHash" && arm !== "D", "unexpected offline hash query");
    const fn = abi.find(x => x.type === "function" && x.name === functionName);
    return hashMessage({ raw: keccak256(encodeAbiParameters([{ type: "uint256" }, { type: "address" }, ...fn.inputs], [31337n, address, ...args])) });
  } };
}
function decodeInner(arm, abi, calldata, token) {
  const { args } = decodeFunctionData({ abi, data: calldata });
  if (arm === "D") return args[1].map(c => ({ target: c.target.toLowerCase(), value: String(c.value), data: c.data, operation: c.operation }));
  if (arm === "B") return [{ target: args[0].toLowerCase(), value: "0", operation: 0,
    data: encodeFunctionData({ abi: token.abi, functionName: "transfer", args: [args[1], args[2]] }) }];
  return [{ target: args[0].toLowerCase(), value: arm === "A" ? String(args[1]) : "0", operation: 0, data: args[arm === "A" ? 2 : 1] }];
}
function pairRule(context, left, right) {
  const a = context.arms[left], b = context.arms[right];
  if (a.status === "N/A" || b.status === "N/A") return { status: "N/A", reason: "unsupported security-condition capability" };
  if (!a.steps.every((s, i) => s.inner_hash === b.steps[i].inner_hash && s.nonce === b.steps[i].nonce)) return { status: "N/A", reason: "different inner scenario inputs" };
  const projection = arm => arm.steps.map(s => [s.expected.kind, s.expected.receipt, s.expected.intent_nonce, s.expected.balances]);
  if (digest(projection(a)) !== digest(projection(b))) return { status: "N/A", reason: "non-equivalent expected enforcement, receipt or nonce semantics" };
  return { status: "PLANNED_CONDITIONAL_ACTION_PAIR", reason: "identical inner action and financial-state projection; different outer ABI/authorization scope",
    full_transaction_equivalent: false, security_policy_equivalent: false, primary_endpoint_eligible: false };
}

export async function prepareBaselinePlan(options = {}) {
  const config = load("docs/research/scope-baseline-preparation/config.json");
  const definitions = load("docs/research/scope-baseline-preparation/security-cohorts.json");
  check(config.measurement_authorized === false && config.live_collection_supported === false && config.candidate_commit === null, "offline only");
  const primary = load("docs/research/scope-phase3/offline-config.json");
  check(primary.measurement_authorized === false && primary.live_collection_supported === false && primary.candidate_commit === null, "primary collection must remain disabled");
  const count = options.contexts ?? config.contexts_per_cohort;
  check(Number.isInteger(count) && count >= 2 && count <= 4 && count % 2 === 0, "two or four offline contexts required");
  const seed = options.seed ?? config.seed, fixtures = baselineFixtures(), pilot = buildPilotPlan();
  validatePilotPlan(pilot);
  const local = fixtureRoles(), token = artifact("MockERC20"), fixture = { USDC: fixtures.D.tokens[0] };
  for (const arm of config.baselines) fixture[arm] = fixtures[arm].account;
  const contexts = [], nonceSet = new Set();
  for (const def of definitions.cohorts) for (let index = 0; index < count; index++) {
    const context = { id: `${def.id}/c${index}`, cohort: def.id, context: index, definition_hash: digest(def), arms: {}, reset_between_steps: false };
    const inputs = [];
    for (let step = 0; step < def.steps.length; step++) {
      const action = def.steps[step], replay = action === "exact_replay";
      const nonce = replay ? inputs[0].nonce : String(1n + BigInt(`0x${digest([seed, def.id, index, step]).slice(0, 32)}`));
      if (!replay) { check(!nonceSet.has(nonce), "nonce collision"); nonceSet.add(nonce); }
      const amount = action === "insufficient_token_balance" ? 1000000000001n : BigInt(1000000 + index * 1000) * (action === "overspend" ? 3n : 1n);
      const maximum = action === "insufficient_token_balance" ? 2000000000000n : BigInt(1000000 + index * 1000) * (action === "overspend" ? 1n : 2n);
      inputs.push({ action, nonce, amount: String(amount), maximum: String(maximum), timestamp: 1700001000 + index * 60 + step,
        minimum_receive: action === "insufficient_receive" ? String(amount + 1n) : "0" });
    }
    context.inputs = inputs;
    for (const arm of config.baselines) {
      if (definitions.unsupported[arm].includes(def.id)) { context.arms[arm] = { status: "N/A", reason: "baseline cannot represent this spend/postcondition/evidence/quarantine security requirement", steps: null }; continue; }
      const abi = artifact(ABI_NAMES[arm]).abi, client = offlineHashClient(arm, abi, fixture);
      const steps = [];
      for (const input of inputs) {
        if (input.action === "exact_replay") {
          const expected = expectation(def.id, arm, input.action);
          steps.push({ ...structuredClone(steps[0]), action: input.action, timestamp: input.timestamp, expected,
            expected_error_data: encodeErrorResult({ abi, errorName: expected.error, args: [] }) }); continue;
        }
        const sourceId = input.action === "overspend" ? "PILOT-03" : "PILOT-01";
        const source = pilot.find(r => r.scenario_id === sourceId && r.baseline === arm);
        const row = { ...structuredClone(source), nonce: input.nonce, measured_timestamp: input.timestamp,
          parameters: { ...source.parameters, nonce: input.nonce, amount: input.amount, max_spend: input.maximum,
            measured_timestamp: input.timestamp, valid_after: 1700000940 + index * 60, valid_until: 1700004600 + index * 60 } };
        const tx = await buildSimplePilotTransaction({ row, fixture, artifacts: { [arm]: { abi }, token }, accountRoles: local, publicClient: client });
        const decoded = decodeFunctionData({ abi, data: tx.calldata });
        if (arm === "D" && input.minimum_receive !== "0") {
          decoded.args[2].assets[0].minReceive = BigInt(input.minimum_receive);
          decoded.args[0].policyHash = hashPolicyV2(decoded.args[2]);
          tx.digest = await client.readContract({ functionName: "hashIntent", args: [decoded.args[0]] });
          decoded.args[3] = await local.owner.sign({ hash: tx.digest });
        }
        if (input.action === "bad_signature") decoded.args[decoded.args.length - 1] = await local.agent.sign({ hash: tx.digest });
        const data = encodeFunctionData({ abi, functionName: decoded.functionName, args: decoded.args });
        const inner = decodeInner(arm, abi, data, token), packet = { to: fixtures[arm].account, from: fixtures[arm].agent, value: "0", data };
        const expected = expectation(def.id, arm, input.action);
        const errorData = expected.error ? encodeErrorResult({ abi: [...abi, ...token.abi], errorName: expected.error,
          args: expected.error === "ERC20InsufficientBalance" ? [fixture[arm], 1000000000000n, BigInt(input.amount)] : [] }) : null;
        steps.push({ action: input.action, timestamp: input.timestamp, nonce: input.nonce, amount: input.amount,
          effect: { token: fixture.USDC.toLowerCase(), recipient: local.recipientAllowed.address.toLowerCase(), amount: input.amount },
          expected, expected_error_data: errorData, authorization_digest: tx.digest,
          calls_hash: arm === "D" ? hashCallsV2(decodeFunctionData({ abi, data }).args[1]) : null,
          inner, inner_hash: digest(inner), packet,
          packet_hash: digest(packet), source_row_hash: digest(source), binding_origin: "OFFLINE_ABI_AND_SIGNATURE_ONLY_NOT_DEPLOYED" });
      }
      context.arms[arm] = { status: "PREPARED_UNEXECUTED", steps };
    }
    context.input_hash = digest({ inputs, initial: { token_balance: fixtures.D.initial_token_balance, native: fixtures.D.native,
      block: fixtures.D.initial_block, owner_nonce: 18, agent_nonce: 0 } });
    context.context_hash = digest(context);
    contexts.push(context);
  }
  const pairNames = [["A", "B"], ["A", "C"], ["A", "D"], ["B", "C"], ["B", "D"], ["C", "D"]], pairs = [];
  for (const def of definitions.cohorts) for (const [left, right] of pairNames) {
    const selected = contexts.filter(c => c.cohort === def.id).sort((a, b) => digest([seed, "order", left, right, a.id]).localeCompare(digest([seed, "order", left, right, b.id])));
    selected.forEach((context, rank) => pairs.push({ id: `${context.id}/${left}${right}`, context_id: context.id,
      context_hash: context.context_hash, input_hash: context.input_hash, arms: [left, right],
      order: rank < count / 2 ? [left, right] : [right, left], ...pairRule(context, left, right),
      order_key: digest([seed, "schedule", context.id, left, right]) }));
  }
  pairs.sort((a, b) => a.order_key.localeCompare(b.order_key));
  const body = normalize({ origin: PLAN_ORIGIN, protocol_id: config.protocol_id, config_hash: digest(config), definitions_hash: digest(definitions), outcome_rules_hash: digest(OUTCOME_RULES),
    seed, contexts_per_cohort: count, fixtures, contexts, pairs,
    parent_v2_protocol_hash: digest(load("docs/research/scope-phase3/offline-config.json")),
    source_pilot_hash: digest(load("paper-artifacts/reproducibility/pilot-scenarios.json")),
    baseline_commit: load("docs/research/scope-phase3/workload-matrix.json").v2_baseline_commit,
    expected_denominators: { contexts: contexts.length, pairs: pairs.length,
      conditional_pairs: pairs.filter(p => p.status !== "N/A").length, na_pairs: pairs.filter(p => p.status === "N/A").length },
    PEC_complete: null, NE_whole_program_predicates: null, measurement_authorized: false, live_collection_supported: false,
    primary_endpoint_eligible: false, note: "No SCOPE candidate; policy equivalence and full ABI equivalence are not asserted. All generated bindings are unexecuted." });
  return { ...body, plan_hash: digest(body) };
}

export function checkBaselinePlan(plan) {
  check(plan.origin === PLAN_ORIGIN && plan.measurement_authorized === false && plan.live_collection_supported === false, "offline plan required");
  check(plan.plan_hash === digest(Object.fromEntries(Object.entries(plan).filter(([k]) => k !== "plan_hash"))), "plan integrity mismatch");
  check(digest(plan.fixtures) === digest(baselineFixtures()), "compiler-backed fixture pins changed");
  for (const context of plan.contexts) check(context.context_hash === digest(Object.fromEntries(Object.entries(context).filter(([k]) => k !== "context_hash"))), "context integrity mismatch");
  for (const pair of plan.pairs) {
    const context = plan.contexts.find(c => c.id === pair.context_id);
    check(context?.context_hash === pair.context_hash && context.input_hash === pair.input_hash, "pair input mismatch");
    const expected = pairRule(context, ...pair.arms);
    check(Object.entries(expected).every(([k, v]) => pair[k] === v), "pair eligibility changed");
  }
  return plan;
}

export async function verifyBaselineBindings(plan) {
  checkBaselinePlan(plan);
  const token = artifact("MockERC20"), local = fixtureRoles();
  let verified = 0;
  for (const context of plan.contexts) for (const arm of ["A", "B", "C", "D"]) {
    const cell = context.arms[arm];
    if (cell.status === "N/A") continue;
    const abi = artifact(ABI_NAMES[arm]).abi, fixture = { D: plan.fixtures.D.account };
    const client = offlineHashClient(arm, abi, fixture);
    for (const step of cell.steps) {
      check(step.packet_hash === digest(step.packet) && step.inner_hash === digest(step.inner), "binding hash mismatch");
      check(step.packet.to === plan.fixtures[arm].account && step.packet.from === plan.fixtures[arm].agent && step.packet.value === "0", "binding deployment mismatch");
      check(digest(decodeInner(arm, abi, step.packet.data, token)) === step.inner_hash, "decoded inner payload mismatch");
      const { args } = decodeFunctionData({ abi, data: step.packet.data });
      let d, nonce;
      if (arm === "D") {
        check(hashCallsV2(args[1]) === args[0].callsHash && hashPolicyV2(args[2]) === args[0].policyHash, "D commitments mismatch");
        d = await client.readContract({ functionName: "hashIntent", args: [args[0]] }); nonce = args[0].nonce;
      } else {
        const values = arm === "A" ? [local.agent.address, args[3], args[4]]
          : arm === "B" ? [local.agent.address, args[0], args[3], args[4], args[5]]
            : [local.agent.address, args[0], args[2], args[3], args[4], args[5]];
        d = await client.readContract({ address: plan.fixtures[arm].account, functionName: "authorizationHash", args: values });
        nonce = args[arm === "A" ? 3 : 4];
      }
      check(d === step.authorization_digest && String(nonce) === step.nonce, "authorization identity mismatch");
      const recovered = (await recoverAddress({ hash: d, signature: args.at(-1) })).toLowerCase();
      check(recovered === (step.action === "bad_signature" ? plan.fixtures[arm].agent : plan.fixtures[arm].owner), "signature recovery mismatch");
      verified++;
    }
  }
  return { origin: "OFFLINE_BINDING_CHECK_ONLY", verified_steps: verified, submitted_transactions: 0 };
}
