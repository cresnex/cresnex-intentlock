// Canonical hashing retained from the existing web/lib/intentV2.ts implementation.
import { encodeAbiParameters, keccak256, parseAbiParameters, hashTypedData } from "viem";
import type { Hex } from "viem";
import type { ExecutionCallV2, PolicyV2, IntentManifestV2 } from "./types.js";
const utf8 = (value: string) => new TextEncoder().encode(value);
const callTypeHash = keccak256(utf8("ExecutionCall(address target,uint256 value,bytes data,uint8 operation)"));
const assetTypeHash = keccak256(
  utf8("AssetConstraint(address token,uint256 maxSpend,address recipient,uint256 minReceive,uint256 minFinalBalance)"),
);
const allowanceTypeHash = keccak256(
  utf8("AllowanceConstraint(address token,address spender,uint256 maxFinalAllowance)"),
);
const policyTypeHash = keccak256(
  utf8("Policy(uint8 module,bytes32 assetsHash,bytes32 allowancesHash,uint256 maxNativeSpend,uint256 minFinalNativeBalance,bytes32 moduleDataHash)"),
);

export const intentTypesV2 = {
  IntentManifest: [
    { name: "version", type: "uint16" },
    { name: "account", type: "address" },
    { name: "owner", type: "address" },
    { name: "agent", type: "address" },
    { name: "chainId", type: "uint256" },
    { name: "callsHash", type: "bytes32" },
    { name: "policyHash", type: "bytes32" },
    { name: "nonce", type: "uint256" },
    { name: "validAfter", type: "uint48" },
    { name: "validUntil", type: "uint48" },
    { name: "allowBatch", type: "bool" },
    { name: "evidenceMode", type: "uint8" },
  ],
} as const;

const hashArray = (hashes: readonly Hex[]) =>
  keccak256(encodeAbiParameters(parseAbiParameters("uint256,bytes32[]"), [BigInt(hashes.length), hashes]));

export function hashCallsV2(calls: readonly ExecutionCallV2[]): Hex {
  return hashArray(calls.map((call) => keccak256(encodeAbiParameters(
    parseAbiParameters("bytes32,address,uint256,bytes32,uint8"),
    [callTypeHash, call.target, call.value, keccak256(call.data), call.operation],
  ))));
}

export function hashPolicyV2(policy: PolicyV2): Hex {
  const assetsHash = hashArray(policy.assets.map((asset) => keccak256(encodeAbiParameters(
    parseAbiParameters("bytes32,address,uint256,address,uint256,uint256"),
    [assetTypeHash, asset.token, asset.maxSpend, asset.recipient, asset.minReceive, asset.minFinalBalance],
  ))));
  const allowancesHash = hashArray(policy.allowances.map((allowance) => keccak256(encodeAbiParameters(
    parseAbiParameters("bytes32,address,address,uint256"),
    [allowanceTypeHash, allowance.token, allowance.spender, allowance.maxFinalAllowance],
  ))));
  return keccak256(encodeAbiParameters(
    parseAbiParameters("bytes32,uint8,bytes32,bytes32,uint256,uint256,bytes32"),
    [
      policyTypeHash,
      policy.module,
      assetsHash,
      allowancesHash,
      policy.nativeConstraint.maxSpend,
      policy.nativeConstraint.minFinalBalance,
      keccak256(policy.moduleData),
    ],
  ));
}


export function intentTypedData(manifest: IntentManifestV2) {
  return {
    domain: { name: "Cresnex IntentLock", version: "2", chainId: manifest.chainId, verifyingContract: manifest.account },
    types: intentTypesV2,
    primaryType: "IntentManifest" as const,
    message: manifest,
  };
}
export function hashIntent(manifest: IntentManifestV2): Hex {
  return hashTypedData(intentTypedData(manifest));
}
