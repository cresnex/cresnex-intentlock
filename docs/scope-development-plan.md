# SCOPE audit and proposed development plan

Date: 2026-10-25. Status: proposal awaiting approval; no SCOPE implementation.
Repository: Nullxnex/cresnex-intentlock. Local branch: research/scope.
Base: paper-experiments-2026, 60fcd0a715fe4dd05bcf0771d69b5e99c775857f.

## Benchmark definition (corrected and approved)

The seven primary paper parameters are PEC (Policy Evaluation Cost, gas and ETH), NE (Number of Evaluations, count), PO (Policy Overlap, average pairwise Jaccard Index), EL (Execution Latency, milliseconds), ARR (Attack Rejection Rate, percent), LCR (Legitimate Completion Rate, percent), and RC (Rollback Correctness, percent). IVBR/FPR/FNR/EPR/QE/PALR are supplementary only. The user approved the read-only Phase 1 validator/report generator; SCOPE algorithm and production security changes remain unapproved.

## Existing security implementation

- contracts/src/CresnexIntentLockAccountV2.sol: EIP-712 call/policy commitments, caller/owner/account/chain/window/nonce binding, owner controls, pause and reentrancy protection. executeIntent authenticates before consuming the nonce; executeIsolated is onlySelf and validates calls/state, invokes bounded calls, then checks outcomes. The outer frame retains violation records, strikes and quarantine when the isolated policy frame rolls back. Ordinary target failure follows a separate ExecutionFailed path and must not be counted as authenticated policy evidence. Preserve these semantics.
- contracts/src/policies/Phase4PolicyValidator.sol: active validateShape, validateCalls and validateOutcome enforce module-specific call shapes and outcomes. Covers transfers, swaps, approvals, batches, DeFi deposit/withdrawal, yield rebalance, treasury/payroll/subscription payments, NFT purchases and administration. V2 also carries stateful/outcome enforcement. Commented legacy validator bodies in V2 must not be mistaken for active duplicate enforcement. Module enum membership alone is not test coverage.
- contracts/src/CresnexIntentLockAccountV3.sol: inherits V2 and requires a CRE verdict bound to account/chain/agent/nonce/callsHash/policyHash before inherited execution. Manifest/domain remain V2. contracts/src/cre/CREIntentRiskConsumer.sol validates reports, workflow provenance, freshness and one-time verdict consumption. V3/CRE tests exist, but the pilot fixture targets V2; V3 verdict-ingestion/gating cost is not measured by the pilot.
- Baselines A/B/C exist in contracts/src/baselines: signature-only, spend-limit, and path/spend guards. D is V2. E (SemanticGuardAccount) is explicitly missing. SCOPE must not silently be equated with E without an agreed model and fair interface/workload specification.
- Unit, fuzz, invariant and gas suites exist. Historical manifest records 378 passing Forge tests and overlapping fuzz/invariant reruns; these are historical results, not fresh validation or independent scenario counts. Coverage compilation failed, including the minimum-IR retry. Preserve original logs and settings; do not weaken enforcement or tests to clear coverage.

## Experiments and dataset generation

scripts/paper/generate_corpus.py deterministically produces and validates a frozen 1,000-scenario corpus: 200 legitimate, 800 adversarial across 33 mutation classes. Labels/applicability are preregistered definitions, not observations. Read-only validation passed during this audit; corpus hash is 6ccd0868e6528a2cf27edfdec0f416c9095c2fcc1a8e289aa5c965f4f15d959a.

| Workload family | Frozen definitions | Measured pilot coverage | Remaining gap |
|---|---|---|---|
| ERC-20 transfer | 228 | Legitimate, recipient substitution, overspend | Full variant execution |
| ERC-20 approval | 126 | Unauthorized spender | Full allowance variants |
| Token swap | 103 | Pilot builders and measured cases | Full router/slippage variants |
| Ordered batch | 117 | Pilot builders and measured cases | Full insertion/deletion/order variants |
| Replay/freshness | 217 | Replay case | Full timestamp/domain/auth variants |
| Outcome/post-state | 116 | Postcondition cases with trace provenance | Full outcomes and state-accounting matrix |
| Quarantine/containment | 93 | Post-quarantine rejection and prerequisites | Full threshold/recovery sequences |

web/scripts/paper-pilot.mjs orchestrates fixture/signing/scenario/builder/prerequisite/trace/observation/row/output checks. paper-transaction-builders.mjs and paper-advanced-transaction-builders.mjs build ten pilot concepts, not the full final corpus. paper-evidence.mjs and trace helpers establish stored records and independently located failure provenance. paper-observation.mjs classifies observations; row materialization retains observed outcomes rather than forcing expected results.

The committed pilot at paper-artifacts/runs/pilot-measured-bbff857 contains 40 rows for ten concepts across A-D: 27 measured applicable executions and 13 preregistered N/A rows, plus 27 journal entries. Every row is PILOT_ONLY. Two applicable rows are UNKNOWN_FAILURE guard rejections; retain their original reason codes and do not silently turn them into successful blocks. Six rows record durable evidence and six record rollback success; these counts alone are not EPR or containment rates.

The older root PAPER_DATA_MANIFEST.md and scripts/paper/README.md describe an earlier zero-execution stage. Their historical statements must not override the later pilot files. No full 1,000-scenario measured dataset or complete comparative statistical analysis was found. Preserve historical manifests; add new versioned provenance/status rather than replacing them.

## Primary metric coverage

