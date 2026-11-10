// In-memory RPC/state fixtures. No Anvil process, socket or research measurement.
import test from "node:test";
import assert from "node:assert/strict";
import { writeFileSync } from "node:fs";
import { encodeAbiParameters, encodeEventTopics, encodeErrorResult, getAbiItem, parseTransaction,
  recoverTransactionAddress, keccak256, hashTypedData, decodeFunctionData, encodeFunctionData } from "viem";
import { V2LocalFixtureAdapter, v2FixturePlan, expectedRuntime, FIXTURE_ORIGIN, LIVE_COLLECTION_ENABLED, fixtureRoles, coordinatorFixtureEnvelope } from "./scope-phase3-v2-adapter.mjs";
import { createOfflineV2FixtureDriver } from "./scope-phase3-v2-driver.mjs";
import { bindCase, digest } from "./scope-phase3-bind.mjs";
import { intentTypesV2, hashPolicyV2 } from "../lib/intentV2.ts";

const ZERO = `0x${"00".repeat(32)}`;
const ZERO_ADDRESS = `0x${"00".repeat(20)}`;
const plan = v2FixturePlan();
const transferAbi = [{ type: "event", name: "Transfer", inputs: [
  { name: "from", type: "address", indexed: true }, { name: "to", type: "address", indexed: true },
  { name: "value", type: "uint256", indexed: false }] }];
const clone = structuredClone;
function event(abi, name, args, address) {
  const item = getAbiItem({ abi, name });
  const dataInputs = item.inputs.filter(x => !x.indexed);
  return { address, topics: encodeEventTopics({ abi, eventName: name, args }),
    data: encodeAbiParameters(dataInputs, dataInputs.map(i => args[i.name])) };
}
function fixtureCase(module = "Transfer") {
  const body = { id: `OFFLINE-${module}`, fixture_id: plan.fixture.fixture_hash, module,
    module_maximum: "20000000", nonce: "777", timestamp: 1700001000, initial_token_balance: "1000000000000",
    assets: [{ token: plan.fixture.tokens[0], recipient: "0x000000000000000000000000000000000000abcd",
      maxSpend: "20000000", minReceive: "0", minFinalBalance: "0" }],
    calls: Array.from({ length: module === "Transfer" ? 1 : 2 }, () => ({ token: plan.fixture.tokens[0],
      recipient: "0x000000000000000000000000000000000000abcd", amount: "10000000", value: "0", operation: 0 })) };
  return { ...body, semantics_hash: digest(body) };
}

