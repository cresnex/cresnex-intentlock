# Approval-scoped comparative bridge: offline validation

Work is confined to `research/scope`. No new Anvil session, comparative measurement, SCOPE implementation, push or merge was performed. Complete policy PEC and whole-program predicate NE remain N/A. The default mode is synthetic and cannot use the real backend.

## Implementation

- `web/scripts/scope-phase3-comparative-bridge.mjs`: exact selection, frozen request, operational approval receipts, paired preconditions, state/effect/authorization/receipt/timing validation, single-use isolated resets and fail-closed journaled execution.
- `web/scripts/scope-phase3-comparative-runtime.mjs`: deferred owned-loopback transport reusing the existing A and V2/D adapters, fixture recipes, signer and timing driver. B/C remain available in the underlying coordinator but are excluded from this proposed allowlist.
- `web/scripts/scope-phase3-comparative-fixtures.mjs` and bridge tests: deterministic synthetic state transitions and corruption tests. Synthetic gas/timing constants are test inputs, not estimates.
- `scripts/paper/comparative_bridge.py`: fresh-directory CLI, pinned environment verification and freezing, offline validation, separately gated future conformance/pilot commands.
- `scripts/paper/scope3_comparative.py` and its tests: independent validation reusing the existing security-transition and receipt/timing validators; eligibility overlay retains all 192 pair slots.

The frozen request includes the source/plan hashes, pinned tool versions and dependencies, compiler optimizer/via-IR settings, artifact hashes and runtime hashes, exact deployment transactions, deterministic test identities, full selected calldata/signatures, nonces and timestamps, chain parameters, expected block environments and measurement definitions. Python version, CPU model, architecture and kernel are included. Port/PID and raw RPC lifecycle provenance are captured dynamically in a future authorized run; no external endpoint is accepted.

`freeze-002` is the current frozen request; `offline-002` contains the corresponding four synthetic observations, append-only raw journal and independent validation report. `freeze-001`/`offline-001` are retained earlier offline iterations; their frozen source hashes intentionally prevent current execution. They are not research evidence or replacement samples. Only templates with `approved: false` are delivered. Approval receipts are operational attestations, not cryptographic proof of human consent.

## Exact-input D readiness and equivalence

Both selected D packets were regenerated through `bindCase` and match the prepared plan's calldata and destination exactly. Their original V2 packet hashes intentionally differ from the parent plan's packet hashes: the latter includes `from`. Both schemas are preserved. See `freeze-002/d_readiness.json`.

**Actual selected-input D conformance is NOT_RUN.** Prior real-D tests used different inputs and cannot satisfy this gate. The new runtime normalization and selected-input A/c1 path are offline-validated only and require a separately approved four-call conformance run. Any discrepancy excludes the result and stops the session; it is never retried as a replacement sample.

The selected transfer amounts are 1,000,000 and 1,001,000 mock-token units. Same inner calldata, nonce, timestamp, owner/agent, balances, allowances and initial financial projection are required within each pair. Baseline A signs nonce/expiry/agent but does not bind the same action/policy protections as D. D additionally enforces registered-agent, signed calls/policy, financial outcomes, evidence and quarantine. Outer calldata, authorization scope, runtime/storage/CREATE nonce, full state roots and prior-header fee environments differ. Those differences are explicit; this is a secondary common-action engineering comparison, **ineligible for the primary V2/SCOPE 10% endpoint or any security-equivalence claim**.

Individual native fee debits are checked before pair post-effects are compared with the fee difference removed. Pre-state native balances must be identical. Nonces begin unused, agent outer nonce 0, owner outer nonce 18, block 18/time 1700000018. Every arm gets its own disposable chain and reset verification. All protected token balances, allowances, observed nonces, identity/configuration and containment/evidence fields must match the expected transition. This pilot does not exercise attack cohorts; their existing acceptance gates remain unchanged and are not inferred from legitimate success.

## Eligibility

`freeze-002/eligibility_matrix.json` lists all 192 pair slots and exclusion reasons:

| Category | Slots | Bridge status |
|---|---:|---|
| Unsupported/non-equivalent by design | 104 | N/A; original reason retained |
| Selected A/D legitimate contexts | 2 | Proposed, not approved; exact-input live conformance missing |
| Other conditional comparisons | 86 | Outside allowlist |
| Currently eligible live comparisons | 0 | Collection disabled |

Existing same-input conformance classifications remain unchanged: 13 ABC c0 common-action checks, 39 unexecuted ABC prepared inputs, 36 D-inclusive prepared inputs pending, 104 N/A. Offline binding checks promote none of these to actual observations. Unsupported precondition, postcondition/evidence/quarantine and target-failure comparisons retain their original semantic exclusions.

