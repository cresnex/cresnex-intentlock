# SCOPE V1.1 repeated-evaluation review — 29 October 2026

**OFFLINE REVIEW COMPLETE. NO EXECUTION AUTHORIZED OR PERFORMED.** The original accepted package, sources, receipts and schedule remain unchanged.

## Findings

- Exact plan verified: three existing contexts, 30 pairs each, **90 pairs /180 selected actions /1,260 setup transactions**. A=Original V2, B=SCOPE V1.1; exactly 15 AB and 15 BA per context.
- Scenario-position balance is not exact (counts are recorded), so this is not a fully balanced factorial design. Three repeated contexts are not 90 independent workload samples.
- Reviewed primary outcomes are the two separate legitimate-context receipt-gas comparisons and repeatability; rejection gas and local latency are separate secondary outcomes. Default analysis is descriptive; no unjustified CI/p-value or significance from deterministic repeats.
- Additional security-cohort source fixtures exist, but matched V1.1 live manifests/adapters are not ready. Unsupported comparisons remain N/A; no event/status-only rollback or containment claim.
- SIVA, OBER and EBAQ are included in the manuscript structure as unresolved author-defined names. No authoritative expansion/specification/code mapping was found in searched local project text. Existing authorization/execution/evidence components must not be relabelled by guess.
- Smallest proposed validation covering every context in both orders: **blocks 1 and 11**, six pairs /12 selected actions /84 setup transactions, validation-only and not credited to the main 90 pairs.

## Deliverables

1. [Reviewed 90-pair protocol](REVIEWED-PROTOCOL.md) and [schedule audit](schedule-review.json).
2. [Exact environment/measurement freeze requirements](FREEZE-REQUIREMENTS.md) and [machine-readable requirements](freeze-requirements.json).
3. [Security execution-readiness review](SECURITY-READINESS.md) and [13-row matrix](security-readiness.csv), including malformed ABI and boundary/fallback families.
4. [Statistical-analysis plan](STATISTICAL-PLAN.md), with deterministic/variable distinctions, pairing/denominators and justified uncertainty restrictions.
5. [Updated manuscript structure](MANUSCRIPT-STRUCTURE.md), including all four named algorithm sections, and [completion checklist](manuscript-checklist.csv).
6. [Smallest safe validation batch](SMALLEST-VALIDATION-BATCH.md) and [exact proposed 12-slot selection](validation-batch-plan.json).

No executable activation was implemented: existing six-action and setup-only collectors stay limited to their frozen scopes. Before any future validation/main run, implement and offline-test a separately approved bounded mode with durable trial enrolment/no-resubmission semantics, capture the prospective host manifest, create a new immutable freeze and obtain human approval. Passing a small batch does not authorize the full run or the security cohorts.

Complete PEC, whole-program NE and precise mining latency remain **N/A**. The frozen Transfer primary endpoint and earlier partial observations remain separate. Missing literature citations, repeated/security results and unsupported novelty are explicitly flagged. The package makes no new measurement or formal security guarantee.

## Offline verification

```sh
python3 docs/research/scope11-evaluation-review-20261029/verify-review.py
python3 docs/research/scope11-evaluation-review-20261029/verify-review.py --self-test
```

These checks read saved files only. `REVIEW-SEAL.json` binds all review outputs and accepted source package identities; hashes/read-only modes are local integrity controls, not external notarization or execution authority. Nothing was pushed or merged. Stopped for review/approval.