// Hand-authored Ethereum/RPC fixture model, not an EVM or security certificate.
class MemoryChain {
  origin = FIXTURE_ORIGIN;
  inMemory = true;
  endpoint = "http://127.0.0.1:18545";
  constructor(kind = "LEGITIMATE_SUCCESS", options = {}) {
    this.kind = kind; this.options = options; this.requests = []; this.clockTick = 0n;
    this.clock = () => { this.clockTick += 1000000n; return this.clockTick; };
    this.reset();
    this.publicClient = { pollingInterval: 4000,
      getChainId: async () => options.wrongChain ? 1 : 31337,
      getGasPrice: async () => 1000000000n,
      getCode: async ({ address }) => options.badCode ? "0x00" : this.s.codes[address.toLowerCase()] ?? "0x",
      getBlock: async () => clone(this.s.block),
      getBalance: async ({ address }) => this.s.native[address.toLowerCase()] ?? 0n,
      getTransactionCount: async ({ address, blockTag }) => (this.s.nonces[address.toLowerCase()] ?? 0)
        + (options.pendingNonce && blockTag === "pending" && address.toLowerCase() === plan.fixture.agent ? 1 : 0),
      readContract: async q => this.read(q),
      waitForTransactionReceipt: async ({ hash }) => clone(this.receipts.get(hash)),
      getTransaction: async ({ hash }) => clone(this.transactions.get(hash)) };
  }
  reset() {
    this.s = { block: { number: 0n, timestamp: 1700000000n, hash: ZERO }, native: {}, nonces: {}, codes: {},
      balances: {}, allowances: {}, used: {}, records: {}, registered: false, quarantined: false, strikes: 0n };
    this.receipts = new Map(); this.transactions = new Map(); this.snapshots = new Map(); this.sequence = 0;
  }
  read({ address, functionName: fn, args = [] }) {
    const f = plan.fixture;
    if (fn === "balanceOf") return this.s.balances[`${address.toLowerCase()}|${args[0].toLowerCase()}`] ?? 0n;
    if (fn === "allowance") return this.s.allowances[`${address.toLowerCase()}|${args[1].toLowerCase()}`] ?? 0n;
    if (fn === "owner") return this.options.badOwner ? f.agent : f.owner;
    if (fn === "pendingOwner") return ZERO_ADDRESS;
    if (fn === "phase4Validator") return plan.validator;
    if (fn === "paused") return false;
    if (fn === "quarantineThreshold") return 3n;
    if (fn === "agents") return [this.options.badAgent ? false : this.s.registered, this.s.quarantined, this.s.strikes];
    if (fn === "usedNonces") return this.options.staleNonce || this.s.used[String(args[0])] || false;
    if (fn === "violations") return clone(this.s.records[args[0]] ?? [ZERO, ZERO_ADDRESS, 0, 0, ZERO, ZERO, 0n, false, 0n, 0n]);
    if (fn === "hashIntent") return hashTypedData({ domain: { name: "Cresnex IntentLock", version: "2", chainId: 31337, verifyingContract: f.account },
      types: intentTypesV2, primaryType: "IntentManifest", message: args[0] });
    throw new Error(`Unexpected read ${fn}`);
  }
  async request(method, params) {
    this.requests.push({ method, params: clone(params) });
    if (method === "anvil_reset") { this.reset(); return true; }
    if (method === "web3_clientVersion") return "anvil/v1.7.1";
    if (method === "anvil_nodeInfo") return this.options.actualAnvilSchema
      ? { forkConfig: { forkUrl: null }, hardFork: "Cancun", environment: { chainId: 31337 } }
      : { forkConfig: { forkUrl: this.options.fork ? "https://example.invalid" : null }, environment: { chainId: 31337, hardFork: "cancun" } };
    if (method === "anvil_setBalance") { this.s.native[params[0].toLowerCase()] = BigInt(params[1]); return true; }
    if (method === "evm_setNextBlockTimestamp") { this.nextTimestamp = BigInt(params[0]); return true; }
    if (method === "evm_snapshot") { const id = `0x${++this.sequence}`; this.snapshots.set(id, clone(this.s)); return id; }
    if (method === "evm_revert") {
      if (this.options.failedReset) return false;
      const records = this.s.records;
      this.s = clone(this.snapshots.get(params[0])); this.snapshots.delete(params[0]);
      if (this.options.badResetState) this.s.strikes = 9n;
      if (this.options.resetEvidenceSurvives) this.s.records = records;
      return true;
    }
    if (method === "debug_traceTransaction") return { failed: true,
      returnValue: encodeErrorResult({ abi: plan.abi, errorName: "InvalidOwnerSignature" }) };
    assert.equal(method, "eth_sendRawTransaction");
    const raw = params[0], tx = parseTransaction(raw), from = (await recoverTransactionAddress({ serializedTransaction: raw })).toLowerCase();
    const hash = keccak256(raw), owner = from === plan.fixture.owner;
    assert.equal(tx.chainId, 31337); assert.equal(tx.nonce, this.s.nonces[from] ?? 0);
    const block = { number: this.s.block.number + 1n, timestamp: this.nextTimestamp ?? this.s.block.timestamp + 1n,
      hash: keccak256(`0x${(this.s.block.number + 1n).toString(16).padStart(64, "0")}`) };
    this.nextTimestamp = null;
    const receipt = { transactionHash: hash, blockNumber: block.number, blockHash: block.hash,
      gasUsed: 150000n, effectiveGasPrice: 1000000000n, status: "success", logs: [] };
    if (owner) {
      const step = plan.transactions[tx.nonce];
      assert.equal(tx.data, step.data); assert.equal(tx.to?.toLowerCase(), step.to);
      if (step.expectedAddress) {
        receipt.contractAddress = step.expectedAddress;
        this.s.codes[step.expectedAddress] = plan.runtimes[step.expectedAddress];
        if (tx.nonce === 0) this.s.codes[plan.validator] = plan.runtimes[plan.validator];
      }
      if (step.kind === "MINT") this.s.balances[`${step.to}|${plan.fixture.account}`] = 10n ** 12n;
      if (step.kind === "REGISTER_AGENT") this.s.registered = true;
    } else {
      assert.equal(from, plan.fixture.agent);
      const [m, calls] = decodeFunctionData({ abi: plan.abi, data: tx.data }).args;
      const intentDigest = this.read({ functionName: "hashIntent", args: [m] });
      const common = { intentDigest, agent: plan.fixture.agent, callsHash: m.callsHash };
      if (this.kind === "AUTHENTICATION_FAILURE") receipt.status = "reverted";
      else {
        this.s.used[String(m.nonce)] = true;
        if (this.kind === "LEGITIMATE_SUCCESS") {
          receipt.logs.push(event(plan.abi, "IntentExecuted", common, plan.fixture.account));
          for (const c of calls) {
            const rawCall = decodeFunctionData({ abi: plan.tokenAbi, data: c.data });
            const recipient = rawCall.args[0].toLowerCase(), amount = rawCall.args[1], token = c.target.toLowerCase();
            const a = `${token}|${plan.fixture.account}`, b = `${token}|${recipient}`;
            this.s.balances[a] -= amount; this.s.balances[b] = (this.s.balances[b] ?? 0n) + amount;
            receipt.logs.push(event(transferAbi, "Transfer", { from: plan.fixture.account, to: recipient, value: amount }, token));
          }
        } else if (this.kind === "TARGET_FAILURE") receipt.logs.push(event(plan.abi, "ExecutionFailed", { ...common, failureHash: ZERO }, plan.fixture.account));
        else {
          this.s.strikes++; this.s.quarantined = this.s.strikes >= 3n;
          const evidenceHash = keccak256(`0x${"11".repeat(32)}`);
          this.s.records[evidenceHash] = [intentDigest, plan.fixture.agent, 1, 0, m.callsHash, ZERO, this.s.strikes, this.s.quarantined, block.number, block.timestamp];
          receipt.logs.push(event(plan.abi, "IntentViolation", { ...common, code: 1, module: 0, evidenceHash,
            strikeCount: this.s.strikes, quarantined: this.s.quarantined }, plan.fixture.account));
          if (this.options.badEvidence) this.s.records[evidenceHash][4] = ZERO;
        }
      }
      if (this.options.leakedBalance) this.s.balances[`${plan.fixture.tokens[1]}|${plan.fixture.account}`] -= 1n;
      if (this.options.leakedAllowance) this.s.allowances[`${plan.fixture.tokens[0]}|${plan.fixture.agent}`] = 1n;
      if (this.options.duplicateEvent) receipt.logs.push(clone(receipt.logs[0]));
      if (this.options.badNative) this.s.native[plan.fixture.account] += 1n;
      this.s.native[from] -= receipt.gasUsed * receipt.effectiveGasPrice;
    }
    this.s.nonces[from] = tx.nonce + 1; this.s.block = block;
    this.transactions.set(hash, { hash, from, to: tx.to, input: tx.data, value: tx.value ?? 0n, nonce: tx.nonce, chainId: tx.chainId });
    if (this.options.badTx && !owner) this.transactions.get(hash).input = "0x";
    this.receipts.set(hash, receipt); return hash;
  }
}

