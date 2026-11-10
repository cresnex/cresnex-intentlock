# PEC and NE offline certification preparation — v1

Status: offline validators and methodology prepared; **complete PEC and whole-program NE remain N/A for all real observations**. No new Anvil process, research transaction, repeated comparison or corpus execution occurred. Work stayed on `research/scope`. No production, historical analyzer, frozen dataset or prior evidence was edited.

The accepted research pilot remains bound to request `6dd5ce1655e1a608da41dbfc6399a3a7266ea30cbe724666ef8eb5f596f450c6`. Its four receipts, signed inputs, raw journals, report, freeze and evidence manifest are preserved. The pilot did not collect opcode traces; this preparation does not backfill it with older traces or estimates.

## 1. Audited implementation and evidence

Reused existing tools:

- `web/scripts/scope-phase2-trace.mjs`: exclusive nested-frame accounting, source-map lookup, intrinsic/refund/receipt reconciliation. Its completeness booleans are not independent certificates.
- `web/scripts/paper-trace-provenance.mjs`: instruction-PC/source-map and pinned build context.
- `web/scripts/scope-phase2-source-attribution.mjs`: compiler/AST comparisons, retained helper entries and historical partial allocation. Broad function ownership, missing generated/shared code and inlining preclude complete attribution.
- `web/scripts/scope-phase2-smoke-report.mjs`: independent saved-frame reconciliation and actual external validator entry evidence.
- Existing bridge, V2/ABC adapters and security validators remain unchanged and disabled for new measurements.

New files:

- `web/scripts/scope-pec-ne-offline.mjs`: offline compiler/source/runtime, trace/control-flow, exclusive-boundary and counting validator; no network or transaction API.
- `web/scripts/scope-pec-ne-fixtures.mjs`: explicitly synthetic hand-calculated gas/count fixtures.
- `web/scripts/scope-pec-ne-offline.test.mjs`: 49 positive/negative tests.
- This directory: saved-evidence audit/replay, machine-readable coverage and one-transaction proposal, methodology and preservation/integrity records.

Five compiler units passed bytecode/source-map identity checks against existing build `771df028a5d937c7`: A SignatureOnlyAccount, B SpendLimitGuardAccount, C PathAndSpendGuardAccount, D CresnexIntentLockAccountV2, and Phase4PolicyValidator. Standard build function-debug entries are zero for all five. Source-map entries / generated or unavailable source entries are: A 822/44, B 853/45, C 967/64, D 9712/780, validator 9966/837. These are compiler-map inventory counts, not dynamic NE or gas coverage. Metadata/unreachable instructions may be in that static inventory.

`v3-compiler-evidence-audit.json` retains build/input/output hashes, per-artifact/source/source-map hashes, compiler settings, immutable spans and A/D deployed runtime hashes matched from the accepted journal. B/C have compiler evidence here; no B/C runtime match is inferred from the A/D pilot. Previously accepted B/C conformance evidence remains separate. Compiler: Solidity 0.8.26+commit.8a97fa7a; optimizer enabled, 200 runs, via-IR, Cancun; Foundry 1.7.1, Node 22.22.2, npm 10.9.7 remain pinned.

Historical Phase 2 replay (`v3-saved-partial-replay.json`) reproduced:

| Saved D cell | Partial source-identified policy core gas | Unassigned gross gas | External entries | Retained bool helper entries | Guard/return comparisons | Loop comparisons |
|---|---:|---:|---:|---:|---:|---:|
| PILOT-01 | 8,165 | 88,657 | 2 | 1 | 21 | 7 |
| PILOT-03 | 6,975 | 171,146 | 2 | 1 | 14 | 4 |
| PILOT-05 | 10,741 | 292,230 | 2 | 2 | 15 | 13 |

These are old partial observations, not new measurements or complete PEC/NE. Separate old readback-support gas is 1,074 / 0 / 2,148 respectively. The original historical report names are not certification authority. Its broad non-policy bucket also needs boundary review: for example `_authenticate` includes policy shape validation as well as signature checks, and source/function names cannot safely assign all surrounding dispatch/copying costs.

