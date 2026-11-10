# V2 / SCOPE V1.1 security driver — offline implementation and validation

**OFFLINE ONLY. No Anvil chain or real transaction was executed.** Work stayed on research/scope. Original V2, accepted V1.1, replay driver and all historical experimental evidence remain unchanged. No V1.2, corpus, push or merge.

## Deliverables

- `implementation.patch` / `CHANGED-FILES.json`: exact nine new implementation/test files; no preexisting source changes.
- `replay-to-security-driver.diff`: review of the successor driver against the accepted replay driver, not an edit to that driver.
- `matched-security-coverage.csv`: all ten primary proposed actions and two separate optional target-failure actions, with applicability, expected outcomes, nonce/strike/quarantine transitions and offline/live status.
- `STATE-TRANSITIONS.md`: source-derived semantics, protected-state/evidence verification, native ledger and proof limitations.
- `CONFORMANCE-PROPOSAL.md`: exact minimal proposed next real-Anvil batch and approval conditions; no execution approval implied.
- `FREEZE-INDEX.json`: final version-002 freeze IDs and budgets. Both approval templates are false.
- `OFFLINE-PRIMARY-002.json` / `OFFLINE-TARGET-002.json`: explicitly synthetic protocol fixture outputs, not measured transactions. Any embedded gas/timing is fixture data, not research evidence.
- `TEST-SUMMARY.json`: passing checks; raw logs and preliminary failed development checks remain preserved.

## Source implementation

The new security plan reuses the accepted auth and containment packets and prepares one separately scoped ordinary router-failure packet. The new driver is an isolated successor of the verified replay execution body. It imports the existing deterministic owned-Anvil launcher, setup receipt observer/submission ledger, EIP-1559 signing/fee guards, deadline-based selected receipt observer, journal buffer, source/runtime/layout validation and block-pinned readback utilities. The new sequence loop retains state until the entire cohort completes; each arm/cohort has a fresh fixture and process. No baseline or candidate enforcement logic is copied, modified or optimized.

Pure outcome guards verify exact outer/isolated returns, ordered target inputs, receipt/event classification, raw compiler-layout storage and getter projections, nonce accounting, native receipt fees, provisional allowance/balance writes, restored economic state, full expected violation records and retained earlier records. Ordinary target failure has a distinct branch: consume signed nonce, return false, emit ExecutionFailed, add no strike or stored violation. Its expected failure hash has direct getter and five-slot vacancy readbacks, rather than inferring vacancy from an event or checking only the three planned policy keys.

The old accepted full-cohort adapter's hardcoded zero-native-recipient assumption is not activated or edited. The successor uses the real starting native balances verified by the accepted replay/setup records (owner, agent and recipient each 10^22 test wei), then requires exact dynamic fee accounting for the submitting agent and no undeclared native movement. Nonzero-native-call scenarios are explicitly unsupported.

The in-memory RPC fixture exercises the same driver body, replays historical setup parser responses and constructs synthetic selected results. No socket is opened. The new standalone Foundry harness independently exercises both actual contract implementations inside Forge's offline EVM: invalid owner authentication, three source-defined violations, persistent records/strikes, quarantine/denial and the exact ordinary-target failure hash. It checks balances, allowances, direct storage and source-bound evidence rather than only logs. These are contract tests, not Anvil research measurements or receipt-gas estimates.

## Completed validation

- Foundry: **553 passed, one optional opcode recorder skipped**, including two new matched-contract tests; original differential/fuzz checks retained.
- Node: **224 passed**, including 23 new security-driver tests plus existing adapter, replay, observer, fee and comparative-bridge regressions.
- Python: **78 passed**, including new security coordinator audits.
- Formatting, lint, typecheck and production web build passed.

Final checks used the memory-safe sequential workflow: 4G RAM cap, zero swap, one Forge worker; the web build used one CPU/one Next worker. Foundry peak was about 1003.2M; combined project-check peak 1.9G, swap 0B. No dependency, compiler or system configuration upgrade occurred. Only tool version inspection used `anvil --version`; no Anvil server was started.

## Development discrepancies and versioning

Initial fixture construction lacked nodeInfo; fixed in the new fixture only. The new Foundry harness initially hit viaIR stack pressure; splitting its test-only execution frames fixed compilation without changing compiler settings. A test then incorrectly treated vm.recordLogs as canonical receipt logs: Forge records provisional reverted logs. The corrected harness verifies exactly one outer ExecutionFailed event, observes the provisional transfer, and verifies restored balances/storage. The real-driver canonical receipt guard remains strict. The extra vacancy readback initially exposed uint48/uint64 Number-versus-BigInt representation differences; canonical integer-string conversion preserves every value while strict zero-field/raw-slot checks remain.

Unexecuted version-001 drafts and their source snapshots are preserved as superseded offline drafts. Final version-002 adds explicit ordinary-failure record vacancy readback. Review/approve only version-002. No historical measurement or accepted freeze was rewritten.

## Reproduce

Source `../toolchain/env.sh` from the repository root and use the recorded resource-limited user scope. Node entry: `node web/scripts/scope11-security-driver.test.mjs`. Python: `python3 -m unittest discover -s scripts/paper -p 'test_scope3_security_diagnostics.py'`. Full recorded scripts are one-time fresh-output preparation recipes; do not rerun freeze creation into sealed directories. A new revision requires new versioned outputs.

Complete PEC, whole-program NE and precise mining latency remain N/A. No ARR/LCR/RC population certification or SCOPE improvement is claimed. Live research collection remains unauthorized and unsupported by these grants. Stop for separate real-Anvil conformance approval.