async function configured(kind = "LEGITIMATE_SUCCESS", options = {}, module = "Transfer") {
  const io = new MemoryChain(kind, options), driver = createOfflineV2FixtureDriver(io);
  const journal = [], adapter = new V2LocalFixtureAdapter({ driver, plan, journal: x => journal.push(x) });
  const c = fixtureCase(module);
  if (kind === "POLICY_VIOLATION") {
    // Authenticated overspend: declared cap below requested transfer amount.
    c.assets[0].maxSpend = "5000000"; c.module_maximum = "5000000";
  } else if (kind === "TARGET_FAILURE") {
    // Transfer is policy-authorized but exceeds the mock account's balance.
    c.calls[0].amount = "1000000000001";
    c.assets[0].maxSpend = "2000000000000"; c.module_maximum = "2000000000000";
  }
  c.semantics_hash = digest(Object.fromEntries(Object.entries(c).filter(([k]) => k !== "semantics_hash")));
  const binding = await bindCase(c, plan.fixture, plan.abi);
  if (kind === "AUTHENTICATION_FAILURE") {
    const signature = await fixtureRoles().agent.signTypedData({ domain: { name: "Cresnex IntentLock", version: "2", chainId: 31337, verifyingContract: plan.fixture.account },
      types: intentTypesV2, primaryType: "IntentManifest", message: binding.manifest });
    binding.packet.data = encodeFunctionData({ abi: plan.abi, functionName: "executeIntent", args: [binding.manifest, binding.calls, binding.policy, signature] });
    binding.packet_hash = digest(binding.packet);
  }
  await adapter.setup(c, plan.fixture);
  return { io, driver, adapter, c, binding, journal };
}
async function trial(context, expected) {
  const { adapter, c, binding } = context, id = await adapter.snapshot();
  try { return await adapter.measure(c, "v2", "latency", binding, 0, expected); }
  finally { await adapter.restore(id); }
}