## 2. PEC attribution methodology

Retain the frozen protocol definition in `docs/research/scope-phase3/experimental-protocol.md`: **gross policy core plus exclusively policy-support work**, reported in separate columns. For trace steps i and semantic boundary b:

`G_b = sum_i [reviewed_owner(i) = b] * exclusive_cost(i)`

`PEC_gas = G_policy_predicate + G_policy_support`, only after complete independent ownership/coverage certification.

`PEC_ETH = PEC_gas * actual_receipt.effectiveGasPrice / 10^18` is a gross cost allocation, not a separately billed fee. `receipt.gasUsed * effectiveGasPrice` is the actual transaction fee. Never substitute Foundry function gas, estimates, deployment gas, D−A gas or a source-hit ratio for PEC.

Accounting checks:

1. Bind chain/hardfork, transaction hash, receipt, signed calldata/type/access list, gas price and complete raw trace. Bind all frames to execution address, storage address, parent/call site, selector/input and exact deployed runtime hash at the transaction's block. Receipts and runtime templates alone do not prove execution coverage.
2. Bind standard-JSON compiler input/output and compiler build/binary, dependency/source hashes, optimizer/IR/EVM/metadata settings and artifact bytecode/source maps. Decode PC offsets across PUSH immediates correctly. Match compiler source IDs, UTF-8 byte ranges, AST and function-debug identity. Library linking needs explicit resolution and is currently refused.
3. Mask only compiler-declared immutable bytes **inside PUSH data**, never instruction bytes or arbitrary mismatches. Keep exact deployed runtime Keccak hashes as a separate identity check. A matching masked template is not a deployment certificate.
4. For a non-call step, use pre-step gas minus next same-frame gas and check recorded opcode cost and control flow. For a nested call, parent exclusive cost is `parent gas before call − parent gas at resume − child gross gas`. Count every child's exclusive costs once. Validate all frame ownership, depths, PC/opcode identity, terminal/outcome, executed JUMP target and ordinary fallthrough. Opaque calls without child steps remain unassigned; do not charge precompile or unknown callee work to policy merely because the call site is in a validator.
5. Require `sum(boundaries including unassigned) = gross_execution` and `intrinsic + gross_execution − applied_refund = receipt.gasUsed`. The initial supported envelope is Cancun type-2, empty access list; intrinsic gas is independently recomputed from exact calldata bytes. Enforce the 1/5 refund cap. Exceptional/OOG, creation/delegate/callcode frame semantics and unresolved linking require additional supported accounting or explicit rejection.

### Boundary ledger

| Boundary | Inclusion rule | Exclusion/ambiguity rule |
|---|---|---|
| Authorization | Signature recovery, commitments/domain/agent/version/time/replay checks and nonce bookkeeping | Shape validation inside `_authenticate` is policy, not automatically authorization; mixed generated code stays shared. |
| Policy predicate/core | Exactly reviewed executed shape/call/stateful/outcome conditions and decision/control opcodes owned solely by those stages | No whole-function proximity rule for shared helpers; optimizer-generated or fused code needs a validated ownership proof. |
| Policy support | Reads, decoding/copying, policy-only dispatch and helper work proved to serve those evaluations exclusively | Shared reads, memory expansion and general ABI overhead stay shared/unassigned without an approved method. |
| Execution | Workload token/target effects and bounded target call work, distinct from policy readbacks | Do not include all child gas just because a parent is policy-owned. |
| Rollback | Explicit REVERT/returndata/error propagation handling, identified by executed context | Gas already spent in reverted policy/workload operations remains in its original category. There is no invented lump-sum EVM “undo cost.” |
| Evidence | Outer hashing/encoding, violation record persistence and events | Excluded from PEC; same instruction serving evidence and quarantine is shared pending review. |
| Quarantine | Strike/threshold/quarantine-state work with reviewed dynamic ownership | Excluded from PEC; no arbitrary split of shared SLOAD/SSTORE/hash/event cost. |
| Shared | Proven mixed-use compiler/runtime work | Explicit remainder, never apportioned by source length or a chosen percentage. |
| Unassigned | Unknown PC/source/callee/ownership or opaque call | A potentially policy-owned remainder blocks complete PEC certification. |

