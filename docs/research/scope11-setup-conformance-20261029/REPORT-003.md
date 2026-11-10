# Original V2 / SCOPE V1.1 real-Anvil setup conformance

**PASS — 14 setup transactions confirmed; zero selected research transactions.** Two fresh owned loopback chains were used sequentially. No retry, resubmission, additional cohort or research measurement was performed.

Accepted correction freeze: `7e4e2f220e32b668b9afbf67cb2b443b15b27ea5cbae311720f35fb8241ae3c5`.
Setup-only activation: `e7958ab3b08d6b901565fead7d4478bf824d90e6beef116bf9a691d6d5b7ec0f`.

## Gates and environment

The complete accepted freeze ID, its 20 workspace bindings, three source snapshots, original candidate verification (167 frozen files / 131 workspace bindings), compiler artifact settings and pinned dependency/tool identities passed before startup and again on execution. The accepted freeze itself remained offline-only and unchanged; a new explicit setup-only activation authorized this task.

Solidity 0.8.26+commit.8a97fa7a; optimizer 200; viaIR; Cancun. Foundry/Anvil 1.7.1 commit 4072e48705af9d93e3c0f6e29e93b5e9a40caed8; Node 22.22.2; viem 2.55.8. OpenZeppelin e4f70216d759d8e6a64144a9e1f7bbeed78e7079 and forge-std 77041d2ce690e692d6e03cc812b57d1ddaa4d505 remain pinned and clean. Binary hashes matched the accepted environment.

Each owned process had a verified PID/listener at 127.0.0.1, chain ID 31337, Cancun, no fork, genesis timestamp 1700000000, zero base fee and 30M block gas limit. Disposable mnemonic roles and mock assets only. A temporary 4 GiB MemoryMax / zero-swap scope contained one coordinator and one chain at a time.

The activation permits only V2 then V1.1, seven frozen owner setup packets per arm, 14 maximum and zero selected transactions. The authorization counter is consumed before broadcast. Extra/selected/duplicate or wrong-arm packets and expanded/research-mode grants were rejected by offline tests.

## Actual setup transactions

Receipt gas and all timing below are **setup conformance diagnostics**, not research gas results or selected-action latency. Blocks 1–7 have the prescribed timestamps 1700000001–1700000007. All receipts succeeded.

| Arm | Owner nonce / block | Setup step | Receipt gas | Queries | Submission ms | Receipt observation ms | Verification ms |
|---|---|---|---:|---:|---:|---:|---:|
| V2 | 0 / 1 | DEPLOY_ACCOUNT | 6,625,162 | 1 | 16.086635 | 1.829999 | 24.292272 |
| V2 | 1 / 2 | DEPLOY_MOCK_TOKEN | 488,558 | 1 | 5.380950 | 0.751155 | 4.871913 |
| V2 | 2 / 3 | DEPLOY_MOCK_TOKEN | 488,582 | 1 | 4.680543 | 0.850968 | 5.220305 |
| V2 | 3 / 4 | DEPLOY_MOCK_TOKEN | 488,594 | 1 | 4.799813 | 0.808642 | 4.756606 |
| V2 | 4 / 5 | DEPLOY_ROUTER | 180,528 | 1 | 4.574396 | 0.781127 | 4.229931 |
| V2 | 5 / 6 | MINT_INPUT | 68,073 | 1 | 3.936873 | 0.933642 | 5.792330 |
| V2 | 6 / 7 | REGISTER_AGENT | 47,290 | 1 | 3.668751 | 0.743468 | 6.742610 |
| V1.1 | 0 / 1 | DEPLOY_ACCOUNT | 6,668,919 | 2 | 14.182958 | 29.155188 | 27.075470 |
| V1.1 | 1 / 2 | DEPLOY_MOCK_TOKEN | 488,558 | 1 | 4.595450 | 0.665793 | 4.458011 |
| V1.1 | 2 / 3 | DEPLOY_MOCK_TOKEN | 488,582 | 1 | 5.380451 | 0.904975 | 5.183455 |
| V1.1 | 3 / 4 | DEPLOY_MOCK_TOKEN | 488,594 | 1 | 4.382653 | 0.990606 | 5.823892 |
| V1.1 | 4 / 5 | DEPLOY_ROUTER | 180,528 | 1 | 3.929873 | 0.500792 | 4.900934 |
| V1.1 | 5 / 6 | MINT_INPUT | 68,073 | 1 | 4.451943 | 0.859000 | 3.934752 |
| V1.1 | 6 / 7 | REGISTER_AGENT | 47,290 | 1 | 3.683842 | 0.806609 | 4.371263 |

