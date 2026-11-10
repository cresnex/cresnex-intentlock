# State-transition and invariant review

## Exact scope and mechanism

The adapter pins the accepted readiness seal a6f6a77918fe59831a8d76b99347e390cbc78e74812c4c6f100f9ce20d21615d, all source-bound expected packets, candidate 9cf8cdbfe0389bcd26dd596f4acd1393c444a81f0eb30a93afe3503a8b5b1bc8, compiler 0.8.26+commit.8a97fa7a /200 optimizer runs/viaIR/Cancun and the existing runtime prediction/layout proof. Equivalent addresses and EIP-712 domain are used on different isolated chains; account/immutable-validator runtime hashes differ by arm as declared. No owner-signature bypass is introduced: only the exact auth fixture intentionally recovers the wrong test key, while the outer signer remains the registered agent.

Inputs, calls, policy commitments, dual ABI encoding, signature role, outer nonce and frozen type-2 2-gwei caps must match the exact sealed packet. Calls cannot be reordered. Scope is six sequence instances in the sealed order, not a selectable broad security suite. No reset between steps; full snapshot reset and verified shutdown are required before advancing to the next arm/cohort. Fresh pre-submission snapshots must equal the previous accepted post-state. Missing observations and mismatches stop progress.

| Cohort | Per-arm expected transition | Protected economic obligations |
|---|---|---|
| Auth (41001) | EOA nonce 0→1; intent remains unused; strikes 0/evidence 0 | Exact owner error; token/native-account/allowance state unchanged; only EOA fee changes |
| Replay (42001) | Legitimate step consumes intent/EOA 0→1; identical intent with EOA nonce 1→2 rejects | First Swap exact debit 100m and intended mint 2e18; second no further economic effect, strike or record |
| Containment (51001..51004) | EOA 0→1→2→3→4; first three intents used, last unused; strikes 1→2→3→3; quarantine false→false→true→true; records 1→2→3→3 | Three exercised inner failures restore protected token/allowance state; subsequent valid action denied; earlier evidence remains |

Receipt status is not the outcome classification. Auth/replay/quarantine are expected status-0 root rejections. Contained postcondition violations have status 1, false outer return and the recomputed outer record key. Ordinary target failure, precondition rejection and postcondition rollback have distinct diagnostic classifications; unsupported outcomes are rejected, not relabelled as an approved case. Wrong-recipient behavior in this mock is **MinOutputNotMet**, with output provisionally minted to the router; it is not the WrongRecipient enum merely because of the scenario name.

## Independent readback checks

For all nine declared role/contract addresses, retain native balances and EOA/contract nonces. For input/output/filler tokens, read supply, every monitored balance and every monitored owner/spender allowance. Read ownership, pending owner, immutable validator, pause/threshold, registered/strike/quarantine state, every planned intent nonce and every prospective evidence record. Full record fields/key are recomputed; previous records must persist. Separately read account slots 0..15, compiler-backed packed agent/nonce/evidence slots, token balance/allowance/supply slots and stateless-router sentinel slots. Compare raw storage to the getter projection. This is a declared mock-specific storage scope, not enumeration of every possible mapping key or arbitrary malicious-target storage.

Gas charges and submitting nonce progression are intentional envelope effects. Every included transaction must reconcile agent balance decrease with receipt gas×effective price; all other monitored native balances remain unchanged. Paired semantic comparison excludes differing paid fees and runtime identity while independently verifying both. Reset comparison retains full native balances, block identity and runtime hashes, not just token state.

## Rollback evidence

Require actual root return and isolated-call revert data, correct PolicyViolation enum/hash and exact ordered target inputs. Raw opcode traces track entered CALL/STATICCALL frames from pre-op stacks. For applicable violations require input debit/credit and output supply/recipient provisional SSTORE values in token frames below the isolated self-call, followed by isolated REVERT and root normal completion; final protected state must be restored. Boolean flags or receipt labels cannot replace these checks. Account events, record keys and quarantine event ordering are independently checked against storage.

Raw trace responses must be complete, transaction/block bound, collected after selected timing, within 100,000 entries/16 MB, and use the supported mock CALL/STATICCALL frame model. Unsupported opcodes, incomplete frames, wrong slots/values, missing writes/revert or inconsistent call/opcode traces fail. This validates fixture structure; no live trace was captured this task. A future owned-process driver must record original RPC request/response provenance and independently confirm decoder compatibility. It must not manufacture traces or infer precise mining time.

## Failure and recovery

Preparation consumes an exact slot. Broadcast attempts and acknowledgements have separate states; an unknown response is BROADCAST_ATTEMPTED_OUTCOME_UNKNOWN, an acknowledged hash with missing receipt is SUBMITTED_BUT_INCOMPLETELY_OBSERVED. Failures retain original expected hash, signed input and partial observations and block later actions. Wrong acknowledgements, inconsistent state, failed reset/shutdown and persistence errors are fatal; no retry or same-instance recovery is allowed. An offline fixture can be corrected and rerun as a new test, never as replacement research evidence.

The replay driver buffers journals in memory and flushes after replay validation. It does not create measurement intervals or collect new latency. Supplied timing records must pass the unchanged deadline-based observer validator (25 ms scheduling, existing timeout/wakeup limits). No change to live timing boundaries is implemented. The future injected transport must retain existing RPC/readback deadlines and failure telemetry before a live capability is reviewed.

## Unsupported or not certified

No live support is claimed yet. Third-party sender cases, malformed ABI/boundaries, call/policy substitutions as selected actions, ordinary target failures, precondition violations, residual allowances, administrative recovery, nonstandard/reentrant/gas-sensitive targets and additional modules remain outside the exact 14-action plan. Some have existing contract tests, but neither diagnostic recognition nor those tests authorizes live enrollment.

The full security batch still needs a reviewed owned-process driver/capability, immutable approval-scoped execution freeze, real-Anvil readback/trace-format/reset conformance and source/environment verification. The old collectors remain unchanged and cannot authorize these new actions. Complete PEC, whole-program NE and precise mining latency remain N/A; no focused security-population rates are certified.
