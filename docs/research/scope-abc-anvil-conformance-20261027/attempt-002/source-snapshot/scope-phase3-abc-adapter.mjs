// A/B/C owned-Anvil conformance adapter. No paired/research collection entry.
import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { resolve } from "node:path";
import { keccak256, decodeFunctionData, decodeErrorResult, decodeEventLog, recoverAddress } from "viem";
import { checkBaselinePlan, ABI_NAMES } from "./scope-phase3-baseline-plan.mjs";
import { digest } from "./scope-phase3-bind.mjs";
import { isOwnedIntegrationDriver, INTEGRATION_ORIGIN } from "./scope-phase3-integration-capability.mjs";

const ROOT = fileURLToPath(new URL("../../", import.meta.url));
const check = (ok, msg) => { if (!ok) throw new Error(msg); };
const equal = (a, b) => digest(a) === digest(b);
const lower = s => s.toLowerCase();
const artifact = name => JSON.parse(readFileSync(resolve(ROOT, `contracts/out/${name}.sol/${name}.json`)));
function checkEndpoint(endpoint) {
  const url = new URL(endpoint);
  check(url.protocol === "http:" && url.hostname === "127.0.0.1" && !url.username && !url.password
    && url.port && url.pathname === "/" && !url.search && !url.hash, "unsafe endpoint");
}

export function classifyABC(arm, action, receiptStatus, errorName) {
  check(["A", "B", "C"].includes(arm), "unsupported ABC arm");
  if (action === "authorized_transfer" && receiptStatus === "success" && errorName === null) return "LEGITIMATE";
  if (receiptStatus === "reverted") {
    if (action === "bad_signature" && errorName === "InvalidAuthorization") return "AUTHENTICATION_REJECTION";
    if (action === "exact_replay" && errorName === "InvalidAuthorization") return "REPLAY_REJECTION";
    if (action === "overspend" && ((arm === "B" && errorName === "SpendExceeded") || (arm === "C" && errorName === "PathRejected"))) return "PRECONDITION_REJECTION";
    if (action === "insufficient_token_balance" && errorName === (arm === "B" ? "ERC20InsufficientBalance" : "ExecutionFailed")) return "ORDINARY_TARGET_FAILURE";
  }
  throw new Error("unresolved or incorrect ABC outcome classification");
}

