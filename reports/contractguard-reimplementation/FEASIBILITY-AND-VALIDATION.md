# ContractGuard paper-guided reimplementation: feasibility and validation

## Scope and claim boundary

This is a research-only independent implementation of graph-indexing helpers and an offline trace-reference detector. It is **not** the original ContractGuard software, is not a full bytecode instrumenter, does not inject a runtime check or rollback, and has not replayed the original benchmark. Phase 1–4 files and IntentLock security code were preserved.

The pinned artifact clone is `/tmp/contractguard-experiments-phase2`, checked out detached at `0226a5958680c26715d424cb95cde3512da6122a`. `git ls-files` returned 1,613 tracked paths and the clone was clean after checkout. SHA-256 of `git ls-tree -r --full-tree HEAD` output is `18412d534c0c4964f34c72272eadaa01925199cc085ffb4589b45b6fbff32198`. The eight `exp2/<project>/<version>` subject directories were enumerated below. The paper's Table 3 totals 12 subject-seeded versions (5+2+2+3); the available directory structure does not identify or map all twelve.

## Artifact inventory and execution audit

| Available subject directory | Test JS files | Training JS files |
|---|---:|---:|
| `exp2/StatuNetwork/v1` | 100 | 2 |
| `exp2/StatuNetwork/v2` | 100 | 3 |
| `exp2/cryptokitties/v1` | 101 | 17 |
| `exp2/cryptokitties/v2` | 101 | 17 |
| `exp2/cryptokitties/v3` | 101 | 17 |
| `exp2/pool-shark/v1` | 100 | 14 |
| `exp2/pool-shark/v2` | 100 | 14 |
| `exp2/voting-dapp/v1` | 100 | 1 |

The 800 numbered test scripts all passed `node --check`. This verifies JavaScript syntax only; it does not establish that Truffle globals, contracts, migrations or runtime assertions execute correctly. A direct `truffle test` attempt in CryptoKitties v1 stopped with `truffle: command not found`. The host has Node 22.23.4 and npm 10.9.2, but no Truffle, `ganache-cli`, or `solc` executable. The repository has no package manifest/lock, Python dependency manifest, container definition, or pinned Truffle/Ganache versions. Subject configs specify Solidity 0.4.25 and local network id 10 at port 8500.

The trace helper imports `eth_rpc_api` (not installed) and `requests`; it assumes a running old Ganache RPC, writes ignored trace outputs, includes hard-coded author-machine paths and shell process management, and does not implement ContractGuard instrumentation. No explicit mutation/seed manifest or attack-result matrix was found. Therefore, replaying the available original training/evaluation tests is not currently reproducible without selecting and documenting a historical dependency stack and resolving the missing subject-to-seed mapping.

## Implemented graph and trace tools

`scripts/contractguard/paper_reimplementation.py` contains:

- Algorithm 1 path-count and edge-value indexing for acyclic CFGs, with path-index lookup.
- Loop backedge replacement using entry-to-source and target-to-exit surrogate edges.
- Calling-context range indexing for acyclic call graphs, distinct callsite identities, inverse return-edge values, and an explicit requirement that recursive sites be represented as entry-to-callee surrogates.
- An offline `structLogs` reference parser that derives segment signatures from actual PC traces and observed frame-depth callsites. This parser is deliberately not presented as the paper's EVM bytecode instrumentation.

The exhaustive tests enumerate all 25 forward CFG DAGs with 2–4 vertices whose vertices can reach the exit, and all 74 forward call DAGs with 2–4 functions. They verify contiguous unique path indices, unique context IDs, loop transformation, separate callsites, and recursive-surrogate handling. The focused tests are in `scripts/contractguard/test_paper_reimplementation.py`.

Algorithm 1's basic numbering and Algorithm 2's calling-context range assignment are implemented at graph level. The paper's edge-value rearrangement optimization, bytecode instrumentation points, adaptive safe-path storage implementations, and virtual-branch semantics are not implemented; consequently the graph helper suite is algorithmic groundwork rather than a complete implementation validation of ContractGuard.

### Local actual-trace smoke check

An ephemeral Anvil node with step tracing was used with a hand-assembled local mock runtime. It has a benign calldata branch that stops and a second branch that stores a value. A profile was frozen only from the benign trace, then evaluated against the training trace and held-out branch trace:

| Observation | Trace steps | Outcome |
|---|---:|---|
| Benign training trace against frozen profile | 5 | accepted by offline profile |
| Held-out branch trace against frozen profile | 9 | anomaly detected |

The trace calls had local receipts of 21,023 and 43,142 gas respectively; deployment used 56,170 gas. These are raw mock transaction costs, not comparable overhead estimates: the branches execute different storage work. The detector reports `enforced: false`; no transaction was reverted by the detector. Raw receipts, traces, frozen profile, and observations are in `anvil-traces/`. Profile SHA-256 is recorded in `anvil-traces/frozen-profile.json`.

This demonstrates that the parser reads actual local EVM steps and can distinguish these two concrete traces. It does not demonstrate general CFG recovery, true function-level calling-context indexing, protection across nested contracts, or performance on the original subjects.

## Unresolved blockers

