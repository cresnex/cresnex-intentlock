import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import test from "node:test";
import { encodeAbiParameters, hashTypedData, keccak256, parseAbiParameters, toBytes, type Address, type Hex } from "viem";
import { hashCalls, intentTypes } from "./intent.ts";

const vectors = JSON.parse(readFileSync(new URL("../../shared/test-vectors/eip712-vectors.json", import.meta.url), "utf8"));
const callType = "ExecutionCall(address target,uint256 value,bytes data)";
const intentType = "IntentManifest(address account,address agent,uint256 chainId,bytes32 callsHash,address inputToken,uint256 maxInputAmount,address outputToken,uint256 minOutputAmount,address recipient,address approvalToken,address approvalSpender,uint256 maxFinalAllowance,uint256 nonce,uint48 validAfter,uint48 validUntil,bool allowBatch)";
const domainType = "EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)";

type V1Manifest = {
  account: Address; agent: Address; chainId: bigint; callsHash: Hex; inputToken: Address; maxInputAmount: bigint;
  outputToken: Address; minOutputAmount: bigint; recipient: Address; approvalToken: Address; approvalSpender: Address;
  maxFinalAllowance: bigint; nonce: bigint; validAfter: bigint; validUntil: bigint; allowBatch: boolean;
};

function normalizeManifest(raw: Record<string, unknown>): V1Manifest {
  return {
    account: raw.account as Address, agent: raw.agent as Address, chainId: BigInt(raw.chainId as string),
    callsHash: raw.callsHash as Hex, inputToken: raw.inputToken as Address, maxInputAmount: BigInt(raw.maxInputAmount as string),
    outputToken: raw.outputToken as Address, minOutputAmount: BigInt(raw.minOutputAmount as string), recipient: raw.recipient as Address,
    approvalToken: raw.approvalToken as Address, approvalSpender: raw.approvalSpender as Address,
    maxFinalAllowance: BigInt(raw.maxFinalAllowance as string), nonce: BigInt(raw.nonce as string),
    validAfter: BigInt(raw.validAfter as string), validUntil: BigInt(raw.validUntil as string), allowBatch: raw.allowBatch as boolean,
  };
}

function domainSeparator(version: string, chainId: bigint, account: `0x${string}`): `0x${string}` {
  return keccak256(encodeAbiParameters(parseAbiParameters("bytes32,bytes32,bytes32,uint256,address"), [
    keccak256(toBytes(domainType)), keccak256(toBytes("Cresnex IntentLock")), keccak256(toBytes(version)), chainId, account,
  ]));
}

function callStructHash(call: { target: `0x${string}`; value: string; data: `0x${string}` }): `0x${string}` {
  return keccak256(encodeAbiParameters(parseAbiParameters("bytes32,address,uint256,bytes32"), [
    keccak256(toBytes(callType)), call.target, BigInt(call.value), keccak256(call.data),
  ]));
}

function intentStructHash(message: V1Manifest): `0x${string}` {
  return keccak256(encodeAbiParameters(
    parseAbiParameters("bytes32,address,address,uint256,bytes32,address,uint256,address,uint256,address,address,address,uint256,uint256,uint48,uint48,bool"),
    [keccak256(toBytes(intentType)), message.account, message.agent, message.chainId, message.callsHash,
      message.inputToken, message.maxInputAmount, message.outputToken, message.minOutputAmount,
      message.recipient, message.approvalToken, message.approvalSpender, message.maxFinalAllowance,
      message.nonce, message.validAfter, message.validUntil, message.allowBatch],
  ));
}

function typed(message: V1Manifest, version = "1", chainId = message.chainId, account = message.account) {
  return hashTypedData({
    domain: { name: "Cresnex IntentLock", version, chainId, verifyingContract: account },
    types: intentTypes,
    primaryType: "IntentManifest",
    message,
  });
}

test("shared EIP-712 V1 golden vectors match the frontend signing schema", () => {
  for (const id of ["single", "multi", "boundary"] as const) {
    const vector = vectors.v1[id];
    const calls = vector.calls.map((call: { target: `0x${string}`; value: string; data: `0x${string}` }) => ({ ...call, value: BigInt(call.value) }));
    assert.deepEqual(vector.calls.map(callStructHash), vector.expected.callStructHashes, `${id} call struct hashes`);
    assert.equal(hashCalls(calls), vector.expected.callsHash, `${id} ordered calls hash`);
    const manifest = normalizeManifest(vector.manifest);
    const structHash = intentStructHash(manifest);
    assert.equal(structHash, vector.expected.intentStructHash, `${id} intent struct hash`);
    assert.equal(domainSeparator("1", manifest.chainId, manifest.account), vector.expected.domainSeparator, `${id} domain separator`);
    assert.equal(typed(manifest), vector.expected.digest, `${id} final typed-data digest`);
  }
  assert.equal(hashCalls([]), vectors.v1.negative.emptyCallsHash, "empty call-list hash is defined; V1 execution itself rejects empty lists");
  const reversed = [...vectors.v1.multi.calls].reverse().map((call: { target: `0x${string}`; value: string; data: `0x${string}` }) => ({ ...call, value: BigInt(call.value) }));
  assert.equal(hashCalls(reversed), vectors.v1.negative.reorderedCallsHash);
  assert.notEqual(hashCalls(reversed), vectors.v1.multi.expected.callsHash);
  const multiManifest = normalizeManifest(vectors.v1.multi.manifest);
  const reorderedManifest = { ...multiManifest, callsHash: hashCalls(reversed) };
  assert.equal(typed(reorderedManifest), vectors.v1.negative.reorderedDigest);
  const base = vectors.v1.single;
  const baseManifest = normalizeManifest(base.manifest);
  assert.equal(domainSeparator("1", baseManifest.chainId + 1n, baseManifest.account), vectors.v1.negative.differentChainDomainSeparator);
  assert.equal(domainSeparator("1", baseManifest.chainId, "0x000000000000000000000000000000000000a009"), vectors.v1.negative.differentAccountDomainSeparator);
  const baseDigest = typed(baseManifest);
  assert.equal(typed(baseManifest, "2"), vectors.v1.negative.wrongVersionDigest);
  assert.notEqual(baseDigest, typed(baseManifest, "1", baseManifest.chainId + 1n));
  assert.notEqual(baseDigest, typed(baseManifest, "1", baseManifest.chainId, "0x000000000000000000000000000000000000a009"));
  assert.notEqual(vectors.v1.single.expected.digest, vectors.v2.single.expected.digest, "the V1 browser schema cannot be substituted for V2");
});
