# Phase 2: installed tools and offline instrumentation

Status: dependency setup and offline implementation complete on research/scope. No new research measurement, benchmark, push or merge was executed. Synthetic analyzer tests and existing correctness tests are not research observations.

## Activate the pinned tools

From [LOCAL_PATH]

```sh
. ../toolchain/env.sh
```

This affects only the current shell. Official checksum-verified binary distributions are installed in ../toolchain, not system directories. Foundry 1.7.1 commit 4072e48705af9d93e3c0f6e29e93b5e9a40caed8, Node 22.22.2, npm 10.9.7, and solc 0.8.26+commit.8a97fa7a match the pins. The same environment script works through flatpak-spawn --host sh on Fedora 44. Solidity submodules are initialized at their original gitlinks; npm ci used the original lockfile. No startup files, Flatpak overrides, compiler settings or system packages changed.

Exact versions, download URLs/checksums and effective configuration: research/scope-phase2-setup/toolchain.json and foundry-effective.json. Existing-check commands/exit codes and logs: foundry-checks.json and web-checks.json in that directory. npm ci added 664 packages and completed successfully. It reported existing peer/deprecation warnings and 26 audit findings (6 moderate, 19 high, 1 critical); no audit fix, lockfile change or dependency upgrade was applied.

## Files and measurement boundaries

- docs/research/scope-phase2-protocol.json defines the explicit research units, six cells, seed/order and repetitions. Changing it creates a different protocol hash.
- web/scripts/scope-phase2-trace.mjs reuses buildPcSourceTable from the existing trace infrastructure. It reconciles exclusive opcode costs plus intrinsic gas minus applied refunds against receipt gas. Nested CALL forwarding is not double-counted. Refunds remain transaction-level. Opaque calls without child steps, exceptional traces, negative stipend accounting, unknown sources and ambiguous entries fail closed or remain missing. It emits gas categories, policy-only allocation in gas/wei/ETH when resolvable, NE dynamic-stage entries and separately named internal atomic-predicate-site counts.
- web/scripts/scope-phase2-predicates.mjs reuses hashPolicyV2/hashCallsV2 and decodes Transfer/Swap/Approval/Batch moduleData. It publishes an explicit literal field-condition set (typed bounds, token/recipient/spender bindings, native bounds and decoded module fields), source field links and object hash. It excludes authorization commitments and universal implicit validator rules. This is a declared syntactic protocol, not a complete logical model of Solidity or proof that a signature is authentic. Unsupported/noncanonical data and hash mismatches are incomplete. Jaccard deduplicates atoms and repeated instances, uses only complete within-module pairs, and excludes empty unions. Thresholds/addresses stay literal; no semantic redundancy inference is made.
- web/scripts/scope-phase2-run.mjs reuses the existing scenario plan, fixture, builders, prerequisites, prepared sender and receipt timing boundary. --prepare generates a deterministic plan without starting Anvil or making RPC calls. New outputs have exclusive attempt ledgers and journals; existing outputs, frozen artifact paths and aliases into them are rejected. Actual collection requires both --smoke and --execute-approved-measurements, and only six one-repetition cells are enabled. Full collection is not enabled. Separate profile/latency invocations start separate Anvil processes; only latency-mode timers count as EL. Profile rows retain raw trace, receipt fee data and a MISSING_REVIEWED_PC_AND_FRAME_MAPPING marker. No raw trace is automatically advertised as policy-only PEC.
- scripts/paper/analyze_scope_phase2.py validates run journals, identities, protocol/source hashes, warmup separation, trace-analysis hashes, bytecode/outcome pairing and fee units. It reuses Phase 1 parsing/summaries and calls the Node overlap implementation rather than duplicating Jaccard. It reports path-specific EL summaries including median/IQR/P95, transaction gas/fees separately, missing mappings and partial attempts. It makes no ARR/LCR/RC or SCOPE improvement estimate from gas/timing-only smoke records.
- Analyzer tests are web/scripts/scope-phase2.test.mjs and scripts/paper/test_analyze_scope_phase2.py. All fixtures are synthetic; no measured-data file was created by tests.