1. **Original instrumentation engine absent.** The paper's defining implementation transforms EVM bytecode to embed EPP profiling, context tracking, safe-path membership, virtual branches and rollback. These pieces are not supplied by the pinned experiments tree.
2. **Independent implementation incomplete for subject protection.** The graph algorithms are validated on finite graph tests, but no Solidity/EVM compiler front end, bytecode CFG extractor, bytecode rewriter, safe-path storage implementation, virtual-branch checks, or rollback enforcement has been implemented. The trace parser hashes dynamic PC segments; it is an offline reference, not a ContractGuard-equivalent runtime detector.
3. **Original replay environment unavailable.** Truffle/Ganache/solc versions and package dependencies are not pinned. The trace helper's `eth_rpc_api` dependency is missing. Installing arbitrary modern packages would not be an academically defensible historical replay.
4. **Benchmark denominator unresolved.** The repo exposes eight project-version directories but no traceable mapping to the twelve Table 3 subject-seeded versions, no exact retained mutant list, and no raw per-case attack/evaluation observations.
5. **OBER extension not started.** Detector validation on the original subjects is a prerequisite. A small mock trace smoke check does not meet that prerequisite. No financial applicability or comparative metrics are claimed here.

Given these blockers, the study stops before original-subject replay and before the OBER extension. This is an explicit partial methodological implementation, not a completed reproduction.

## Reproduction commands

From the Cresnex IntentLock repository root:

```bash
git clone https://github.com/contractguard/experiments.git /tmp/contractguard-experiments-phase2
git -C /tmp/contractguard-experiments-phase2 checkout 0226a5958680c26715d424cb95cde3512da6122a
git -C /tmp/contractguard-experiments-phase2 rev-parse HEAD
git -C /tmp/contractguard-experiments-phase2 ls-files | wc -l

python3 -m unittest -v scripts/contractguard/test_paper_reimplementation.py
python3 scripts/contractguard/audit_original_artifacts.py \
  /tmp/contractguard-experiments-phase2 --syntax-check \
  --output reports/contractguard-reimplementation/original-inventory.json
python3 scripts/contractguard/freeze_trace_profile.py \
  --training reports/contractguard-reimplementation/anvil-traces/benign-training-structlogs.json \
  --output /tmp/cg-profile.json
python3 scripts/contractguard/evaluate_trace.py \
  --profile /tmp/cg-profile.json \
  --trace reports/contractguard-reimplementation/anvil-traces/heldout-branch-structlogs.json \
  --output /tmp/cg-heldout-observation.json
```

The actual trace lab used this initcode (runtime branches on `CALLDATALOAD(0)`, stopping for zero and storing for nonzero): `0x600e600c600039600e6000f3600035600757005b600160005500`. It was run on an ephemeral local node only:

```bash
anvil --silent --port 18545 --steps-tracing
cast send --rpc-url http://127.0.0.1:18545 --private-key <ephemeral-anvil-key> \
  --create 0x600e600c600039600e6000f3600035600757005b600160005500 --json
cast send --rpc-url http://127.0.0.1:18545 --private-key <ephemeral-anvil-key> \
  0x5fbdb2315678afecb367f032d93f642f64180aa3 --data 0x00 --json
cast rpc --rpc-url http://127.0.0.1:18545 debug_traceTransaction <benign-tx-hash>
cast send --rpc-url http://127.0.0.1:18545 --private-key <ephemeral-anvil-key> \
  0x5fbdb2315678afecb367f032d93f642f64180aa3 --data 0x01 --json
cast rpc --rpc-url http://127.0.0.1:18545 debug_traceTransaction <heldout-tx-hash>
```

The exact transaction outputs and trace inputs are retained in `anvil-traces/`. The default Anvil development key was used only for this local disposable chain; it is intentionally not duplicated in the artifacts or report. The node was stopped after collection.

## Repository validation

- `python3 -m unittest -v scripts/contractguard/test_paper_reimplementation.py`: 7 passed.
- `cd contracts && forge test --root .`: 844 passed, 0 failed, 2 skipped across 52 suites. Repeated with `forge test --root contracts --summary`; raw summary is `foundry-regression-summary.txt`.
- `forge build --root contracts`: succeeded; Foundry reported compilation skipped because no Solidity files changed. It emitted existing lint warnings in repository Solidity/test code.
- `forge fmt --check --root contracts`: failed on pre-existing formatting differences in `contracts/src/CresnexIntentLockAccount.sol` and `contracts/src/CresnexIntentLockAccountV2.sol`. Those files were not formatted because the request explicitly preserves existing security implementations.
- `make web-check`: SDK tests/typecheck/export tests and web lint/typecheck/build completed successfully.
- `git diff --exit-code`: succeeded; no tracked files changed. Phase 1–4 and deployable security Solidity were left unchanged.

The full Foundry run provides regression evidence for the repository, not validation that this Python research detector works as an embedded on-chain control.

## Methodology limits

The published paper describes context-tagged acyclic paths, safe paths learned from passed developer tests, bytecode-level instrumentation and rollback, and reports the seeded benchmark's 83.3% result using its own subject and case construction. This package has not reproduced that engine, denominator, training procedure, or recall calculation. It must not be reported as reproducing the full benchmark or compared numerically to the published recall. It is best described as algorithm-level graph tests plus a limited, offline, trace-derived mock demonstration.
