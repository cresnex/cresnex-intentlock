# Adapted TOU versus OBER: minimal local proof of concept

## Scope and labels

This is a four-case, deterministic Foundry proof of concept using isolated mock ERC-20s and local EVM execution. The TOU arm is an **adapted runtime wrapper**. It applies the original TOU predicate `amount > learnedMaximum` to each outgoing transfer, with the historical maximum frozen at `100,000,000` token base units. It does not reproduce Trace2Inv's authors' runtime enforcement, training pipeline, or complete benchmark. The OBER arm executes the existing V2 account with a real owner-signed transfer policy. No production contract was changed.

The owner-signed limit is the independent financial ground truth for this POC. A financial violation is a transfer above that case's signed limit. A compliant case is at or below the signed limit. “Blocked” counts only if the wrapper/account rejects and measured source and recipient balances show no transfer persisted.

## Cases and observed results

| Case | Amount | Learned TOU max | Signed OBER max | Adapted TOU | OBER |
|---|---:|---:|---:|---|---|
| Matched financial violation | 101,000,000 | 100,000,000 | 100,000,000 | Blocked; no balance change | Blocked; no balance change |
| Matched compliant control | 75,000,000 | 100,000,000 | 100,000,000 | Allowed | Allowed |
| Owner limit below historical max | 90,000,000 | 100,000,000 | 80,000,000 | Allowed; prohibited outflow persisted | Blocked; no balance change |
| Owner limit above historical max | 125,000,000 | 100,000,000 | 150,000,000 | Rejected; compliant transfer refused | Allowed |

Across all four cases, EBR is **adapted TOU 1/2 (50%)** and **OBER 2/2 (100%)**; FPR is **adapted TOU 1/2 (50%)** and **OBER 0/2 (0%)**. Compliant success is **adapted TOU 1/2 (50%)** and **OBER 2/2 (100%)**. These denominators are the two predeclared financial-violation cases and two compliant cases in this small workload.

For the matched historical-maximum subset alone, both methods block **1/1** violation and accept **1/1** compliant case (EBR 100%, FPR 0%). On owner-specific varying limits, adapted TOU blocks **0/1** signed-limit violation and rejects **1/1** compliant case; OBER blocks **1/1** and rejects **0/1** compliant cases. These tiny fractions are case descriptions, not estimates of population rates.

## Evidence and reproduction

The Foundry test emits one `Observation` event per case and arm with the applied limit, attempted amount, and before/after source and recipient balances. The raw verbose trace is `adapted-tou-ober-trace.txt`; the collector validates pair coverage and matched starts, then derives the CSV and JSON from those events. Foundry's machine-readable test report is `adapted-tou-ober-foundry.json`.

From the repository root:

```sh
cd contracts
forge test --root . --match-path test/research/AdaptedTOUvsOBER.t.sol -vvvv > ../reports/adapted-tou-ober-trace.txt 2>&1
forge test --root . --match-path test/research/AdaptedTOUvsOBER.t.sol --json-file ../reports/adapted-tou-ober-foundry.json
cd ..
python3 scripts/collect_adapted_tou_ober.py
forge test --root contracts
```

Final full-suite run: **848 passed, 0 failed, 2 skipped** across 53 suites. The compiler emitted pre-existing warnings in V3 and evaluation tests and Foundry warned that its global signature cache could not be written in this environment; neither caused test failure.

## Limitations

- The POC learns no history itself: it uses an explicit frozen historical maximum to isolate runtime predicate behavior. Original artifact data needed to run its training pipeline is incomplete.
- TOU's inference/detection in Trace2Inv is offline. This wrapper adds runtime enforcement and must not be labeled as the authors' deployed/runtime method.
- OBER uses the actual IntentLock V2 authorization and signed-policy execution path, while the adapted TOU wrapper uses the test agent gate and fixed bound. This is not a full matched comparison of all authorization and runtime costs.
- Only fee-free, single-transfer mock tokens are covered. No batches, inflows, fee-on-transfer/rebasing tokens, multi-token accounting, gas comparison, or deployment receipt measurements are included.
- Four deterministic cases are insufficient for statistical generalization. No comparison is made to Trace2Inv's published 17/27 result.
