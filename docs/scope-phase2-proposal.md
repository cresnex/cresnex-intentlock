# Phase 2 proposal — PEC, NE, PO and EL

2026-10-25. Branch: research/scope. Preparation only; implementation and push await approval. Phase 1 is accepted. Production contract sources, authorization, isolated rollback, persistent evidence and quarantine remain unchanged. No dependencies were installed and no system configuration was modified during this inspection.

## Environment findings

The running terminal is VS Code Flatpak com.visualstudio.code on Freedesktop SDK 25.08. Both flatpak-spawn and host-spawn exist. A read-only `flatpak-spawn --host sh -lc` successfully reached Fedora 44 Workstation and could read this checkout.

| Check | Flatpak terminal | Fedora host |
|---|---|---|
| forge / cast / anvil | Absent from PATH | Absent from login PATH |
| node / npm | Absent from PATH | Absent from login PATH |
| Python | Available | /usr/bin/python3 |
| Package manager | No dnf/sudo in this runtime | /usr/bin/dnf available |

Host rpm queries report nodejs, nodejs22, nodejs24, npm and foundry uninstalled. No matching executables were found in checked alternatives: ~/.foundry/bin, ~/.nvm, ~/.local/share/fnm, ~/.cargo/bin, ~/.local/bin, ~/.local/share/mise/installs, ~/.asdf/installs, /opt/nodejs, /opt/node, /usr/local/bin. This is evidence of missing tools, not solely sandbox PATH isolation; it does not rule out arbitrary custom locations elsewhere. No host binary or version was available to validate against the lock.

Both git submodules are uninitialized (leading '-' in git submodule status). web/node_modules is absent. Use the host execution bridge for a future approved setup/run rather than modifying Flatpak overrides, shell startup files or system package configuration.

## Required dependencies (setup needs separate approval)

Reuse scripts/paper/toolchain-lock.json exactly:

- forge/cast/anvil 1.7.1, commit 4072e48705af9d93e3c0f6e29e93b5e9a40caed8.
- Node 22.22.2; npm 10.9.7; Python >=3.10 and Git.
- solc 0.8.26+commit.8a97fa7a; optimizer=true, runs=200, via_ir=true from contracts/foundry.toml.
- forge-std gitlink 77041d2ce690e692d6e03cc812b57d1ddaa4d505 and OpenZeppelin e4f70216d759d8e6a64144a9e1f7bbeed78e7079.
- Existing web/package-lock.json via npm ci; viem 2.55.8 is already declared. No additional npm/Python research package is proposed.
- Local Anvil/RPC only, Cancun hardfork, chain 31337, existing fixture timestamp and local test roles. No public-network key or RPC required.

Recommended setup, if approved later: download verified official pinned binary distributions into a project-local ignored tool directory; obtain the exact matching solc; initialize the two pinned submodules; run npm ci in web. Resolve official asset URLs and checksums for review before executing installation; do not substitute Fedora's current package versions or silently update locks. No installation commands have been executed. A PATH change should be scoped to the one host subprocess, never persisted. Local tool paths and downloaded compiler versions must be included in run provenance.

Approved setup would include these exact dependency commands (not executed):

```sh
git submodule update --init --recursive -- contracts/lib/forge-std contracts/lib/openzeppelin-contracts
npm --prefix web ci
```

Foundry/Node/solc download commands are deliberately not finalized until their exact official assets/checksums and the installation location are approved. Tools remain a prerequisite; approval of code alone must not be interpreted as approval to install them.

## Measurement design

### PEC — policy-only gas and ETH

Reuse the current fixture, transaction builders, receipt collection and source-map trace resolver. Collect new measurements; never retrofit policy-only gas onto the old pilot. Keep ordinary receipt gas as a separate total-transaction category. Foundry test-function snapshots remain regression evidence, not PEC.

Proposed policy boundary: validateShape; validateCalls; _validateStatefulPolicy; _validateOutcomes, including validateOutcome and policy-attributable balance/allowance/oracle reads. Separate pre-execution state snapshots used solely by outcome validation as policy-support readback. Exclude signature/nonce authorization, target workload CALL subtrees, durable evidence/strike/quarantine writes and fixture/deployment costs. Report stages separately and show both narrow validator-only and broader policy-support totals; preregister which becomes the primary PEC before collection.

Use debug_traceTransaction, compiler build-info/source maps and call-depth/PC ranges. Account for exclusive opcode costs and child frames once; never blindly sum CALL gasCost (forwarded gas can be double-counted). Separate intrinsic/calldata cost, gross execution, refund effects, policy/support, authorization, workload and unassigned cost. Report source-attribution coverage. Validate accounting against a known synthetic trace and actual frame/receipt totals, with explicit intrinsic/refund treatment. Optimized via-IR inlining/shared PC ambiguity, unavailable gas accounting, or an unexplained residual makes policy-only PEC unavailable, not zero. Do not modify source or compiler optimization to force attribution.