Memory expansion, EIP-150 forwarding, cold/warm account/slot access, reverted SSTORE effects and refunds depend on execution order and context. Charge observed exclusive gas at the actual instruction; this is not a counterfactual standalone or marginal policy cost. Preserve slot/warmth/refund context for independent replay. Successful stateful budget updates in `_recordSuccessfulPolicy`, shared pre/post balance reads and generic ABI/hash/error helpers need specific ownership decisions; do not silently classify them. If a validated split is unavailable, keep the primary metric N/A. Refunds remain transaction-level and are never allocated proportionally to policy.

The new validator returns explicit boundary totals and unassigned/shared remainders. `partialPolicyOpcodeGas` is core only; support is the separate `gas.boundaries.policy_support` column. Complete PEC and allocated primary ETH are always null in this preparation API, even on fully labeled synthetic fixtures.

## 3. NE counting methodology

The accepted protocol already defines the unit as a **semantic policy-stage evaluation start**, not a whole transaction, a whole decision, every function entry or a predicate comparison. This preparation preserves that definition:

`NE(W) = sum_(t in specified observed workload W) sum_(s in independently certified inventory) dynamic_starts(t,s)`.

D inventory: `validateShape`, `validateCalls`, `_validateStatefulPolicy`, `_validateOutcomes`, and applicable `validateOutcome`. Starting a stage counts once even if it rejects. A helper call, wrapper dispatch or loop iteration does not create a new stage evaluation. An inlined or optimized-away stage is not assumed zero: it requires independent semantic-entry mapping, with uncertainty retained if mapping cannot be established. Report per-stage started/completed/rejected/incomplete status; the new validator checks starts only, so completion/exit certificates remain a blocker.

Important ordering: D calls `validateShape` before recovering the final owner signature. An unregistered-agent rejection before shape may have zero policy-stage starts; an invalid signature after shape can still have one. Authentication failure must not automatically mean NE=0. Batch assets/calls may multiply predicate invocations while stage starts remain once per invocation. `validateOutcome` is conditional for YieldRebalance/NftPurchase; a Transfer's absence at that specific stage is not an unknown zero for all policy work.

A has no policy evaluator: PEC/NE are N/A, not invented zeros from its authentication checks. Proposed B/C local guard inventories (`spendBound`, and `pathShape` plus `spendBound`) describe narrower capabilities and require independent methodological review. They are not automatically interchangeable with D's stages or a paper-wide cross-baseline NE.

Maintain separate outputs:

- Logical semantic-stage starts and workload identity/policy ID, with whole-workload NE still null.
- External validator entries by actual frame/selector and internal compiler-retained helper invocations by verified executed jump destination.
- Exactly mapped atomic comparison checks, loop-control comparisons and unresolved/inlined/short-circuit sites. A JUMPI, ISZERO, source-line hit or arbitrary comparison is not automatically a logical predicate check.

The new marker validator binds entries to compiler debug IDs and source AST; predicate sites require exact BinaryOperation bool AST identity/source span and supported comparison opcode. It compares actual dynamic events against a preregistered independent start oracle and rejects missing, duplicate or unexpected starts. The oracle and completeness flags are input assertions, not independent proof: passing them never yields certification. An independent review must prove all possible policy entry routes, stage inventory applicability and trace completeness. Currently one transaction is accepted per envelope; workload aggregation requires complete enrollment/failed/incomplete records and independently certified per-transaction counts. N/A cases stay out of applicable denominators; missing required evidence is an incomplete observation, not zero.

## 4. Certification coverage matrix

