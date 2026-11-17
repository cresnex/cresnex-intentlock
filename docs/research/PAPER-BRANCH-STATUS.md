# SCOPE v1.1 paper branch — verified status

## Branch and source identity

- Branch: `research/scope-v1.1-paper-demo`.
- Parent snapshot: `10eb488b1b79f9f6302742119c02874e1fc85713`.
- Manuscript's original source-anchor commit differs because the uploaded repository is a flattened snapshot. The seven direct V2/SCOPE source files were also compared against the branch parent using Git blob IDs and are byte-identical. All 13 file hashes in `docs/research/final-paper/data/source-bindings.json` match.
- The curation removes files from this branch's tree only. The parent snapshot preserves the larger product and research tree in Git history.

## What this branch demonstrates

`bash scripts/paper-demo.sh` checks the source-bound evidence, reports the known incomplete historical index, and runs selected real entry-point security and gas tests under Foundry with no RPC. It demonstrates authentication rejection, authorization, rollback/evidence behavior, replay rejection, quarantine, ordinary target failure behavior, and the optimized Swap membership-validation path. It does not recreate archived Anvil receipts or provide a wallet-connected UI demo.

The full curated offline Foundry run completed: **128 passed, 0 failed, 1 skipped**. The skipped test is `testOpcodeTraceOriginalRegressions`, explicitly marked skipped in the retained test source. The reproducibility script's selected cases passed as well.

`forge build --offline` exited 0. Foundry emitted lint warnings in the retained code and a warning that its global signature cache could not be written in the sandbox. These did not fail compilation. Full test command: `cd contracts && /home/roo/.foundry/bin/forge test --offline`.

## Confirmed F-01 limitation

`contracts/test/research/F01ScopeV11.t.sol` invokes the actual SCOPE v1.1 signed-intent entry point using a local token whose `transfer` returns `false` and moves no tokens. The test confirms:

- With `minReceive == 0`, v1.1 reports execution success and emits `IntentExecuted`; the signed-intent nonce is consumed, but token balances do not change and no strike is recorded.
- With a positive minimum receipt, the outcome is rejected as a policy violation and evidence/strike handling occurs.

This is a reproduced limitation, not an acceptable-security assertion. The production implementation was not changed, no fix was integrated, and the paper branch must **not** be described as security-validated or production-ready.

## Gas evidence and boundaries

Archived manuscript receipt-gas results, V2→SCOPE v1.1:

| Workload | V2 | SCOPE v1.1 | Difference |
|---|---:|---:|---:|
| Legitimate Swap, k2 early | 222,366 | 221,195 | −1,171 |
| Legitimate Swap, k8 late | 300,276 | 292,883 | −7,393 |
| Missing-input structural rejection | 80,878 | 77,806 | −3,072 |

These are historical receipt gas values bound to retained archived source records; the local script does not reproduce those transactions. A fresh Foundry harness test logged 320,900 vs 313,507 account-call-frame gas (difference 7,393) in its late-k8 context, including the distinct Foundry measurement boundary. Do not call these receipt gas or substitute the separate v1.2 cold account-call result. The data are workload-specific, and broader statistical evaluation is incomplete.

## Evidence limitations

- Historical `live-evidence-index.json`: 12/14 exact. The archived `run-approved.sh` is absent and `execution.stderr` differs from its recorded digest. The index is unchanged; no missing values were reconstructed.
- The retained `PACKAGE-SEAL.json` describes the original, wider paper package. Generated compiler output/cache and rendered review PNGs were excluded from this branch. The old seal is retained unchanged as historical metadata and does not seal the curated tree.
- Formal verification is **NOT RUN**. Independent security review is incomplete. Production readiness is **NOT READY**.

## Local recommendation

The branch is reproducible for its selected offline Foundry experiment. It is not security-cleared, a full wallet demo, or a fresh replay of the manuscript's live receipt-gas data. Any publication must retain these limits and get human scientific/security review.
