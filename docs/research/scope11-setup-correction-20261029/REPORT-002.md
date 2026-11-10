# SCOPE V1.1 setup receipt correction — offline validation

Status: **PASS — OFFLINE ONLY.** No Anvil chain was launched, no setup transaction was broadcast, and no selected research transaction was executed. Work stayed on `research/scope`; no production/algorithm changes, dependency upgrades, push or merge.

Successor freeze: **7e4e2f220e32b668b9afbf67cb2b443b15b27ea5cbae311720f35fb8241ae3c5** (`experiment-freeze-002/MANIFEST.json`).

Parent experiment: `985a29f4231c340ddcd4fe2d0cb541b4ac6d382882014dd178f0eebd87f045d7`.
Accepted algorithm candidate: `9cf8cdbfe0389bcd26dd596f4acd1393c444a81f0eb30a93afe3503a8b5b1bc8`.

## Root cause

The original private `setup(session,p,arm,recording)` in `web/scripts/scope11-experiment.mjs` submitted a setup transaction and immediately called `client.getTransactionReceipt({hash})` once. Broadcast acknowledgement does not guarantee immediate receipt visibility. On the preserved second chain, the deployment hash was acknowledged but the lookup returned null; viem threw. That proves incomplete observation, not deployment failure. The retained data cannot determine whether mining or RPC visibility was delayed.

The original runner, its freeze and partial evidence remain byte-for-byte unchanged. In particular, the first V2 research observation remains **222,366 actual receipt gas**; no new performance observation replaces or augments it here.

## Exact patch and files

Three files were added; no pre-existing file was edited:

- `web/scripts/scope11-setup-receipts.mjs`: setup-only single-submission ledger, bounded receipt observation, outcome/evidence classification and receipt/deployment validation.
- `web/scripts/scope11-experiment-setup-v2.mjs`: successor of the original runner. Its setup function delegates to the new helper, retains setup evidence on errors and prepares freeze 002. Its CLI accepts preparation only; exported live execution rejects before any chain lifecycle operation.
- `web/scripts/scope11-setup-receipts.test.mjs`: 29 offline regression/negative tests.

`exact-added-files.patch` is the complete added-file diff. `setup-correction.patch` compares the old and successor runners for review; it is not an instruction to overwrite the frozen original. Documentation, check logs, preservation manifests and the successor freeze live in this new output directory.

## Setup observation method

1. Compute the expected hash from the exact original signed bytes. Consume the per-session setup slot/hash before calling the submission callback. A second attempt using the same slot or hash is rejected, including after timeouts, uncertain submission or persistence failures.
2. Submit those signed bytes once, with a **1,000 ms submission RPC deadline**. Retain expected and acknowledged hashes; mismatch fails closed. Never estimate a new nonce, replace fees or resubmit because a receipt is null.
3. Reuse the unchanged `Timeline` and `observeReceipt` from `scope-phase3-latency.mjs`. Query only the acknowledged original hash, which must equal the computed hash. First query is immediate; later queries start **no earlier than the preceding response + 25 ms**. Observation has a **10,000 ms acknowledgement-anchored deadline**, per-RPC budget **at most 1,000 ms**, at most **401 attempts** and **32 wakeups per wait**. Scheduler wakeups cannot extend the overall budget.
4. Validate the observed receipt and subsequent deployment state under a separate **10,000 ms verification budget**, with per-RPC budgets at most 1,000 ms clipped to the remaining budget. This is a distinct phase, not an extension of receipt observation.
5. Mark confirmation only after every required check passes and retain the raw signed transaction, original/acknowledged hashes, receipt, phase stamps, polls, waits, verification results and failure details. Persistence failure throws with retained in-memory evidence; it does not permit another submission or a success claim. Disk unavailability cannot guarantee durable evidence and remains a fail-closed limitation.

Classifications distinguish `PENDING_RECEIPT_OBSERVATION`, `CONFIRMED`, `FAILED_RECEIPT`, `TIMED_OUT`, `SUBMITTED_BUT_INCOMPLETELY_OBSERVED`, `BROADCAST_ATTEMPTED_OUTCOME_UNKNOWN`, `INVALID_SETUP_EVIDENCE` and `PERSISTENCE_FAILED`. “Pending receipt observation” means absence of a receipt; it does not assert a mempool or mining state.

## Confirmation guards

