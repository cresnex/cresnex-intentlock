# Phase 4 evidence-correction protocol

**Status:** design frozen after the Phase 4 harness and collector pass development validation, and before the final raw evidence run. The freeze manifest will bind this document, workload manifest, collector, test harness, measurement fixtures, source hashes, Foundry config, dependency revisions and tool versions. Any subsequent protocol/source change requires a new run identifier and a new raw run.

## Scope and comparison arms

Retain all 16 Phase 3 scenario identifiers and arms A–F. Preserve V2, V3, SIVA, replay protection, OBER, EBAQ and SCOPE v1.2 source implementations. Phase 4 adds only test-only observation instrumentation, a local receipt-gas fixture and evidence tooling.

Primary comparison is E vs F: both use the same `ContractGuardControlFlowAccount` implementation, `pathGuardEnabled=false`, `internalPathGuardEnabled=true`, same owner/agent keys, signed semantic policy, nonce, mock fixture and initial balances/allowances. The sole intended arm toggle is `outcomeEnforcementEnabled` (`false` for E, `true` for F). A dedicated assertion checks implementation type, owner and all enforcement flags; runtime code hashes differ because constructor immutables are embedded. Accounts have distinct addresses, so EIP-712 digests necessarily differ.

Other arms remain: A research account with all enforcement toggles off; B external call-context profile only; C existing V2 account; D external call-context plus OBER; E adapted internal path only; F adapted internal path plus OBER. A/B/D/E/F use separately labeled research-only code. They are semantic comparisons, not byte-identical implementations of V2.

## Frozen workload

`workload.json` is the frozen denominator/scenario map. It contains only scenario identity, family, test name, nonce, expected role, expected financial-violation status and tagged abnormal-path status. It contains no arm outcomes and is never used to populate observed verdict/state/event/evidence fields.

Each isolated run emits actual returned verdict, nonce state, target-call expectation, strikes, account/recipient balances for every signed asset constraint, all signed allowance values, native-balance constraints, account event mask and violation-record digest. The test suite checks the corresponding Solidity events and storage record before reverting each fixture snapshot; the observation event is emitted after the rollback so it remains in raw Forge output. `vm.expectCall` is armed for every signed target call; the test fails if an explicit target invocation is not observed.

The collector joins observations to the frozen scenario map by nonce, rejects missing/duplicate/unknown rows, validates raw account logs against emitted masks, checks verdict/evidence/record/strike consistency, verifies all six arms and checks equivalent initial policy state and signed constraint values across arms. It derives metrics only from these validated observation events. The A/B controls independently establish that each frozen violation breaches measured policy constraints and each frozen compliant case satisfies them. Expected labels remain separate from observed fields.

## Training and profile freeze

Each test fixture trains B/D or E/F on one benign successful target execution before its held-out trial. It calls the profile-freeze method before the trial and emits the resulting profile digest. The raw run must contain the expected profiles; held-out cases are never added to profiles. The profile is re-created in each isolated Foundry test fixture from the same frozen benign family example. This is per-fixture training from a fixed corpus, not one shared on-chain profile.

Internal profiles are manually instrumented Solidity branch tags and target-level execution digests. They are not bytecode CFG coverage, full call-stack capture or faithful ContractGuard instrumentation. Nested token paths not exposed through explicit account call targets remain a known visibility limitation.

## Metrics

All denominators are frozen case IDs, never rerun counts. Report integer numerators and denominators with each rate.

* Financial-violation recall: validated expected financial-violation cases with observed OBER, call-context, or internal-path rejection event / all 9 frozen financial-violation cases.
* Prevention: those violation cases rejected with measured balances, allowances and native state restored to the measured starting state / all 9 violation cases.
* False-positive rate: frozen compliant cases rejected by a path/outcome guard / all 6 compliant cases. The A/B measured states must independently satisfy the signed constraints.
* Compliant success: frozen compliant cases whose actual arm returned success and whose measured post-state satisfies all signed constraints / all 6 compliant cases.
* Adapted internal-path detection: tagged abnormal financial cases with observed `ResearchInternalPathRejected` / all 7 tagged abnormal financial cases, including the nested-token case.
* Evidence event persistence: detected financial cases with an observed, matching account event in raw Forge logs / detected financial cases.
* OBER record persistence: detected OBER cases with both the OBER event and a nonzero measured violation-record digest / all detected OBER cases.
* Prevention and evidence are separate: a detected event alone is not treated as proof that target balances rolled back or that a violation record persisted.

