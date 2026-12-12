# Research branch publication inventory

Branch: `research/intentlock-tou-ober`
Base: `2eca2e6208c05d63bab760fad7bee5e59e891f77`

Planned committed files: **141**. This list names every file in the three grouped research commits, including this inventory.

## Included paths

```text
contracts/research/AdaptedTOUBatchRuntimeGuard.sol
contracts/research/AdaptedTOURuntimeGuard.sol
contracts/research/ContractGuardComparativeAccount.sol
contracts/research/ContractGuardControlFlowAccount.sol
contracts/research/InstrumentedPathERC20.sol
contracts/research/InstrumentedPathERC4626Vault.sol
contracts/research/InstrumentedUniswapV3Router.sol
contracts/research/MatchedTOUFixture.sol
contracts/research/Phase3InstrumentedPathERC20.sol
contracts/research/Phase4ReceiptToken.sol
contracts/research/Phase4TrainingControlFlowAccount.sol
contracts/snapshots/ContractGuardComparative.json
contracts/snapshots/ContractGuardPhase2.json
contracts/snapshots/ContractGuardPhase3.json
contracts/snapshots/ContractGuardPhase4.json
contracts/test/research/AdaptedTOUOBERWorkload.t.sol
contracts/test/research/AdaptedTOUvsOBER.t.sol
contracts/test/research/ConfirmatoryIntentLockEvaluation.t.sol
contracts/test/research/ContractGuardComparative.t.sol
contracts/test/research/ContractGuardPhase2.t.sol
contracts/test/research/ContractGuardPhase3.t.sol
contracts/test/research/ContractGuardPhase4.t.sol
contracts/test/research/MatchedTOUOBERConfirmatory.t.sol
contracts/test/research/OBEROutcomeAblation.t.sol
reports/adapted-tou-ober-ebr.svg
reports/adapted-tou-ober-foundry.json
reports/adapted-tou-ober-fpr.svg
reports/adapted-tou-ober-observations.csv
reports/adapted-tou-ober-protocol.json
reports/adapted-tou-ober-results.json
reports/adapted-tou-ober-trace.txt
reports/adapted-tou-ober-validation.md
reports/adapted-tou-ober-workload-foundry.json
reports/adapted-tou-ober-workload-observations.csv
reports/adapted-tou-ober-workload-results.json
reports/adapted-tou-ober-workload-trace.txt
reports/adapted-tou-ober-workload-validation.md
reports/confirmatory-intentlock/audit-manifest.json
reports/confirmatory-intentlock/audited-observations.csv
reports/confirmatory-intentlock/audited-results.json
reports/confirmatory-intentlock/collector-rejection.txt
reports/confirmatory-intentlock/final-validation-report.md
reports/confirmatory-intentlock/frozen-protocol.json
reports/confirmatory-intentlock/frozen-protocol.sha256
reports/confirmatory-intentlock/raw-trace.txt
reports/contractguard-phase1/raw-forge.json
reports/contractguard-phase1/results.csv
reports/contractguard-phase1/results.json
reports/contractguard-phase2/raw-forge.json
reports/contractguard-phase2/results.csv
reports/contractguard-phase2/results.json
reports/contractguard-phase3/PROTOCOL.md
reports/contractguard-phase3/raw-forge.json
reports/contractguard-phase3/results-arms.csv
reports/contractguard-phase3/results-metrics.svg
reports/contractguard-phase3/results-validation.md
reports/contractguard-phase3/results.csv
reports/contractguard-phase3/results.json
reports/contractguard-phase4/PROTOCOL.md
reports/contractguard-phase4/anvil-gas.json
reports/contractguard-phase4/artifact-manifest.json
reports/contractguard-phase4/metrics.csv
reports/contractguard-phase4/metrics.svg
reports/contractguard-phase4/observations.csv
reports/contractguard-phase4/observations.json
reports/contractguard-phase4/raw-forge.json
reports/contractguard-phase4/receipt-gas.csv
reports/contractguard-phase4/run-manifest.json
reports/contractguard-phase4/run-manifest.sha256
reports/contractguard-phase4/validation-report.md
reports/contractguard-phase4/workload.json
reports/contractguard-reimplementation/FEASIBILITY-AND-VALIDATION.md
reports/contractguard-reimplementation/SHA256SUMS
reports/contractguard-reimplementation/anvil-traces/benign-observation.json
reports/contractguard-reimplementation/anvil-traces/benign-receipt.json
reports/contractguard-reimplementation/anvil-traces/benign-training-structlogs.json
reports/contractguard-reimplementation/anvil-traces/deployment-receipt.json
reports/contractguard-reimplementation/anvil-traces/frozen-profile.json
reports/contractguard-reimplementation/anvil-traces/heldout-branch-structlogs.json
reports/contractguard-reimplementation/anvil-traces/heldout-observation.json
reports/contractguard-reimplementation/anvil-traces/heldout-receipt.json
reports/contractguard-reimplementation/foundry-regression-summary.txt
reports/contractguard-reimplementation/original-inventory.json
reports/manuscript-evidence-2026-12-12/README.md
reports/manuscript-evidence-2026-12-12/branch-publication-inventory.md
reports/manuscript-evidence-2026-12-12/evidence-manifest.json
reports/manuscript-evidence-2026-12-12/figures/architecture.svg
reports/manuscript-evidence-2026-12-12/figures/confirmatory-ober.svg
reports/manuscript-evidence-2026-12-12/figures/matched-comparison.svg
reports/manuscript-evidence-2026-12-12/figures/ober-ablation.svg
reports/manuscript-evidence-2026-12-12/make_figures.py
reports/manuscript-evidence-2026-12-12/manuscript.md
reports/manuscript-evidence-2026-12-12/verify_package.py
reports/matched-tou-ober-confirmatory/artifact-manifest.json
reports/matched-tou-ober-confirmatory/comparison.svg
reports/matched-tou-ober-confirmatory/failed-compile-preflight.txt
reports/matched-tou-ober-confirmatory/full-regression-passed.txt
reports/matched-tou-ober-confirmatory/observations.csv
reports/matched-tou-ober-confirmatory/per-case-results.csv
reports/matched-tou-ober-confirmatory/protocol-v1-failed-preflight.json
reports/matched-tou-ober-confirmatory/protocol-v1-failed-preflight.sha256
reports/matched-tou-ober-confirmatory/protocol.json
reports/matched-tou-ober-confirmatory/protocol.sha256
reports/matched-tou-ober-confirmatory/raw-trace.txt
reports/matched-tou-ober-confirmatory/results.json
reports/matched-tou-ober-confirmatory/tou-semantics-audit.md
reports/matched-tou-ober-confirmatory/validation-report.md
reports/ober-outcome-ablation/artifact-manifest.json
reports/ober-outcome-ablation/full-regression.txt
reports/ober-outcome-ablation/observations.csv
reports/ober-outcome-ablation/raw-trace.txt
reports/ober-outcome-ablation/results.json
reports/ober-outcome-ablation/validation-report.md
reports/trace2inv-final-confirmatory/benchmark-subject-inventory.csv
reports/trace2inv-final-confirmatory/final-validation-report.md
reports/trace2inv-final-confirmatory/historical-incident-screen.csv
reports/trace2inv-final-confirmatory/official-benchmark-manifest.json
reports/trace2inv-final-confirmatory/osf-ready-preregistration.json
reports/trace2inv-final-confirmatory/source-manifest.json
scripts/audit_confirmatory_intentlock_results.py
scripts/collect_adapted_tou_ober.py
scripts/collect_adapted_tou_ober_workload.py
scripts/collect_confirmatory_intentlock.py
scripts/collect_matched_tou_ober.py
scripts/collect_ober_outcome_ablation.py
scripts/contractguard/PHASE2.md
scripts/contractguard/README.md
scripts/contractguard/audit_original_artifacts.py
scripts/contractguard/collect_phase1.py
scripts/contractguard/collect_phase2.py
scripts/contractguard/collect_phase3.py
scripts/contractguard/collect_phase4.py
scripts/contractguard/evaluate_trace.py
scripts/contractguard/freeze_phase4.py
scripts/contractguard/freeze_trace_profile.py
scripts/contractguard/paper_reimplementation.py
scripts/contractguard/run_phase4_anvil_gas.py
scripts/contractguard/test_paper_reimplementation.py
scripts/freeze_adapted_tou_ober_protocol.py
scripts/freeze_confirmatory_intentlock_protocol.py
sdk/tools/phase4_anvil_gas.mjs
```