## Offline commands (safe now)

```sh
node --experimental-strip-types --test web/scripts/scope-phase2.test.mjs
python3 -B -m unittest discover -s scripts/paper -p 'test_analyze_scope_phase2.py' -v
node --experimental-strip-types web/scripts/scope-phase2-run.mjs --prepare --protocol docs/research/scope-phase2-protocol.json --output /tmp/scope-phase2-new-plan
```

The default protocol prepares 180 measured and 30 warmup trials; preparation does not execute them. --prepare --smoke prepares only six trials. A preparation-only schedule was generated at /tmp/intentlock-scope-phase2-prepared-001; it records NOT_EXECUTED.

For previously acquired traces, the offline CLI is:

```sh
node --experimental-strip-types web/scripts/scope-phase2-trace.mjs --input /tmp/reviewed-trace-envelope.json --output /tmp/new-trace-analysis.json
```

Envelope requirements: actual transactionHash and structLogs; complete frame start/end/depth associations with bytecode/codeHash; reviewed per-code PC sites bound to source-map file IDs/ranges; explicit category/entry/predicate review IDs; receipt gasUsed/effectiveGasPrice; separately established intrinsicGas and refundApplied. Mapping completeness flags are review assertions, not inferred proofs. Entries need supported jump/dispatch evidence; atomic checks need individually reviewed JUMPI sites. Unresolved optimized inlining must not be relabelled as an evaluation count. Do not use synthetic test maps as live maps. A trace result must be wrapped with its execution key when passed as a JSON list to --analyses.

## Remaining prerequisites before any first measurement

1. Separate user approval for the six-trial local smoke collection. Full 1,000-scenario execution remains outside this phase.
2. Review the protocol's primary PEC boundary (exclusive validator/outcome opcodes; support readbacks separate), NE dynamic-stage unit, and the explicit literal PO grammar. The implemented overlap is field-condition overlap, not whole-program logical overlap.
3. Verify compiler artifacts/frame identities and prepare reviewed PC/entry/predicate mappings before claiming actual policy-only PEC or complete NE counts. The offline engine supports these inputs, but no live mapping has been certified in this phase. Source-map and refund reconciliation limitations must remain visible.
4. The first smoke run verifies runtime/receipt equivalence, timer metadata and immutable output handling. Only one repetition is enabled; its latency is a diagnostic, not a statistical performance claim. Snapshot RPC success is checked, but richer state/evidence readbacks and explicit reset-equivalence certification are still needed before a larger comparative benchmark.
5. Configure and record any host-local RPC polling changes through a new protocol, not hidden tuning. Preserve separate profile/EL processes and avoid inferring consensus latency.
6. Keep the existing dependency audit findings recorded; dependency remediation requires a separate approved change to the frozen dependency baseline.

## Proposed first measured experiment — NOT EXECUTED

Only after separate approval, from this checkout with the tools activated:

```sh
node --experimental-strip-types web/scripts/scope-phase2-run.mjs --collect profile --smoke --execute-approved-measurements --protocol docs/research/scope-phase2-protocol.json --output /tmp/intentlock-scope-phase2-profile-smoke-001
node --experimental-strip-types web/scripts/scope-phase2-run.mjs --collect latency --smoke --execute-approved-measurements --protocol docs/research/scope-phase2-protocol.json --output /tmp/intentlock-scope-phase2-latency-smoke-001
python3 -B scripts/paper/analyze_scope_phase2.py --profile /tmp/intentlock-scope-phase2-profile-smoke-001 --latency /tmp/intentlock-scope-phase2-latency-smoke-001 --output /tmp/intentlock-scope-phase2-smoke-report-001
```

Each collection is six trials: legitimate transfer on A/B/C/D, overspend on D, and postcondition failure on D. Fixture/prerequisite transactions are excluded. Without a reviewed trace mapping the report deliberately leaves PEC/NE unmeasured; raw receipt gas does not fill that gap. All output paths must be new. No old pilot sentinel or artifacts are removed or reused.
