import { decodeAbiParameters, decodeFunctionData, encodeAbiParameters, parseAbiParameters, keccak256, isAddress } from "viem";
import { hashPolicyV2, hashCallsV2 } from "../lib/intentV2.ts";

const layouts = ["address,address,uint256,bool,address,bytes4", "address,address,address,address", "address,address,uint256,bool", ""];
const fields = [["token", "recipient", "maxAmount", "nativeTransfer", "target", "selector"],
  ["router", "inputToken", "outputToken", "recipient"], ["token", "spender", "maxAmount", "requireZero"], []];
function check(ok, message) { if (!ok) throw new Error(message); }
const uint = x => { const n = BigInt(x); check(n >= 0n && n < 2n ** 256n, "invalid uint256"); return n; };
const address = x => { check(isAddress(x, { strict: false }), "invalid address"); return x.toLowerCase(); };
export function normalizedPolicy(raw) {
  return { module: Number(raw.module), moduleData: raw.moduleData.toLowerCase(),
    assets: raw.assets.map(a => ({ token: address(a.token), recipient: address(a.recipient), maxSpend: uint(a.maxSpend), minReceive: uint(a.minReceive), minFinalBalance: uint(a.minFinalBalance) })),
    allowances: raw.allowances.map(a => ({ token: address(a.token), spender: address(a.spender), maxFinalAllowance: uint(a.maxFinalAllowance) })),
    nativeConstraint: { maxSpend: uint(raw.nativeConstraint.maxSpend), minFinalBalance: uint(raw.nativeConstraint.minFinalBalance) } };
}
export function extractPredicates({ policy: raw, manifest, calls, instanceId }) {
  try {
    check(typeof instanceId === "string" && instanceId.length > 0, "missing policy instance ID");
    const policy = normalizedPolicy(raw);
    check([0, 1, 2, 3].includes(policy.module), "unsupported module");
    check(hashPolicyV2(policy).toLowerCase() === manifest.policyHash.toLowerCase(), "policy binding mismatch");
    const normalizedCalls = calls.map(c => ({ ...c, target: address(c.target), value: uint(c.value) }));
    check(hashCallsV2(normalizedCalls).toLowerCase() === manifest.callsHash.toLowerCase(), "calls binding mismatch");
    const atoms = new Set(), source = {};
    function add(parts, field) {
      const atom = JSON.stringify(parts.map(x => typeof x === "bigint" ? x.toString() : x));
      atoms.add(atom); (source[atom] ??= []).push(field);
    }
    add(["module", "eq", policy.module], "policy.module");
    add(["native", "spend", "le", policy.nativeConstraint.maxSpend], "policy.nativeConstraint.maxSpend");
    add(["native", "finalBalance", "ge", policy.nativeConstraint.minFinalBalance], "policy.nativeConstraint.minFinalBalance");
    for (const [i, a] of policy.assets.entries()) {
      add(["asset", a.token, "spend", "le", a.maxSpend], `policy.assets[${i}].maxSpend`);
      add(["asset", a.token, a.recipient, "received", "ge", a.minReceive], `policy.assets[${i}].minReceive`);
      add(["asset", a.token, "finalBalance", "ge", a.minFinalBalance], `policy.assets[${i}].minFinalBalance`);
    }
    for (const [i, a] of policy.allowances.entries()) add(["allowance", a.token, a.spender, "finalAllowance", "le", a.maxFinalAllowance], `policy.allowances[${i}].maxFinalAllowance`);
    const types = layouts[policy.module];
    if (!types) check(policy.moduleData === "0x", "unexpected batch moduleData");
    else {
      const abi = parseAbiParameters(types), values = decodeAbiParameters(abi, policy.moduleData);
      check(encodeAbiParameters(abi, values).toLowerCase() === policy.moduleData, "noncanonical/trailing moduleData");
      values.forEach((v, i) => add(["module", policy.module, fields[policy.module][i], typeof v === "bigint" ? "le" : "eq", typeof v === "string" ? v.toLowerCase() : v], `policy.moduleData.${fields[policy.module][i]}`));
    }
    return { status: "COMPLETE_DEFINED_LITERAL_FIELD_SET", instanceId, module: policy.module,
      policyHash: manifest.policyHash.toLowerCase(), atoms: [...atoms].sort(), source,
      objectHash: keccak256(new TextEncoder().encode(JSON.stringify(raw, (_, v) => typeof v === "bigint" ? v.toString() : v))),
      scope: "Declared policy field conditions only; excludes authorization and implicit universal validator checks; no signature authenticity claim." };
  } catch (error) { return { status: "INCOMPLETE", instanceId, reason: error.message }; }
}
// Builders use `calls` for simple transactions and `signedCalls` /
// `executedCalls` for advanced transactions. Prefer the actually submitted ABI
// arguments when available; never silently bind a signed set to mutated calls.
export function extractTransactionPredicates(transaction, instanceId, abi) {
  if (transaction.calldata && abi) {
    try {
      const decoded = decodeFunctionData({ abi, data: transaction.calldata });
      if (decoded.functionName !== "executeIntent") return { status: "INCOMPLETE", instanceId, reason: "not a V2 executeIntent" };
      const [manifest, calls, policy] = decoded.args;
      return extractPredicates({ policy, manifest, calls, instanceId });
    } catch (error) { return { status: "INCOMPLETE", instanceId, reason: `calldata: ${error.message}` }; }
  }
  const calls = transaction.executedCalls ?? transaction.calls ?? transaction.signedCalls;
  if (!transaction.policy || !transaction.manifest || !calls) return { status: "INCOMPLETE", instanceId, reason: "baseline has no bound V2 policy" };
  return extractPredicates({ policy: transaction.policy, manifest: transaction.manifest, calls, instanceId });
}
export function jaccard(left, right) {
  const a = new Set(left), b = new Set(right), union = new Set([...a, ...b]);
  return union.size ? [...a].filter(x => b.has(x)).length / union.size : null;
}
export function overlapMatrix(policies) {
  const unique = new Map();
  for (const p of policies) {
    if (unique.has(p.instanceId)) {
      check(JSON.stringify(unique.get(p.instanceId)) === JSON.stringify(p), "conflicting repeated policy instance");
    } else unique.set(p.instanceId, p);
  }
  const values = [...unique.values()], pairs = [];
  for (let i = 0; i < values.length; i++) for (let j = i + 1; j < values.length; j++) {
    const a = values[i], b = values[j];
    const eligible = a.status === "COMPLETE_DEFINED_LITERAL_FIELD_SET" && b.status === a.status && a.module === b.module;
    pairs.push({ left: a.instanceId, right: b.instanceId, module: a.module, value: eligible ? jaccard(a.atoms, b.atoms) : null });
  }
  const eligible = pairs.filter(p => p.value !== null);
  return { unit: "unique_bound_policy_instance_pairs_within_module", pairs, eligiblePairs: eligible.length,
    excludedPairs: pairs.length - eligible.length,
    mean: eligible.length ? eligible.reduce((a, p) => a + p.value, 0) / eligible.length : null };
}
