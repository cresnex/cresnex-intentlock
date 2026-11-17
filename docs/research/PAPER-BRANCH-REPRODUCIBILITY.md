# Reproducing the SCOPE v1.1 paper branch

## Requirements

Linux/macOS shell, Python 3, Foundry (`forge`), solc 0.8.26, and the vendored libraries in `contracts/lib`. The recorded local Foundry version is 1.9.0. Tests use the local EVM; no RPC, wallet, funded account, npm dependencies, or secrets are required.

## One-command selected demonstration

From the repository root:

```bash
bash scripts/paper-demo.sh
```

The script verifies all 13 source-bound manuscript hashes, reports each known gap in the historical live-evidence index, then runs selected tests for F-01, gas, authentication, rollback/evidence, replay, quarantine, ordinary target failure, instrumentation and regression. It does not write replacement logs or call an RPC endpoint. It passed during preparation.

## Complete curated suite

```bash
cd contracts
forge build --offline
forge test --offline
```

Observed preparation result using forge 1.9.0 and solc 0.8.26: build exit 0; full curated suite **128 passed, 0 failed, 1 skipped**. The skip is the source-declared `testOpcodeTraceOriginalRegressions`. Foundry emitted lint warnings and a sandbox warning for its global signature cache; neither caused a build or test failure. Build cache and `contracts/out/` are generated locally and ignored.

The suite includes fixed fuzz seeds only where the tests explicitly configure them; default fuzz cases use the Foundry configuration. The two `testFuzz...` cases in the SCOPE v1.1 differential test ran 256 cases each in this observed run.

## Historical data

`docs/research/final-paper/RESULTS-TABLES.md` contains archived receipt-gas results bound through `data/source-bindings.json`. The one-command demo does **not** recreate those Anvil transactions. Its fresh gas logs are Foundry account-call-frame measurements, which are a different boundary. The historical live-evidence index is incomplete (12/14 exact); see `PAPER-BRANCH-STATUS.md`.

The original `REPRODUCIBILITY.md`, generated QA outputs that were removed from this branch, and the original `PACKAGE-SEAL.json` belong to the historical paper package. They have not been rewritten. This file is the reproducibility guide for the curated branch.