Persist receipt effectiveGasPrice. Report total transaction fee = receipt.gasUsed * effectiveGasPrice in wei and exact decimal ETH. Any attributed policy-gas times effectiveGasPrice is a cost allocation, not an independently billed fee; identify gross/net/refund conventions. Anvil's local fee is a local experiment cost, not a mainnet estimate. No current exchange rate or fiat conversion is needed.

### NE — actual evaluation counts

Preregister the unit: one dynamic entry into a declared policy-stage function. Report counts per function and per transaction, plus the sum of stage invocations; do not call that sum distinct policies or predicate checks. The proposed set is validateShape, validateCalls, _validateStatefulPolicy, _validateOutcomes and nested validateOutcome. Preserve zero counts when execution demonstrably never reaches a stage. Record entered/completed/reverted status, including repeated calls and early exit. Baseline A/B/C stage definitions are separate and must not be assumed equivalent to D.

Reuse the same trace and source/frame resolver as PEC. Function entry counts require validated entry/jump evidence; source-line hits or opcode totals are not invocation counts. If inlining prevents sound identification, report unresolved counts and stop that metric until a separately approved research-only diagnostic method exists. Do not add counters to deployed production contracts. Begin with D/V2; V3 has additional authentication/gate behavior and is a later separate stratum.

### PO — explicit predicate sets and Jaccard

Add a versioned protocol for the unit (one unique signed policy instance), exact atomic predicate grammar and supported modules. First slice: V2 Transfer, Swap, Approval and Batch, matching existing pilot builders. Extract from decoded IntentTypesV2.Policy and signed manifest/calls only where the protocol explicitly includes them; tag authorization commitments separately so they cannot inflate policy overlap. Verify bindings with existing hash helpers. Record source object hash and predicate-to-field/validator mapping.

Canonical atoms include typed asset/spender/recipient identities, operators, exact integer limits and units. Normalize address casing and array/set ordering; deduplicate identical atoms. Preserve literal bindings and thresholds; do not equate different addresses or infer semantic range intersections. Examples: (asset,token,maxSpend,<=,amount) and (allowance,token,spender,maxFinalAllowance,<=,amount). Include module/call/recipient/native constraints only according to the explicit grammar. Unsupported moduleData, malformed or mismatched bindings, and missing required constraints make the extraction incomplete; do not publish its Jaccard score.

For complete sets P_i and P_j, J=|intersection|/|union|. Average equally over eligible unordered pairs of unique policy instances, excluding repeat executions and N/A entries; stratify by module/compatibility. Define empty/empty as N/A and report excluded-pair counts. Publish both pair matrix and mean, with eligible/total pairs and protocol hash. Syntactic overlap is not proof of policy redundancy, conflict or SCOPE optimization. Do not infer sets from names, policy hashes or scenario labels.

### EL — reproducible local execution latency

Reuse prepareMeasuredOuterTransaction and sendPreparedMeasuredTransaction from paper-measured-transaction-executor.mjs. Preserve the frozen timer: monotonic nanoseconds immediately before sending an already-signed raw transaction through receipt availability; report milliseconds. Exclude signing, fixture deployment, prerequisite/reset work, post-state reads, tracing, analysis and disk output. Persist receipt polling interval/transport settings because polling contributes to observed latency. This is local RPC latency, not consensus latency.

Proposed small new run: PILOT-01 on A/B/C/D, PILOT-03 on D and PILOT-05 on D (six baseline/path cells). Five separately labelled warmups, then 30 measured repetitions per cell (180 measured transactions; 30 warmups), using preregistered seeded interleaving. Restore a validated snapshot, prerequisites, balances, nonces, timestamp and storage state for each trial; EVM warm storage state resets per transaction, while host/compiler/process caching remains a separate warmup effect. Never pool attack and legitimate paths or count repeated timings as independent attack scenarios.

Collect EL in a trace-free Anvil process. Collect PEC/NE in a separate fresh trace-enabled process using the same fixture/inputs; pair by logical scenario/seed rather than asserting identical gas/state across incompatible settings. Record and compare bytecode, settings, call/policy hashes and final outcomes across modes. Persist OS/CPU/load, tool builds, RPC polling, seed/order, warmups, repetition, timestamps and timing resolution. Retain unresolved failures and partial runs, use exclusive output creation and immutable attempt ledgers, and forbid overwriting the frozen pilot or deleting its no-retry sentinel.

## Exact proposed file changes

No production .sol file, existing frozen script, toolchain lock or paper-artifacts file changes.

