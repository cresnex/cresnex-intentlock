# SCOPE V1.1 journal evidence and manuscript package

Prepared on `research/scope`; delivery QA31October2026. **Complete human-review draft; not ready for journal submission.** No V1.2, production-contract change, push or merge.

## Read first

- `MANUSCRIPT.md` — complete journal-neutral draft with actual measurements and verified bibliography.
- `output/pdf/scope-v1_1-journal-draft.pdf` — compiled14-page review copy, visually checked.
- `RESULTS-TABLES.md` — exact exploratory and six-pair validation gas/latency results.
- `DEVELOPMENT-COMPARISON.md` — every historical V2/V1/V1.1 development gas case, including V1 regressions and unchanged cases.
- `ALGORITHM-SPECIFICATIONS.md` — four source-derived definitions; SIVA/OBER/EBAQ naming is newly assigned, not novelty evidence.
- `SECURITY-VALIDATION.md` — live dispositions, failure interpretation and remaining security gates.
- `METRIC-COVERAGE.md` — seven metrics and applicable denominators.
- `references/` — verified16-source set, BibTeX, related-work matrix and primary-source retrieval records.
- `REPRODUCIBILITY.md` — exact identities, offline rebuilding and check commands.
- `REVIEWER-RISKS.md` and `READINESS-CHECKLIST.md` — missing evidence, experimental priorities and submission blockers.
- `qa/` — arithmetic, provenance, preservation, PDF and regression checks; failed/interrupted runs remain explicit.

## Observed results

| Context | Original V2 receipt gas | SCOPE V1.1 receipt gas | Reduction |
|---|---:|---:|---:|
| Legitimate Swap, k2 early | 222366 | 221195 | 1171 / 0.5266% |
| Legitimate Swap, k8 late | 300276 | 292883 | 7393 / 2.4621% |
| Missing-input structural rejection | 80878 | 77806 | 3072 / 3.7983% |

The six validation pairs reproduced those three context values in both orders. Total processing latency worsened in four of six validation pairs. Repeated identical states are not independent workloads or evidence of statistical significance. The earlier incomplete222366-gas observation remains separate. The frozen Transfer primary endpoint is not replaced by exploratory Swap results.

## Live security batch stopped safely

The separately approved10-action/28-setup batch produced two validated bad-signature diagnostics, then stopped after the first V2 overspend submission at the trace-size guard. Three selected submissions and21 setup transactions occurred; seven actions were not executed. Receipt/pre/post data remain retained. The guard correctly rejected a17,608,877-byte combined trace against its16,000,000-byte limit. Cleanup and shutdown passed. No retry or additional actions ran.

The partial overspend receipt used434188gas, a diagnostic observation only. It is not a passed containment result or a completed research measurement. The consumed approval cannot be reused. Matched live rollback/evidence/strike/quarantine validation remains incomplete; correction, successor freeze and new authorization are required.

Complete PEC, whole-program NE and precise mining latency remain N/A. Current narrow LCR/replay/authentication counts have separate cohort denominators; no population ARR/RC is claimed. The claimed75-paper corpus,30-paper shortlist and base paper were not located and are not fabricated.

## Integrity

`data/source-bindings.json` links derived observations to accepted originals. `data/live-evidence-index.json` binds the new stopped run. `data/numerical-claim-ledger.json` maps arithmetic and narrative number groups to evidence/settings. `PACKAGE-SEAL.json` identifies the delivered package; its verifier also checks bound source/evidence hashes. All3143 pre-existing preservation hashes and Git refs are checked independently.

New artifacts are under this directory and the new diagnostic evidence directories. Accepted V2/V1/V1.1 sources, historical evidence and branch refs remain unchanged. No public artifact publication is implied.
