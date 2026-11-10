# Replay-only Anvil conformance driver — offline validated

**No Anvil chain was launched; no selected or setup transaction was broadcast.** This package implements the proposed two-step replay sequence for SCOPE V1.1, then Original V2: four diagnostic actions and 14 setup transactions only. It is not security research collection or the 90-pair experiment. Directory naming retains the task's starting date; completion occurred on 2026-10-30 in Asia/Kolkata.

## Review artifacts

- `driver-implementation.patch` / `CHANGED-FILES.json`: exact additions, six new implementation/test files; no accepted implementation modified.
- `four-action-coverage.csv`: every arm/action, exact signed hash, expected nonce/outcome/state and unexecuted measurement status.
- `experiment-freeze-001/MANIFEST.json`: source/environment/compiler/runtime/input hashes, deterministic setup packets and exact expected transitions. Source snapshots are in its `sources/` directory.
- `experiment-freeze-001/APPROVAL-TEMPLATE.json`: **approved=false**. No approved execution grant was written. Test-only grants were constructed in memory for an in-memory protocol fixture.
- `STATE-READBACK-REVIEW.md`: guards, native funding discrepancy, sequence invariants and known limitations.
- `READINESS.md`: conditional readiness, future execution procedure and exclusions.
- `OFFLINE-RESULTS.json`: synthetic protocol-driver output, not live evidence. Any receipt gas/timing inside is fixture data, not a new measurement.
- `OFFLINE-MISSING-RECEIPT.json` / `OFFLINE-DELAYED-SETUP.json`: controlled failure telemetry and polling examples; actual broadcasts zero.

## Implementation

`web/scripts/scope11-replay-freeze.mjs` binds the accepted sequence-adapter seal, frozen candidate, exact two replay steps per arm, seven deterministic setup packets per arm, toolchain/compiler/runtime identities and explicit approval requirements.

`web/scripts/scope11-replay-conformance.mjs` provides the restricted execution body, one-use/concurrency-safe submission gate, bounded setup observation, preserved-state sequencing, block-pinned readbacks, receipt/fee/trace verification, buffered journals, paired semantic comparison, reset/genesis cleanup and independently verified process/listener shutdown. A private owned-launch capability is created only by the separately approved live entry point. A forged injected live factory is rejected.

The accepted full-cohort adapter still rejects live modes and is unchanged. The successor replay facade reuses its pure packet, environment, snapshot, expected-transition, trace-classification and event validators. It does not relabel live evidence as synthetic or feed it through a disabled legacy entry point. Existing owned-Anvil transport, setup receipt observer, EIP-1559 signer/guard, deadline-based receipt observer and readback builder are imported unchanged.

`web/scripts/scope11-replay-conformance-fixtures.mjs` runs the same driver against the existing RPC recorder with an in-memory fetch implementation. It opens no socket and spawns no chain. Historical setup RPC responses test parsers and the corrected observer; selected execution responses are explicitly synthetic. The Python audit uses the existing coordinator canonicalization and verifies sequence continuity, outcomes and paired protected-state equality.

## Reproduction

From the repository root, source `../toolchain/env.sh`. Use the recorded memory-safe user scope for tool-version subprocess checks, 4G RAM, zero swap and sequential execution. Run the Node test file and Python tests; see recorded validation scripts/commands. `run-offline-validation.sh` is a one-time preparation recipe using fresh outputs; rerunning its freeze-preparation step into this sealed directory is intentionally rejected. For a future offline revision use a new versioned directory, never overwrite this package.

The CLI `execute` path is not authorized by this package. Do not run it using the unapproved template or copy an older grant: mode, full freeze ID, candidate, four action IDs, exact budgets and explicit separate human authorization must all match before output creation or process launch. Actual diagnostics must use a fresh child of `docs/research/scope11-replay-conformance-runs/`.

Complete PEC, whole-program NE and precise mining latency remain N/A. No performance improvement, attack rate, live replay result or security certification is claimed here. Do not run auth/containment cohorts, the complete security batch or repeated research comparisons under this scope.

## Completed checks

201 Node tests passed, including 20 new full-driver/guard tests and existing adapter, transport, observer and bridge fixtures. All 76 Python tests passed, including three new replay audits. Foundry: 551 passed, one optional opcode recorder skipped; original differential/fuzz configurations retained. Formatting, lint, typecheck and the single-worker web build passed. All checks used existing dependencies; no installation or upgrade occurred. The initial sandbox version-subprocess restriction and the single automatic approval-review timeout are recorded; the permitted scoped runs succeeded.

`TEST-SUMMARY.json` and the raw logs report these checks. The native starting-state discrepancy is documented separately from security outcomes. No live result was inferred from test success.
