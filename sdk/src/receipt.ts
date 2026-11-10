import { decodeEventLog, type TransactionReceipt } from "viem";
import { intentLockAbi } from "./abi.js";
import { IntentLockError } from "./errors.js";
import { hashIntent } from "./hashes.js";
import { normalizeSignedIntent } from "./validation.js";
import type { ExecutionOutcome, SignedIntent } from "./types.js";

/** A successful outer receipt may contain a policy violation or ordinary execution failure. */
export function decodeExecutionReceipt(receipt: TransactionReceipt, value: SignedIntent): ExecutionOutcome {
  const snapshot = normalizeSignedIntent(value);
  if (receipt.status === "reverted") return Object.freeze({ kind: "transaction-reverted" });
  if (receipt.status !== "success") throw new IntentLockError("UNEXPECTED_RECEIPT", "Receipt is not finalized with a recognized status");
  const digest = hashIntent(snapshot.manifest);
  const outcomes: ExecutionOutcome[] = [];
  for (const log of receipt.logs) {
    if (log.address.toLowerCase() !== snapshot.manifest.account.toLowerCase()) continue;
    let decoded;
    try { decoded = decodeEventLog({ abi: intentLockAbi, data: log.data, topics: log.topics, strict: true }); }
    catch { continue; }
    if (decoded.eventName !== "IntentExecuted" && decoded.eventName !== "IntentViolation" && decoded.eventName !== "ExecutionFailed") continue;
    const args = decoded.args;
    if (args.intentDigest.toLowerCase() !== digest.toLowerCase()) continue;
    if (args.agent.toLowerCase() !== snapshot.manifest.agent.toLowerCase()) throw new IntentLockError("UNEXPECTED_RECEIPT", "Outcome agent does not match the signed intent");
    if (decoded.eventName === "IntentExecuted") {
      if (decoded.args.callsHash !== snapshot.manifest.callsHash) throw new IntentLockError("UNEXPECTED_RECEIPT", "Outcome calls hash does not match");
      outcomes.push(Object.freeze({ kind: "executed", intentDigest: digest }));
    } else if (decoded.eventName === "IntentViolation") {
      const a = decoded.args;
      if (a.module !== snapshot.policy.module) throw new IntentLockError("UNEXPECTED_RECEIPT", "Violation module does not match the signed policy");
      outcomes.push(Object.freeze({ kind: "policy-violation", intentDigest: digest, evidenceHash: a.evidenceHash, code: a.code, module: a.module, strikeCount: a.strikeCount, quarantined: a.quarantined }));
    } else {
      if (decoded.args.callsHash !== snapshot.manifest.callsHash) throw new IntentLockError("UNEXPECTED_RECEIPT", "Outcome calls hash does not match");
      outcomes.push(Object.freeze({ kind: "execution-failed", intentDigest: digest, evidenceHash: decoded.args.failureHash }));
    }
  }
  if (outcomes.length !== 1) throw new IntentLockError("UNEXPECTED_RECEIPT", "Receipt must contain exactly one matching IntentLock outcome");
  const outcome = outcomes[0];
  if (!outcome) throw new IntentLockError("UNEXPECTED_RECEIPT", "Matching outcome is missing");
  return outcome;
}
