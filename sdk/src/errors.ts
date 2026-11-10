export type IntentLockErrorCode =
  | "INVALID_INPUT" | "HASH_MISMATCH" | "WRONG_CHAIN" | "WRONG_SIGNER"
  | "INVALID_SIGNATURE" | "MISSING_ACCOUNT" | "SIGNING_FAILED" | "SIMULATION_FAILED"
  | "PREDICTED_FAILURE" | "SUBMISSION_FAILED" | "READ_FAILED" | "UNEXPECTED_RECEIPT";
export class IntentLockError extends Error {
  readonly code: IntentLockErrorCode;
  constructor(code: IntentLockErrorCode, message: string, options?: ErrorOptions) {
    super(message, options); this.name = "IntentLockError"; this.code = code;
  }
}