test("deterministic fixture plan binds V2, immutable validator and eight mock tokens", () => {
  assert.deepEqual(v2FixturePlan(), plan); assert.equal(plan.transactions.length, 18);
  assert.equal(Object.keys(plan.runtimeHashes).length, 10); assert.equal(plan.liveCollectionEnabled, false);
  assert.equal(plan.transactions[0].expectedAddress, plan.fixture.account);
  assert.deepEqual(plan.transactions.map(t => t.nonce), Array.from({ length: 18 }, (_, i) => i));
});
test("immutable patching rejects missing values, overlap and unresolved links", () => {
  const a = { deployedBytecode: { object: `0x${"00".repeat(40)}`, immutableReferences: { 1: [{ start: 0, length: 32 }] } } };
  assert.equal(expectedRuntime(a, { 1: "x" }, { x: `0x${"01".repeat(32)}` }), `0x${"01".repeat(32)}${"00".repeat(8)}`);
  assert.throws(() => expectedRuntime(a, {}, {}), /unknown immutable/);
  a.deployedBytecode.immutableReferences[2] = [{ start: 1, length: 32 }];
  assert.throws(() => expectedRuntime(a, { 1: "x", 2: "x" }, { x: ZERO }), /overlapping/);
  a.deployedBytecode.linkReferences = { library: {} };
  assert.throws(() => expectedRuntime(a, {}, {}), /unresolved library/);
});
test("live transport and non-loopback endpoints fail before IO", () => {
  assert.equal(LIVE_COLLECTION_ENABLED, false);
  assert.throws(() => createOfflineV2FixtureDriver({ origin: "LIVE" }), /live transport disabled/);
  const io = new MemoryChain(); io.endpoint = "http://192.0.2.1:8545";
  assert.throws(() => createOfflineV2FixtureDriver(io), /loopback-only/);
  assert.equal(io.requests.length, 0);
});
for (const moduleName of ["Transfer", "Batch"]) test(`${moduleName} success preserves protected state and resets exact snapshot`, async () => {
  const ctx = await configured("LEGITIMATE_SUCCESS", {}, moduleName), row = await trial(ctx);
  assert.equal(row.security.kind, "LEGITIMATE_SUCCESS"); assert.equal(row.origin, FIXTURE_ORIGIN);
  assert.equal(row.elapsed_ns, "1000000"); assert.equal(row.PEC_complete, null); assert.equal(row.NE_whole_program_predicates, null);
  assert.equal(row.pre.agent_outer_nonce, 0); assert.equal(row.post.agent_outer_nonce, 1);
  assert.equal((await ctx.adapter.read_state()).used_nonces[ctx.c.nonce], false);
});
for (const kind of ["AUTHENTICATION_FAILURE", "POLICY_VIOLATION", "TARGET_FAILURE"]) test(`${kind} independently classified with protected state readbacks`, async () => {
  const ctx = await configured(kind), expected = { kind, error: "InvalidOwnerSignature", code: 1 };
  const row = await trial(ctx, expected);
  assert.equal(row.security.kind, kind); assert.equal(row.security.rollback_exercised, null);
  assert.deepEqual(row.pre.balances, row.post.balances);
  assert.equal(row.post.used_nonces[ctx.c.nonce], kind !== "AUTHENTICATION_FAILURE");
  assert.equal(row.post.strikes, kind === "POLICY_VIOLATION" ? 1 : 0);
});
for (const [option, message] of [["wrongChain", /incorrect chain ID/], ["badCode", /code hash mismatch/],
  ["badOwner", /owner configuration/], ["badAgent", /agent configuration/], ["staleNonce", /stale signed nonce/], ["fork", /fork\/environment/]])
  test(`setup rejects ${option}`, async () => { await assert.rejects(configured("LEGITIMATE_SUCCESS", { [option]: true }), message); });
