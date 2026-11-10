# Proposed Phase 3 workload matrix

**Design only; no workload has been executed by this phase.** Candidate SCOPE does not yet exist and is not authorized for implementation.

| Cell | Calls per intent | Asset groups | Target PO | Paired contexts | Role |
|---|---:|---:|---:|---:|---|
| transfer-low-k2 | 1 | 2 | 0.0 | 200 | Required secondary |
| transfer-low-k4 | 1 | 4 | 0.0 | 200 | Required secondary |
| transfer-low-k8 | 1 | 8 | 0.0 | 200 | Required secondary |
| transfer-medium-k2 | 1 | 2 | 0.5 | 200 | Required secondary |
| transfer-medium-k4 | 1 | 4 | 0.5 | 200 | Required secondary |
| transfer-medium-k8 | 1 | 8 | 0.5 | 200 | Required secondary |
| transfer-high-k2 | 1 | 2 | 1.0 | 200 | Required secondary |
| transfer-high-k4 | 1 | 4 | 1.0 | 200 | Required secondary |
| transfer-high-k8 | 1 | 8 | 1.0 | 200 | Primary 10% target |
| batch-low-k2 | 2 | 2 | 0.0 | 200 | Required secondary |
| batch-low-k4 | 2 | 4 | 0.0 | 200 | Required secondary |
| batch-low-k8 | 2 | 8 | 0.0 | 200 | Required secondary |
| batch-medium-k2 | 2 | 2 | 0.5 | 200 | Required secondary |
| batch-medium-k4 | 2 | 4 | 0.5 | 200 | Required secondary |
| batch-medium-k8 | 2 | 8 | 0.5 | 200 | Required secondary |
| batch-high-k2 | 2 | 2 | 1.0 | 200 | Required secondary |
| batch-high-k4 | 2 | 4 | 1.0 | 200 | Required secondary |
| batch-high-k8 | 2 | 8 | 1.0 | 200 | Required secondary |

Every cell: 20 independent fixture blocks × 10 related contexts, two implementations. Main gas: 400 measured transactions and 200 excluded warmups per cell. EL: ten preselected contexts × 30 repetitions × two implementations = 600 measured transactions, plus 100 warmups per cell. Separate profiling: ten contexts × two implementations = 20 transactions per cell.

Across 18 cells: 3,600 paired main contexts; 7,200 main measured transactions; 3,600 main warmups; 10,800 latency measurements; 1,800 latency warmups; 360 profiling transactions. Total proposed performance transactions = 23,760, excluding fixture/deployment/stateful setup and security cohorts. These are planned counts, not measured samples.

Security cohorts are separate: the unchanged 1,000 frozen definitions (200 legitimate, 800 adversarial, including 24 target-revert reliability controls), 60 dedicated postcondition-rollback cases per implementation and 40 nine-transaction quarantine/recovery sequences per implementation. Setup and sequence steps must remain separately counted. Existing Forge test counts are not additional security scenarios.

## Predicate-group construction

For an asset constraint a, P(a) contains exactly three typed literal conditions:

1. (token, account spend <= maxSpend)
2. (token, recipient, recipient gain >= minReceive)
3. (token, account final balance >= minFinalBalance)

Token/recipient identities and integer token units are part of each relevant atom. Set elements are deduplicated within a group; repeated groups at different signed array indices are retained for pairwise PO. Native, module, authorization and allowance conditions are recorded and enforced but excluded from this variable-group PO denominator. This is a prospective Phase 3 unit; do not pool it with historical whole-policy-instance PO.

- Low: k distinct tokens with distinct recipient bindings; no three-atom group shares an atom. J=0 for every pair. First group protects the actively transferred token; others protect unchanged balances. All groups use minReceive=0 and minFinalBalance=0.
- Medium: same token and recipient across k groups; minReceive=0 and minFinalBalance=0; distinct positive maxSpend bounds. Two shared atoms and one different bound yield J=2/4=0.5.
- High: k byte-identical asset constraint groups, including maxSpend. All three atoms match; J=3/3=1.0. These are intentional signed duplicate groups, not duplicate measurement rows.

Transfer executes one standard mock ERC-20 transfer to the first group recipient. Batch executes two ordered transfers of that same token to that recipient. No extra target call is added or removed between arms. k≤8 and calls≤16. Every transfer is below the tightest bound. The exact units, seeds, state and validity-window construction are specified in experimental-protocol.md.

Low-overlap cases necessarily access more distinct token state. Report cold/warm-access covariates; between-stratum differences alone are not a causal estimate of overlap. The primary comparison is paired V2/SCOPE within the same cell and exact input.