Statuses refer to actual evidence, not synthetic fixture success. Machine-readable detail: `certification-matrix.json`.

| Baseline | Actual measured evidence retained | Certifiable/verifiable subset | PEC | NE |
|---|---|---|---|---|
| A — SignatureOnlyAccount | Historical receipts/state; accepted A/D pilot receipts | Compiler layout/runtime identity and authentication diagnostics | **N/A:** no policy evaluator | **N/A:** no policy-stage inventory |
| B — SpendLimitGuardAccount | Prior receipt/conformance evidence; no new run | Compiler/source-map identity; candidate spend-bound mapping requires review | **N/A:** no certified guard/support map | **N/A:** narrower stage inventory and entry coverage unreviewed |
| C — PathAndSpendGuardAccount | Prior receipt/conformance evidence; no new run | Compiler/source-map identity; candidate path/spend guard mapping requires review | **N/A:** inline/mixed code not attributed completely | **N/A:** path/spend stage boundaries unreviewed |
| D — V2 + validator | Historical partial source/frame gas and entry/comparison counts; four pilot receipts | Exact deployed layout and separately named partial quantities | **Partial; complete N/A** | **Partial external/helper/comparison observations; complete N/A** |

“Certifiable/verifiable subset” does not mean a primary metric is already certified. No row has complete PEC or whole-program NE certification. No new B/C result is inferred from an A/D record. The synthetic validator handles B/C only when an explicit narrower inventory is declared; its test result says nothing about actual B/C compiler entries.

## 5. Implemented validation and limitations

49 targeted tests cover hand-computed nested gas (18 gross = 8 core + 10 support), separate start/external/helper/predicate counts, internal JUMP evidence, transaction-level refunds, shared/unassigned gas, raw-byte hashes and safe immutable masking. Negative cases cover wrong compiler settings/maps/source ranges/runtime/PC/opcodes, missing/overlapping frames and stacks, wrong target/storage identities, missing trace steps, outcome/receipt/calldata/refund mismatch, missing/duplicated starts, missing debug/AST, unsupported stage/unit/baseline, incorrect selector, compound predicates and unsupported fork/access list.

The full regression/check results are in `validation-results.json` and logs. Existing Foundry timestamp lint/read-only signature-cache and Node module-type warnings remain nonfatal; no dependency/configuration changes were made.

The new analyzer is a fail-closed preparation tool, not an EVM reimplementation or independent compiler certificate. It verifies provided artifacts and recorded execution relationships but cannot prove an adversarial trace came from a node solely from JSON, infer all optimizer/inlining behavior, classify all shared instructions or certify unobserved paths. It deliberately refuses unsupported semantics. Existing raw pilot evidence has no trace, so no new primary values can be assigned to it.

## 6. Smallest controlled calibration proposal — NOT EXECUTED

`calibration-proposal.json` contains exact c0/D inputs, serialized type-2 transaction/signature, predicted hash, policy/manifest/calls, deployment transactions, runtime hashes, frozen fee settings, chain/header/environment specification and prior pre/post reference snapshots. Status is `PROPOSED_NOT_APPROVED_NOT_EXECUTABLE`; it is not an activation freeze or an approval receipt.

Proposed scope: **one D-only legitimate c0 transaction**, on one fresh owned loopback-only Anvil chain, 18 required deterministic setup transactions excluded, no fork/real funds/retries. Reuse the accepted D c0 selected transaction bytes and frozen fees (both caps 2 gwei), actor/owner/recipient, policy, nonce 0, runtime and fixture. Transfer 1,000,000 mock raw units from 1,000,000,000,000 to the zero-balance recipient. Snapshots in the proposal are reference evidence: compare the declared protected/economic projection and applicable configuration, not identical full state roots or historical block hashes.

Source-derived hypothesis, **not a measurement**: Transfer begins `validateShape`, `validateCalls`, `_validateStatefulPolicy`, `_validateOutcomes` once each and does not enter `validateOutcome`. The expected total 4 must be verified against compiler-backed dynamic boundaries, not hard-coded as a result. Internal helper/predicate counts have no guessed expected totals.