All signed/mined setup transactions were type 2, chain ID 31337, value zero, gas limit 8M, empty access list, maxFeePerGas and maxPriorityFeePerGas both 2 gwei. Receipt effective gas price was 2 gwei with actual zero base fee; every block remained below the 15M gas target. Original signed bytes, receipts, block/transaction records, runtime validation and RPC transcripts are retained.

### Original transaction hashes

| Arm | Owner nonce | Transaction hash |
|---|---:|---|
| V2 | 0 | `0x34cc7cd4dd8522022195d89f5ef05a9621c8ab66ccc49b3b2126c6c1e8836999` |
| V2 | 1 | `0x108e73703a6be961b374c4696a95444f76b3ff47a742bca8ba7fa1654c9d7b14` |
| V2 | 2 | `0x40349e67cdd97458cba1cc60adfed57fa459b3a132fecab209516e0d4fcc2839` |
| V2 | 3 | `0x5d9c0e37cb61dfb5a8493959e6fa6ece146fe910270c7622e26e30cb72a88bc5` |
| V2 | 4 | `0x84fc2e0c4624917b19ec01087d817aea41e6f1077ecd248eaa95c5bb592d47f5` |
| V2 | 5 | `0x2bd9e1cf435e0fe9da71263922067bbfdddff19933aa53360b2b6f43eaf27086` |
| V2 | 6 | `0xadaf9132a555a3d6347b3dcf3c13bff535f23b7e8031020a23854e0ae15b9c87` |
| V1.1 | 0 | `0xd1420f93e65cc4c05a0afc0c2f63c2e8039d4c75e0b7b837a679058799795850` |
| V1.1 | 1 | `0x108e73703a6be961b374c4696a95444f76b3ff47a742bca8ba7fa1654c9d7b14` |
| V1.1 | 2 | `0x40349e67cdd97458cba1cc60adfed57fa459b3a132fecab209516e0d4fcc2839` |
| V1.1 | 3 | `0x5d9c0e37cb61dfb5a8493959e6fa6ece146fe910270c7622e26e30cb72a88bc5` |
| V1.1 | 4 | `0x84fc2e0c4624917b19ec01087d817aea41e6f1077ecd248eaa95c5bb592d47f5` |
| V1.1 | 5 | `0x2bd9e1cf435e0fe9da71263922067bbfdddff19933aa53360b2b6f43eaf27086` |
| V1.1 | 6 | `0xadaf9132a555a3d6347b3dcf3c13bff535f23b7e8031020a23854e0ae15b9c87` |

Hashes for identical mock deployment/mint/register packets repeat across the two isolated chains as expected. This is deterministic fresh-chain setup, not a retry on a previous chain. Each hash was submitted exactly once per approved fixture.

## Receipt-polling observations

**15 receipt queries**, comprising 13 immediately available receipts and one deployment requiring two queries. There were **one null response, zero RPC errors, zero timeouts, zero failed receipts and zero rebroadcasts**.

The SCOPE V1.1 account deployment reproduced the relevant visibility case on a fresh chain: hash `0xd1420f93e65cc4c05a0afc0c2f63c2e8039d4c75e0b7b837a679058799795850` was acknowledged, first receipt query returned null, and the next query confirmed the same original hash. No transaction was replaced or resubmitted.

Its observer measured 29.155188 ms from acknowledgement to receipt observation. The next query began **26.226304 ms after the prior response**, satisfying the 25 ms not-before rule. The first requested 25 ms sleep woke after **24.567731 ms**; the deadline-based implementation correctly performed one additional requested 1 ms sleep (observed **1.374685 ms**). Total response-to-wait-end was **26.209149 ms**. Two wakeups stayed below the 32-wakeup limit; no busy-wait or deadline extension occurred.

The 10-second observation deadline remained anchored to acknowledgement; per-receipt RPC budgets stayed at most 1,000 ms. No live deadline exhaustion was induced; negative/timeout handling remains covered by offline tests. Each receipt is followed by separate bounded verification with its own explicit 10-second budget. Raw phases, poll deadlines, requested/observed sleeps and validation timestamps are retained per setup row.

These observations demonstrate receipt visibility handling and bounded early-wakeup correction in this run. They do not establish precise mining latency or selected-action execution latency. Setup RPC/journal overhead is part of these setup diagnostics; selected measurement instrumentation was never started.

## Deployment identities and runtime verification

Deterministic addresses in both isolated fixtures: account `0x5fbdb2315678afecb367f032d93f642f64180aa3`; constructor-created validator `0xa16e02e87b7454126e5e10d957a927a7f5b5d2be`; input `0xe7f1725e7734ce288f8367e1bb143e90bb3f0512`; output `0x9fe46736679d2d9a65f0992f2272de9f3c7fa6e0`; filler `0xcf7ed3acca5a467e9e704c703e8d87f634fb0fc9`; router `0xdc64a140aa3e981100a9beca4e685f962f0cf6c9`. All actual deployment addresses matched.

