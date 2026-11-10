# Proposed first real-Anvil sequence conformance — NOT APPROVED OR EXECUTED

## Smallest multi-step check

Propose **replay cohort only**, in its sealed order: entire V1.1 sequence then entire V2 sequence. Two fresh disposable 127.0.0.1 chains /seven deterministic owner setup transactions each /two agent actions each = **14 setup +4 diagnostic selected =18 total broadcasts**. No auth/containment action, benchmark result or retry is included. This is a proposal requiring separate approval and live-driver review, not a runnable grant.

Exact inputs are the existing `security-fixtures.json` replay rows:

1. `replay/legitimate-first`: intent nonce 42001, agent EOA nonce 0, block 8/time 1700000100; frozen 8-asset late-witness Swap; approve 100000000; router input 100000000/output 2000000000000000000/intended recipient/behavior Valid=0.
2. `replay/same-intent-next-eoa-nonce`: identical EIP-712 manifest, owner signature and executeIntent calldata; agent EOA nonce 1, block 9/time 1700000101. Expected NonceAlreadyUsed status 0, not an RPC nonce failure.

Both caps remain 2 gwei, type 2/gas limit 8M/value 0/access list empty/chain 31337, no public fork, disposable test roles/mock assets. Exact serialized bytes/hashes and per-arm runtime hashes remain in the accepted fixture; do not regenerate new inputs silently.

## Required implementation/review gate before that run

1. Keep this offline adapter sealed and review a minimal separate owned-Anvil conformance driver. Reuse startScope11Anvil, setup submission ledger/receipt observer, fixed-fee guard, Timeline/observeReceipt and BufferedJournal. The new adapter currently rejects live modes unconditionally; this task creates no activation grant or live CLI. Any successor activation must pin only these two steps/two arms and no research mode.
2. Bind source/compiler/dependency/environment hashes and both runtime maps. Verify loopback listener/PID ownership/no fork and fee fields. Record the exact deterministic setup; observe original deployment hashes without resubmitting. Restore owner/agent test balances using the accepted setup plan, then verify a block-7 fixture snapshot.
3. Verify EIP-1898 support, actual getter/raw storage projection and bounded injected RPC/readback behavior. Capture canonical receipt/transaction/block, source-aware call trace, complete phase timestamps and protected snapshots. Trace capture is outside timing; do not launch a trace inside receipt observation.
4. Before each step, verify current state/nonce/block and exact signed input. Preserve state between the two actions. Confirm first legitimate economic effect and intent consumption; second exact replay error, retained first effect, no extra strike/evidence and EOA nonce 2.
5. Revert to the exact initial snapshot only after the sequence; verify block/native/token/storage/nonces/code; verify genesis cleanup and clean process shutdown. Stop on any guard failure; retain hashes/partial records, no retry or subsequent arm.

## Acceptance and next stage

All four diagnostic dispositions, packet bindings, isolated initial states, receipt/trace classifications, protected projections, nonce progression and both resets must pass. Receipt gas is integration diagnostic only; precise mining time, PEC and whole-program NE remain N/A. Any failed observation is a failure, never a successful replacement.

Passing replay conformance alone does **not** validate the provisional-write/record/quarantine path. A separately approved containment-only conformance (four actions per arm, 8 selected +14 setup) is still needed before claiming real adapter coverage of rollback/evidence/quarantine. Authentication rejection also needs a matched diagnostic check before complete live coverage. Do not silently combine these follow-ups or enable the complete 14-action research batch. All later grants require explicit scope/freeze review.
