# Smallest safe pre-repeat validation batch — proposed only

**NOT AUTHORIZED; no execution performed.** Current collectors do not support this 12-action scope. A new narrow validation-only activation and offline fixture tests are prerequisites.

Criterion: exercise each of the exact three existing contexts once in AB and once in BA, so both orientations, repeated IDs/packet reuse, cohort classification, enrolment, receipt observation, state comparison, reset and shutdown are tested. That requires at least **six pairs /12 selected actions**. It is a correctness/readiness check, not a statistical study or full security test.

Use the lexicographically first complementary pair of existing time blocks: **1 and 11**. The seed, policies, signed economic input references and within-pair orders are unchanged. Run block 1 then block 11; do not execute intervening or other blocks. Copy them into validation-prefixed trial/pair IDs to avoid crediting them to the main experiment.

Budget: 12 fresh chains, seven setup transactions per chain = **84 setup**, plus **12 selected**, total **96 broadcasts**, zero warmups/retries. This is separate from all 90 main pairs; passing does not authorize the main study and validation observations must not be silently pooled.

| Validation slot | Source planned slot | Context | Implementation | Order |
|---:|---:|---|---|---|
| 1 | 1 | scope11/reject-missing-input-k8 | V2 | AB |
| 2 | 2 | scope11/reject-missing-input-k8 | V1.1 | AB |
| 3 | 3 | scope11/swap-k2-early | V2 | AB |
| 4 | 4 | scope11/swap-k2-early | V1.1 | AB |
| 5 | 5 | scope11/swap-k8-late | V1.1 | BA |
| 6 | 6 | scope11/swap-k8-late | V2 | BA |
| 7 | 61 | scope11/swap-k2-early | V1.1 | BA |
| 8 | 62 | scope11/swap-k2-early | V2 | BA |
| 9 | 63 | scope11/swap-k8-late | V2 | AB |
| 10 | 64 | scope11/swap-k8-late | V1.1 | AB |
| 11 | 65 | scope11/reject-missing-input-k8 | V1.1 | BA |
| 12 | 66 | scope11/reject-missing-input-k8 | V2 | BA |

The packet indices/hashes and exact source references are in `validation-batch-plan.json`. Four pairs are legitimate, two pairs are expected structural rejection; this would produce eight legitimate and four expected-revert selected receipts if all prescribed outcomes occurred. Those are prospective counts, not observed results.

Before any future action: validate source/ABI/compiler/dependency/runtime and the prospective host/measurement manifest; freeze the exact 12-slot validation manifest/analysis/source hashes and actor/network scope; test rejection of any main-study/unsupported action, wrong packet/order, duplicate submission, missing receipt/evidence, failed reset/shutdown and uncertain crash/resumption. Keep original V2/V1.1 logic, fees and timing boundaries unchanged.

Gates: byte-identical applicable packets within each pair; equivalent verified protected pre-state; expected economic/error/nonce/evidence behavior; original hash observed without replacement; setup/selected timings separated; complete raw evidence; reset and clean shutdown before advancement. Any guard failure stops subsequent actions, retaining failed/incomplete attempts. No silent retries. All 12 slots must be accounted for; no significance or broad security result follows from passing.

The batch does not validate authentication attacks, actual postcondition rollback, retained violation/quarantine sequence or malformed-input execution; those require separately bound/approved cohorts and cannot inherit this approval. Main-experiment readiness remains conditional on those stated claim/safety requirements, not merely performance validation.
