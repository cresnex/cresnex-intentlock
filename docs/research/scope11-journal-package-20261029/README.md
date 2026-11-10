# SCOPE V1.1 journal evidence package — 29 October 2026

**Verified accepted evidence; manuscript draft and future designs only. No new research transactions.** No accepted source, previous freeze, data or historical branch was changed. This package makes no novelty, certified PEC/NE, general security, 10% or statistical-significance claim.

## Concise comparison: legitimate Swap

| Context | V2 receipt gas | V1.1 receipt gas | Saving | Saving / V2 |
|---|---:|---:|---:|---:|
| Two constraints, early witnesses | 222,366 | 221,195 | 1,171 | 0.5266% |
| Eight constraints, late witnesses | 300,276 | 292,883 | 7,393 | 2.4621% |

## Separate structural rejection

| Context | V2 receipt gas | V1.1 receipt gas | Saving | Saving / V2 |
|---|---:|---:|---:|---:|
| Missing input witness, eight constraints | 80,878 | 77,806 | 3,072 | 3.7983% |

Each context has one matched pair. Four legitimate actions and two expected structural reverts are all indexed; no exclusions or retries. The earlier partial 222,366-gas result remains separate and is not an extra replicate. Full PEC, whole-program NE and precise mining latency remain N/A. Latency does not consistently improve; every observed value is retained.

## Deliverables

- [Frozen six-action index](results-index.json): freeze/slot identity, six receipts, all provenance references/hashes, runtime maps and pre/post/timing pointers. Six observations share three transaction hashes across six isolated chain instances; hash alone is not record identity.
- [Journal algorithm and methodology draft](JOURNAL-DRAFT.md): pseudocode, conditional correctness, complexity, formal obligations, architecture, actual results, seven-metric coverage and threats to validity.
- [Legitimate table](tables/legitimate-swap.csv), [rejection table](tables/structural-rejection.csv), [six timing rows](tables/trial-latency.csv), [gas-boundary comparison](tables/gas-boundaries.csv).
- [Figure-ready JSON](figure-data.json), [gas figure data](figures/receipt-gas.csv), [latency figure data](figures/latency.csv) and [caption/rendering guidance](FIGURE-CAPTIONS.md). No invented error bars or unmeasured figures.
- [Repeated-pair protocol](REPEATED-PROTOCOL.md), [plan](repeated-plan.json) and [180-slot schedule](repeated-schedule.csv): proposed 30 balanced pairs per each of three contexts, 15 AB/15 BA; 90 pairs are repetitions, not 90 distinct contexts. **No execution approval.**
- [Minimum additional security cohorts](SECURITY-COHORTS.md): prospective 32 selected diagnostic actions / 11 paired cohorts, pending exact fixture/actor approval and independent evidence requirements.
- [Prioritized submission tasks](SUBMISSION-TASKS.md).

## Verification and evidence access

From the repository root, run:

```sh
python3 docs/research/scope11-journal-package-20261029/verify-package.py
python3 docs/research/scope11-journal-package-20261029/verify-package.py --self-test
```

These are offline read-only validators. They do not create a chain, sign, broadcast or enable a collector. `build-evidence.py` and `design-schedule.py` generated derived files exclusively with create-new writes; rerun only in a deliberately separate new package directory. Original raw evidence remains at `docs/research/scope11-swap-research-20261029`; index paths are repository-relative. Extracted receipt JSON preserves the raw receipt object values and points back to the hashed original observation; it is not claimed to be a byte-for-byte copy of an original whole file.

`PACKAGE-SEAL.json` freezes this package’s outputs with SHA-256 and binds source-evidence identities. Hashes/read-only modes detect changes relative to the seal; they are not external notarization. The package is not a security certificate or publication authorization. A separate future approval/freeze is required for repeated or security measurements. No push or merge was performed.