## Deliberate exclusions

- `reports/contractguard-phase4/anvil-gas-dev.json`: development gas draft; final `anvil-gas.json` and receipt CSV are included.
- `reports/matched-tou-ober-confirmatory/full-regression-incomplete.txt`: incomplete compilation log; the passed full regression log is included.
- Ignored `contracts/out/`, `contracts/cache/`, `web/.next/`, `node_modules/`, Python caches, coverage, and local environment/credential files: generated or local-only, not staged.

## Pre-publication checks

- No tracked changes were present at branch creation; all included research files were previously untracked.
- Frozen-manifest and original-source assertions: 155 checks across 131 distinct paths, zero mismatches.
- Research manuscript package verifier: 27 preserved evidence, 10 source, and package file hashes matched before staging.
- Secret-pattern scan of all 142 untracked files found no PEM private keys, GitHub tokens, AWS keys, password assignments, credential-bearing URLs, or email addresses. The included receipt-gas helper uses the standard public Anvil development key on an ephemeral local chain; Solidity tests use deterministic fixture keys. These keys must never fund real assets.
- Full repository formatting check has known differences in preserved sources and frozen CSV line endings; bytes were retained to preserve hashes.

The manifest in this package checks the selected frozen evidence and source bytes. Git commit trees provide exact publication identity for all listed files.