The executable coverage matrix and observed baseline are in research/scope-phase1/metric-coverage.json and research/scope-phase1/baseline.md. PEC policy-only gas/ETH, internal NE counts and explicit PO condition sets are missing. Receipt transaction gas is supplementary cost evidence. EL is measured local submission-to-receipt time. ARR uses scenario-specific evidence and visible unresolved counts; LCR requires observed completion. RC is restricted to two traced postcondition-failure trials with state/evidence readback; pre-call rejection alone is not exercised rollback. Neither rate proves arbitrary side-effect containment.

## Gas, latency and reproducibility

contracts/test/GasBenchmarks*.t.sol, contracts/.gas-snapshot and paper-artifacts/raw/forge.snapshot are useful regression evidence. Test-function gas is not per-transaction receipt gas and must remain separate.

web/scripts/paper-measured-transaction-executor.mjs uses receipt.gasUsed and a monotonic process.hrtime.bigint interval from submitting an already signed raw transaction until receipt availability. Setup, signing, nonce/fee lookup and post-state reads are excluded. Pilot prerequisites and evm_snapshot/evm_revert isolate measured cases. This is local Anvil/RPC latency, not consensus or production confirmation latency. Missing: full-corpus execution, approved repetitions/warmups/order, standalone provenance with EVM/tool settings, intrinsic/calldata breakdown, paired path-matched overhead summaries and uncertainty analysis. V3/CRE needs a separate measurement stratum.

paper-output-writer.mjs enforces branch=paper-experiments-2026, HEAD matching origin/paper-experiments-2026, clean tree, 27 observations/40 rows, exclusive writes and atomic publication. The committed runs/.measured-pilot-attempt.json forbids retries. Do not delete/reset the sentinel, repoint its origin to evade checks, or run the old writer on research/scope. A future separately approved runner needs its own versioned manifest/output namespace and independent immutable lifecycle.

scripts/paper/reproduce.py, paper-evidence.py, export_audit.py and paper-source-inventory.py provide environment/correctness/source evidence, not a complete comparative benchmark. Toolchain lock pins Foundry 1.7.1, Node 22.22.2, npm 10.9.7, solc 0.8.26, submodule SHAs and lockfile hash. Current environment lacks forge/cast/anvil/node/npm and installed frontend dependencies, so format/build/tests/frontend lint/typecheck/build and JS pilot validation could not be rerun. No historical passing result is represented as current.

## Prioritized plan (Phase 1 approved; later implementation requires approval)

1. Confirm benchmark names and SCOPE inputs/outputs, threat model and success criteria. Freeze file hashes and corpus/pilot identity. Keep all original baseline files and results byte-identical.
2. First measurable implementation: add a standalone read-only frozen-pilot validator/report generator, proposed scripts/paper/analyze_scope_baseline.py. This is benchmark infrastructure only. Use a fresh output directory outside the frozen artifact tree; never deploy or submit transactions. Initial output reports structure, observed distributions, metric eligibility/unresolved counts, gas/latency descriptive summaries by baseline/path, source hashes and explicit missing/N/A statuses. No final-corpus claims or pooled pilot security-rate headline.
   Acceptance: validate exactly 40 rows, 27 applicable/13 N/A, ten concepts, 27 unique execution keys with matching journal observations, all 70 schema fields, null gas/latency/hash for N/A, actual provenance and scenario/applicability alignment. Preserve both UNKNOWN_FAILURE rows as unresolved. Validate journal/row source commit against the historical bbff857 commit (not current HEAD). Output deterministic results from the same bytes, reject an existing output directory, and prove no input hash changed. Use meaningful malformed/duplicate-key/N/A/provenance mismatch fixtures. Report zero denominator as N/A; do not infer unavailable eligibility from absent data.
3. Confirm primary metric operational definitions (PEC boundary, NE unit, PO canonical condition sets, ARR/RC eligibility). Approve a versioned analysis/classification protocol for A/B/C guard rejection, reliability controls and unresolved outcomes. Implement the seven primary estimators only once eligibility is explicit; report numerator, denominator, exclusions and unresolved. Keep IVBR/FPR/FNR/EPR/QE/PALR supplementary; PALR remains N/A. Preserve raw historical labels; derived reinterpretation must cite a separate protocol version.
4. Add an independent full-corpus execution adapter using the existing fixture/builders as references. Expand beyond the ten pilot concepts; prove applicability and prerequisites for all supported variants, paired reset equivalence and state/evidence accounting. Leave E missing unless a fair semantic baseline is separately specified and approved. Collect a new immutable run, excluding pilot rows from final denominators.
5. Produce path-matched gas and local latency summaries, paired effects and valid statistical analysis with template dependence documented. Generate tables/figures from one immutable dataset hash. Restore the pinned toolchain and rerun required correctness checks into a fresh output tree; retain and investigate the coverage compiler failure separately.
6. Specify SCOPE algorithm semantics and evaluate it in an off-chain prototype or shadow mode against the frozen baseline. Only after separate approval consider contract integration, security review, adversarial/fuzz/invariant regression and a new versioned comparison. No contract-security edits are authorized by this plan.

## Preservation and branch handling

research/scope was created locally at the exact migrated paper-experiments-2026 tip. No development branch has been pushed. destination is the new repository; origin remains a read-only-by-workflow historical source. Configure this branch's future push target as destination/research/scope, not its starting paper branch. main has two commits absent from this branch (421e609 and ccac5f7); review separately later, with no automatic merge.

Phase 1 adds the analyzer, tests and derived reports alongside this plan; no frozen file is changed. A SHA-256 snapshot of all existing tracked regular files is saved outside the repository at ../scope-baseline-hashes.json, including the contracts, corpus, measured rows, journal and no-retry sentinel. No existing source or artifact content was modified, and no new measurement was performed.
