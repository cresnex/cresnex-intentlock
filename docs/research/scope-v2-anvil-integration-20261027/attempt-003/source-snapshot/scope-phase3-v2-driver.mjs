// Shared signing/RPC sequence for offline fixtures or registered owned Anvil
// correctness tests. This module constructs no transport or research CLI.
import { prepareMeasuredOuterTransaction } from "./paper-measured-transaction-executor.mjs";
import { fixtureRoles, FIXTURE_ORIGIN } from "./scope-phase3-v2-adapter.mjs";
import { isOwnedIntegrationIO, registerOwnedIntegrationDriver, INTEGRATION_ORIGIN } from "./scope-phase3-integration-capability.mjs";

const check = (ok, message) => { if (!ok) throw new Error(message); };
const quantity = n => `0x${BigInt(n).toString(16)}`;
const ALLOWED = new Set(["web3_clientVersion", "anvil_nodeInfo", "anvil_reset", "anvil_setBalance",
  "evm_snapshot", "evm_revert", "evm_setNextBlockTimestamp", "eth_sendRawTransaction", "debug_traceTransaction"]);

export function createV2AdapterDriver(io) {
  const integration = isOwnedIntegrationIO(io) && io.origin === INTEGRATION_ORIGIN;
  check((io.origin === FIXTURE_ORIGIN && io.inMemory === true) || integration, "live transport disabled");
  const url = new URL(io.endpoint);
  check(url.protocol === "http:" && url.hostname === "127.0.0.1" && !url.username && !url.password
    && url.port && url.pathname === "/" && !url.search && !url.hash, "loopback-only fixture endpoint required");
  const local = fixtureRoles(), client = io.publicClient;
  check(client.pollingInterval === 4000, "receipt polling mismatch");
  const request = async (method, params = []) => {
    check(ALLOWED.has(method), "unsupported fixture RPC");
    // Forking resets are deliberately impossible through this implementation.
    if (method === "anvil_reset") check(params.length === 0, "fork reset forbidden");
    return io.request(method, params);
  };
  const send = async (signer, transaction, nonce) => {
    const actual = await client.getTransactionCount({ address: signer.address, blockTag: "pending" });
    check(actual === nonce, "setup/outer nonce mismatch");
    const raw = await signer.signTransaction({ chainId: 31337, nonce, gas: 30000000n,
      gasPrice: await client.getGasPrice(), value: 0n, ...transaction });
    const hash = await request("eth_sendRawTransaction", [raw]);
    const receipt = await client.waitForTransactionReceipt({ hash });
    check(receipt.transactionHash === hash && receipt.status === "success", "fixture setup receipt mismatch");
    return receipt;
  };
  const driver = { origin: integration ? INTEGRATION_ORIGIN : FIXTURE_ORIGIN, endpoint: io.endpoint, publicClient: client, request,
    async prepareFixture(plan) {
      check(plan.liveCollectionEnabled === false && plan.anvil.host === "127.0.0.1" && plan.anvil.fork === null,
        "unsafe fixture plan");
      await request("anvil_reset", []);
      check(await client.getChainId() === 31337, "incorrect chain ID");
      const genesis = await client.getBlock({ blockTag: "latest" });
      check(genesis.number === 0n && genesis.timestamp === 1700000000n, "unexpected fixture genesis");
      for (const step of plan.transactions) {
        // Automining otherwise advances with wall time. Pin each setup block,
        // matching the coordinator's genesis + 18 transaction fixture recipe.
        await request("evm_setNextBlockTimestamp", [1700000000 + step.nonce + 1]);
        const receipt = await send(local.owner, { data: step.data, ...(step.to ? { to: step.to } : {}) }, step.nonce);
        if (step.expectedAddress) check(receipt.contractAddress?.toLowerCase() === step.expectedAddress, "deployment address mismatch");
      }
      // Reset exact native balances after setup fees. Mock token units never
      // imply real assets. These are excluded fixture-preparation mutations.
      for (const [address, amount] of Object.entries(plan.nativeBalances)) await request("anvil_setBalance", [address, quantity(amount)]);
    },
    async sendPreparedFixture({ binding, outerNonce, caseData }) {
      const prepared = await prepareMeasuredOuterTransaction({
        transaction: { to: binding.packet.to, calldata: binding.packet.data }, account: local.agent, publicClient: client });
      check(prepared.outerNonce === outerNonce, "stale prepared outer nonce");
      const timestamp = integration ? Math.max(caseData.timestamp, Number((await client.getBlock({ blockTag: "latest" })).timestamp) + 1) : caseData.timestamp;
      await request("evm_setNextBlockTimestamp", [timestamp]);
      // Same Phase 2 timing boundary; offline fixtures inject a deterministic
      // clock, while owned correctness tests use the actual monotonic clock.
      const started = io.clock();
      const transactionHash = await request("eth_sendRawTransaction", [prepared.serialized]);
      const receipt = await client.waitForTransactionReceipt({ hash: transactionHash });
      const ended = io.clock();
      let revertData = null;
      if (receipt.status === "reverted") {
        // Diagnostic after timing. Require transaction-bound raw revert bytes;
        // an RPC exception message or expected label is not authentication proof.
        const diagnostic = await request("debug_traceTransaction", [transactionHash, { disableStorage: true, disableMemory: true }]);
        check(diagnostic.failed === true && typeof diagnostic.returnValue === "string", "missing authentication revert evidence");
        revertData = diagnostic.returnValue.startsWith("0x") ? diagnostic.returnValue : `0x${diagnostic.returnValue}`;
      }
      return { receipt, transactionHash, executionTimeNs: ended - started, executionTimeMs: Number(ended - started) / 1e6,
        timerBoundary: "signed_submit_to_receipt", pollingInterval: client.pollingInterval, trace: null, revertData };
    } };
  return integration ? registerOwnedIntegrationDriver(driver) : driver;
}
export const createOfflineV2FixtureDriver = createV2AdapterDriver;
