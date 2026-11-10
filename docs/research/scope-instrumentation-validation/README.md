# Instrumentation completion validation

**Result: PO collector and security validation completed; compiler-backed attribution/counting improved, but complete primary PEC and whole-program predicate counts are not certified.** No new smoke/full-benchmark run was executed. This report replays the preserved smoke and adds a focused local Foundry threshold test.

## Supported instrumentation coverage

| V2 saved cell | Attributed policy-only gas, partial | Separate readback-support gas | Unattributed gross gas | External validator entries | Internal bool-helper invocations | Identified guard/return comparisons | Loop-control comparisons |
|---|---:|---:|---:|---:|---:|---:|---:|
| PILOT-01 | 8165 | 1074 | 88657 | 2 | 1 | 21 | 7 |
| PILOT-03 | 6975 | 0 | 171146 | 2 | 1 | 14 | 4 |
| PILOT-05 | 10741 | 2148 | 292230 | 2 | 2 | 15 | 13 |

These are separately named units and must not be added or substituted for a complete NE/predicate total. Helper counts are actual entries into compiler-retained bool-returning functions, checked against JUMP targets and independently rescanned against the old audited frame boundaries. Atomic comparisons require an exact unique bool AST/source-map match and a corresponding EQ/LT/GT/SLT/SGT opcode; JUMPI/ISZERO/source-line hits are not counted as atomic comparisons. Loop controls are explicitly separate.
PEC uses exclusive opcode costs: external validator frame gas plus uniquely source-owned internal policy instructions. Token/oracle readback child gas is separately reported as support. Source-identifiable non-policy gas and unknown gas remain separate. Each opcode is charged once and category sums equal the independent root gas delta; receipt gas reconciles after intrinsic/calldata cost and capped refunds. Transaction receipt gas remains a different metric. The JSON includes gross policy allocation in wei/ETH at the actual recorded effectiveGasPrice; this is not a separately billed fee.

## Compiler and ambiguity limits

A read-only diagnostic compilation requested functionDebugData using the existing pinned sources, optimizer, EVM and compiler. Both resulting runtime bytecodes match the existing artifacts byte-for-byte. Saved V2 runtime matches the compiler artifact after masking only declared immutables. Source-map AST IDs, ranges and exact predicate opcodes are retained in attribution-certified-scope.json.
Compiler-retained bool helpers are measurable (transfer cases: one _hasAsset specialization; swap: _hasToken and _hasAsset). Inlined stage functions have no physical callable entry. Many compiler-generated/shared helper instructions lack unique source ownership, and some logical predicates have no recoverable exact site. Complete primary PEC and whole-program logical predicate counts therefore remain N/A, not zero. This phase has not manufactured completion by assigning unknown code to a nearby source region or by altering production bytecode. A/B/C do not yet have corresponding compiler-backed policy maps; their totals also remain N/A.

## PO source fix and regressions

scope-phase2-run.mjs now calls extractTransactionPredicates. It decodes the submitted executeIntent calldata when ABI data is available; otherwise it recognizes executedCalls/calls/signedCalls, preferring actual executed calls. Calls and policy must match the manifest hashes. Simple, advanced, actual recorded swap, and mutated-call regression cases pass. No old raw collector record was rewritten.
Three distinct explicit six-atom predicate sets have hand-checked Jaccard results: A/B=5/7, B/C=5/7, A/C=4/8; mean=9/14. These are synthetic unit tests, not new experiments or an improvement claim. The saved smoke still has only one eligible same-module policy pair. See po-regression.json and the source tests.

## Security validation

All 12 saved smoke security observations and 12 exact reset comparisons were revalidated read-only. This includes eight legitimate transfers, four policy rejections with retained event-matching records, and two observations of the one postcondition-rollback case. Pre-call overspend rejection is not counted as exercised rollback. The old smoke/frozen pilot were not retried or edited.
New test: contracts/test/research/ScopeInstrumentationValidation.t.sol::testScopeThresholdCrossingDeniesExecutionAndRetainsEvidence. It uses original signed-call fixture helpers, never the auto-resetting _assertViolation helper. Three distinct authenticated violations produce strikes 1, 2 and 3; quarantine is false, false, true. Every rejection consumes its signed nonce and leaves protected funds unchanged. A fresh properly signed legitimate transfer then reverts specifically with AgentQuarantinedError, leaves its nonce unused and preserves funds, quarantine, three strikes, and every prior violation record. Historical record strike/quarantine fields are checked individually.
The threshold test runs in Foundry test isolation. Its printed test-function gas is not added to PEC or receipt measurements. No authorization, rollback, threshold or quarantine implementation changed.

## Checks and preservation

391 Forge tests, 23 Node analyzer tests and 11 Python analyzer tests passed. Solidity formatting/build, SDK tests, frontend lint, typecheck and build also passed. Forge totals include inherited tests and are not research scenario counts. Exact commands/exits are in checks.json.
All 333 original tracked regular-file hashes and all archived raw smoke hashes are unchanged. Dependencies retain their pins. No algorithm change, full-scale benchmark, push or merge occurred. Nonfatal existing Node module-type and Foundry read-only signature-cache warnings do not alter test outcomes.

## Files

- attribution-certified-scope.json: per-trial categories, partial gas/ETH allocation, internal helper and per-definition comparison counts, source mappings and remaining N/A fields.
- compiler-diagnostic-standard-input.json / compiler-diagnostic-standard-output.json: reproducible read-only debug-data compilation. Earlier diagnostic wrapper error files are retained separately; the successful standard input strips Foundry transport-only keys without changing compilation settings.
- security-revalidation.json: read-only revalidation of the existing smoke outcomes/reset evidence.
- independent-counter-check.json: independently derived retained-helper entry counts.
- po-regression.json: nontrivial explicit-set Jaccard oracle.
- checks.json / summary.json and *.log: commands and results.

Stopped after validation for review. Completing the remaining primary fields requires a defensible mapping for optimizer-generated/inlined policy work; widening benchmark scale would not fix that attribution gap.