Execution prerequisites and acceptance:

1. Review/freeze the exact policy-core/support and non-policy PC ownership plus inlined semantic-stage starts for this build. Identify all unresolved sites before approval. Obtain an independent mapping/entry/trace review; current standard functionDebugData is insufficient. Request additional compiler debug/IR output only with byte-identical runtime/source-map verification; no compiler/dependency upgrade.
2. Implement and offline-test a separately approved one-transaction calibration collection gate and bundle exporter. Existing pilot/conformance grants cannot authorize it. **There is no enabled calibration collector command today.** The current tool is offline only.
3. Under separate execution approval, verify owned 127.0.0.1 listener, no fork, chain ID, actors, exact runtime hashes, frozen transaction fields, initial protected state and snapshot. Submit once; retain failed/submitted-incomplete evidence and stop rather than retry.
4. Capture receipt, actual signed bytes/fees, complete structLogs (stack and required memory/storage context enabled), frame input/selector/address/storage context, pre/post protected state and reset. Use `debug_traceTransaction` after the receipt and outside any latency observation. Raw trace options are recorded in the proposal; verify node support and no truncation. This is diagnostic calibration, not a new paired EL measurement.
5. Verify full depth/PC/control-flow/frame ownership, independent raw-trace scanner/call-frame agreement and compiler/runtime identity. Reconcile each cost once to gross execution and receipt including intrinsic/refund. All policy-owned work must be resolved for complete PEC; otherwise return partial/N/A with exact remainders. Cross-check NE starts against the independent source/control-flow oracle; compare statuses and no helper/entry double-counting. Unknown stage coverage blocks complete NE.
6. Verify the expected transfer, unchanged other balances/allowances and configuration, correct agent and replay nonce changes, no spurious violation/strike/quarantine effects, and exact applicable snapshot reset. Retain setup separately. Receipt gas should be compared with the prior 139,080 diagnostic/pilot reference; investigate differences without overwriting either observation.

This one positive path is the smallest initial calibration, **not** certification of the whole implementation or workload. Separate future calibration proposals are required for short-circuit authorization/precondition failures, authenticated postcondition rollback and refunds, retained evidence/quarantine threshold, other modules, B/C mappings and batching. No extra transaction is included in this proposal.

Offline commands available now (already exercised on the synthetic bundle):

```bash
. ../toolchain/env.sh
node --experimental-test-isolation=none --test web/scripts/scope-pec-ne-offline.test.mjs
node web/scripts/scope-pec-ne-offline.mjs \
  --input docs/research/scope-pec-ne-preparation-20261028/v3-synthetic-calibration-bundle.json \
  --output /tmp/pec-ne-validation-NEW-UNUSED.json
```

The CLI writes with exclusive creation and refuses an existing destination. It never launches Anvil or calls RPC. The exact future live command must be reviewed with the new calibration runner/freeze; no hypothetical executable is presented as implemented.

## 7. Remaining blockers and stop boundary

Priority order: (1) independent D PC ownership and semantic stage-entry/exit review, including shared/readback/generated/optimized code; (2) independent trace provenance and full-capture verifier, raw-frame oracle and approved one-transaction calibration exporter/gate; (3) separate approval and the one-path calibration; (4) separately scoped negative/module/B/C coverage and certification of a fully specified workload. No primary total may be promoted merely because an expected count or completeness boolean matches.

Authoritative final audit outputs use the `v3-` prefix. Earlier unprefixed/v2 synthetic outputs are retained development drafts and do not define the accepted NE unit or raw-file hash method; they are not research measurements. Existing Phase 3 protocol files and historical evidence remain unchanged. `preservation.json` and `evidence-manifest.json` record final byte preservation and new output hashes.

Stop after offline validation. No calibration measurement, SCOPE optimization, push, merge or additional research execution is authorized or performed by this report.
