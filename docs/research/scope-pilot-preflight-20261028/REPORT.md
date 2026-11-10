# Conditional A/D pilot preflight — STOP before research transactions

**The latency pre-execution gate failed. No research pilot was executed.** There were zero new research transactions, zero setup transactions and zero new Anvil chains. The conditional approval was not activated, and no research-pilot approval receipt was created.

Work remained on `research/scope`. The approved freeze remains unchanged:

`f7e4e5c927829fbed8952ddcaa5c7ab84acdffcd180230f9b53b97cbcb2bb0a0`

## Findings

### The 4-second path is polling-sensitive; actual execution duration remains unresolved

The saved conformance records show this ordered RPC behavior:

| Existing diagnostic | First receipt | First block-number check | Transaction lookup | Later receipt | Recorded total ms |
|---|---|---:|---|---|---:|
| `legitimate/c0/AD/A` | Missing | 19 | Mined in 19 | Available in initial callback | 14.616055 |
| `legitimate/c0/AD/D` | Missing | 18 | Pending | Available after block polling advances to 19 | 4,024.068868 |
| `legitimate/c1/AD/D` | Missing | 18 | Pending | Available after block polling advances to 19 | 4,019.590364 |
| `legitimate/c1/AD/A` | Missing | 19 | Mined in 19 | Available in initial callback | 9.645496 |

These are **previous conformance observations, not new research samples**. The raw ordered observations are extracted in `saved-conformance-rpc-patterns.json`.

The pinned Viem `waitForTransactionReceipt` first queries the receipt, then uses `watchBlockNumber` with `emitOnBegin: true` and a **4000 ms** polling interval. If the initial callback still observes block 18 and a pending transaction, the next block check waits one polling interval. A's initial callback already observed block 19; D's did not. Replacement-detection RPCs also occur on the pending path. A null receipt alone does not prove this long wait: both A and D initially returned null, but their first block observations differed.

An offline logical-clock replay calls the **installed pinned Viem implementation**, with local mock methods and no transport. It confirms:

- A-like initial receipt miss followed by an already visible block 19 can resolve in the initial callback.
- D-like mining visibility at simulated 20 ms is observed by this client at 4000 ms.
- D-like mining visibility at simulated 3990 ms is also observed at 4000 ms.

This is a client scheduling demonstration, **not measured mining or execution performance**. It proves that the four-second client observation does not identify when mining completed. The same observation can hide very different underlying times. The saved journal lacks per-RPC start/end timestamps and an independent mining-visibility observation, so it cannot distinguish a small timing race amplified by polling from a substantial underlying execution/availability delay. It would be unjustified to call D's 4 seconds EVM execution time, or to subtract 4000 ms and label the remainder execution time.

### A frozen exclusion is contradicted by the implementation

The freeze's `measurements.timing_exclusions` includes **`file writes`**. The actual call path does synchronous file writes inside the timed await:

1. `web/scripts/scope-phase3-v2-driver.mjs` starts `io.clock()` before `request("eth_sendRawTransaction", ...)`, then awaits `waitForTransactionReceipt`, and reads the end clock only after the waiter returns.
2. `web/scripts/scope-phase3-owned-anvil.mjs` parses/recover-verifies the signed transaction before its `fetch`, and calls `append(...)` after parsing each RPC response but before returning it.
3. `web/scripts/scope-phase3-comparative-runtime.mjs` routes that transport append into the bridge's journal callback.
4. `scripts/paper/comparative_bridge.py` supplies a callback that calls **`appendFileSync`**.

Therefore submission and receipt-polling journal writes, serialization and related client work are inside the elapsed interval. Pre-broadcast transport parsing/signer verification is inside it too. This is not a reason to weaken those checks; the frozen measurement description must accurately represent or separate them. File-write time need not explain the four-second gap for this to be a real protocol inconsistency.

## Exact measurement-boundary audit

| Stage | Current relation to total clock | Independently recorded duration |
|---|---|---|
| Fixture deployment, native normalization, pre-state and authorization checks | Before start | N/A |
| Nonce/base-fee preparation and explicit type-2 signing | Before start | N/A |
| Pre-submit parent/base-fee recheck and signed-input journal entry | Before start | N/A |
| Transport-level transaction parsing and signer verification | After start, before broadcast | N/A |
| JSON serialization, local HTTP submission and response parsing | Inside | N/A |
| Local mining / transaction availability | May overlap client waiting | N/A; fixed block timestamps are not wall-clock durations |
| Receipt RPCs, block polling, replacement-detection RPCs and timer waits | Inside | Only polling interval and ordered calls known; no individual durations |
| Synchronous transport RPC journal writes | Inside, contrary to frozen exclusion | N/A |
| Receipt formatting/waiter return and end clock | Inside | Total monotonic ns/ms only |
| Mined-fee verification and economic post-state readbacks | After end | N/A |
| Snapshot revert, reset readback and cleanup | After end | N/A |

The total stopwatch value is preserved as a real client-side elapsed observation. The invalid claims would be that it excludes all file writes or isolates contract execution time. It is not yet a suitable basis for an execution-path latency comparison.

## Other gates

