# Final validation report —31October2026

The manuscript and offline checks are complete. Scientific completeness is explicitly limited; this is not a journal-submission certificate.

| Check | Actual result |
|---|---|
| Full contract tests, one Forge worker | 553 PASS, one optional recorder SKIP |
| Node adapter/bridge/security/receipt regressions | 224 PASS across15 suites; zero failures |
| Python coordinator/analyzer tests | 78 PASS |
| Paper provenance/arithmetic/denominator/figure tests | 13 PASS |
| Format | PASS |
| Existing-build validation | PASS; compiler cache confirms no changed source; compilation skipped |
| Frontend lint/typecheck/build | PASS; one-worker production build |
| Preservation | All3143 pre-existing file hashes and Git refs unchanged |
| PDF | 14pages; all pages visually reviewed; text/geometry/citation checks PASS |
| Successful scoped process | 2.6GiB peak, zero swap,4GiB cap |

## Failed/interrupted build attempts retained

A clean116-file viaIR rebuild exceeded the4GiB process cap and was killed safely. It is not a pass. A copied-cache attempt invalidated artifacts because of changed output paths and was deliberately stopped. The subsequent successful run used the unchanged original project cache paths, with identical compiler/settings, and reran the actual tests. A clean rebuild within4GiB therefore remains an environment limitation. No dependency, memory cap or compiler upgrade was used to hide it. Initial interruption/permission-review timeout did not produce test credit.

Existing compiler lint warnings remain in the build log; no production security logic was changed to suppress them. No Anvil was launched by the offline check script.

## Research and diagnostic conclusions

The accepted exploratory study shows legitimate receipt-gas savings of0.5266% and2.4621%, separately from3.7983% structural-rejection savings. The six validation pairs reproduce those context-specific values; total processing latency worsens in four of six pairs. No independent-workload, significance or10% claim follows.

The newly approved security batch validated two bad-signature actions, then stopped on the first V2 containment action after submission. Seven actions did not execute. The recorded incomplete receipt gas is434188, a diagnostic value only. Its combined trace exceeds the frozen size guard, so live rollback/evidence/quarantine certification remains incomplete. Twenty-one setup transactions and three selected submissions occurred, with no retry and verified cleanup/shutdown. Existing replay diagnostics remain a separate successful cohort.

PEC, whole-program NE and precise mining latency remain N/A. ARR/LCR/RC are not generalized from tiny deterministic cohorts. Complete corpus75/shortlist30/base-paper comparison is unavailable. These limitations are visible in the abstract, results, conclusion and reviewer-risk matrix.

## Delivery assessment

Ready for author/mentor human review: **YES**. Ready for journal submission: **NO**. Next engineering prerequisite is an offline bounded trace-observation correction that retains complete required evidence, followed by a successor freeze and separate live approval. Further performance work should prioritize distinct workloads over simply running the remaining84 identical-context pairs.