test("pending outer nonce mismatch rejects before measured submission", async () => {
  const ctx = await configured(); ctx.io.options.pendingNonce = true;
  const before = ctx.io.requests.filter(x => x.method === "eth_sendRawTransaction").length;
  await assert.rejects(trial(ctx), /stale\/pending outer nonce/);
  assert.equal(ctx.io.requests.filter(x => x.method === "eth_sendRawTransaction").length, before);
});
for (const [option, pattern] of [["leakedBalance", /unsafe inner effects survived/], ["leakedAllowance", /unsafe allowance survived/],
  ["badNative", /native state\/fee/], ["badEvidence", /stored evidence/], ["duplicateEvent", /ambiguous\/duplicate/], ["badTx", /transaction identity/]])
  test(`policy violation rejects inconsistent ${option} and journals failure`, async () => {
    const ctx = await configured("POLICY_VIOLATION", { [option]: true });
    await assert.rejects(trial(ctx, { kind: "POLICY_VIOLATION", code: 1 }), pattern);
    assert.equal(ctx.journal.length, 1); assert.equal(ctx.journal[0].status, "FAILED_NOT_RETRIED");
    assert.ok(ctx.journal[0].observation.receipt);
  });
test("ordinary target failure cannot be relabelled as an attack", async () => {
  const ctx = await configured("TARGET_FAILURE");
  await assert.rejects(trial(ctx, { kind: "POLICY_VIOLATION", code: 1 }), /policy violation classification/);
});
for (const option of ["failedReset", "badResetState"]) test(`${option} fails closed and consumes snapshot`, async () => {
  const ctx = await configured(), id = await ctx.adapter.snapshot(); ctx.io.options[option] = true;
  await assert.rejects(ctx.adapter.restore(id), /failed chain reset|reset readback mismatch/);
  await assert.rejects(ctx.adapter.restore(id), /unknown\/consumed/);
});
test("case mutation, candidate arms and profiling remain disabled", async () => {
  const ctx = await configured();
  await assert.rejects(ctx.adapter.measure(ctx.c, "scope", "gas", ctx.binding), /V2 single/);
  await assert.rejects(ctx.adapter.measure(ctx.c, "v2", "profile", ctx.binding), /profile\/live/);
  const changed = clone(ctx.binding); changed.packet.data = "0x";
  await assert.rejects(ctx.adapter.measure(ctx.c, "v2", "gas", changed), /binding\/case/);
});
test("fixture coordinator wrapper journals success after verified reset", async () => {
  const ctx = await configured();
  const row = await ctx.adapter.runFixtureTrial(ctx.c, ctx.binding);
  assert.equal(row.reset_verified, true); assert.deepEqual(row.pre, row.reset);
  assert.equal(ctx.journal[0].status, "VALIDATED_OFFLINE_FIXTURE");
  assert.equal(ctx.adapter.snapshots.size, 0);
  const envelope = coordinatorFixtureEnvelope(ctx.c, row);
  assert.equal(envelope.observation.receipt.chainId, 31337);
  if (process.env.SCOPE_V2_FIXTURE_RECORD) writeFileSync(process.env.SCOPE_V2_FIXTURE_RECORD, JSON.stringify(envelope, null, 2) + "\n", { flag: "wx" });
});
test("fixture coordinator wrapper retains trial and reset errors and poisons session", async () => {
  const ctx = await configured("POLICY_VIOLATION", { leakedBalance: true }); ctx.io.options.failedReset = true;
  await assert.rejects(ctx.adapter.runFixtureTrial(ctx.c, ctx.binding, { kind: "POLICY_VIOLATION", code: 1 }), error => {
    assert.ok(error instanceof AggregateError); assert.equal(error.errors.length, 2); return true;
  });
  assert.deepEqual(ctx.journal.map(x => x.status), ["FAILED_NOT_RETRIED", "RESET_FAILED_NOT_RETRIED"]);
  await assert.rejects(ctx.adapter.setup(ctx.c, plan.fixture), /idle adapter/);
});
test("valid owner signature cannot be called an authentication failure", async () => {
  const ctx = await configured();
  await assert.rejects(trial(ctx, { kind: "AUTHENTICATION_FAILURE", error: "InvalidOwnerSignature" }), /inconsistent authentication/);
});
test("runtime corruption after setup is rejected before signing/sending", async () => {
  const ctx = await configured(); ctx.io.s.codes[plan.validator] = "0x00";
  const before = ctx.io.requests.filter(x => x.method === "eth_sendRawTransaction").length;
  await assert.rejects(trial(ctx), /code hash mismatch/);
  assert.equal(ctx.io.requests.filter(x => x.method === "eth_sendRawTransaction").length, before);
});
test("validly re-signed altered policy cannot replace prescribed transaction semantics", async () => {
  const ctx = await configured(), policy = clone(ctx.binding.policy);
  policy.assets[0].maxSpend += 1n;
  const manifest = { ...ctx.binding.manifest, policyHash: hashPolicyV2(policy) };
  const signature = await fixtureRoles().owner.signTypedData({ domain: { name: "Cresnex IntentLock", version: "2", chainId: 31337, verifyingContract: plan.fixture.account },
    types: intentTypesV2, primaryType: "IntentManifest", message: manifest });
  ctx.binding.packet.data = encodeFunctionData({ abi: plan.abi, functionName: "executeIntent", args: [manifest, ctx.binding.calls, policy, signature] });
  ctx.binding.packet_hash = digest(ctx.binding.packet);
  await assert.rejects(trial(ctx), /differs from prescribed/);
});
test("nonpositive local timing and changed polling metadata fail validation", async () => {
  for (const issue of ["timer", "polling"]) {
    const ctx = await configured();
    if (issue === "timer") ctx.io.clock = () => 0n;
    else ctx.io.publicClient.pollingInterval = 1;
    await assert.rejects(trial(ctx), /timing methodology/);
  }
});
test("policy evidence must survive observation but disappear after snapshot reset", async () => {
  const ctx = await configured("POLICY_VIOLATION", { resetEvidenceSurvives: true });
  await assert.rejects(ctx.adapter.runFixtureTrial(ctx.c, ctx.binding, { kind: "POLICY_VIOLATION", code: 1 }), /evidence survived reset/);
  assert.equal(ctx.adapter.poisoned, true);
  assert.equal(ctx.journal[0].status, "RESET_FAILED_NOT_RETRIED");
});
test("pinned Anvil top-level capitalized hardfork response is accepted", async () => {
  const ctx = await configured("LEGITIMATE_SUCCESS", { actualAnvilSchema: true });
  const row = await trial(ctx);
  assert.equal(row.security.verified, true);
});
test("integration metadata alone cannot open the owned-process capability", () => {
  const io = new MemoryChain(); io.origin = "LOCAL_ANVIL_INTEGRATION_DIAGNOSTIC_NOT_RESEARCH"; io.inMemory = false;
  assert.throws(() => createOfflineV2FixtureDriver(io), /live transport disabled/);
  assert.throws(() => new V2LocalFixtureAdapter({ driver: { ...io, ownedLoopback: true } }), /live transport disabled/);
});
test("every setup block timestamp is explicitly pinned before deployment or mutation", async () => {
  const ctx = await configured();
  const stamps = ctx.io.requests.filter(x => x.method === "evm_setNextBlockTimestamp").map(x => x.params[0]);
  assert.deepEqual(stamps, Array.from({ length: 18 }, (_, i) => 1700000001 + i));
  assert.equal((await ctx.adapter.read_state()).block.timestamp, 1700000018);
});
