# Sequence-aware V2 / SCOPE V1.1 security adapter

**Offline implementation and fixture validation only. No Anvil launch, no selected or setup transaction, no collector activation.** The 14-slot plan and frozen original/candidate implementations are preserved. No V1.2, push or merge.

## Deliverables

- `web/scripts/scope11-security-sequence.mjs`: sealed-plan/source/runtime/compiler binding, exact signed-packet gate, six-sequence planner, 14-action enrollment, no-resubmission ledger, fail-stop outcome/state validation, paired semantic comparison and coordinator envelope. Live modes always reject; future activation requires separately reviewed code, capability and freeze.
- `web/scripts/scope11-security-readbacks.mjs`: read-only injected-session snapshot builder. Every EVM query uses EIP-1898 blockHash/requireCanonical; final canonical-block verification rejects mixed/reorganized observations. Getter values are checked separately against raw compiler-layout storage projections. No transport is created.
- `web/scripts/scope11-security-sequence-fixtures.mjs` and two `.test.mjs` files: deterministic synthetic observations, actual prepared cryptographic packets, saved historical setup receipt parser replay and negative tests. Synthetic gas is arbitrary fixture data and is not a measurement.
- `scripts/paper/scope3_security_sequence.py` and `test_scope3_security_sequence.py`: offline grouping/continuity/pair-equivalence bridge using existing scope3_common canonical/digest/require conventions. Existing PairedHarness remains unchanged and disabled for live collection; its reset-per-transaction benign path is not used for multi-step security sequences.
- `security-coverage-14-actions.csv`: every exact arm/action slot, expected classification/nonce/strikes/quarantine and offline/live status.
- `STATE-TRANSITIONS.md`: invariants, classification and failure behavior.
- `CONFORMANCE-PROPOSAL.md`: smallest proposed real-Anvil sequence test and remaining acceptance gates.

## Validation

153 Node tests passed (24 new adapter/readback tests and 129 existing fee, latency, deployment, adapter and restricted-runner regressions). 73 Python tests passed (68 existing coordinator/analysis tests plus five new sequence bridge tests). Foundry: 551 passed, one optional opcode-recorder test skipped. Existing differential and fuzz tests ran with the pinned configuration; no contract tests or assertions were weakened. Formatting, lint, typecheck and production web build passed.

Foundry ran in a temporary user scope with MemoryMax=4G, MemorySwapMax=0, TasksMax=64 and --threads 1. Peak 3.2G, swap 0B. Web build: peak 1.9G, swap 0B. First build compiled but failed with process-limit EAGAIN during page generation; logs are retained. Successful rerun used CIRCLE_NODE_TOTAL=2 (the pinned Next version computes one worker), UV_THREADPOOL_SIZE=1, RAYON_NUM_THREADS=1, one CPU affinity and the same resource caps. No project/system configuration or dependency changed. Node's existing TypeScript module-type warning is retained; no package change was made to silence it.

`offline-transition-results.json` is synthetic verification output, not live evidence. `coordinator-envelope.json` contains synthetic protected snapshots for interoperation tests. `failure-telemetry-example.json` demonstrates a controlled offline submitted-but-incompletely-observed failure. Setup receipt replay uses accepted historical observations for parser testing and does not establish setup on a new chain.

Complete policy-only PEC, whole-program NE and precise mining latency remain N/A. No ARR/LCR/RC population estimate or new gas result is produced. A fixture passing an offline trace validator is not independent certification of live rollback.

## Reproduce offline checks

From the repository root, source `../toolchain/env.sh`, then run:

```sh
node web/scripts/scope11-security-sequence.test.mjs
node web/scripts/scope11-security-readbacks.test.mjs
python3 -m unittest discover -s scripts/paper -p 'test_scope3_security_sequence.py'
python3 docs/research/scope11-sequence-adapter-20261029/verify-package.py
```

Do not substitute a live driver or run any old collector CLI. The new adapter exports no execution CLI and accepts offline fixture mode only.
