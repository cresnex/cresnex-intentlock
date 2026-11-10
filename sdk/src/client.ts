import { recoverTypedDataAddress, type Account, type Address, type Hex } from "viem";
import { intentLockAbi } from "./abi.js";
import { IntentLockError } from "./errors.js";
import { intentTypedData } from "./hashes.js";
import { address, hex, normalizeIntent, normalizeSignedIntent, signature } from "./validation.js";
import type { AgentStatus, EvidenceResult, Intent, IntentLockPublicClient, IntentLockWalletClient, SignedIntent, SimulationResult } from "./types.js";

const ZERO_HASH = `0x${"00".repeat(32)}`;
function same(a: string, b: string): boolean { return a.toLowerCase() === b.toLowerCase(); }
function signer(wallet: IntentLockWalletClient, override: Account | Address | undefined, expected: Address): Account | Address {
  const account = override ?? wallet.account;
  if (!account) throw new IntentLockError("MISSING_ACCOUNT", "A wallet account must be supplied");
  const actual = address(typeof account === "string" ? account : account.address, "wallet account");
  if (!same(actual, expected)) throw new IntentLockError("WRONG_SIGNER", "Wallet account does not match the required owner or agent");
  return account;
}
async function checkChain(client: Pick<IntentLockPublicClient, "getChainId">, expected: bigint): Promise<void> {
  let chainId: number;
  try { chainId = await client.getChainId(); }
  catch (cause) { throw new IntentLockError("READ_FAILED", "Client chain ID could not be read", { cause }); }
  if (!Number.isSafeInteger(chainId) || BigInt(chainId) !== expected) throw new IntentLockError("WRONG_CHAIN", "Client network differs from the signed intent chain");
}
async function verifyOwner(value: SignedIntent): Promise<void> {
  try {
    const recovered = await recoverTypedDataAddress({ ...intentTypedData(value.manifest), signature: value.ownerSignature });
    if (!same(recovered, value.manifest.owner)) throw new IntentLockError("INVALID_SIGNATURE", "Signature does not recover the manifest owner");
  } catch (cause) {
    if (cause instanceof IntentLockError) throw cause;
    throw new IntentLockError("INVALID_SIGNATURE", "Could not verify the owner signature", { cause });
  }
}
export async function signIntent(wallet: IntentLockWalletClient, intent: Intent, account?: Account | Address): Promise<SignedIntent> {
  const snapshot = normalizeIntent(intent);
  const ownerAccount = signer(wallet, account, snapshot.manifest.owner);
  await checkChain(wallet, snapshot.manifest.chainId);
  if (wallet.chain && BigInt(wallet.chain.id) !== snapshot.manifest.chainId) throw new IntentLockError("WRONG_CHAIN", "Configured wallet chain differs from the intent");
  try {
    const ownerSignature = signature(await wallet.signTypedData({ ...intentTypedData(snapshot.manifest), account: ownerAccount }));
    const signed = Object.freeze({ ...snapshot, ownerSignature });
    await verifyOwner(signed);
    return signed;
  } catch (cause) {
    if (cause instanceof IntentLockError) throw cause;
    throw new IntentLockError("SIGNING_FAILED", "Wallet did not sign the intent", { cause });
  }
}
export async function simulateIntent(client: IntentLockPublicClient, value: SignedIntent): Promise<SimulationResult> {
  const snapshot = normalizeSignedIntent(value);
  await verifyOwner(snapshot);
  await checkChain(client, snapshot.manifest.chainId);
  try {
    const { result } = await client.simulateContract({ address: snapshot.manifest.account, abi: intentLockAbi, functionName: "executeIntent", account: snapshot.manifest.agent, args: [snapshot.manifest, snapshot.calls, snapshot.policy, snapshot.ownerSignature] });
    const [success, evidenceHash] = result;
    if (typeof success !== "boolean") throw new IntentLockError("SIMULATION_FAILED", "Unexpected simulation result");
    hex(evidenceHash, "simulation evidenceHash", 32);
    if (success && evidenceHash !== ZERO_HASH) throw new IntentLockError("SIMULATION_FAILED", "Execution success must return zero evidence under this ABI");
    return Object.freeze({ outcome: success ? "would-execute" as const : "contained-failure" as const, success, evidenceHash, advisory: true as const });
  } catch (cause) {
    if (cause instanceof IntentLockError) throw cause;
    throw new IntentLockError("SIMULATION_FAILED", "Contract simulation reverted or could not be completed", { cause });
  }
}
export type ExecuteOptions = Readonly<{ account?: Account | Address; allowPredictedFailure?: boolean }>;
/** Returns submission hash only. Inspect the eventual receipt with decodeExecutionReceipt. */
export async function executeIntent(client: IntentLockPublicClient, wallet: IntentLockWalletClient, value: SignedIntent, options: ExecuteOptions = {}): Promise<Hex> {
  const snapshot = normalizeSignedIntent(value);
  if (options.allowPredictedFailure !== undefined && typeof options.allowPredictedFailure !== "boolean") throw new IntentLockError("INVALID_INPUT", "allowPredictedFailure must be a boolean");
  const agentAccount = signer(wallet, options.account, snapshot.manifest.agent);
  const chain = wallet.chain;
  if (!chain || BigInt(chain.id) !== snapshot.manifest.chainId) throw new IntentLockError("WRONG_CHAIN", "Execution requires a wallet configured for the signed chain");
  await checkChain(wallet, snapshot.manifest.chainId);
  const predicted = await simulateIntent(client, snapshot);
  if (!predicted.success && options.allowPredictedFailure !== true) throw new IntentLockError("PREDICTED_FAILURE", "Simulation predicts contained failure; explicit opt-in is required to submit it");
  // Recheck the wallet after asynchronous simulation; the contract remains the final authority.
  signer(wallet, agentAccount, snapshot.manifest.agent);
  await checkChain(wallet, snapshot.manifest.chainId);
  try {
    return await wallet.writeContract({ account: agentAccount, chain, address: snapshot.manifest.account, abi: intentLockAbi, functionName: "executeIntent", args: [snapshot.manifest, snapshot.calls, snapshot.policy, snapshot.ownerSignature] });
  } catch (cause) {
    throw new IntentLockError("SUBMISSION_FAILED", "Intent transaction could not be submitted", { cause });
  }
}
export async function getAgentStatus(client: IntentLockPublicClient, contract: Address, agent: Address): Promise<AgentStatus> {
  try {
    const [registered, quarantined, strikes] = await client.readContract({ address: address(contract, "contract"), abi: intentLockAbi, functionName: "agents", args: [address(agent, "agent")] });
    return Object.freeze({ registered, quarantined, strikes });
  } catch (cause) {
    if (cause instanceof IntentLockError) throw cause;
    throw new IntentLockError("READ_FAILED", "Agent status could not be read", { cause });
  }
}
export async function getEvidence(client: IntentLockPublicClient, contract: Address, key: Hex): Promise<EvidenceResult> {
  const evidenceKey = hex(key, "evidence key", 32);
  try {
    const [intentDigest, agent, code, module, callsHash, innerEvidenceHash, strikeCount, quarantined, blockNumber, timestamp] = await client.readContract({ address: address(contract, "contract"), abi: intentLockAbi, functionName: "violations", args: [evidenceKey] });
    if (intentDigest === ZERO_HASH) return Object.freeze({ kind: "not-stored" as const, key: evidenceKey });
    return Object.freeze({ kind: "stored-policy-violation" as const, key: evidenceKey, record: Object.freeze({ intentDigest, agent, code, module, callsHash, innerEvidenceHash, strikeCount, quarantined, blockNumber, timestamp }) });
  } catch (cause) {
    if (cause instanceof IntentLockError) throw cause;
    throw new IntentLockError("READ_FAILED", "Stored violation evidence could not be read", { cause });
  }
}