| Arm | Account runtime Keccak-256 | Validator runtime Keccak-256 |
|---|---|---|
| V2 | `0xe506b0e4d7b0ccb350695d73fe7fb6880c8686ccf015a40d12f8630875139643` | `0xe72f24a890c76ff8423dc37f248b70bf40b5b7c4c80c8548d8cbe15f9278c346` |
| V1.1 | `0xc69a53693784b1375091ffa8c7ede546cbed1d81cc9b261fc2b2e35fca2ef31e` | `0x440fb32b135d6f42905af1e754136552d7ea682813f238095866ade174462a1e` |

All mock/router runtime hashes also matched the context-correct frozen predictions. The account/validator hashes intentionally differ between V2 and V1.1. Full hash maps are in each implementation result. Deployment receipt/transaction hashes, canonical block identity and transaction inclusion were checked independently of event labels.

## Initialized protected state and resets

- Owner and validator matched the deterministic fixture; pending owner was zero, paused false and quarantine threshold 3. Agent was registered, unquarantined, with zero strikes.
- Owner nonce 7; agent nonce 0; account CREATE nonce 2. Intent nonces 11001, 11002 and 11003 all remained unused, checked through getters and compiler-backed raw mapping slots.
- Account input balance/supply: 1,000,000,000,000 raw mock units. Output and filler supplies/balances remained zero; router/recipient balances zero; all monitored allowances zero. No Swap, approval call from the account, or intent execution occurred.
- Owner and agent native balances were normalized to 10^22 test wei as in the approved fixture; account native balance zero. Configuration, raw declared storage, all monitored token balances/allowances, replay state and initialized protected-state projections matched across arms. Full global state roots are not claimed equivalent because deployed code and block history differ.
- Fixture snapshot/revert acknowledged true and reproduced the initialized projection/runtime map. This immediate fixture snapshot check is not a policy-rollback test.
- A second, nontrivial reset returned each chain to its predeployment genesis snapshot: block 0, absent account/validator/mock/router code, restored balances and EOA/contract nonces. Complete captured genesis projections matched.
- Both owned processes logged STOP with exit code 0, no signal. No dirty chain was reused.

No authorization, balance, allowance, runtime, nonce or reset discrepancy was found. These setup checks do not exercise authenticated policy violations, rollback, evidence persistence under attack or quarantine transitions. They do not certify security-rate metrics.

## Validation, evidence and preservation

This task passed **152 relevant offline Node tests**, including the four new setup-only activation tests and 29 accepted setup-observer tests, plus fee, deadline, latency, adapter and bridge regressions. Contract formatting, frontend lint/typecheck/build passed. No Solidity source changed; the accepted correction package’s 551-passing/one-skipped Foundry evidence remains preserved, and its compiler/runtime identities were verified for this deployment.

An independent post-run offline audit rechecked original signed setup packet identities, seven owner broadcasts per chain, receipt-poll spacing, runtime maps, equivalent initialized projections, genesis restoration and clean process lifecycle. It found zero selected transactions.

Raw results: `run-001/V2-RESULT.json`, `run-001/V1_1-RESULT.json`, `run-001/RESULTS.json`; complete RPC/process logs and startup provenance sit alongside them. `AUDIT.json` contains the independently checked setup/timing summary. `activation-001/MANIFEST.json` and `APPROVAL.json` document the exact setup-only authorization.

All **2,208 pre-existing protected files** and Git refs remain unchanged, including the original candidate, correction/experiment freezes and preserved partial **222,366-gas** research observation. No historical branch, production security source or frozen data was modified. Nothing was committed, pushed or merged. The retained Node module-type warning is unrelated to conformance; it did not require a dependency or configuration change.

## Research readiness

**The deployment/setup observation blocker is resolved for both implementations in this conformance run.** The existing three-pair/six-selected-transaction research design can proceed to separate approval. This result does not supply any missing V1.1 selected receipt gas or paired performance result.

Before research execution, a new approval-scoped research activation/freeze must bind the accepted setup correction, this actual conformance evidence, the unchanged exact six-action selection/order and fees/latency methodology, and fresh output paths. The setup-only activation cannot authorize selected actions, and the frozen successor research runner remains disabled. The original partial run must remain separate and unchanged; no silent rerun, replacement or pooling is authorized.

A prospective six-action research run requires six fresh fixtures (42 setup transactions) as already specified, not reuse of these now-reset/disposed conformance chains. It must preserve the original V2/V1.1 comparisons, fixed selected inputs, stop-on-first-failure rule and no retries. No new scenario or algorithm change is needed to resolve the setup blocker.

Complete policy-only PEC and whole-program NE remain **N/A**. There is no claim of general gas superiority, statistical significance or research measurement completion. Stopped after setup validation; awaiting separate research approval.
