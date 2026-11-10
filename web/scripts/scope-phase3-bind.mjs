// Offline ABI binding and signing with the existing LOCAL TEST fixture only.
// No RPC client, provider, deployment or transaction submission is constructed.
import { createHash } from "node:crypto";
import { readFileSync, writeFileSync, existsSync, realpathSync } from "node:fs";
import { resolve, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import { getContractAddress, encodeAbiParameters, parseAbiParameters, encodeFunctionData, parseAbi, recoverTypedDataAddress } from "viem";
import { roles } from "./paper-fixture-preflight.mjs";
import { hashPolicyV2, hashCallsV2, intentTypesV2 } from "../lib/intentV2.ts";
import { extractPredicates } from "./scope-phase2-predicates.mjs";

const ROOT = fileURLToPath(new URL("../../", import.meta.url));
export function canonical(value) {
  if (typeof value === "bigint") return JSON.stringify(value.toString());
  if (Array.isArray(value)) return `[${value.map(canonical).join(",")}]`;
  if (value && typeof value === "object") return `{${Object.keys(value).sort().map(k => `${JSON.stringify(k)}:${canonical(value[k])}`).join(",")}}`;
  return JSON.stringify(value);
}
export const digest = value => createHash("sha256").update(canonical(value)).digest("hex");
const check = (ok, message) => { if (!ok) throw new Error(message); };

export function fixtureDescription() {
  const local = roles();
  const owner = local.owner.address.toLowerCase();
  const body = { origin: "PREDICTED_FIXTURE_NOT_DEPLOYED", owner, agent: local.agent.address.toLowerCase(),
    account: getContractAddress({ from: owner, nonce: 0n }).toLowerCase(),
    tokens: Array.from({ length: 8 }, (_, i) => getContractAddress({ from: owner, nonce: BigInt(i + 1) }).toLowerCase()),
    chainId: 31337, tokenDecimals: 6, deploymentRecipe: "owner deploys account at nonce 0 and eight identical mock tokens at nonces 1..8; no deployment executed" };
  return { ...body, fixture_hash: digest(body) };
}

export async function bindCase(caseData, fixture, abi, owner = roles().owner) {
  check(caseData.fixture_id === fixture.fixture_hash, "fixture binding mismatch");
  check(caseData.semantics_hash === digest(Object.fromEntries(Object.entries(caseData).filter(([k]) => k !== "semantics_hash"))), "case integrity mismatch");
  check(owner.address.toLowerCase() === fixture.owner, "local signer does not match declared fixture owner");
  check(["Transfer", "Batch"].includes(caseData.module) && caseData.assets.length > 0 && caseData.assets.length <= 8, "unsupported module/cardinality");
  check(caseData.calls.length === (caseData.module === "Transfer" ? 1 : 2), "call-template mismatch");
  check(caseData.calls.every(c => c.token === fixture.tokens[0] && c.recipient === caseData.assets[0].recipient
    && c.value === "0" && c.operation === 0), "target/recipient/value semantics mismatch");
  const calls = caseData.calls.map(c => ({ target: c.token, value: BigInt(c.value), operation: c.operation,
    data: encodeFunctionData({ abi: parseAbi(["function transfer(address recipient, uint256 amount) returns (bool)"]),
      functionName: "transfer", args: [c.recipient, BigInt(c.amount)] }) }));
  const policy = { module: caseData.module === "Transfer" ? 0 : 3,
    assets: caseData.assets.map(a => ({ ...a, maxSpend: BigInt(a.maxSpend), minReceive: BigInt(a.minReceive), minFinalBalance: BigInt(a.minFinalBalance) })),
    allowances: [], nativeConstraint: { maxSpend: 0n, minFinalBalance: 0n },
    moduleData: caseData.module === "Transfer" ? encodeAbiParameters(parseAbiParameters("address,address,uint256,bool,address,bytes4"),
      [calls[0].target, caseData.calls[0].recipient, BigInt(caseData.module_maximum), false, calls[0].target, "0xa9059cbb"]) : "0x" };
  const manifest = { version: 2, account: fixture.account, owner: fixture.owner, agent: fixture.agent, chainId: 31337n,
    callsHash: hashCallsV2(calls), policyHash: hashPolicyV2(policy), nonce: BigInt(caseData.nonce),
    validAfter: caseData.timestamp - 60, validUntil: caseData.timestamp + 3600, allowBatch: calls.length > 1, evidenceMode: 1 };
  const domain = { name: "Cresnex IntentLock", version: "2", chainId: 31337, verifyingContract: fixture.account };
  const signature = await owner.signTypedData({ domain, types: intentTypesV2, primaryType: "IntentManifest", message: manifest });
  const recovered = await recoverTypedDataAddress({ domain, types: intentTypesV2, primaryType: "IntentManifest", message: manifest, signature });
  check(recovered.toLowerCase() === fixture.owner, "signature recovery failed");
  const data = encodeFunctionData({ abi, functionName: "executeIntent", args: [manifest, calls, policy, signature] });
  const packet = { to: fixture.account, value: "0", data };
  const paper = extractPredicates({ policy, manifest, calls, instanceId: caseData.id });
  check(paper.status === "COMPLETE_DEFINED_LITERAL_FIELD_SET", "base-paper condition-set extraction failed");
  return { origin: "GENERATED_UNEXECUTED_SIGNED_INPUT", case_id: caseData.id, semantics_hash: caseData.semantics_hash,
    packet, packet_hash: digest(packet), manifest, policy, calls, ownerSignature: signature, recoveredSigner: recovered,
    PO_inter_policy_set: { unit: "whole_policy_explicit_conditions", atoms: paper.atoms },
    PEC_complete: null, NE_whole_program_predicates: null };
}

function writeNew(path, value) {
  const target = resolve(path), frozen = realpathSync(resolve(ROOT, "paper-artifacts"));
  const actual = resolve(realpathSync(dirname(target)), target.split("/").at(-1));
  check(!existsSync(target) && actual !== frozen && !actual.startsWith(frozen + "/"), "existing/frozen output refused");
  writeFileSync(target, JSON.stringify(value, (_, v) => typeof v === "bigint" ? v.toString() : v, 2) + "\n", { flag: "wx" });
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  try {
    const args = process.argv.slice(2), get = flag => args[args.indexOf(flag) + 1];
    check(args.includes("--output"), "--output NEW_FILE required");
    if (args.includes("--fixture")) writeNew(get("--output"), fixtureDescription());
    else {
      check(args.includes("--manifest"), "--manifest GENERATED_FILE required");
      const workload = JSON.parse(readFileSync(get("--manifest"), "utf8"));
      check(workload.origin === "GENERATED_UNEXECUTED_INPUTS", "not an unexecuted workload");
      check(workload.manifest_hash === digest(Object.fromEntries(Object.entries(workload).filter(([k]) => k !== "manifest_hash"))), "manifest integrity mismatch");
      const artifact = JSON.parse(readFileSync(resolve(ROOT, "contracts/out/CresnexIntentLockAccountV2.sol/CresnexIntentLockAccountV2.json")));
      const signer = roles().owner;
      if (args.includes("--verify-bindings")) {
        const supplied = JSON.parse(readFileSync(get("--verify-bindings"), "utf8"));
        check(supplied.origin === "GENERATED_UNEXECUTED_SIGNED_INPUTS" && supplied.workload_hash === workload.manifest_hash
          && supplied.fixture_hash === workload.fixture.fixture_hash && supplied.abi_hash === digest(artifact.abi), "binding provenance mismatch");
        check(supplied.content_hash === digest(Object.fromEntries(Object.entries(supplied).filter(([k]) => k !== "content_hash"))), "binding content hash mismatch");
        const all = [...workload.cases, ...(workload.warmups ?? [])];
        check(supplied.cases.length === all.length, "binding cardinality mismatch");
        for (let i = 0; i < all.length; i++) check(digest(supplied.cases[i]) === digest(await bindCase(all[i], workload.fixture, artifact.abi, signer)), `binding/signature/semantics mismatch: ${all[i].id}`);
        writeNew(get("--output"), { origin: "OFFLINE_SIGNATURE_AND_ABI_VALIDATION_ONLY", verified_cases: all.length,
          workload_hash: workload.manifest_hash, binding_content_hash: supplied.content_hash, deployments: 0, transactions_submitted: 0 });
        process.exitCode = 0;
      } else {
      const bound = [];
      for (const c of [...workload.cases, ...(workload.warmups ?? [])]) bound.push(await bindCase(c, workload.fixture, artifact.abi, signer));
      const output = { origin: "GENERATED_UNEXECUTED_SIGNED_INPUTS", workload_hash: workload.manifest_hash,
        fixture_hash: workload.fixture.fixture_hash, abi_hash: digest(artifact.abi), cases: bound };
      // Normalize bigint values to their exact JSON decimal representation before hashing.
      const normalized = JSON.parse(JSON.stringify(output, (_, v) => typeof v === "bigint" ? v.toString() : v));
      writeNew(get("--output"), { ...normalized, content_hash: digest(normalized) });
      }
    }
  } catch (error) { console.error(error.message); process.exitCode = 1; }
}
