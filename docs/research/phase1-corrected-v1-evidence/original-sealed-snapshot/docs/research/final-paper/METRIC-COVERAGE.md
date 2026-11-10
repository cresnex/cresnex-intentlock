# Seven-metric coverage and denominators

| Primary metric | Formula / unit | Current result | Certification gap |
|---|---|---|---|
| PEC | Sum exclusive policy-evaluation gas; convert at declared realized wei/gas / 10^18 for ETH | Complete PEC N/A | Compiler/runtime/source alignment, exclusive frames/phases, shared costs, access warming, refund reconciliation and independent calibration |
| NE | Number of policy evaluations over enrolled workload under a defined logical evaluation unit | Whole-program NE N/A | Complete logical site inventory and source/trace counting certification; no substitution of entries or comparisons |
| PO | Mean of J(Pi,Pj)=size(intersection)/size(union) over eligible explicit inter-policy sets | Restricted earlier Phase 2 pair: 12/12 = 1; one eligible pair | Not full workload coverage; no optimization-induced change shown; missing corpus/base-paper comparability |
| EL | Submission, receipt observation, total processing / ms | Actual saved observations, all rows in CSV | Host/RPC/polling variation; precise mining latency N/A |
| ARR | 100 * verified attack rejections/containments / applicable enrolled attack attempts | General ARR N/A; replay 2/2 and bad-signature 2/2 separately observed | Focused diagnostic cohorts; overspend 1 enrolled unresolved, later slots not executed; no general attack distribution |
| LCR | 100 * verified legitimate completions / enrolled legitimate attempts | Exploratory 4/4; validation 8/8; replay first executions 2/2 | Separate deterministic cohorts, not population estimates or full-corpus rates |
| RC | 100 * verified exercised rollbacks / applicable enrolled rollback attempts | Matched live RC N/A; one incomplete overspend attempt | Provisional effects and complete frame/write validation plus matched candidate sequence |

True N/A cases do not enter an applicable denominator. Incomplete applicable attempts remain enrolled/unresolved; never discard them to improve rates. Planned but never submitted actions are separate dispositions. Structural rejection has no exercised postcondition rollback and supplies no RC numerator.

## Explicit PO evidence

The declared-set source is `docs/research/scope-phase2-approved-smoke-20261027/predicate-sets-and-jaccard.json`, with literal atoms and field provenance. Two same-module Transfer policy sets each contain the same twelve atoms (module, token, target, selector, recipient, maximum/native-transfer setting, native spend/final balance and asset spend/receipt/final balance). Their intersection and union are both twelve. Fourteen pairs are excluded by recorded completeness/module applicability rules. The Swap set has no eligible same-module comparison in that small collection. This is not an SCOPE workload overlap result.

Within-policy constraint-group overlap, synthetic Jaccard fixtures, validator entries, helper entries, individual comparisons, whole-transaction gas, account-call gas, and test-function gas are supplementary categories. None replaces PEC/NE/PO.

## Generated versus executed

The historical 1,000 generated scenarios are not 1,000 executions. The principal manuscript performance sets are six exploratory selected actions and twelve validation selected actions. Replay diagnostics (four), new validated authentication diagnostics (two), and incomplete containment (one submission) remain separate. The earlier partial gas observation and earlier A/D studies are preserved, not silently pooled as SCOPE replicates.
