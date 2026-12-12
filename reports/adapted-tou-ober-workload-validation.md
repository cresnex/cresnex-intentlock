# Adapted TOU–OBER comparative workload validation

## Protocol and interpretation

Protocol `intentlock-adapted-tou-ober-60case-v1` was frozen before the final raw measurement. The manifest records 60 distinct parameterized transaction configurations: 30 financial violations and 30 compliant controls across historical-maximum excess, owner-specific limits below and above history, and cumulative outflows. It records three training profiles, their observations and derived maxima, all case inputs, metric definitions, dependency versions, source hashes and the pinned Trace2Inv artifact revision. These are distinct input configurations in a designed workload, **not 60 independent exploit mechanisms or a random sample**.

The comparator is an **adapted TOU runtime wrapper**, not Trace2Inv's original runtime implementation and not a faithful reproduction. Frozen historical maxima are computed from three declared historical outflow observations, requiring at least two distinct values. Runtime enforcement preserves TOU's per-transfer rule: reject when an individual amount is greater than the learned maximum. A batch adapter applies that check independently to each transfer and adds no aggregate bound.

The OBER arm runs the existing IntentLock V2 account with actual owner-signed constraints. Every case–arm pair deploys a fresh account and fee-free mock token, starts with 10,000 tokens, and uses the same amount vector and recipient. Cases run independently; the same research agent calls both arms. OBER's owner signature and TOU's fixed-profile wrapper are different authorization mechanisms. This mismatch is inherent to evaluating owner-signed limits against a learned fixed bound and remains a limitation.

Attack ground truth is predeclared against the owner-signed maximum: total outflow above that maximum is a financial violation. A blocked result counts toward EBR only if execution is rejected and measured source and recipient balances show no harmful transfer persisted. The raw trace confirms cumulative OBER cases execute their individual token transfers inside IntentLock's isolated frame, then trigger a policy violation and roll back; final balances are unchanged.

## Results from measured observations

The collector validated **120/120** observations: one for every case–arm pair. It checked each record against the frozen protocol, paired amounts and starting balances, measured balance deltas, and derived metrics from actual verdicts and balances.

| Comparison | Adapted TOU | IntentLock OBER |
|---|---:|---:|
| All-case EBR | 10/30 (33.33%) | 30/30 (100%) |
| All-case FPR | 5/30 (16.67%) | 0/30 (0%) |
| Compliant success | 25/30 (83.33%) | 30/30 (100%) |
| Matched maximum-outflow EBR | 10/10 (100%) | 10/10 (100%) |
| Matched maximum-outflow compliant-control FPR | 0/10 (0%) | 0/10 (0%) |

The adapted TOU blocked all **10/10** attacks above the shared historical/signed maximum. It blocked **0/10** transfers exceeding a lower owner-signed limit while remaining below history, and **0/10** cumulative attacks whose individual transfers remained under the TOU bound. OBER blocked **10/10** in each of those additional strata.

Among owner-limit-below-history compliant controls, both arms accepted **10/10**. For owner-signed limits above history, TOU rejected **5/5** compliant transfers (FPR **5/5, 100%**) while OBER accepted **5/5** (FPR **0/5, 0%**). Both accepted **10/10** matched historical controls and **5/5** compliant cumulative batches. JSON percentages have exact numerators and denominators; metrics with no cases in a stratum use denominator zero and `null` rather than a misleading 0%.

No inferential statistics are reported: the cases are deliberately designed parameter variations, not independent draws. Local percentages are not compared with Trace2Inv's published 17/27 result.

## Reproduction and artifacts

From the repository root, using the repository's local toolchain and vendored dependencies:

```sh
# Optional: regenerate the deterministic frozen workload and manifest.
python3 scripts/freeze_adapted_tou_ober_protocol.py

cd contracts
forge fmt --check research/AdaptedTOURuntimeGuard.sol research/AdaptedTOUBatchRuntimeGuard.sol test/research/AdaptedTOUvsOBER.t.sol test/research/AdaptedTOUOBERWorkload.t.sol
forge test --root . --match-path test/research/AdaptedTOUvsOBER.t.sol -vv
forge test --root . --match-path test/research/AdaptedTOUOBERWorkload.t.sol -vv
forge test --root . --match-path test/research/AdaptedTOUOBERWorkload.t.sol -vvvv > ../reports/adapted-tou-ober-workload-trace.txt 2>&1
forge test --root . --match-path test/research/AdaptedTOUOBERWorkload.t.sol --json-file ../reports/adapted-tou-ober-workload-foundry.json
cd ..
python3 scripts/collect_adapted_tou_ober_workload.py
forge test --root contracts
```

The collector rejects source-hash mismatches, missing/duplicate observations, protocol mismatches, unpaired arms, unequal amount vectors or starting balances, blocked outcomes with persistent balance changes, and harmful-effect flags inconsistent with measured balances. The results JSON binds the protocol, raw trace, Foundry JSON, CSV, and both SVGs by SHA-256.

Artifacts:

- Frozen protocol and workload: `adapted-tou-ober-protocol.json`
- Raw execution evidence: `adapted-tou-ober-workload-trace.txt`
- Foundry JSON report: `adapted-tou-ober-workload-foundry.json`
- Validated per-case/per-arm CSV: `adapted-tou-ober-workload-observations.csv`
- Derived metrics and hashes: `adapted-tou-ober-workload-results.json`
- Figures: `adapted-tou-ober-ebr.svg`, `adapted-tou-ober-fpr.svg`

## Validation and limitations

Focused tests passed: four-case POC **4/4**, expanded workload **7/7**. Full regression passed: **855 passed, 0 failed, 2 skipped** across 54 suites. The skipped cases are existing SCOPE opcode-trace regressions. Formatting checks passed. Full compilation reported existing mutability/shadowing warnings; Foundry warned its global signature cache could not be written in this environment.

Evaluation is limited to local fee-free mock ERC-20 transfers. There is no gas comparison, receipt-gas measurement, live protocol trace, fee-on-transfer/rebase behavior, or public deployment. Synthetic profiles exercise the maximum-bound inference rule but do not reproduce Trace2Inv's full dataset, parser, instrumentation, or benchmark. Cumulative results compare TOU's per-transfer predicate with OBER's aggregate account-level postcondition and are presented as an additional OBER capability.
