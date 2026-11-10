import type { Address, Hex, PublicClient, WalletClient } from "viem";

export const PolicyModule = {
  Transfer: 0, Swap: 1, Approval: 2, Batch: 3, DeFiDeposit: 4,
  DeFiWithdrawal: 5, YieldRebalance: 6, TreasuryPayment: 7,
  Payroll: 8, Subscription: 9, NftPurchase: 10, Administration: 11,
} as const;
export type PolicyModule = (typeof PolicyModule)[keyof typeof PolicyModule];
export type ExecutionCallV2 = Readonly<{ target: Address; value: bigint; data: Hex; operation: 0 }>;
export type AssetConstraint = Readonly<{ token: Address; maxSpend: bigint; recipient: Address; minReceive: bigint; minFinalBalance: bigint }>;
export type AllowanceConstraint = Readonly<{ token: Address; spender: Address; maxFinalAllowance: bigint }>;
export type PolicyV2 = Readonly<{
  module: PolicyModule;
  assets: readonly AssetConstraint[];
  allowances: readonly AllowanceConstraint[];
  nativeConstraint: Readonly<{ maxSpend: bigint; minFinalBalance: bigint }>;
  moduleData: Hex;
}>;
export type IntentManifestV2 = Readonly<{
  version: 2; account: Address; owner: Address; agent: Address; chainId: bigint;
  callsHash: Hex; policyHash: Hex; nonce: bigint; validAfter: number; validUntil: number;
  allowBatch: boolean; evidenceMode: 1;
}>;
export type Intent = Readonly<{ schemaVersion: 2; manifest: IntentManifestV2; calls: readonly ExecutionCallV2[]; policy: PolicyV2 }>;
export type SignedIntent = Intent & Readonly<{ ownerSignature: Hex }>;
export type CreateIntentInput = Readonly<{
  account: Address; owner: Address; agent: Address; chainId: bigint; nonce: bigint;
  validAfter: number; validUntil: number; allowBatch?: boolean;
  calls: readonly ExecutionCallV2[]; policy: PolicyV2;
}>;
export type IntentLockPublicClient = Pick<PublicClient, "getChainId" | "readContract" | "simulateContract">;
export type IntentLockWalletClient = Pick<WalletClient, "account" | "chain" | "getChainId" | "signTypedData" | "writeContract">;
export type AgentStatus = Readonly<{ registered: boolean; quarantined: boolean; strikes: bigint }>;
export type SimulationResult = Readonly<{ outcome: "would-execute" | "contained-failure"; success: boolean; evidenceHash: Hex; advisory: true }>;
export type ViolationRecord = Readonly<{
  intentDigest: Hex; agent: Address; code: number; module: number; callsHash: Hex;
  innerEvidenceHash: Hex; strikeCount: bigint; quarantined: boolean; blockNumber: bigint; timestamp: number;
}>;
export type EvidenceResult = Readonly<{ kind: "stored-policy-violation"; key: Hex; record: ViolationRecord }> | Readonly<{ kind: "not-stored"; key: Hex }>;
export type ExecutionOutcome =
  | Readonly<{ kind: "transaction-reverted" }>
  | Readonly<{ kind: "executed"; intentDigest: Hex }>
  | Readonly<{ kind: "policy-violation"; intentDigest: Hex; evidenceHash: Hex; code: number; module: number; strikeCount: bigint; quarantined: boolean }>
  | Readonly<{ kind: "execution-failed"; intentDigest: Hex; evidenceHash: Hex }>;
