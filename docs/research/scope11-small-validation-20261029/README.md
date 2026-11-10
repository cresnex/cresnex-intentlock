# SCOPE V1.1 small validation batch — blocks 1 and 11

**COMPLETE: six pairs /12 selected actions, exactly 84 setup transactions.** No remaining 84 pairs, security cohort or corpus run was executed. All selected actions, resets and clean shutdowns passed; zero retries or omitted failures. Main-study credit remains zero under the accepted reviewed validation plan.

- [Validation report: all 12 dispositions, six gas pairs, latency regressions and remaining blockers](VALIDATION-REPORT.md).
- [Separate SIVA/OBER/EBAQ mapping audit](ALGORITHM-MAPPING.md): exact implemented component anchors/pseudocode/inputs/outputs/invariants/test evidence; no authoritative formal label mappings were found. No acronym expansion or novelty is invented.
- [Local history/name search evidence](algorithm-history-audit.json) — 112 reachable local commits, zero exact historical/current name matches in searched sources; [component test evidence](mapping-test-evidence.json).
- [Trial table](trial-results.csv), [pair table](paired-results.csv), [integer-nanosecond paired latency arithmetic](paired-latency-arithmetic.csv), [analysis](ANALYSIS.json), [independent saved-record audit](INDEPENDENT-AUDIT.json).
- [Execution freeze](execution-freeze-001/MANIFEST.json), explicit approval, source snapshots and review diff. Freeze ID: `fc19631a3ef342d46c9634c2c08f54f338d551d0df57e846b0b65164a8fc5658`.
- `run-001/` contains all original receipts/journals, signed fields, protected states, setup receipts, timing/observer records, enrolment and reset/lifecycle records. No old research dataset was overwritten or pooled.

## Legitimate results, same gas in both orientations

| Context | V2 receipt gas | V1.1 receipt gas | Saved gas / V2 |
|---|---:|---:|---:|
| k2 early | 222,366 | 221,195 | 1,171 /0.5266% |
| k8 late | 300,276 | 292,883 | 7,393 /2.4621% |

## Separate structural rejection

Missing-input k8: 80,878→77,806, saving 3,072 /3.7983%, in both orientations. These are expected InvalidPolicy reverts, not authenticated rollback/attack-containment evidence.

V1.1 total processing latency was higher in four of six pairs. All slower observations and slot-5’s three receipt queries are preserved. Deterministic gas repeatability over three contexts does not establish independent samples, general superiority or significance. Complete PEC, whole-program NE and precise mining latency remain N/A.

Preflight: 551 contract passes /one optional recorder skipped; 227 Node passes; format/lint/typecheck/build passed using the memory-safe sequential workflow. An initial malformed negative-test fee fixture was corrected before the full passing preflight; its failed log remains preserved. Production/source security logic and frozen evidence are unchanged.

The experiment is over. Its exclusive output directory prevents silent rerun under the same activation. Any main study needs new approval, explicit accounting/selection and a new freeze. Naming the actual authentication/isolation/evidence mechanisms SIVA/OBER/EBAQ still requires authoritative author definitions; this package supplies descriptive source mappings only. Nothing was pushed or merged.
