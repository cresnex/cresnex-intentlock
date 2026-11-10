// V2 adapter library. No research CLI, scheduler or live research collection.
// Offline fixtures or registered owned-process integration drivers only.
import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { resolve } from "node:path";
import { keccak256, encodeAbiParameters, parseAbiParameters, encodeDeployData,
  encodeFunctionData, getContractAddress, padHex, toHex, stringToHex,
  decodeFunctionData, decodeEventLog, decodeErrorResult, parseAbi, recoverTypedDataAddress } from "viem";
import { fixtureDescription, bindCase, digest } from "./scope-phase3-bind.mjs";
import { roles } from "./paper-fixture-preflight.mjs";
import { hashCallsV2, hashPolicyV2, intentTypesV2 } from "../lib/intentV2.ts";
import { extractDReceiptSignals, verifyStoredViolation } from "./paper-evidence.mjs";
import { INTEGRATION_ORIGIN, isOwnedIntegrationDriver } from "./scope-phase3-integration-capability.mjs";

const ROOT = fileURLToPath(new URL("../../", import.meta.url));
const check = (ok, message) => { if (!ok) throw new Error(message); };
const equal = (a, b) => digest(a) === digest(b);
const lower = x => x.toLowerCase();
const word = x => padHex(typeof x === "bigint" ? toHex(x) : x, { size: 32 });
const ZERO = `0x${"00".repeat(32)}`;
export const LIVE_COLLECTION_ENABLED = false;
export const FIXTURE_ORIGIN = "SYNTHETIC_ADAPTER_FIXTURE_NOT_MEASURED";
const tokenAbi = parseAbi(["function balanceOf(address) view returns(uint256)",
  "function allowance(address,address) view returns(uint256)",
  "function transfer(address,uint256) returns(bool)",
  "event Transfer(address indexed from,address indexed to,uint256 value)"]);

function artifact(name) {
  return JSON.parse(readFileSync(resolve(ROOT, `contracts/out/${name}.sol/${name}.json`)));
}
function immutableNames(ast, out = {}) {
  if (Array.isArray(ast)) for (const x of ast) immutableNames(x, out);
  else if (ast && typeof ast === "object") {
    if (ast.nodeType === "VariableDeclaration" && ast.mutability === "immutable") out[ast.id] = ast.name;
    for (const v of Object.values(ast)) if (v && typeof v === "object") immutableNames(v, out);
  }
  return out;
}
function shortString(text) {
  const bytes = Buffer.from(text);
  check(bytes.length < 32, "short string too long");
  return `0x${bytes.toString("hex").padEnd(62, "0")}${bytes.length.toString(16).padStart(2, "0")}`;
}

// Never ignore immutable ranges. Derive every value from constructor inputs.
export function expectedRuntime(a, names, values) {
  check(Object.keys(a.deployedBytecode.linkReferences ?? {}).length === 0, "unresolved library links");
  const code = Buffer.from(a.deployedBytecode.object.replace(/^0x/, ""), "hex");
  const used = new Set();
  for (const [id, sites] of Object.entries(a.deployedBytecode.immutableReferences ?? {})) {
    const name = names[id];
    check(name && values[name], `unknown immutable ${id}`);
    for (const { start, length } of sites) {
      const bytes = Buffer.from(values[name].replace(/^0x/, ""), "hex");
      check(bytes.length === length && start >= 0 && start + length <= code.length, "immutable range/value mismatch");
      for (let i = start; i < start + length; i++) { check(!used.has(i), "overlapping immutable ranges"); used.add(i); }
      bytes.copy(code, start);
    }
  }
  return `0x${code.toString("hex")}`;
}