| File | Proposed purpose |
|---|---|
| docs/research/scope-phase2-protocol.json | Versioned boundaries, NE units, PO grammar, cells/order/repetitions, units and run schema |
| web/scripts/scope-phase2-trace.mjs | Read-only gas attribution and dynamic stage-entry analysis, importing existing trace/source-map utilities where exported |
| web/scripts/scope-phase2-predicates.mjs | Complete typed condition-set extraction, binding checks and Jaccard matrix |
| web/scripts/scope-phase2-run.mjs | New immutable run lifecycle; imports existing fixture, builders, prerequisites and measured sender; separate profile/latency modes |
| web/scripts/scope-phase2.test.mjs | Offline gas-accounting, counting, predicate and run-safety tests |
| scripts/paper/analyze_scope_phase2.py | New-schema aggregation using Phase 1 summary/evidence helpers where compatible; no change to frozen pilot analyzer contract |
| scripts/paper/test_analyze_scope_phase2.py | Aggregation, denominator, provenance and missing-measurement tests |
| docs/scope-phase2-usage.md | Commands, setup provenance, limitations and reproducibility |

Before implementation, check utility exports and source-map completeness. If reuse needs a change to a frozen helper or production code, stop and propose that scope separately. The old measured writer cannot run on research/scope and must not be bypassed. New measurements use fresh directories outside paper-artifacts, with a distinct PHASE2_MICROBENCH dataset role and source/protocol/tool hashes. Phase 1 report and accepted pilot remain intact.

## Commands after setup and implementation approval

All commands below are proposed, not executed. Use a Fedora host terminal with the pinned tools on its temporary PATH, from [LOCAL_PATH] A Flatpak terminal can use `flatpak-spawn --host sh -lc` around the same commands; this needs no system overrides. Choose a fresh output path on every run.

Existing checks:

```sh
git branch --show-current
git submodule status
forge --version
cast --version
anvil --version
node --version
npm --version
forge fmt --root contracts --check
forge build --root contracts --build-info
python3 -B scripts/paper/reproduce.py --stage versions
forge test --root contracts
npm --prefix web run test:sdk
npm --prefix web run lint
npm --prefix web run typecheck
npm --prefix web run build
node --experimental-strip-types web/scripts/paper-pilot.mjs --validate paper-artifacts/runs/pilot-measured-bbff857
python3 -B -m unittest discover -s scripts/paper -p 'test_analyze_scope_baseline.py' -v
```

Future proposed interfaces (files do not exist yet):

```sh
node --experimental-strip-types --test web/scripts/scope-phase2.test.mjs
python3 -B -m unittest discover -s scripts/paper -p 'test_analyze_scope_phase2.py' -v
node --experimental-strip-types web/scripts/scope-phase2-run.mjs --mode profile --protocol docs/research/scope-phase2-protocol.json --output /tmp/intentlock-scope-phase2-profile-001
node --experimental-strip-types web/scripts/scope-phase2-run.mjs --mode latency --protocol docs/research/scope-phase2-protocol.json --output /tmp/intentlock-scope-phase2-latency-001
python3 -B scripts/paper/analyze_scope_phase2.py --profile /tmp/intentlock-scope-phase2-profile-001 --latency /tmp/intentlock-scope-phase2-latency-001 --output /tmp/intentlock-scope-phase2-report-001
```

## Validation and approval gates

1. **Setup gate:** separate approval for pinned tool downloads, submodule initialization and npm ci. Verify versions, commit IDs, compiler build/flags, lockfile and bytecode hashes. Default compiler downloads by forge build also require that setup approval. No system changes proposed.
2. **First implementation slice:** offline trace/predicate analyzers with hand-audited fixtures before any run. Test nested CALL costs without double-counting, refunds/residuals, internal-call entry counts versus line hits, early rejection/reentry/loop cases, unresolved inlining, Jaccard 0/1/1/3, duplicate/order/case normalization, unequal threshold/address atoms, empty/unsupported policies and binding mismatch. Unknown extraction/attribution must fail closed or remain missing.
3. **Measurement gate:** demonstrate reproducible reset and byte-identical deployed contract code. Run a minimal single-repetition smoke collection before the proposed 180-trial latency collection. Trace acquisition occurs outside EL and in a separate process. Match rows to receipts, scenario/seed/protocol and immutable output ledgers; verify evidence with existing observation/evidence tools.
4. **Acceptance:** exact evaluation-unit counts where resolvable, reconciled category accounting or explicit PEC gaps, ETH from actual effectiveGasPrice, pair eligibility and canonical predicate provenance, separate warmup/measurement rows and EL summaries (N, median, IQR, P95, min/max). Repeated analysis of fixed inputs must be byte-identical; repeated live timings are expected to vary and must not be forced to match.
5. **Preservation:** rerun Phase 1 tests and baseline hash checks; all original 333 tracked regular files unchanged. Retain coverage compilation failure as a separate known issue. No SCOPE improvement claims, full-corpus claims, production-security changes, commits/merges/pushes are part of this proposal.

Next approval should distinguish (A) dependency setup, (B) offline implementation, and (C) new local measurement collection. Nothing beyond this proposal is implemented in Phase 2.
