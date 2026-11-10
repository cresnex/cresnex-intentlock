# SCOPE V1.1 exploratory Swap evaluation — stopped partial run

**Status: STOPPED_NO_RETRY. One of six approved selected transactions executed; no matched pair completed.** This is preserved research evidence, not a successful six-transaction evaluation. No V1.1 selected transaction was submitted. Further execution requires separate approval.

Candidate freeze: `9cf8cdbfe0389bcd26dd596f4acd1393c444a81f0eb30a93afe3503a8b5b1bc8`.

Execution freeze: `985a29f4231c340ddcd4fe2d0cb541b4ac6d382882014dd178f0eebd87f045d7` (`experiment-freeze-001/MANIFEST.json`). Source/input/environment hashes and explicit six-only approval are preserved there. The candidate and earlier Transfer primary endpoint remain unchanged.

## Pre-execution validation

- Branch `research/scope`; baseline HEAD `60fcd0a715fe4dd05bcf0771d69b5e99c775857f`. All Git refs unchanged; no commit, push or merge.
- Accepted candidate verifier: 167 frozen files and 131 workspace bindings passed, including the read-only guards.
- Solidity 0.8.26+commit.8a97fa7a, optimizer 200, viaIR, Cancun; Foundry/Anvil 1.7.1 commit 4072e48705af9d93e3c0f6e29e93b5e9a40caed8; Node 22.22.2, viem 2.55.8. Executable hashes match the candidate provenance. OpenZeppelin e4f70216d759d8e6a64144a9e1f7bbeed78e7079 and forge-std 77041d2ce690e692d6e03cc812b57d1ddaa4d505 remain pinned and clean.
- Final Foundry run: **551 passed, 1 optional opcode recorder skipped**; one worker, fixed frozen fuzz seed, 4 GiB memory limit, zero swap. Original 520 normal tests retained. Added readiness suites have 31 passes: seven focused tests plus 24 inherited regressions.
- Readiness tests cover malformed dynamic offsets/lengths/aliasing, ABI boundary cuts, high address bits, full-account witness ordering, duplicate constraints retaining stricter financial postconditions, and oversized-array rejection/fallback. These are substantial finite checks, not an exhaustive proof over all calldata.
- Existing Node bridge/adapter/fee/latency/coordinator regressions: 170 passed; final new activation/fixture tests: 8 passed. New negative tests reject unapproved order/budget/mode/hash, wrong signed nonce/input/fees/signer/chain, wrong runtime/immutable context, incorrect state/reset and fork/environment configurations.
- Formatting under contracts/foundry.toml, frontend lint (zero warnings after cleanup), typecheck and production build passed. An initial format check from the repository root used the wrong configuration and reported dependency formatting differences; no dependencies were edited. An initial sandbox preparation attempt returned EPERM for subprocess execution; preparation succeeded under the approved host scope before any selected action.
- Compiler-generated storage layouts match; `usedNonces` is slot 6 in both implementations. Context-matched runtime templates and immutable IDs independently reconstruct the frozen predicted hashes. Both arm ABIs encode identical proposed selected calldata, and on-chain V2 policy/call/intent hashes plus owner recovery passed before action 1.

## Exact approved order and observed disposition

| Order | Selected action | Actual receipt gas | Outcome |
|---:|---|---:|---|
| 1 | scope11/swap-k2-early/V2 | 222,366 | Legitimate success; state and reset verified |
| 2 | scope11/swap-k2-early/V1.1 | N/A | Not submitted: its first setup receipt was unavailable |
| 3 | scope11/swap-k8-late/V1.1 | N/A | Not started after stop |
| 4 | scope11/swap-k8-late/V2 | N/A | Not started after stop |
| 5 | scope11/reject-missing-input-k8/V2 | N/A | Not started after stop |
| 6 | scope11/reject-missing-input-k8/V1.1 | N/A | Not started after stop |