export function v2FixturePlan() {
  const fixture = fixtureDescription();
  const v2 = artifact("CresnexIntentLockAccountV2"), validator = artifact("Phase4PolicyValidator"), token = artifact("MockERC20");
  check([v2, validator, token].every(a => a.metadata.compiler.version === "0.8.26+commit.8a97fa7a"), "compiler pin mismatch");
  const names = immutableNames(artifact("EIP712").ast, immutableNames(v2.ast));
  const validatorAddress = lower(getContractAddress({ from: fixture.account, nonce: 1n }));
  const domainHash = keccak256(encodeAbiParameters(parseAbiParameters("bytes32,bytes32,bytes32,uint256,address"),
    [keccak256(stringToHex("EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)")),
      keccak256(stringToHex("Cresnex IntentLock")), keccak256(stringToHex("2")), 31337n, fixture.account]));
  const values = { _cachedDomainSeparator: domainHash, _cachedChainId: word(31337n), _cachedThis: word(fixture.account),
    _hashedName: keccak256(stringToHex("Cresnex IntentLock")), _hashedVersion: keccak256(stringToHex("2")),
    _name: shortString("Cresnex IntentLock"), _version: shortString("2"), phase4Validator: word(validatorAddress) };
  const runtimes = { [fixture.account]: expectedRuntime(v2, names, values),
    [validatorAddress]: expectedRuntime(validator, {}, {}) };
  const tokenRuntime = expectedRuntime(token, immutableNames(token.ast), { _mockDecimals: word(6n) });
  for (const address of fixture.tokens) runtimes[address] = tokenRuntime;
  const transactions = [{ nonce: 0, kind: "DEPLOY_V2", expectedAddress: fixture.account,
    data: encodeDeployData({ abi: v2.abi, bytecode: v2.bytecode.object, args: [fixture.owner] }) }];
  for (let i = 0; i < 8; i++) transactions.push({ nonce: i + 1, kind: "DEPLOY_MOCK_TOKEN", expectedAddress: fixture.tokens[i],
    data: encodeDeployData({ abi: token.abi, bytecode: token.bytecode.object, args: ["Scope fixture token", "SFT", 6] }) });
  for (let i = 0; i < 8; i++) transactions.push({ nonce: i + 9, kind: "MINT", to: fixture.tokens[i],
    data: encodeFunctionData({ abi: token.abi, functionName: "mint", args: [fixture.account, 10n ** 12n] }) });
  transactions.push({ nonce: 17, kind: "REGISTER_AGENT", to: fixture.account,
    data: encodeFunctionData({ abi: v2.abi, functionName: "registerAgent", args: [fixture.agent] }) });
  const body = { origin: "DETERMINISTIC_UNEXECUTED_FIXTURE_PLAN", fixture, validator: validatorAddress,
    runtimeHashes: Object.fromEntries(Object.entries(runtimes).map(([a, c]) => [a, keccak256(c)])),
    abiHash: digest(v2.abi), compiler: v2.metadata.compiler.version,
    nativeBalances: { [fixture.owner]: String(10n ** 22n), [fixture.agent]: String(10n ** 22n), [fixture.account]: "0" },
    transactions, ownerNonceAfterSetup: 18, agentNonceAfterSetup: 0,
    anvil: { host: "127.0.0.1", chainId: 31337, hardfork: "cancun", timestamp: 1700000000, fork: null },
    liveCollectionEnabled: false };
  return { ...body, planHash: digest(body), runtimes, abi: v2.abi, tokenAbi: token.abi };
}

function verifyPlan(plan) {
  const expected = v2FixturePlan();
  check(equal(plan, expected), "fixture plan/artifact integrity mismatch");
}
function loopback(endpoint) {
  const url = new URL(endpoint);
  check(url.protocol === "http:" && url.hostname === "127.0.0.1" && !url.username && !url.password
    && /^\d+$/.test(url.port) && url.pathname === "/" && !url.search && !url.hash, "loopback-only endpoint required");
}
function transferEvents(receipt, plan) {
  const events = [];
  for (const log of receipt.logs) {
    if (!plan.fixture.tokens.includes(lower(log.address))) continue;
    let decoded; try { decoded = decodeEventLog({ abi: tokenAbi, ...log }); } catch { continue; }
    if (decoded.eventName === "Transfer") events.push({ token: lower(log.address), from: lower(decoded.args.from),
      to: lower(decoded.args.to), amount: String(decoded.args.value) });
  }
  return events;
}

