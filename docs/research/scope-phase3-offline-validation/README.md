# Phase 3 offline implementation validation

Completed on `research/scope`, with no new research benchmark measurements,
deployments, transactions, dependency upgrades, enforcement changes, pushes or
merges. See [usage and readiness](../scope-phase3/offline-harness-usage.md) and
[methodology amendment](../scope-phase3/methodology-amendment-v1.1.md).

## Evidence

| Check | Result |
| --- | --- |
| Python analyzer/harness suite | 59 passed, including 26 Phase 3 tests |
| Phase 3 Node ABI/signature tests | 5 passed |
| Existing Phase 2 Node tests | 23 passed |
| Existing Foundry suite | 391 passed, zero failures/skips |
| Solidity formatting/build | Passed; cached compilation |
| Frontend lint/typecheck/production build | Passed |
| Existing SDK test files | Passed, with direct test logs retained |
| Offline generated inputs | 3,600 controlled contexts plus 2,700 separate warmup definitions |
| Independently regenerated signatures/ABI packets | All 6,300 verified; zero submitted |
| Synthetic journal | 1,300 rows: 600 gas-mode and 700 latency-mode fixtures, including 300 warmup rows |
| Research measurements / RPC calls | 0 / 0 |
| Preservation | 333 original tracked files, 83 prior implementation files, eight raw smoke files unchanged |

The synthetic gas fixture deliberately sets a constant 20% reduction to test
arithmetic. Its 20% point and lower bound are **not observed performance**, are
not evidence about a SCOPE implementation, and never accept a scientific
endpoint. The synthetic 2 ms timing is similarly only a unit-test value.
`SYNTHETIC-statistical-procedure.json` records exact rational decisions and the
resampling-stream hash. Raw fixture readbacks/reset outcomes are retained in
`SYNTHETIC-rows.jsonl.gz`; hashes of original generated artifacts are retained in
`generated-artifact-hashes.json`. `attempt.json` records the exact validated source
and environment hashes. Saved Phase 2 V2 profiles/latencies are reused read-only,
never paired as V2/SCOPE results.

Tests reject mismatched pre-states/packets/post-states, failed resets, altered
target events/balances/allowances/nonces, missing/duplicate primary rows,
post-hoc inference configuration, incomplete rollback evidence, erased violation
records and unauthorized configuration changes. Security fixtures exercise the
third-strike quarantine transition, denial while quarantined and owner/non-owner
recovery gates. They certify collector behavior only. The separate unchanged
Foundry suite exercises the actual existing contracts.

Generated overlap reports use 200 policy instances and 19,900 pairs per cell.
Low/medium/high refer to within-policy constraint-group overlap 0/0.5/1.
The independently calculated inter-policy values differ; no equivalence is
assumed. Distinct explicit-set regression tests also check 1/3, zero and empty-set
N/A cases. Duplicate condition positions remain in signed calldata while
Jaccard uses set membership within the explicitly declared unit.

## Limitations and remaining work

Full policy-only PEC and whole-program logical-predicate NE remain N/A. Partial
policy gas, external validator entries, helper entries and comparisons are
separate diagnostic slots, N/A in synthetic rows; this phase does not improve
their independent certification. Synthetic profile generation is rejected rather
than inventing traces. The prior measured baseline remains unchanged.

No SCOPE candidate or real chain adapter is implemented. The full original
security corpus plus additional rollback/quarantine cohorts have declarations,
but still need executable builders, verified deployment/code hashes and complete
real-state evidence. The primary gas comparison tests one template with 200
distinct controlled contexts in 20 clusters; it does not imply 200 independent
programs. Bootstrap finite-sample coverage and statistical power are not proven.
Local EL would describe the declared submission-to-receipt boundary, not public
network consensus latency.

Existing Node module-type warnings and Foundry timestamp lint warnings persist.
Foundry also reports an inability to write its optional signature cache under
the read-only home directory; the build/test checks nevertheless pass. No system
configuration or package versions were changed to suppress these warnings.

Status: **ready for review of offline harness behavior; not ready for a measured
V2/SCOPE comparison**. Separate approval is required before candidate development,
new research measurement, push or merge.
