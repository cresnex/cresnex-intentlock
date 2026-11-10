# Phase 2 six-trial smoke-validation results

Completed on research/scope. Six profiling transactions and six separate latency transactions; no warmups, no full benchmark. All raw observations are retained unchanged. No dependency upgrade, production security change, push, merge or publication claim.

## Per-cell observations

| Cell | Receipt gas (both modes) | Local EL (ms) | Known external validator gas, partial | Unassigned gross gas | Observed external policy entries | Complete NE / atomic predicate invocations |
|---|---:|---:|---:|---:|---:|---|
| PILOT-01/A | 86553 | 3.470106 | 0 | 65033 | 0 | N/A / N/A |
| PILOT-01/B | 86097 | 2.869133 | 0 | 65009 | 0 | N/A / N/A |
| PILOT-01/C | 87211 | 3.254512 | 0 | 65491 | 0 | N/A / N/A |
| PILOT-01/D | 138876 | 3.623628 | 6619 | 103257 | 2 | N/A / N/A |
| PILOT-03/D | 216507 | 2.405408 | 6855 | 180664 | 2 | N/A / N/A |
| PILOT-05/D | 359500 | 3.305775 | 8432 | 317344 | 2 | N/A / N/A |

Receipt gas is whole-transaction net gas, not policy-only PEC or Foundry test-function gas. Partial validator gas covers observed external validation frames only. It excludes unmapped internal policy functions, so complete PEC remains N/A. Zero external entries for A/B/C is not zero policy evaluations.
Exclusive per-frame accounting sums to independent root-frame gas delta. Known validator + policy support + unassigned gas equals gross execution gas; adding calldata/intrinsic gas and subtracting the observed, Cancun-capped refund equals receipt gas for all six profiling trials. Actual refund is 2,800 gas in every cell. Fee values from effectiveGasPrice are in per-trial.csv and the base aggregate report. Refunds are not silently assigned to policy-only work.

## Invocation counts and policy overlap

All three V2 profiling cells each have validateShape=1 and validateCalls=1. The counts were independently checked by a separate selector-dispatch scan over actual child-frame entries. The preflight counter test independently exercises one function entry versus two predicate-site visits. Source-map hits or arbitrary JUMPI executions are never substituted for predicate checks. Compiler artifacts lack certified internal entry and atomic-predicate maps; complete evaluation and predicate invocation counts remain unavailable.
Predicate sets were recovered from recorded executeIntent calldata, hash-bound with existing SDK helpers. Transfer/legitimate and transfer/overspend each have 12 identical explicit conditions: intersection=12, union=12, Jaccard=1.0. Exactly one eligible within-module pair exists; 14 other pairs are excluded. The swap has 14 declared conditions but no same-module partner. A/B/C expose no V2 policy set under this protocol. Mean eligible overlap=1.0, describing identical transfer policies in different signed contexts, not redundancy or a SCOPE improvement. Every literal atom is recorded in analysis/validated-smoke.json.

## Security and isolation

- All 12 transactions have checked scenario-specific security outcomes and successful receipts.
- All 12 reset comparisons passed for balances across A/B/C/D and recipients, protected allowances, signed nonce, D agent registration/strike/quarantine state, threshold, owner/agent outer nonce, agent ETH balance and latest block identity/time.
- Eight legitimate transfers completed with exact observed balance changes, no unintended allowance or containment change, and V2 success events where applicable.
- Four policy-rejection observations retained event-matching on-chain violation records before reset, consumed the signed nonce and added exactly one strike. State readbacks show protected balances/allowances unchanged. Evidence was removed only by the subsequent test-isolation reset, as expected.
- Two observations of the single swap postcondition case exercised rollback (one per mode). The profile trace associates the inner REVERT with _validateOutcomes at PC 3726 and ViolationCode.MinOutputNotMet; retained record code=2. Overspend is a pre-call rejection and is not counted as exercised rollback.
- Quarantine flag remained false at one strike versus threshold three; no threshold-crossing, replay or post-quarantine rejection scenario is included in this six-cell smoke. No claim about arbitrary unobserved assets or side effects follows.

## Environment and limitations

Foundry 1.7.1 at the pinned commit, solc 0.8.26 with optimizer=200/via-IR and Cancun, Node 22.22.2/npm 10.9.7, local Anvil chain 31337, deterministic fixture, timestamp and signed-submit-to-receipt monotonic timing boundary were retained. Exact tool versions/host loads/source hashes are in the raw attempt records. CPU: Intel i5-1240P; host kernel 6.19.10-300.fc44.x86_64.
Both modes recorded receipt pollingInterval=4,000 ms. Receipts were available on their initial checks, yielding the observed few-millisecond EL. No statistical comparison is justified by one repetition/no warmups, changing host load or different execution paths; this is local RPC timing, not consensus latency. Profile timing was intentionally not used as EL.

## Anomalies and retained records

The collector incorrectly marked the advanced swap as lacking a V2 policy because its builder returns signedCalls/executedCalls instead of calls. Raw observations are preserved. The supplemental offline report corrects extraction by decoding actual recorded calldata. No measurement was retried.
The prepared primary analyzer deliberately leaves PEC/NE unresolved without certified internal mappings. The supplemental audit reports only measured external-stage gas/counts, full unassigned gas and explicit limitations; it does not relabel partial metrics as complete.
The initial sandbox blocked the collector Git subprocess before the attempt ledger or any transaction. The approved commands then ran outside that sandbox. Node emits the existing typeless-package warning; no pinned package file was changed to suppress it.
All 333 original tracked regular files, including frozen pilot/corpus/security contracts, remain byte-identical. Archived raw copies match the /tmp captures by SHA-256. See raw-sha256.json.

## Files and reproducibility

- raw-profile/: original six profiling rows, full traces, receipts, security observations, reset journal and attempt/completion records.
- raw-latency/: original six latency rows and equivalent security/provenance/reset records.
- analysis/phase2-report.json: output of the exact third proposed command.
- analysis/validated-smoke.json: additional read-only frame/gas, invocation, corrected PO and security audit.
- per-trial.csv: gas categories, latency, invocation availability and fees.
- checks/: preflight analyzer tests and final checks (added after collection).

No further measurements, full-scale benchmark, algorithm changes, pushes or merges are authorized or performed.