| Pair | V2 receipt gas | V1.1 receipt gas | Absolute / percentage saving |
|---|---:|---:|---|
| swap-k2-early | 222,366 | N/A | N/A — incomplete pair |
| swap-k8-late | N/A | N/A | N/A — unexecuted |
| reject-missing-input-k8 | N/A | N/A | N/A — unexecuted |

There were **seven confirmed successful setup transactions, one submitted setup transaction with incomplete receipt observation, one selected research transaction and zero retries**. Total broadcasts: nine. Setup observations are excluded from selected gas/latency. No incomplete observation was replaced with success.

## Stop condition and root cause

On chain 2, the owner nonce-0 SCOPE V1.1 account-deployment setup transaction was acknowledged as:

`0xd1420f93e65cc4c05a0afc0c2f63c2e8039d4c75e0b7b837a679058799795850`

Its single immediate `eth_getTransactionReceipt` returned null. viem raised `TransactionReceiptNotFoundError`; the runner stopped, retained the raw signed setup transaction/hash and null RPC response, and closed that chain. Classification: **SETUP_SUBMITTED_BUT_INCOMPLETELY_OBSERVED**, not unsent and not a proven deployment revert. Mining completion versus RPC visibility cannot be resolved from the retained observations.

The narrow setup path incorrectly assumed that broadcast acknowledgement made a receipt immediately available. The selected-action path already uses the validated bounded receipt observer and did not make that assumption: action 1 also initially returned a null receipt and then completed through the approved 25 ms polling method. This is direct evidence for an observation-handling discrepancy, not evidence of an algorithm or contract failure.

No selected action for chain 2 or any later action was attempted. No patch, replacement freeze, chain restart, transaction resubmission or retry was performed after the stop.

## Completed action: gas, fees and latency

Transaction: `0x9b9494a73e5129bb0c534dcc76c6d425b8084d6434047ff94717a11973e839e3`.

Actual type-2 receipt gas: **222,366**. Both signed fee caps: **2 gwei**. Actual base fee: **0**; effective price: **2 gwei**. Actual paid fee: **444,732,000,000,000 wei (0.000444732 test ETH)**. Gas limit: 8,000,000; access list empty; value zero; chain ID 31337; outer agent nonce 0. Full actual signed bytes, decoded transaction, receipt and block are in `run-001/1-V2-observation.json`.

| Timing quantity | Observed milliseconds | Definition |
|---|---:|---|
| Preparation | 59.032325 | preparation_start → preparation_end |
| Signing (within preparation) | 0.656007 | signing_start → signing_end |
| Submission | 4.999873 | broadcast_start → RPC acknowledgement |
| Receipt observation | 34.142469 | acknowledgement → receipt_observed |
| Broadcast to receipt observation | 39.142342 | broadcast_start → receipt_observed |
| Fee validation | 4.782233 | fee_validation_start → fee_validation_end |
| Protected post-state validation | 149.914840 | post_state_validation_start → post_state_validation_end |
| Total processing | 252.912009 | preparation_start → post_state_validation_end |

All raw monotonic phase timestamps are retained. There were two receipt queries: absent then present. The next query began **25.357817 ms** after the preceding response, satisfying the 25 ms not-before rule. One wait requested 25 ms; observed wake duration 25.166569 ms, response-to-wait-end 25.342986 ms. No early wake, RPC failure, receipt timeout or 32-wakeup exhaustion occurred for this action. Offline negative tests cover those cases; they were not induced on the live chain.

The observer and timeouts are unchanged. Journal buffering and sinks reject writes while the timeline is active; the retained persistence record confirms flushing after timing ended. Receipt timing measures RPC visibility, including scheduling and polling, **not precise mining time**. Total processing includes many protected-state RPC reads and does not mean contract execution time. One unpaired observation supports no latency comparison.

## Actual protected-state checks

For action 1, all six expected runtime hashes matched, including account, validator, input/output/filler mocks and router. Owner, agent, pending owner, validator, unpaused state and quarantine threshold matched the frozen fixture. The chain was owned Anvil, chain ID 31337/Cancun, bound only to 127.0.0.1, no fork, with disposable test roles and mock assets.

