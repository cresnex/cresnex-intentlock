import { createPublicClient, createWalletClient, http, encodeAbiParameters, encodeFunctionData, parseAbi, parseAbiParameters, type Address } from "viem";
import { foundry } from "viem/chains";
import { createIntent, signIntent, simulateIntent, executeIntent, getEvidence, getAgentStatus, decodeExecutionReceipt, PolicyModule } from "../src/index.js";

/** Template only: this function is never run by the test/build commands. */
export async function integrate(owner: Address, agent: Address, contract: Address, token: Address, recipient: Address, nonce: bigint) {
  // Use caller-provided wallet transports in an application. No key is read or stored by the SDK.
  const publicClient = createPublicClient({ chain: foundry, transport: http("http://127.0.0.1:8545") });
  const ownerWallet = createWalletClient({ account: owner, chain: foundry, transport: http("http://127.0.0.1:8545") });
  const agentWallet = createWalletClient({ account: agent, chain: foundry, transport: http("http://127.0.0.1:8545") });
  const callData = encodeFunctionData({ abi: parseAbi(["function transfer(address,uint256) returns(bool)"]), functionName: "transfer", args: [recipient, 100n] });
  const now = Number((await publicClient.getBlock()).timestamp);
  const value = createIntent({
    account: contract, owner, agent, chainId: BigInt(foundry.id), nonce,
    validAfter: now, validUntil: now + 3600,
    calls: [{ target: token, value: 0n, data: callData, operation: 0 }],
    policy: { module: PolicyModule.Transfer,
      assets: [{ token, recipient, maxSpend: 100n, minReceive: 100n, minFinalBalance: 0n }],
      allowances: [], nativeConstraint: { maxSpend: 0n, minFinalBalance: 0n },
      moduleData: encodeAbiParameters(parseAbiParameters("address,address,uint256,bool,address,bytes4"), [token, recipient, 100n, false, token, "0xa9059cbb"]),
    },
  });
  const signed = await signIntent(ownerWallet, value);
  const preview = await simulateIntent(publicClient, signed);
  if (!preview.success) return preview;
  const hash = await executeIntent(publicClient, agentWallet, signed);
  const receipt = await publicClient.waitForTransactionReceipt({ hash });
  const outcome = decodeExecutionReceipt(receipt, signed);
  if (outcome.kind === "policy-violation" || outcome.kind === "execution-failed") {
    return { outcome, storedEvidence: await getEvidence(publicClient, contract, outcome.evidenceHash), agentStatus: await getAgentStatus(publicClient, contract, agent) };
  }
  return outcome;
}