**Unchanged request/environment gate: PASS.** The existing environment manifest was regenerated read-only and compared exactly to the frozen manifest. Toolchain versions, compiler settings/artifacts, installed lockfile, execution-source hashes, fee-sensitivity review hash, runtime hashes, chain configuration, signatures, calldata, actors, amounts, nonces and timestamps remain bound to the same request. No refreeze or protocol modification was performed.

The selected-action fee settings remain type 2, chain 31337, gas 8,000,000, empty access list, zero value, `maxFeePerGas = maxPriorityFeePerGas = 2,000,000,000 wei`. The unchanged saved conformance still passes the full request/result validators and independent evidence tests. Actual signed/mined field checks and strict fee-mismatch rejection remain intact.

**Prior local-isolation conformance gate: PASS for existing evidence only.** The accepted records still validate their disposable PID-owned `127.0.0.1` chains, no public fork, mock assets, exact economic effects/nonces and four isolated resets. No claim is made that new chains or resets were exercised during this preflight: none were launched because the latency gate failed.

**Latent measurement consistency / attribution gate: FAIL / unresolved.** In-clock file writes violate the frozen exclusion, and available timestamps cannot resolve the execution-versus-observation delay. The conditional pilot must stop here.

## Proposed correction — requires separate approval, not implemented

Limit the next engineering task to latency instrumentation and offline validation:

1. Preserve all enforcement, exact action inputs, fee settings, selection/approval gates and original observations.
2. Buffer original timed RPC observations in memory and persist them after the end clock, including an error/finally flush. Persist the approved context, signed inputs and pre-state before starting. Do not perform synchronous file writes in an interval declared to exclude them; mark any crash/incomplete evidence explicitly.
3. Add monotonic start/end fields for preparation, signing, transport validation, broadcast request/response, each block/receipt RPC, observed timer waits, total receipt observation, fee/post-state checks and reset. Mark uninstrumented stages N/A. Keep guards intact; make client overhead explicit rather than silently deleting validation.
4. Separate **client-observed submit-to-receipt latency** from mining/receipt-availability bounds. Define exactly which processing is included. Pure EVM execution milliseconds stay N/A without independent node-side evidence.
5. Propose a fixed, identical receipt-observation methodology for both arms, with timestamped availability observations and a documented polling/detection error bound. A shorter fixed polling interval may reduce quantization, but changing 4000 ms requires protocol review, a new freeze and renewed approval; do not change it under the current hash. Any separate observer must also have declared overhead and must not silently alter the experiment.
6. Offline-test delayed mining visibility, initial null receipts, client guard overhead, logging delay, delayed RPC responses, error paths and incomplete observations. Confirm that writing/verification work outside the declared interval cannot contaminate it and that unavailable subdurations are not invented.
7. Likely files: `scope-phase3-owned-anvil.mjs`, `scope-phase3-v2-driver.mjs`, `scope-phase3-comparative-runtime.mjs`, `scope-phase3-fixed-fees.mjs` (phase markers only if necessary), `scope-phase3-comparative-bridge.mjs`, `scripts/paper/comparative_bridge.py`, and their tests/readers. No production contract changes.
8. Freeze the reviewed methodology and source/environment hashes in a new version. Seek separate approval for only the same selected A/D **conformance diagnostics** to establish timing behavior before renewing research-pilot execution. Do not add security cohorts or benchmark pairs.

No correction, new diagnostic action, polling change or research transaction was executed under this task.

## Requested pilot report status

| Requested result | Status |
|---|---|
| New A/D paired research gas observations/differences | N/A: pilot did not execute; diagnostic gas must not be relabeled as research |
| New research fees, signed inputs, receipts and latency | N/A: no selected research transaction |
| New research economic post-state, nonce/replay and reset observations | N/A; existing conformance remains valid, separately labeled |
| Latency suitability for larger repeated experiments | Not ready until corrected, refrozen and causally validated |
| Complete policy-only PEC | N/A: no independent certification |
| Whole-program predicate NE | N/A: no independent certification |
| Security-comparison claims | Not established; legitimate-only actions cannot prove attack/rollback/evidence/quarantine rates; A and D have different protection mechanisms |

Whole-transaction receipt gas remains a distinct available metric in the previous diagnostics, not complete policy-only PEC. Counts of selected transactions or emitted events are not whole-program policy NE. A larger study also requires explicit cohort applicability, denominators and security gates; no SCOPE implementation, full-corpus execution or improvement claim was made.

## Checks and preservation

- **3/3 offline pinned-library logical-clock replay tests passed.** The simulated times are test inputs, not research data.
- **11/11 existing saved-conformance evidence tests passed**, including rejection of mismatches and misuse of conformance-only approval for research execution.
- Current frozen request and complete prior conformance validation passed. Current environment/source hashes match.
- Only new preflight report, extraction and test artifacts were created. Production code, frozen evidence, prior reports and historical branches were not modified. No dependency, system configuration, push or merge was involved.

See `gate-result.json`, `saved-conformance-rpc-patterns.json`, `pinned-library-source-hashes.json`, test logs and `preservation.json`. Stop pending separate approval for the proposed instrumentation correction.