- Exact receipt/transaction hash, chain ID 31337, canonical block number/hash and transaction inclusion.
- Mined transaction binding to the original signed calldata, nonce, sender, target, value, type-2 configuration, 8M gas limit, empty access list and both 2 gwei fee caps.
- Expected setup block number/timestamp, 30M block gas limit, receipt gas below the 15M target, zero base fee and exact effective gas price.
- Successful receipt, correct predicted deployment address and nonempty runtime code matching the frozen hash at the receipt block. Account deployment also checks the constructor-created validator runtime.
- Owner, validator, pending owner, pause state, quarantine threshold and account CREATE nonce after account deployment; exact mint balance and registered/unquarantined zero-strike agent configuration at the applicable later steps; owner nonce after each step.
- The existing complete post-setup protected-state, all-runtime and reset gates remain in the successor unchanged.

A verified reverted receipt is a failed setup transaction, unlike receipt timeout or RPC failure. Any failed or incomplete guard stops progression.

## Measurement and security preservation

The selected-action measurement block and the original setup signing expression are byte-identical, checked by an automated regression test. The original latency observer, fee helper, V2 account, accepted V1/V1.1 contracts, policy behavior, signed economic inputs, pair order and frozen datasets are unchanged.

Setup uses its own timeline and records under `SETUP_OBSERVATION_SEPARATE_FROM_SELECTED`. It never installs that timeline as the selected-action transport timeline. Setup RPC journals may contribute overhead to setup observation; these timestamps are diagnostic and must not be reported as selected research latency. Receipt visibility is not precise mining time.

## Tests and workflow

- **Foundry: 551 passed, 1 optional opcode recorder skipped.** One thread, fixed accepted fuzz seed, offline compiler, temporary 4 GiB memory limit, zero swap. Copied artifacts/cache and fresh outputs avoid modifying historical compiler evidence. No global internal/opcode tracing.
- **Node: 207 passed, zero failures.** This comprises 170 existing bridge/adapter/coordinator/fee/latency tests, 8 prior selection/fixture tests and 29 new setup tests. The final setup tests were repeated after the preparation-path updates and all 29 passed.
- New tests cover immediate/delayed/multiple-null receipts; replay of the saved absent-then-present visibility pattern; receipt RPC failure and timeout; acknowledgement-anchored timeout exhaustion; reverted deployment; wrong runtime/validator/address/nonce/fees/chain/receipt/block; noncanonical block or missing inclusion; all seven setup steps; bad authorization/mint/agent state; missing evidence; duplicate prevention; persistence failure; uncertain broadcast; nonmonotonic clocks; bounded wakeups; late or missing validation; failed reset; and independently disabled live execution.
- Fixture transport is synthetic. It reuses saved V2 receipts, blocks, transaction bytes and runtime observations, with explicit synthetic authorization/state responses and controlled clocks. No actual delayed mining or network failure was induced on a new chain. V1.1 runtime predictions remain covered by the unchanged context-matched immutable binding tests; the corrected V1.1 live setup path is not yet independently exercised.
- Contract formatting, frontend lint, typecheck and build passed. Local tool versions and binary hashes match the parent environment. Reading `anvil --version` for provenance did not start a chain.

See `validation-summary.json`, `node-summary.json`, individual TAP files, `foundry-tests.json`, and frontend logs. The new freeze binds the validation summary, which hashes the retained check evidence.

## Preservation and freeze

All **2,021 pre-existing protected files** and all Git refs were rechecked unchanged, including the original candidate, prior execution freeze, raw journals, partial report and 222,366-gas observation. The candidate verifier still checks its 167 files and 131 workspace bindings.

Freeze 002 binds 20 workspace source/evidence files, the unchanged parent environment/configuration/input identities, setup observer settings and original prospective six-action order. It includes three read-only source snapshots. Its mode is `OFFLINE_SETUP_CORRECTION_ONLY`; `execution_enabled`, `conformance_authorized` and `research_authorized` are all false. No old research approval is carried forward and no execution approval file is generated.

Complete PEC and whole-program NE remain **N/A**. No new gas, latency, security-rate or comparative-performance measurement is claimed.

## Readiness and next approval

Ready for a separately approved **fresh-chain setup-conformance task**, subject to a narrowly scoped conformance activation tied to this successor freeze and fresh output paths. A suitable next validation is the seven deterministic setup steps on each original V2 and V1.1 fixture, receipt/runtime/configuration checks, protected-state inspection and snapshot/reset verification on disposable loopback-only chains. This need not execute selected research actions.

The current successor intentionally cannot launch that test from its CLI. A future approval must authorize the conformance mode, exact transaction scope and activation binding; the previous six-call research grant must not be reused. Do not enable a research collector or retry/replace the preserved partial pilot under this freeze.

Stopped after offline validation and refreezing. Awaiting the user's next approval.
