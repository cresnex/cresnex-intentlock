// Offline completion of source-identifiable attribution; ambiguity is retained.
import { readFileSync, writeFileSync } from "node:fs";
import { resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { createHash } from "node:crypto";
import { describeFrames } from "./scope-phase2-smoke-report.mjs";
import { buildPcSourceTable, loadTraceProvenanceContext } from "./paper-trace-provenance.mjs";

const ROOT = fileURLToPath(new URL("../../", import.meta.url));
const check = (ok, message) => { if (!ok) throw new Error(message); };
const sha = x => createHash("sha256").update(x).digest("hex");
const split = src => src.split(":").map(Number);
const contains = (range, entry) => range[2] === entry.fileId && range[0] <= entry.start && entry.start + entry.length <= range[0] + range[1];
const stages = new Set(["_validateStatefulPolicy", "_validateOutcomes", "validateShape", "validateCalls", "validateOutcome"]);

export function predicateOpcode(operator, op) {
  return ["==", "!="].includes(operator) ? op === "EQ" : ["<", ">", "<=", ">="].includes(operator) && ["LT", "GT", "SLT", "SGT"].includes(op);
}

export function sourceModel(ast, sourcePath) {
  const functions = [], atoms = [];
  function walk(node, owner = null, role = "other_boolean") {
    if (!node || typeof node !== "object") return;
    if (node.nodeType === "FunctionDefinition" && node.body) {
      owner = { id: node.id, name: node.name || node.kind, range: split(node.src), policy: stages.has(node.name), path: sourcePath,
        returnsBool: node.returnParameters?.parameters?.some(p => p.typeDescriptions?.typeString === "bool") === true };
      functions.push(owner);
    }
    if (owner && node.nodeType === "BinaryOperation" && node.typeDescriptions?.typeString === "bool"
      && ["==", "!=", "<", ">", "<=", ">="].includes(node.operator)) {
      atoms.push({ id: `${sourcePath}:${node.id}`, operator: node.operator, range: split(node.src), owner: owner.name, role,
        policy: owner.policy, unit: "source-identified comparison opcode evaluation" });
    }
    for (const [key, value] of Object.entries(node)) {
      const childRole = key === "condition" && ["ForStatement", "WhileStatement", "DoWhileStatement"].includes(node.nodeType) ? "loop_control"
        : key === "condition" && node.nodeType === "IfStatement" ? "policy_guard"
          : node.nodeType === "Return" ? "predicate_return" : role;
      if (Array.isArray(value)) value.forEach(child => walk(child, owner, childRole));
      else if (value && typeof value === "object") walk(value, owner, childRole);
    }
  }
  walk(ast);
  return { functions, atoms };
}

export function classifySource(entry, model) {
  if (!entry || entry.fileId < 0 || entry.start < 0) return { category: "unassigned", owner: null };
  const owners = model.functions.filter(f => contains(f.range, entry));
  if (owners.length !== 1) return { category: "unassigned", owner: null };
  return { category: owners[0].policy ? "policy_source" : "nonpolicy_source", owner: owners[0].name };
}

function loadModels() {
  const ctx = loadTraceProvenanceContext();
  const buildPath = resolve(ROOT, "contracts/out/build-info", `${ctx.buildId}.json`);
  const bytes = readFileSync(buildPath), build = JSON.parse(bytes);
  const result = {};
  const diagnostic = JSON.parse(readFileSync(resolve(ROOT, "docs/research/scope-instrumentation-validation/compiler-diagnostic-standard-output.json")));
  for (const [path, name] of [["src/CresnexIntentLockAccountV2.sol", "CresnexIntentLockAccountV2"],
    ["src/policies/Phase4PolicyValidator.sol", "Phase4PolicyValidator"]]) {
    const artifact = JSON.parse(readFileSync(resolve(ROOT, `contracts/out/${name}.sol/${name}.json`)));
    const source = build.output.sources[path];
    check(source?.ast && source.id === artifact.id, `AST/artifact source identity mismatch: ${path}`);
    const extra = diagnostic.contracts[path][name].evm.deployedBytecode;
    check(extra.object.replace(/^0x/, "") === artifact.deployedBytecode.object.replace(/^0x/, ""), `diagnostic bytecode differs: ${name}`);
    result[name] = { artifact, model: sourceModel(source.ast, path), debug: extra.functionDebugData,
      pcs: new Map(buildPcSourceTable({ bytecode: artifact.deployedBytecode.object, sourceMap: artifact.deployedBytecode.sourceMap }).map(e => [e.pc, e])),
      bytes: readFileSync(resolve(ROOT, "contracts", path)) };
  }
  return { result, buildSha256: sha(bytes), buildId: ctx.buildId };
}

export function attributeSaved(profilePath, priorReportPath) {
  const { result: models, buildSha256, buildId } = loadModels();
  const original = readFileSync(profilePath), rows = original.toString().trim().split("\n").map(x => JSON.parse(x));
  const prior = JSON.parse(readFileSync(priorReportPath));
  check(Object.values(prior.rawHashes).includes(sha(original)), "raw profile not bound to prior audit");
  const results = [];
  for (const row of rows) {
    const known = prior.trials.find(t => t.key === row.key);
    check(known, "missing independently reconciled trial");
    const logs = structuredClone(row.trace.structLogs), frames = describeFrames(logs, row.receipt.to);
    const validatorAddresses = new Set(known.policyFrames.map(f => f.address));
    const categories = { externalPolicy: 0n, internalPolicySource: 0n, nonpolicySource: 0n, policySupport: 0n, unassigned: 0n };
    const atomCounts = new Map(), unresolvedDefinitions = new Set(), sourceSteps = {}, helperCalls = {};
    for (const frame of frames) {
      const model = row.baseline === "D" && frame.address === row.receipt.to.toLowerCase() ? models.CresnexIntentLockAccountV2
        : validatorAddresses.has(frame.address) ? models.Phase4PolicyValidator : null;
      const external = validatorAddresses.has(frame.address);
      if (model && frame.address === row.receipt.to.toLowerCase()) {
        const expected = Buffer.from(model.artifact.deployedBytecode.object.slice(2), "hex"), observed = Buffer.from(row.runtime.slice(2), "hex");
        check(expected.length === observed.length, "saved runtime length mismatch");
        for (const spans of Object.values(model.artifact.deployedBytecode.immutableReferences ?? {})) for (const span of spans) {
          expected.fill(0, span.start, span.start + span.length); observed.fill(0, span.start, span.start + span.length);
        }
        check(expected.equals(observed), "saved runtime/compiler opcode mapping mismatch");
      }
      const retainedHelpers = model ? Object.entries(model.debug).filter(([, d]) => model.model.functions.some(f => f.id === d.id && f.returnsBool)) : [];
      for (let i = frame.start; i <= frame.end; i++) {
        const step = logs[i];
        if (step.frameId !== frame.id) continue;
        if (model && logs[i - 1]?.frameId === frame.id && logs[i - 1].op === "JUMP"
          && logs[i - 1].stack?.length && BigInt(logs[i - 1].stack.at(-1)) === BigInt(step.pc)) {
          for (const [name, data] of retainedHelpers) if (step.pc === data.entryPoint) helperCalls[name] = (helperCalls[name] ?? 0) + 1;
        }
        let cost;
        const next = logs[i + 1];
        if (next && next.depth > step.depth) {
          const child = frames[next.frameId];
          cost = BigInt(step.gas) - BigInt(logs[child.end + 1].gas) - child.grossGas;
        } else cost = i < frame.end ? BigInt(step.gas) - BigInt(next.gas) : BigInt(step.gasCost);
        check(cost >= 0n, "negative exclusive opcode cost");
        const entry = model?.pcs.get(step.pc);
        const classification = model ? classifySource(entry, model.model) : null;
        const parent = frame.parent === null ? null : frames[frame.parent];
        const parentModel = parent?.address === row.receipt.to.toLowerCase() && row.baseline === "D" ? models.CresnexIntentLockAccountV2 : null;
        const parentEntry = parentModel?.pcs.get(frame.callPc);
        const knownSupport = parent && (validatorAddresses.has(parent.address) || (parentModel && classifySource(parentEntry, parentModel.model).category === "policy_source"));
        const category = external ? "externalPolicy" : !model ? knownSupport ? "policySupport" : "unassigned" : classification.category === "policy_source"
          ? "internalPolicySource" : classification.category === "nonpolicy_source" ? "nonpolicySource" : "unassigned";
        categories[category] += cost;
        if (classification?.owner) sourceSteps[classification.owner] = (sourceSteps[classification.owner] ?? 0) + 1;
        // Count only comparison opcodes exactly mapped to a unique bool AST
        // expression, not JUMPI/ISZERO, generic source hits or compound guards.
        if (model) {
          const candidates = model.model.atoms.filter(a => (external || a.policy) && entry && a.range[0] === entry.start
            && a.range[1] === entry.length && a.range[2] === entry.fileId && predicateOpcode(a.operator, step.op));
          if (candidates.length === 1) {
            const a = candidates[0];
            if (!atomCounts.has(a.id)) atomCounts.set(a.id, { ...a, snippet: model.bytes.subarray(a.range[0], a.range[0] + a.range[1]).toString(), count: 0, pcs: new Set() });
            const counter = atomCounts.get(a.id); counter.count++; counter.pcs.add(step.pc);
          }
        }
      }
      if (model) for (const a of model.model.atoms.filter(a => external || a.policy)) {
        const sites = [...model.pcs.values()].filter(e => e.start === a.range[0] && e.length === a.range[1] && e.fileId === a.range[2]);
        if (!sites.length) unresolvedDefinitions.add(a.id);
      }
    }
    const gross = frames[0].grossGas;
    check(gross === BigInt(known.grossExecutionGas), "independent root gas mismatch");
    check(gross + BigInt(known.intrinsicGas) - BigInt(known.refundApplied) === BigInt(row.receipt.gasUsed), "receipt gas reconciliation failed");
    check(Object.values(categories).reduce((a, b) => a + b, 0n) === gross, "category conservation failed");
    check(categories.externalPolicy === BigInt(known.PEC.partialExternalValidatorGas), "external frame gas oracle mismatch");
    const identified = categories.externalPolicy + categories.internalPolicySource;
    const allocatedWei = identified * BigInt(row.receipt.effectiveGasPrice);
    results.push({ key: row.key, transactionGas: row.receipt.gasUsed, grossExecutionGas: gross.toString(),
      categories: Object.fromEntries(Object.entries(categories).map(([k, v]) => [k, v.toString()])),
      PEC: { attributedPolicyGas: row.baseline === "D" ? identified.toString() : null,
        attributedPolicyWei: row.baseline === "D" ? allocatedWei.toString() : null,
        attributedPolicyETH: row.baseline === "D" ? `${allocatedWei / 10n ** 18n}.${(allocatedWei % 10n ** 18n).toString().padStart(18, "0")}` : null,
        separatePolicySupportGas: categories.policySupport.toString(),
        completePolicyGas: null,
        convention: "Gross exclusive external-validator frame plus uniquely AST-owned internal policy opcodes; refunds remain transaction-level.",
        attributionCoverage: Number(gross - categories.unassigned) / Number(gross),
        uncertainty: "Optimizer-generated/shared code is not assigned to policy by proximity. Internal policy helper/support costs can remain unassigned." },
      externalValidatorEntries: known.NE.observedExternalPolicyEntries,
      internalPredicates: { observedComparisonEvaluations: row.baseline === "D" ? [...atomCounts.values()].reduce((a, x) => a + x.count, 0) : null,
        observedGuardOrReturnComparisons: row.baseline === "D" ? [...atomCounts.values()].filter(a => ["policy_guard", "predicate_return"].includes(a.role)).reduce((n, a) => n + a.count, 0) : null,
        loopControlComparisons: row.baseline === "D" ? [...atomCounts.values()].filter(a => a.role === "loop_control").reduce((n, a) => n + a.count, 0) : null,
        retainedBoolHelperInvocations: { byFunction: helperCalls, total: row.baseline === "D" ? Object.values(helperCalls).reduce((a, b) => a + b, 0) : null,
          unit: "Actual entries into compiler-retained bool-returning functions; excludes inlined predicates and generic comparison opcodes." },
        definitions: [...atomCounts.values()].map(a => ({ ...a, pcs: [...a.pcs] })),
        unmappedDefinitions: [...unresolvedDefinitions], completePredicateCount: null,
        unit: "Executed EQ/LT/GT/SLT/SGT opcode exactly mapped to a unique atomic comparison AST node. This is not a whole-program logical predicate-invocation total." },
      sourceStepDiagnostics: sourceSteps });
  }
  return { status: "SOURCE_IDENTIFIABLE_ATTRIBUTION_WITH_EXPLICIT_REMAINDERS", buildId, buildSha256,
    analyzerSha256: sha(readFileSync(fileURLToPath(import.meta.url))),
    rawProfileSha256: sha(original), results, limitations: ["No new measurements; replay of saved smoke traces only.",
      "Codegen/shared helpers and short-circuit/optimized predicates prevent certified complete totals; remaining nulls are intentional."] };
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const args = process.argv.slice(2), get = f => args[args.indexOf(f) + 1];
  try {
    check(["--profile", "--prior-report", "--output"].every(f => args.includes(f)), "--profile --prior-report --output required");
    writeFileSync(get("--output"), JSON.stringify(attributeSaved(get("--profile"), get("--prior-report")), null, 2) + "\n", { flag: "wx" });
  } catch (error) { console.error(error.message); process.exitCode = 1; }
}