No confidence intervals or significance tests: each deterministic scenario contributes one case outcome. Repeated tool runs are reproducibility checks, not independent samples.

## Gas protocol

Foundry gas snapshots remain available only as diagnostics; they are **excluded** from comparative gas metrics because arms execute sequentially in shared Foundry test transactions and access warmth is not controlled. The Phase 4 receipt runner measures six mined local Anvil transactions for three matched E/F swap cases (compliant, same-path output shortfall, unseen-compliant flow). Each arm/case gets newly deployed research account and mock fixtures, an independent setup/training transaction sequence, equal initial policy state and a separate execution transaction. Execution receipt `gasUsed` is reported separately from deployment, funding, approval, training and profile-freeze transaction gas. Anvil starts empty on a private ephemeral chain ID 31337, listens only on loopback, and is terminated after collection. No public-network use is permitted.

Receipt gas is limited to this three-case E/F slice; no all-arm/all-family receipt-gas mean is claimed. It is a matched diagnostic sample, not an inferential population estimate. The Phase 4 Foundry result rows leave receipt gas blank outside that receipt slice.

## Instrumented-fixture equivalence

The Phase 4 equivalence test reuses the Phase 3 paired success-path checks for the router, ERC-20 transfer/transferFrom/approval and ERC-4626 deposit/withdraw. It verifies balances, shares, return values and allowances for those tested inputs. This establishes only the tested branches; instrumentation overhead and altered branch behavior remain possible outside them. The receipt-gas harness labels instrumented fixture execution as such and does not subtract mock instrumentation overhead.

## Evidence binding and commands

Before final collection, generate `run-manifest.json` from the finalized protocol, workload, Phase 4 collector/harness, relevant account and fixture sources, `foundry.toml`, remappings, pinned dependency revisions and Forge/Solc/Anvil versions. Freeze its SHA-256 in `run-manifest.sha256`. The collector must reject changed sources or workload/protocol, missing/failed tests, malformed event data, duplicate/missing observations or inconsistent raw logs. After collection, record the raw Forge JSON SHA-256 and freeze-manifest SHA-256 in JSON, table, CSV and validation report. `artifact-manifest.json` records hashes for each generated CSV, JSON, report and SVG, binding the derived files to the raw and frozen inputs.

From the repository root:

```sh
cd contracts
forge fmt --check research/Phase4TrainingControlFlowAccount.sol research/Phase4ReceiptToken.sol test/research/ContractGuardPhase4.t.sol
forge build --force
forge test --match-contract ContractGuardPhase4Test --summary
cd ..
python3 scripts/contractguard/freeze_phase4.py
cd contracts
forge test --json -vvvv --match-contract ContractGuardPhase4Test > ../reports/contractguard-phase4/raw-forge.json
cd ..
python3 scripts/contractguard/run_phase4_anvil_gas.py --out reports/contractguard-phase4/anvil-gas.json
python3 scripts/contractguard/collect_phase4.py --raw reports/contractguard-phase4/raw-forge.json --manifest reports/contractguard-phase4/workload.json --freeze reports/contractguard-phase4/run-manifest.json --anvil-gas reports/contractguard-phase4/anvil-gas.json --out-dir reports/contractguard-phase4
forge test --root contracts --summary
make web-check
```

`run_phase4_anvil_gas.py` refuses to attach to an existing process on its configured port. It starts and stops its own Anvil instance, restricts the listener to `127.0.0.1`, uses only default local test keys and mock/research contracts, and records deployment/setup gas separately. `anvil-gas.json` is an additional post-freeze artifact and is bound into the final evidence manifest by hash.

## Limitations and correction history

Phase 3 used a scenario/arm expected-outcome mapper and its gas means are not reused. Phase 4 replaces row outcomes with emitted verdict/state/event/record observations. The protected-balance V2 test case is corrected in the Phase 4 copy: the prior Phase 3 call supplied the account address instead of the token address in that arm's policy. Phase 1–3 source/result artifacts remain unchanged; the Phase 4 result is a fresh analysis and is not forced to match previous metrics.

The mock workload is curated, small, and deterministic. Authorization is semantically matched but account addresses/domains differ. Solidity branch tags do not represent all EVM control flow. Balance and allowance capture covers signed policy assets, not every possible external state surface. The local receipt sample covers only E/F swaps. No result is directly compared to ContractGuard's published 83.3% recall, and no faithful reproduction or universal security claim is made.