// Driver seam matches existing viem/Anvil APIs. The separate fixed integration
// suite owns any real process; the research coordinator remains closed.
export class V2LocalFixtureAdapter {
  origin = FIXTURE_ORIGIN;
  constructor({ driver, plan = v2FixturePlan(), journal = () => {} }) {
    const integration = isOwnedIntegrationDriver(driver) && driver.origin === INTEGRATION_ORIGIN;
    check(driver.origin === FIXTURE_ORIGIN || integration, "live transport disabled");
    loopback(driver.endpoint);
    verifyPlan(plan);
    this.driver = driver; this.plan = structuredClone(plan); this.client = driver.publicClient;
    this.integration = integration; this.origin = integration ? INTEGRATION_ORIGIN : FIXTURE_ORIGIN;
    this.journal = journal; this.snapshots = new Map(); this.busy = false;
  }
  async verifyEnvironment({ fresh = true } = {}) {
    const d = this.driver, p = this.plan;
    verifyPlan(p);
    loopback(d.endpoint);
    check(await this.client.getChainId() === 31337, "incorrect chain ID");
    check(/^anvil\//i.test(await d.request("web3_clientVersion", [])), "not Anvil");
    const info = await d.request("anvil_nodeInfo", []);
    check(info.forkConfig?.forkUrl === null && info.environment?.chainId === 31337
      && (info.hardFork ?? info.environment?.hardFork)?.toLowerCase() === "cancun", "fork/environment mismatch or missing provenance");
    for (const [address, hash] of Object.entries(p.runtimeHashes)) {
      const code = await this.client.getCode({ address });
      check(code && code !== "0x" && keccak256(code) === hash, `code hash mismatch: ${address}`);
    }
    const read = (name, args = []) => this.client.readContract({ address: p.fixture.account, abi: p.abi, functionName: name, args });
    check(lower(await read("owner")) === p.fixture.owner && /^0x0{40}$/i.test(await read("pendingOwner")), "owner configuration mismatch");
    check(lower(await read("phase4Validator")) === p.validator, "validator identity mismatch");
    check(await read("paused") === false && await read("quarantineThreshold") === 3n, "containment configuration mismatch");
    const agent = await read("agents", [p.fixture.agent]);
    check(agent[0] === true && (!fresh || (agent[1] === false && agent[2] === 0n)), "agent configuration mismatch");
  }
  async setup(caseData, fixture, arm = "v2") {
    check(!this.busy && !this.poisoned && arm === "v2", "V2-only idle adapter required");
    check(equal(fixture, this.plan.fixture) && caseData.fixture_id === fixture.fixture_hash, "fixture identity mismatch");
    check(caseData.semantics_hash === digest(Object.fromEntries(Object.entries(caseData).filter(([k]) => k !== "semantics_hash"))), "case integrity mismatch");
    check(["Transfer", "Batch"].includes(caseData.module) && caseData.policy_extensions === undefined, "unsupported stateful module");
    check(caseData.initial_token_balance === String(10n ** 12n), "fixture mint amount mismatch");
    check(this.snapshots.size === 0, "unresolved snapshot prevents fixture setup");
    verifyPlan(this.plan);
    this.prepared = false; this.case = caseData; this.evidenceKeys = []; this.observedNonces = [caseData.nonce];
    // The driver applies precisely the plan, including native balance setup.
    // Driver prepares an in-memory fixture or the owned integration-test chain.
    await this.driver.prepareFixture(this.plan);
    await this.verifyEnvironment();
    const state = await this.read_state();
    check(state.agent_outer_nonce === 0 && state.owner_outer_nonce === 18, "setup outer nonce mismatch");
    check(state.used_nonces[caseData.nonce] === false, "stale signed nonce");
    check(Object.entries(state.balances).every(([k, v]) => v === (k.endsWith(`|${fixture.account}`) ? caseData.initial_token_balance : "0")), "initial protected balances mismatch");
    check(Object.values(state.allowances).every(v => v === "0"), "initial protected allowance mismatch");
    check(equal(state.native, { account: "0", owner: String(10n ** 22n), agent: String(10n ** 22n) }), "initial native balances mismatch");
    this.prepared = true;
    return state;
  }
  async read_state() {
    const p = this.plan, f = p.fixture, c = this.case;
    check(c, "case not configured");
    const block = await this.client.getBlock({ blockTag: "latest" });
    const at = block.number;
    const read = (address, abi, name, args = []) => this.client.readContract({ address, abi, functionName: name, args, blockNumber: at });
    const agent = await read(f.account, p.abi, "agents", [f.agent]);
    const holders = [...new Set([f.account, f.owner, f.agent, ...c.assets.map(a => a.recipient), ...c.calls.map(a => a.recipient)])].sort();
    const balances = {}, allowances = {}, evidence = {}, codeHashes = {};
    for (const token of f.tokens) {
      for (const holder of holders) balances[`${token}|${holder}`] = String(await read(token, tokenAbi, "balanceOf", [holder]));
      for (const spender of holders.filter(x => x !== f.account)) allowances[`${token}|${spender}`] = String(await read(token, tokenAbi, "allowance", [f.account, spender]));
    }
    for (const key of this.evidenceKeys) evidence[key] = await read(f.account, p.abi, "violations", [key]);
    for (const address of Object.keys(p.runtimeHashes)) codeHashes[address] = keccak256(await this.client.getCode({ address, blockNumber: at }));
    const owner = lower(await read(f.account, p.abi, "owner"));
    const pendingOwner = lower(await read(f.account, p.abi, "pendingOwner"));
    const state = { balances, allowances, evidence, codeHashes, owner, pendingOwner,
      agent: f.agent, account: f.account, validator: lower(await read(f.account, p.abi, "phase4Validator")),
      registered: agent[0], quarantined: agent[1], strikes: Number(agent[2]),
      paused: await read(f.account, p.abi, "paused"), threshold: Number(await read(f.account, p.abi, "quarantineThreshold")),
      used_nonces: {},
      agent_outer_nonce: await this.client.getTransactionCount({ address: f.agent, blockNumber: at }),
      owner_outer_nonce: await this.client.getTransactionCount({ address: f.owner, blockNumber: at }), native: {},
      block: { number: Number(block.number), timestamp: Number(block.timestamp), hash: block.hash } };
    for (const name of ["owner", "agent", "account"]) state.native[name] = String(await this.client.getBalance({ address: f[name], blockNumber: at }));
    for (const nonce of this.observedNonces) state.used_nonces[nonce] = await read(f.account, p.abi, "usedNonces", [BigInt(nonce)]);
    check(await this.client.getTransactionCount({ address: f.agent, blockTag: "pending" }) === state.agent_outer_nonce
      && await this.client.getTransactionCount({ address: f.owner, blockTag: "pending" }) === state.owner_outer_nonce,
    "stale/pending outer nonce snapshot");
    check(equal(await this.client.getBlock({ blockNumber: at }), block), "inconsistent read snapshot");
    return state;
  }
  configureIntegrationCases(cases) {
    check(this.integration && this.prepared && !this.busy && this.snapshots.size === 0, "integration case configuration unavailable");
    check(cases.length <= 10 && cases.every(c => c.fixture_id === this.plan.fixture.fixture_hash
      && c.semantics_hash === digest(Object.fromEntries(Object.entries(c).filter(([k]) => k !== "semantics_hash")))), "invalid fixed integration cases");
    this.integrationCases = new Map(cases.map(c => [c.id, structuredClone(c)]));
    this.observedNonces = [...new Set(cases.map(c => c.nonce))].sort();
  }
  selectIntegrationCase(caseData) {
    check(this.integration && this.prepared && !this.busy && !this.poisoned
      && equal(caseData, this.integrationCases?.get(caseData.id)), "undeclared integration case");
    this.case = structuredClone(caseData);
  }
  async snapshot() {
    check(this.prepared && !this.poisoned && !this.busy, "setup required or poisoned/busy session");
    const pre = await this.read_state();
    const id = await this.driver.request("evm_snapshot", []);
    check(typeof id === "string" && !this.snapshots.has(id), "invalid snapshot ID");
    this.snapshots.set(id, { pre, keys: [...this.evidenceKeys], caseData: this.case });
    return id;
  }
  async restore(id) {
    const saved = this.snapshots.get(id);
    check(saved, "unknown/consumed snapshot");
    this.snapshots.delete(id);
    try {
    check(await this.driver.request("evm_revert", [id]) === true, "failed chain reset");
    // Query newly recorded evidence after reset too; it must be absent.
    for (const key of this.evidenceKeys.filter(k => !saved.keys.includes(k))) {
      const record = await this.client.readContract({ address: this.plan.fixture.account, abi: this.plan.abi, functionName: "violations", args: [key] });
      check(record[0] === ZERO && record[6] === 0n, "evidence survived reset");
    }
    this.evidenceKeys = saved.keys;
    this.case = saved.caseData;
    check(equal(await this.read_state(), saved.pre), "reset readback mismatch");
    return true;
    } catch (error) {
      this.poisoned = true;
      this.journal({ status: "RESET_FAILED_NOT_RETRIED", snapshot: id, pre: saved.pre, error: error.message });
      throw error;
    }
  }
  async runFixtureTrial(caseData, binding, expected = { kind: "LEGITIMATE_SUCCESS" }, mode = "gas") {
    const id = await this.snapshot();
    let row, failure;
    try { row = await this.measure(caseData, "v2", mode, binding, 0, expected); }
    catch (error) { failure = error; }
    try { await this.restore(id); }
    catch (resetError) {
      if (failure) throw new AggregateError([failure, resetError], "trial and reset failed; both errors retained");
      throw resetError;
    }
    if (failure) throw failure;
    row.reset_verified = true;
    row.reset = await this.read_state();
    this.journal({ status: "VALIDATED_OFFLINE_FIXTURE", row });
    return row;
  }
  async measure(caseData, arm, mode, binding, repetition = 0, expected = { kind: "LEGITIMATE_SUCCESS" }) {
    check(this.prepared && !this.poisoned && !this.busy && arm === "v2" && repetition === 0, "V2 single fixture trial required");
    check(["gas", "latency"].includes(mode), "profile/live collection disabled");
    check(equal(caseData, this.case) && binding.case_id === caseData.id && binding.semantics_hash === caseData.semantics_hash
      && binding.packet_hash === digest(binding.packet), "binding/case mismatch");
    check(this.snapshots.size === 1, "one isolation snapshot required");
    this.busy = true;
    let observation = null, pre = null, post = null;
    try {
      await this.verifyEnvironment({ fresh: !this.integration });
      pre = await this.read_state();
      const replay = this.integration && expected.kind === "NONCE_REPLAY_REJECTION";
      check(pre.used_nonces[caseData.nonce] === replay, "stale signed nonce");
      check(await this.client.getTransactionCount({ address: pre.agent, blockTag: "pending" }) === pre.agent_outer_nonce, "stale/pending outer nonce");
      const decoded = decodeFunctionData({ abi: this.plan.abi, data: binding.packet.data });
      check(decoded.functionName === "executeIntent" && lower(binding.packet.to) === pre.account && binding.packet.value === "0", "transaction semantics mismatch");
      const [manifest, calls, policy, signature] = decoded.args;
      const prescribed = await bindCase(caseData, this.plan.fixture, this.plan.abi);
      // ABI encoding normalizes checksummed addresses and uint representations;
      // only the test signature may differ for authentication-negative fixtures.
      check(encodeFunctionData({ abi: this.plan.abi, functionName: "executeIntent", args: [manifest, calls, policy, "0x"] })
        === encodeFunctionData({ abi: this.plan.abi, functionName: "executeIntent", args: [prescribed.manifest, prescribed.calls, prescribed.policy, "0x"] }),
        "signed policy/manifest differs from prescribed fixture");
      check(manifest.nonce === BigInt(caseData.nonce) && lower(manifest.agent) === pre.agent
        && lower(manifest.account) === pre.account && lower(manifest.owner) === pre.owner && manifest.chainId === 31337n,
      "signed manifest identity mismatch");
      check(hashCallsV2(calls) === manifest.callsHash && hashPolicyV2(policy) === manifest.policyHash, "signed commitments mismatch");
      check(calls.length === caseData.calls.length && manifest.version === 2 && manifest.evidenceMode === 1
        && manifest.allowBatch === (calls.length > 1) && manifest.validAfter <= caseData.timestamp
        && manifest.validUntil >= caseData.timestamp && manifest.validUntil > manifest.validAfter, "manifest constraints mismatch");
      for (let i = 0; i < calls.length; i++) {
        const c = calls[i], declared = caseData.calls[i];
        const decodedCall = decodeFunctionData({ abi: tokenAbi, data: c.data });
        check(lower(c.target) === declared.token && c.value === 0n && c.operation === 0
          && decodedCall.functionName === "transfer" && lower(decodedCall.args[0]) === declared.recipient
          && String(decodedCall.args[1]) === declared.amount, "target call differs from declared fixture");
      }
      const signer = lower(await recoverTypedDataAddress({ domain: { name: "Cresnex IntentLock", version: "2", chainId: 31337, verifyingContract: pre.account },
        types: intentTypesV2, primaryType: "IntentManifest", message: manifest, signature }));
      if (expected.kind !== "AUTHENTICATION_FAILURE") check(signer === pre.owner, "unauthenticated policy/outcome classification");
      else check(expected.error === "InvalidOwnerSignature" && signer !== pre.owner, "unsupported/inconsistent authentication fixture");
      const result = await this.driver.sendPreparedFixture({ binding, outerNonce: pre.agent_outer_nonce, caseData, mode });
      observation = result;
      const receipt = result.receipt;
      check(receipt.transactionHash === result.transactionHash && receipt.gasUsed > 0n && receipt.effectiveGasPrice >= 0n, "invalid receipt");
      const tx = await this.client.getTransaction({ hash: result.transactionHash });
      check(lower(tx.from) === pre.agent && lower(tx.to) === pre.account && tx.input === binding.packet.data
        && tx.value === 0n && tx.nonce === pre.agent_outer_nonce && tx.chainId === 31337, "mined transaction identity mismatch");
      const signals = extractDReceiptSignals({ receipt, account: pre.account, abi: this.plan.abi });
      let outcomeEvents = 0;
      for (const log of receipt.logs) {
        if (lower(log.address) !== pre.account) continue;
        try {
          const d = decodeEventLog({ abi: this.plan.abi, ...log });
          if (["IntentExecuted", "IntentViolation", "ExecutionFailed"].includes(d.eventName)) outcomeEvents++;
        } catch { /* Other contract events are not outcome evidence. */ }
      }
      check(outcomeEvents === (receipt.status === "reverted" ? 0 : 1), "ambiguous/duplicate outcome events");
      const event = signals.intentViolationEvent;
      if (event) this.evidenceKeys.push(event.evidenceHash);
      post = await this.read_state();
      check(receipt.blockNumber === BigInt(post.block.number) && receipt.blockHash === post.block.hash
        && post.block.timestamp === (this.integration ? Math.max(caseData.timestamp, pre.block.timestamp + 1) : caseData.timestamp)
        && post.block.number === pre.block.number + 1, "receipt/block progression mismatch");
      const security = await this.validateOutcome({ pre, post, receipt, signals, manifest, signer, expected, result });
      const ns = result.executionTimeNs;
      check(typeof ns === "bigint" && ns > 0n && result.executionTimeMs === Number(ns) / 1e6
        && ((["scope-latency-v1","scope-latency-v2-deadline-wait"].includes(result.latency_profile) && result.timerBoundary === "candidate_broadcast_to_receipt" && result.pollingInterval === 25)
          || (result.latency_profile === undefined && result.timerBoundary === "signed_submit_to_receipt" && result.pollingInterval === 4000)) && result.trace === null, "timing methodology mismatch");
      return { origin: this.origin, case_id: caseData.id, arm: "v2", mode, repetition,
        packet_hash: binding.packet_hash, transaction_hash: result.transactionHash,
        receipt, elapsed_ns: mode === "latency" ? String(ns) : null, elapsed_ms: mode === "latency" ? result.executionTimeMs : null,
        pre, post, security, PEC_complete: null, NE_whole_program_predicates: null,
        polling_interval_ms: result.pollingInterval, timer_boundary: result.timerBoundary, trace: null,
        revert_data: result.revertData ?? null,
        events: { intent_executed: signals.intentExecuted, violation: signals.intentViolationEvent, execution_failed: signals.executionFailed },
        target_events: transferEvents(receipt, this.plan) };
    } catch (error) {
      this.journal({ status: "FAILED_NOT_RETRIED", case_id: caseData.id, pre, post, observation, error: error.message });
      throw error;
    } finally { this.busy = false; }
  }
  async validateOutcome({ pre, post, receipt, signals, manifest, signer, expected, result }) {
    const integrationRejection = this.integration && ["NONCE_REPLAY_REJECTION", "QUARANTINE_REJECTION"].includes(expected.kind);
    check(integrationRejection || ["LEGITIMATE_SUCCESS", "AUTHENTICATION_FAILURE", "POLICY_VIOLATION", "TARGET_FAILURE"].includes(expected.kind), "unsupported outcome classification");
    for (const k of ["owner", "pendingOwner", "agent", "account", "validator", "registered", "paused", "threshold", "owner_outer_nonce", "codeHashes"])
      check(equal(pre[k], post[k]), `protected configuration changed: ${k}`);
    check(post.agent_outer_nonce === pre.agent_outer_nonce + 1, "outer nonce accounting mismatch");
    const fee = receipt.gasUsed * receipt.effectiveGasPrice;
    check(BigInt(post.native.agent) === BigInt(pre.native.agent) - fee && post.native.owner === pre.native.owner
      && post.native.account === pre.native.account, "native state/fee mismatch");
    check(equal(pre.allowances, post.allowances), "unsafe allowance survived");
    const events = [signals.intentExecuted, signals.intentViolation, signals.executionFailed].filter(Boolean).length;
    if (expected.kind === "AUTHENTICATION_FAILURE" || integrationRejection) {
      const decodedError = decodeErrorResult({ abi: this.plan.abi, data: result.revertData });
      if (integrationRejection) {
        check(expected.error === (expected.kind === "NONCE_REPLAY_REJECTION" ? "NonceAlreadyUsed" : "AgentQuarantinedError"), "rejection reason mismatch");
        check(expected.kind === "NONCE_REPLAY_REJECTION" ? pre.used_nonces[this.case.nonce] : pre.quarantined, "rejection prerequisite missing");
      }
      check(receipt.status === "reverted" && events === 0 && typeof expected.error === "string" && expected.error.length > 0
        && decodedError.errorName === expected.error, "authentication outcome mismatch");
      check(equal(pre.used_nonces, post.used_nonces) && pre.strikes === post.strikes && pre.quarantined === post.quarantined
        && equal(pre.evidence, post.evidence) && equal(pre.balances, post.balances), "authentication rejection changed protected state");
      check(receipt.logs.length === 0, "reverted receipt retained logs");
    } else {
      check(receipt.status === "success" && events === 1 && signer === pre.owner
        && equal(post.used_nonces, { ...pre.used_nonces, [this.case.nonce]: true }), "authenticated outcome/nonce mismatch");
      const event = signals.intentExecutedEvent ?? signals.intentViolationEvent ?? signals.executionFailedEvent;
      const intentDigest = await this.client.readContract({ address: pre.account, abi: this.plan.abi, functionName: "hashIntent", args: [manifest], blockNumber: receipt.blockNumber });
      check(lower(event.agent) === pre.agent && event.intentDigest === intentDigest, "outcome event identity mismatch");
      if (expected.kind !== "POLICY_VIOLATION") check(event.callsHash === manifest.callsHash, "outcome calls hash mismatch");
      if (expected.kind === "LEGITIMATE_SUCCESS") {
        const balances = structuredClone(pre.balances);
        for (const call of this.case.calls) {
          const a = `${call.token}|${pre.account}`, b = `${call.token}|${call.recipient}`;
          balances[a] = String(BigInt(balances[a]) - BigInt(call.amount));
          balances[b] = String(BigInt(balances[b]) + BigInt(call.amount));
        }
        check(signals.intentExecuted && equal(balances, post.balances), "legitimate protected effects mismatch");
        const transfers = transferEvents(receipt, this.plan);
        check(equal(transfers, this.case.calls.map(c => ({ token: c.token, from: pre.account, to: c.recipient, amount: c.amount }))), "target transfer ordering mismatch");
      } else {
        check(equal(pre.balances, post.balances), "rejected unsafe inner effects survived");
        check(transferEvents(receipt, this.plan).length === 0, "rejected inner transfer log survived");
      }
      if (expected.kind === "POLICY_VIOLATION") {
        check(signals.intentViolation && Number(signals.intentViolationEvent.code) === expected.code
          && Number(signals.intentViolationEvent.module) === (this.case.module === "Transfer" ? 0 : 3), "policy violation classification mismatch");
        const stored = await verifyStoredViolation({ publicClient: this.client, account: pre.account, abi: this.plan.abi, event: signals.intentViolationEvent });
        check(stored.storedViolationMatchesEvent && stored.violationRecord.callsHash === manifest.callsHash
          && stored.violationRecord.blockNumber === receipt.blockNumber && stored.violationRecord.timestamp === BigInt(post.block.timestamp), "stored evidence identity mismatch");
        check(post.strikes === pre.strikes + 1 && post.quarantined === (post.strikes >= post.threshold), "policy containment mismatch");
      } else check(pre.strikes === post.strikes && pre.quarantined === post.quarantined && equal(pre.evidence, post.evidence), "non-policy failure changed containment");
      if (expected.kind === "TARGET_FAILURE") check(signals.executionFailed, "ordinary target failure misclassified");
    }
    for (const [key, record] of Object.entries(pre.evidence)) check(equal(record, post.evidence[key]), "prior evidence changed");
    // This adapter proves restored monitored state, not an independently traced
    // write-then-revert path. RC certification requires additional trace evidence.
    return { verified: true, kind: expected.kind, unsafeEffectsAbsent: expected.kind !== "LEGITIMATE_SUCCESS",
      rollback_exercised: null, limitation: "Declared Transfer/Batch token/native/allowance/configuration/evidence readbacks only; not whole-chain state or RC certification." };
  }
}

// Expose local test roles for fixture drivers without duplicating key handling.
export const fixtureRoles = roles;
export { V2LocalFixtureAdapter as V2LocalAdapter };

// Data-only bridge for independently rechecking success fixture records with
// the existing Python coordinator validators. Never changes adapter origin or
// makes a fixture acceptable to live collection or the paired claim analyzer.
export function coordinatorFixtureEnvelope(caseData, row) {
  check(row.origin === FIXTURE_ORIGIN, "verified offline fixture required");
  return coordinatorEnvelope(caseData, row);
}
export function coordinatorIntegrationEnvelope(caseData, row) {
  check(row.origin === INTEGRATION_ORIGIN, "local integration diagnostic required");
  return coordinatorEnvelope(caseData, row);
}
function coordinatorEnvelope(caseData, row) {
  check(row.reset_verified === true, "verified reset required");
  return JSON.parse(JSON.stringify({ origin: row.origin, case: caseData, row,
    observation: { receipt: { ...row.receipt, chainId: 31337, timestamp: row.post.block.timestamp },
      transaction_hash: row.transaction_hash, packet_hash: row.packet_hash,
      elapsed_ns: row.elapsed_ns, elapsed_ms: row.elapsed_ms, polling_interval_ms: row.polling_interval_ms,
      timer_boundary: row.timer_boundary, trace: null, events: row.events, target_events: row.target_events } },
  (_, v) => typeof v === "bigint" ? String(v) : v));
}