## Proposed smallest paired pilot — NOT EXECUTED

Four calls, two distinct controlled amounts, counterbalanced order, no warmups:

1. `legitimate/c0/AD/A`
2. `legitimate/c0/AD/D`
3. `legitimate/c1/AD/D`
4. `legitimate/c1/AD/A`

The two contexts demonstrate bridge orchestration and diagnostic receipt gas/latency only. They provide no confidence-bound or reduction claim. They do not replace the protocol's 200 paired high-overlap contexts. Setup is 18 excluded transactions per fresh chain: 72 per four-arm run. A future conformance run also uses four selected calls; it is separate from any later approved pilot and is not pooled with it.

Reproduce offline validation from the repository root, using an unused directory:

```bash
. ../toolchain/env.sh
python3 -B scripts/paper/comparative_bridge.py validate-offline \
  --request docs/research/scope-comparative-bridge-20261028/freeze-002/request.json \
  --output docs/research/scope-comparative-bridge-20261028/offline-review-001
```

Only after **separate approval for selected-input conformance**, create a matching human approval receipt from `freeze-002/conformance_template.json`; do not edit the frozen template. Proposed command:

```bash
python3 -B scripts/paper/comparative_bridge.py execute-selected-conformance \
  --request docs/research/scope-comparative-bridge-20261028/freeze-002/request.json \
  --approval /tmp/scope-selected-conformance-approved.json \
  --output docs/research/scope-comparative-bridge-20261028/selected-conformance-001
```

After that passes, **separate approval for the four-call pilot** and a matching receipt from `pilot_template.json` are required:

```bash
python3 -B scripts/paper/comparative_bridge.py execute-pilot \
  --request docs/research/scope-comparative-bridge-20261028/freeze-002/request.json \
  --approval /tmp/scope-paired-pilot-approved.json \
  --conformance docs/research/scope-comparative-bridge-20261028/selected-conformance-001/result.json \
  --output docs/research/scope-comparative-bridge-20261028/paired-pilot-001
```

Neither approved receipt exists. An unchanged current environment/source request, working loopback process/listener inspection, test-only accounts/mock tokens, exact initial headers/runtime hashes and a successful independent conformance report are prerequisites. A mismatch stops execution. Source or environment changes require a fresh request and renewed scope approval, never editing an existing evidence directory.

## Limitations

No comparative costs or latency results were collected. Full PEC, policy-only certified attribution, whole-program NE, ARR/LCR/RC population rates and SCOPE improvements are N/A. No attack containment claim follows from this legitimate-only selection. Runtime state readbacks cover declared protected fields, not all chain storage. Existing Anvil uses `--steps-tracing`; no trace RPC occurs during timing, but server instrumentation and receipt polling affect latency and must remain fixed. Local CPU contention and OS scheduling are not eliminated. The bridge records a simultaneous engineering gas/timing diagnostic, not the primary protocol's separate large collection. Live errors, reset failures, missing receipts and non-equivalence must retain original observations and all four enrolled slots; no replacement successes are allowed.

## Validation results and preservation

- Bridge suite: **25/25 passed**, including deterministic positive execution and rejection of modified selection, source/environment/compiler/runtime/input bindings, invalid approvals, synthetic conformance substitution, stale nonces, wrong chain/hash, missing receipt/timing, incorrect outcomes/events/provenance and failed reset without retries.
- Python suites: **95/95 passed**, including three new independent-reader tests with multiple corruption subcases.
- Existing four Node binding/adapter test files passed. SDK intent/state test files passed.
- Foundry formatting check and build passed; **391/391 contract tests passed**. Existing timestamp lint notices and a read-only Foundry signature-cache warning remain; no production source was changed.
- Frontend lint, typecheck and production build passed. Existing Node module-type warning remains; no dependency/configuration change was made to silence it.
- One intermediate test run failed after execution-source edits invalidated its in-memory frozen request; its log is retained. The stable-source rerun passed all 25 tests. Earlier offline iterations remain immutable, not substituted measured successes.
- Preservation verification: **546 pre-existing protected files and all 333 original tracked files are unchanged**. Frozen pilot/corpus, prior raw evidence and production sources remain intact. No branches were pushed, merged or rewritten.

`offline-002/validation.json` is the independent current synthetic result. `preservation.json` records the preservation checks. The next authorized step would be the exact-selected-input four-call A/D conformance check above; live readiness remains conditional until that passes and the separate paired-pilot approval is granted.
