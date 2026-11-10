# State-transition, provenance and guard review

## Exact four-action procedure

Order: V1.1 legitimate execution, V1.1 replay; close/reset that chain; V2 legitimate execution, V2 replay. Intent nonce 42001 and owner signature/calldata are identical for both steps and both arms. The two submitting EOA nonces are 0 and 1; the second transaction has a different outer signature/hash and reaches contract replay protection. Blocks 8/9 and timestamps 1700000100/1700000101 are frozen. Each arm has its own verified block-7 initial fixture.

The legitimate operation approves 100,000,000 raw input units and requests the existing mock Swap with output 2,000,000,000,000,000,000 to the intended recipient. Account input becomes 999,900,000,000, router input 100,000,000, output recipient/supply 2e18, final allowance zero. The intent is used and EOA nonce becomes 1. Replay is expected to revert with the exact NonceAlreadyUsed error and status 0: intent remains used, no further economic effect, EOA nonce becomes 2. Strikes remain zero, quarantine false and stored evidence empty throughout. Paid transaction fees and EOA nonce changes are verified envelope effects, not forbidden economic effects.

EIP-712 digest, call/policy commitments and signature roles are verified off chain and against contract hash getters. The selected EIP-1559 transaction is signed using the existing local-test signer and compared byte-for-byte to the frozen signed packet. Type 2, chain 31337, 8M gas limit, both caps 2 gwei, zero value and empty access list cannot drift. Runtime hashes differ between account/validator implementations as declared; economic inputs and relevant initial state remain equivalent.

## Native funding discrepancy found during preparation

The accepted older offline fixture assumed zero recipient native balance. Preserved real-Anvil setup evidence actually records **10,000 test ETH (10^22 wei)** for the recipient, the third default Anvil test account. Both accepted V2 and V1.1 genesis/setup readbacks agree. The new driver freezes those actual native starting balances; it does not send extra funding transactions or change recipient state. Owner/agent funding uses only the already approved deterministic setup operations.

The old adapter/fixture and accepted evidence were not edited. The successor replay guard strictly checks the actual initial native map and requires every monitored non-agent native balance to remain unchanged. Agent balance must decrease by receipt gas × effective gas price exactly. Before any full-cohort live adapter is enabled, its hardcoded older native-funding assumption needs a separately reviewed successor boundary correction; passing this replay driver does not establish full-cohort readiness.

## Readbacks and classification

Reuse EIP-1898 blockHash/requireCanonical queries and a final canonical block check. Inspect all declared token balances, supplies, allowances, native balances, relevant EOA/contract nonces, ownership/pause/threshold/agent state, all planned used nonces and prospective evidence getters. Independently compare raw compiler-layout slots to getter projections. Readback operations have a hard 10-second phase deadline and 1-second per-RPC bound; receipt observation retains its existing 10-second deadline, 25 ms not-before scheduling and bounded early-wakeup handling. No timeout extension or transaction resubmission occurs.

Success requires exact state transitions plus the actual outer return and IntentExecuted event. Replay requires the actual root revert data, no mutation/isolated frame, no events and unchanged protected state except EOA nonce/fee. Receipt status alone is insufficient. Canonical transaction/receipt/block identities, actual mined fee fields and frozen runtime hashes are checked. Call-tracer and opcode-tracer return data must agree and be bound to the same requested transaction. Trace capture is read-only and outside selected timing. The driver makes no rollback-containment claim from this replay-only cohort.

## Failure, preservation and cleanup

Every raw setup or selected packet is consumed once by a serial, concurrency-safe scope gate before submission. Unknown submission response and acknowledged-but-incompletely-observed submission remain different states. A null setup receipt triggers bounded queries of the original hash only. Missing, failed or contradictory receipts, nonce drift, missing traces, state changes, failed resets, bad approvals and persistence failures stop the arm and all subsequent actions. All four planned slots retain a disposition, including unexecuted slots after failure. Failure output retains signed inputs, expected/acknowledged hashes, raw receipts where available, partial states, polling/timing evidence and cleanup errors. No research observation is retried or silently replaced.

After the complete two-step sequence only, revert to the exact fixture snapshot and compare all readbacks, then revert to genesis and compare code/balances/latest and pending nonces/block. Close the owned process and independently verify PID absence plus listener absence. On failure perform cleanup only, never a later arm. Output directories must be new children of the dedicated diagnostics root; existing outputs and symlink roots are rejected.

Buffered journals exclude file writes from measured intervals. Submission, receipt observation and total processing remain separately defined by the unchanged observer. Preparation performs actual local signing; post-state validation completes before its closing timestamp. Trace retrieval follows timing. Receipt visibility is not precise block inclusion; precise mining latency remains N/A.

## Offline proof boundary

The in-memory transport does not prove current Anvil EIP-1898 support, current listener/process lifecycle, actual mining or actual receipt gas for these four transactions. It replays historical setup responses and generates synthetic selected responses. An independent real-Anvil conformance run is still required and must stop on any incompatible format/invariant. The driver validates only the declared mock-specific state scope, not every possible storage key or arbitrary malicious/reentrant token/target. No full policy-only gas attribution or whole-program predicate counting is added.