- Account mock-input balance: 1,000,000,000,000 → 999,900,000,000.
- Router input: 0 → 100,000,000; recipient output: 0 → 2,000,000,000,000,000,000.
- Output supply increased by that exact output; other monitored balances, filler state and all monitored allowances retained expected values. Final account→router allowance was zero.
- Intent nonce 11001: unused → used, verified by getter and compiler-backed raw mapping slot. Other declared intent nonces stayed unused; agent EOA nonce 0 → 1; owner EOA nonce remained 7; account CREATE nonce remained 2.
- Agent stayed registered, unquarantined, zero strikes. Declared account storage and empty evidence record were unchanged; exactly the expected account success event was present. No violation or rollback was exercised, so rollback/evidence-failure behavior is N/A for this action.
- Native agent balance decreased by precisely the receipt fee; other declared native balances matched their expected values.
- Block 8 timestamp 1700000100, zero base fee and frozen fees verified. Snapshot revert returned true, and the complete declared pre-state, header, balances/allowances, nonces and runtime hashes were restored. Both owned chains later exited with code 0.

**Cross-arm outcome/economic equivalence is N/A.** The raw row's `outcome.economic_equivalence: true` field records agreement with the expected fixture projection for that single action; it must not be interpreted as a completed A/B comparison. No V1.1 deployed-runtime, selected outcome or reset validation was completed after chain 2 setup stopped.

## Foundry versus receipt gas

The preserved corresponding V2 development case `swap-2-early-fallback` measured **198,482 external account-call gas**, versus this action's **222,366 whole-transaction receipt gas**, a difference of **23,884 gas**. These differ in boundary, fixture and refund accounting; they are not paired measures of SCOPE savings.

The actual 2,180-byte selected calldata implies **36,584 Cancun intrinsic transaction gas** (21,000 plus zero/nonzero calldata charges; empty access list). Adding that to the historical account-call figure does not reproduce the receipt: residual **−12,700 gas**. Refund treatment, transaction-level warmness, call-envelope costs and differing exact fixture context have not been independently reconciled; do not label that residual as policy gas or a measured refund. Historical V1.1 call gas 197,311 is not a substitute for the missing receipt.

Complete PEC, whole-program NE and precise mining latency remain **N/A**. No ARR/LCR/RC population denominator, policy overlap study, gas superiority, statistical significance or general security equivalence follows from this run.

## Files and remaining work

New implementation files: `web/scripts/scope11-experiment.mjs`, `web/scripts/scope11-owned-anvil.mjs`, `web/scripts/scope11-experiment.test.mjs`, `contracts/test/research/Scope11EvaluationReadiness.t.sol`. The execution sources are now bound by the immutable experiment manifest; do not edit them without a successor freeze. Existing timing/fee helpers, production contracts, accepted V1/V1.1 sources and all earlier evidence were unchanged.

Evidence: `run-001/RESULTS.json`, individual raw RPC journals (including setup signed bytes and receipts), action-1 preflight/observation/reset, action-2 failure, process logs and `PARTIAL-ANALYSIS.json`. Test/configuration evidence is alongside them. All **1,914 pre-existing protected files** and all Git refs were independently rechecked unchanged.

**Next engineering task proposed for separate approval:** correct only the setup receipt-observation assumption. Reuse the existing bounded, direct 25 ms deadline observer in a setup-only timeline outside selected measurement intervals; preserve submission hashes and distinguish incomplete setup visibility from deployment failure. Add deterministic null-then-visible, deadline/RPC-failure, incomplete-receipt and no-resubmission tests. Do not change selected fees/payloads, observation method, scenarios or contract behavior. Refreeze the runner and obtain separate approval for a fresh six-action successor run; keep this partial run intact and do not silently pool or replace it.

Only after all three pairs complete under a validated successor setup path should a repeated, predeclared experiment be proposed. Such an experiment must specify fresh-chain repetitions, counterbalanced order, denominators/exclusions and appropriate paired uncertainty analysis in advance. No further live execution is authorized or performed here.