export class ABCConformanceAdapter {
  origin = INTEGRATION_ORIGIN;
  constructor({ arm, plan, driver, journal = () => {} }) {
    check(["A", "B", "C"].includes(arm), "ABC only");
    check(isOwnedIntegrationDriver(driver) && driver.origin === INTEGRATION_ORIGIN, "owned integration driver required");
    checkEndpoint(driver.endpoint);
    checkBaselinePlan(plan);
    this.arm = arm; this.plan = structuredClone(plan); this.fixture = this.plan.fixtures[arm];
    this.abi = artifact(ABI_NAMES[arm]).abi; this.tokenAbi = artifact("MockERC20").abi;
    this.driver = driver; this.client = driver.publicClient; this.journal = journal;
    this.contexts = this.plan.contexts.filter(c => c.context === 0);
    this.nonces = [...new Set(this.contexts.flatMap(c => c.inputs.map(s => s.nonce)))].sort();
    this.recipients = [...new Set(this.contexts.flatMap(c => ["A", "B", "C", "D"].flatMap(a => c.arms[a].steps?.map(s => s.effect.recipient) ?? [])))].sort();
    this.snapshots = new Map(); this.poisoned = false;
  }
  async setup() {
    const f = this.fixture;
    await this.driver.prepareFixture({ transactions: f.transactions, liveCollectionEnabled: false,
      anvil: { host: "127.0.0.1", fork: null }, nativeBalances: { [f.owner]: f.native.owner, [f.agent]: f.native.agent, [f.account]: f.native.account } });
    await this.verifyEnvironment();
    const s = await this.read_state();
    check(s.owner_outer_nonce === 18 && s.agent_outer_nonce === 0 && s.contract_creation_nonce === 1, "initial nonce mismatch");
    check(s.block.number === 18 && s.block.timestamp === 1700000018, "initial block mismatch");
    check(equal(s.native, f.native) && Object.values(s.used_nonces).every(x => x === false), "initial native/intent nonce mismatch");
    check(Object.entries(s.balances).every(([key, value]) => value === (key.endsWith(`|${f.account}`) ? f.initial_token_balance : "0"))
      && Object.values(s.allowances).every(value => value === "0"), "initial financial state mismatch");
    this.baseline = s;
    return s;
  }
  async verifyEnvironment() {
    const f = this.fixture;
    checkBaselinePlan(this.plan);
    checkEndpoint(this.driver.endpoint);
    check(await this.client.getChainId() === 31337 && /^anvil\//i.test(await this.driver.request("web3_clientVersion", [])), "incorrect chain/client");
    const info = await this.driver.request("anvil_nodeInfo", []);
    check(info.forkConfig?.forkUrl === null && info.environment?.chainId === 31337 && info.hardFork?.toLowerCase() === "cancun", "fork/configuration mismatch");
    for (const [address, hash] of Object.entries(f.runtimeHashes)) {
      const code = await this.client.getCode({ address });
      check(code && code !== "0x" && keccak256(code) === hash, `runtime mismatch: ${address}`);
    }
    const owner = await this.client.readContract({ address: f.account, abi: this.abi, functionName: "owner" });
    check(lower(owner) === f.owner, "owner mismatch");
  }
  async read_state() {
    const f = this.fixture, c = this.client, block = await c.getBlock({ blockTag: "latest" }), at = block.number;
    const read = (address, abi, functionName, args = []) => c.readContract({ address, abi, functionName, args, blockNumber: at });
    const holders = [...new Set([f.account, f.owner, f.agent, ...this.recipients])].sort();
    const balances = {}, allowances = {}, nonces = {}, codes = {}, native = {}, storage = {};
    for (const token of f.tokens) {
      for (const h of holders) balances[`${token}|${h}`] = String(await read(token, this.tokenAbi, "balanceOf", [h]));
      for (const h of holders.filter(x => x !== f.account)) allowances[`${token}|${h}`] = String(await read(token, this.tokenAbi, "allowance", [f.account, h]));
    }
    for (const n of this.nonces) nonces[n] = await read(f.account, this.abi, "usedNonces", [BigInt(n)]);
    for (const address of Object.keys(f.runtimeHashes)) codes[address] = keccak256(await c.getCode({ address, blockNumber: at }));
    for (const name of ["owner", "agent", "account"]) native[name] = String(await c.getBalance({ address: f[name], blockNumber: at }));
    for (let i = 0; i < 16; i++) {
      storage[i] = await c.getStorageAt({ address: f.account, slot: `0x${i.toString(16).padStart(64, "0")}`, blockNumber: at });
      check(typeof storage[i] === "string" && /^0x[0-9a-f]{64}$/i.test(storage[i]), "incomplete raw storage readback");
    }
    const state = { account: f.account, owner: lower(await read(f.account, this.abi, "owner")), agent: f.agent,
      balances, allowances, used_nonces: nonces, native, codeHashes: codes, chain: f.chain,
      agent_outer_nonce: await c.getTransactionCount({ address: f.agent, blockNumber: at }),
      owner_outer_nonce: await c.getTransactionCount({ address: f.owner, blockNumber: at }),
      contract_creation_nonce: await c.getTransactionCount({ address: f.account, blockNumber: at }), raw_storage: storage,
      containment: null, evidence: null, block: { number: Number(at), timestamp: Number(block.timestamp), hash: block.hash } };
    check(await c.getTransactionCount({ address: f.agent, blockTag: "pending" }) === state.agent_outer_nonce
      && await c.getTransactionCount({ address: f.owner, blockTag: "pending" }) === state.owner_outer_nonce, "pending nonce mismatch");
    check(equal(await c.getBlock({ blockNumber: at }), block), "inconsistent state snapshot");
    return state;
  }
  async snapshot() {
    check(this.baseline && !this.poisoned && this.snapshots.size === 0, "uninitialized/poisoned/busy adapter");
    const pre = await this.read_state(), id = await this.driver.request("evm_snapshot", []);
    check(typeof id === "string", "invalid snapshot ID");
    this.snapshots.set(id, pre);
    return id;
  }
  async restore(id) {
    const pre = this.snapshots.get(id); check(pre, "unknown/consumed snapshot"); this.snapshots.delete(id);
    try {
      check(await this.driver.request("evm_revert", [id]) === true, "reset RPC failed");
      const reset = await this.read_state(); check(equal(pre, reset), "reset state mismatch");
      return reset;
    } catch (error) { this.poisoned = true; this.journal({ status: "RESET_FAILED_NOT_RETRIED", error: error.message, pre }); throw error; }
  }
  async observe(context, index) {
    check(!this.poisoned && this.snapshots.size === 1 && this.contexts.some(c => equal(c, context)), "unregistered/unisolated conformance context");
    const cell = context.arms[this.arm]; check(cell.status !== "N/A", "unsupported cohort is N/A");
    check(Number.isInteger(index) && index >= 0 && index < cell.steps.length, "invalid conformance step index");
    const step = cell.steps[index], f = this.fixture;
    await this.verifyEnvironment();
    const pre = await this.read_state();
    check(pre.owner === f.owner && equal(pre.codeHashes, f.runtimeHashes), "pre-state identity/code mismatch");
    check(pre.used_nonces[step.nonce] === (step.action === "exact_replay"), "intent nonce prerequisite mismatch");
    check(step.packet_hash === digest(step.packet) && step.packet.to === f.account && step.packet.from === f.agent && step.packet.value === "0", "packet binding mismatch");
    const { args } = decodeFunctionData({ abi: this.abi, data: step.packet.data });
    const hashArgs = this.arm === "A" ? [f.agent, args[3], args[4]] : this.arm === "B" ? [f.agent, args[0], args[3], args[4], args[5]] : [f.agent, args[0], args[2], args[3], args[4], args[5]];
    const actualDigest = await this.client.readContract({ address: f.account, abi: this.abi, functionName: "authorizationHash", args: hashArgs });
    check(actualDigest === step.authorization_digest, "on-chain authorization digest differs from prepared binding");
    const recovered = lower(await recoverAddress({ hash: actualDigest, signature: args.at(-1) }));
    check(recovered === (step.action === "bad_signature" ? f.agent : f.owner), "unexpected authorization signer");
    const result = await this.driver.sendPreparedFixture({ binding: step, outerNonce: pre.agent_outer_nonce, caseData: { timestamp: step.timestamp } });
    this.journal({ status: "RECEIPT_OBSERVED_PENDING_VALIDATION", context_id: context.id, arm: this.arm, index, pre, result });
    const post = await this.read_state(), receipt = result.receipt;
    check(receipt.gasUsed > 0n && receipt.effectiveGasPrice >= 0n, "invalid receipt gas/price");
    const tx = await this.client.getTransaction({ hash: result.transactionHash });
    check(receipt.transactionHash === result.transactionHash && receipt.blockHash === post.block.hash && Number(receipt.blockNumber) === post.block.number, "receipt identity/block mismatch");
    check(lower(tx.from) === f.agent && lower(tx.to) === f.account && tx.input === step.packet.data && tx.value === 0n
      && tx.chainId === 31337 && tx.nonce === pre.agent_outer_nonce, "mined transaction identity mismatch");
    const errorName = receipt.status === "reverted" ? decodeErrorResult({ abi: [...this.abi, ...this.tokenAbi], data: result.revertData }).errorName : null;
    const classification = classifyABC(this.arm, step.action, receipt.status, errorName);
    check(classification === step.expected.kind && receipt.status === step.expected.receipt && result.revertData === step.expected_error_data, "incorrect planned outcome");
    const targets = [];
    for (const log of receipt.logs) {
      if (!f.tokens.includes(lower(log.address))) continue;
      let d; try { d = decodeEventLog({ abi: this.tokenAbi, ...log }); } catch { continue; }
      if (d.eventName === "Transfer") targets.push({ token: lower(log.address), from: lower(d.args.from), to: lower(d.args.to), amount: String(d.args.value) });
    }
    const expected = structuredClone(pre); expected.agent_outer_nonce++;
    expected.native.agent = String(BigInt(pre.native.agent) - receipt.gasUsed * receipt.effectiveGasPrice);
    expected.block = post.block;
    check(post.block.number === pre.block.number + 1 && post.block.timestamp === step.timestamp, "block progression mismatch");
    if (step.expected.intent_nonce === "consume") expected.used_nonces[step.nonce] = true;
    if (classification === "LEGITIMATE") {
      const e = step.effect, a = `${e.token}|${f.account}`, b = `${e.token}|${e.recipient}`;
      expected.balances[a] = String(BigInt(pre.balances[a]) - BigInt(e.amount)); expected.balances[b] = String(BigInt(pre.balances[b]) + BigInt(e.amount));
      check(equal(targets, [{ token: e.token, from: f.account, to: e.recipient, amount: e.amount }]), "target event/effect mismatch");
    } else check(targets.length === 0 && receipt.logs.length === 0, "rejected target effects/logs survived");
    check(equal(post, expected), "protected state/allowance/storage/nonce mismatch");
    return { origin: INTEGRATION_ORIGIN, context_id: context.id, arm: this.arm, index, classification,
      plan_hash: this.plan.plan_hash, fixture_hash: f.fixture_hash, pre, post,
      raw: { origin: INTEGRATION_ORIGIN, packet_hash: step.packet_hash, transaction_hash: result.transactionHash,
        transaction: { from: lower(tx.from), to: lower(tx.to), data: tx.input, nonce: tx.nonce, value: String(tx.value), chainId: tx.chainId },
        receipt: { ...receipt, chainId: 31337, timestamp: post.block.timestamp }, elapsed_ns: null, elapsed_ms: null, trace: null,
        target_events: targets, account_events: [], error_name: errorName, revert_data: result.revertData,
        stored_violation: null, rollback_proof: null, PEC_complete: null, NE_whole_program_predicates: null,
        provenance: { plan_context_hash: context.context_hash, fixture_hash: f.fixture_hash, baseline: this.arm, packet_hash: step.packet_hash, inner_hash: step.inner_hash } },
      authorization: { on_chain_digest: actualDigest, recovered_signer: recovered, owner: pre.owner, agent_registration: null },
      PEC_complete: null, NE_whole_program_predicates: null };
  }
}
