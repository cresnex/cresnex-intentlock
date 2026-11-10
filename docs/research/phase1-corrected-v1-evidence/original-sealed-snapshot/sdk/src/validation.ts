import { getAddress, isAddress, type Address, type Hex } from "viem";
import { IntentLockError } from "./errors.js";
import { hashCallsV2, hashPolicyV2 } from "./hashes.js";
import type { CreateIntentInput, Intent, PolicyModule, PolicyV2, SignedIntent } from "./types.js";

const UINT256_MAX = (1n << 256n) - 1n;
const UINT48_MAX = 2 ** 48 - 1;
const MODULE_LENGTHS = [192, 128, 128, 0, 192, 160, 160, 224, 224, 256, 384, 224] as const;
const HALF_ORDER = 0x7fffffffffffffffffffffffffffffff5d576e7357a4501ddfe92f46681b20a0n;
const ORDER = 0xfffffffffffffffffffffffffffffffebaaedce6af48a03bbfd25e8cd0364141n;
function invalid(field: string): never { throw new IntentLockError("INVALID_INPUT", `Invalid ${field}`); }
export function record(value: unknown, field: string): Record<string, unknown> {
  if (typeof value !== "object" || value === null || Array.isArray(value)) return invalid(field);
  return value as Record<string, unknown>;
}
export function address(value: unknown, field: string): Address {
  if (typeof value !== "string" || !isAddress(value, { strict: true }) || /^0x0{40}$/i.test(value)) return invalid(field);
  return getAddress(value);
}
export function hex(value: unknown, field: string, bytes?: number): Hex {
  if (typeof value !== "string" || !/^0x(?:[0-9a-fA-F]{2})*$/.test(value) || (bytes !== undefined && value.length !== 2 + bytes * 2)) return invalid(field);
  return value.toLowerCase() as Hex;
}
function uint(value: unknown, field: string): bigint {
  if (typeof value !== "bigint" || value < 0n || value > UINT256_MAX) return invalid(field);
  return value;
}
function timestamp(value: unknown, field: string): number {
  if (typeof value !== "number" || !Number.isSafeInteger(value) || value < 0 || value > UINT48_MAX) return invalid(field);
  return value;
}
function array(value: unknown, field: string, max: number): readonly unknown[] {
  if (!Array.isArray(value) || value.length > max) return invalid(field);
  return value;
}
function boolean(value: unknown, field: string): boolean {
  if (typeof value !== "boolean") return invalid(field);
  return value;
}
function policy(value: unknown): PolicyV2 {
  const p = record(value, "policy");
  if (typeof p.module !== "number" || !Number.isInteger(p.module) || p.module < 0 || p.module > 11) return invalid("policy.module");
  const moduleData = hex(p.moduleData, "policy.moduleData", MODULE_LENGTHS[p.module]);
  const assets = array(p.assets, "policy.assets", 8).map((value, i) => {
    const a = record(value, `assets[${i}]`);
    return Object.freeze({ token: address(a.token, "asset.token"), recipient: address(a.recipient, "asset.recipient"), maxSpend: uint(a.maxSpend, "asset.maxSpend"), minReceive: uint(a.minReceive, "asset.minReceive"), minFinalBalance: uint(a.minFinalBalance, "asset.minFinalBalance") });
  });
  const allowances = array(p.allowances, "policy.allowances", 8).map((value, i) => {
    const a = record(value, `allowances[${i}]`);
    return Object.freeze({ token: address(a.token, "allowance.token"), spender: address(a.spender, "allowance.spender"), maxFinalAllowance: uint(a.maxFinalAllowance, "allowance.maxFinalAllowance") });
  });
  const native = record(p.nativeConstraint, "policy.nativeConstraint");
  return Object.freeze({ module: p.module as PolicyModule, assets: Object.freeze(assets), allowances: Object.freeze(allowances), nativeConstraint: Object.freeze({ maxSpend: uint(native.maxSpend, "native.maxSpend"), minFinalBalance: uint(native.minFinalBalance, "native.minFinalBalance") }), moduleData });
}
export function createIntent(input: CreateIntentInput): Intent {
  const raw = record(input, "intent input");
  const account = address(raw.account, "account");
  const calls = array(raw.calls, "calls", 16).map((value, i) => {
    const c = record(value, `calls[${i}]`);
    const target = address(c.target, "call.target");
    if (c.operation !== 0 || target === account) return invalid("call.operation or self-target");
    return Object.freeze({ target, value: uint(c.value, "call.value"), data: hex(c.data, "call.data"), operation: 0 as const });
  });
  if (calls.length === 0) return invalid("empty calls");
  const allowBatch = raw.allowBatch === undefined ? calls.length > 1 : boolean(raw.allowBatch, "allowBatch");
  if (calls.length > 1 && !allowBatch) return invalid("batch permission");
  const validAfter = timestamp(raw.validAfter, "validAfter");
  const validUntil = timestamp(raw.validUntil, "validUntil");
  if (validUntil <= validAfter) return invalid("validity window");
  const p = policy(raw.policy);
  const chainId = uint(raw.chainId, "chainId");
  if (chainId === 0n || chainId > BigInt(Number.MAX_SAFE_INTEGER)) return invalid("chainId (SDK requires a positive safe RPC chain ID)");
  const manifest = Object.freeze({ version: 2 as const, account, owner: address(raw.owner, "owner"), agent: address(raw.agent, "agent"), chainId, callsHash: hashCallsV2(calls), policyHash: hashPolicyV2(p), nonce: uint(raw.nonce, "nonce"), validAfter, validUntil, allowBatch, evidenceMode: 1 as const });
  return Object.freeze({ schemaVersion: 2 as const, manifest, calls: Object.freeze(calls), policy: p });
}
export function normalizeIntent(value: unknown): Intent {
  const raw = record(value, "intent");
  const m = record(raw.manifest, "manifest");
  if (raw.schemaVersion !== 2 || m.version !== 2 || m.evidenceMode !== 1) return invalid("schema, version or evidence mode");
  // Rebuild a defensive immutable snapshot before any asynchronous wallet/RPC work.
  const result = createIntent({ account: address(m.account, "manifest.account"), owner: address(m.owner, "manifest.owner"), agent: address(m.agent, "manifest.agent"), chainId: uint(m.chainId, "manifest.chainId"), nonce: uint(m.nonce, "manifest.nonce"), validAfter: timestamp(m.validAfter, "manifest.validAfter"), validUntil: timestamp(m.validUntil, "manifest.validUntil"), allowBatch: boolean(m.allowBatch, "manifest.allowBatch"), calls: raw.calls as CreateIntentInput["calls"], policy: raw.policy as PolicyV2 });
  if (hex(m.callsHash, "manifest.callsHash", 32) !== result.manifest.callsHash || hex(m.policyHash, "manifest.policyHash", 32) !== result.manifest.policyHash) throw new IntentLockError("HASH_MISMATCH", "Signed calls or policy no longer match their manifest hashes");
  return result;
}
export function signature(value: unknown): Hex {
  const s = hex(value, "ownerSignature", 65);
  const rr = BigInt(`0x${s.slice(2, 66)}`); const ss = BigInt(`0x${s.slice(66, 130)}`);
  if (rr === 0n || rr >= ORDER || ss === 0n || ss > HALF_ORDER || !["1b", "1c"].includes(s.slice(130))) throw new IntentLockError("INVALID_SIGNATURE", "Signature is not a canonical 65-byte ECDSA signature accepted by this contract");
  return s;
}
export function normalizeSignedIntent(value: unknown): SignedIntent {
  const raw = record(value, "signed intent");
  return Object.freeze({ ...normalizeIntent(raw), ownerSignature: signature(raw.ownerSignature) });
}
export function serializeIntent(value: SignedIntent): string {
  return JSON.stringify(normalizeSignedIntent(value), (_, v: unknown) => typeof v === "bigint" ? v.toString() : v, 2);
}
export function parseSignedIntent(json: string): SignedIntent {
  let raw: unknown;
  try { raw = JSON.parse(json); } catch (cause) { throw new IntentLockError("INVALID_INPUT", "Invalid intent JSON", { cause }); }
  const root = record(raw, "package"); const m = record(root.manifest, "manifest");
  const integer = (v: unknown, field: string): bigint => {
    if (typeof v !== "string" || !/^(0|[1-9][0-9]*)$/.test(v)) return invalid(field);
    return uint(BigInt(v), field);
  };
  const p = record(root.policy, "policy"); const native = record(p.nativeConstraint, "nativeConstraint");
  const calls = array(root.calls, "calls", 16).map((v) => { const c = record(v, "call"); return { ...c, value: integer(c.value, "call.value") }; });
  const assets = array(p.assets, "assets", 8).map((v) => { const a = record(v, "asset"); return { ...a, maxSpend: integer(a.maxSpend, "maxSpend"), minReceive: integer(a.minReceive, "minReceive"), minFinalBalance: integer(a.minFinalBalance, "minFinalBalance") }; });
  const allowances = array(p.allowances, "allowances", 8).map((v) => { const a = record(v, "allowance"); return { ...a, maxFinalAllowance: integer(a.maxFinalAllowance, "maxFinalAllowance") }; });
  return normalizeSignedIntent({ ...root, manifest: { ...m, chainId: integer(m.chainId, "chainId"), nonce: integer(m.nonce, "nonce") }, calls, policy: { ...p, assets, allowances, nativeConstraint: { maxSpend: integer(native.maxSpend, "native.maxSpend"), minFinalBalance: integer(native.minFinalBalance, "native.minFinalBalance") } } });
}
