# Corrected-timing conformance preflight — blocked by frozen live hold

**No Anvil chain or selected transaction was executed. The four real-Anvil conformance results are unavailable.** This is a diagnostic gate failure, not a successful timing measurement.

The offline candidate I prepared has an activation defect: it has no approval-based release path for its unconditional live hold. Both the coordinator and runtime reject any request containing the new latency profile, even after a correct conformance approval is supplied. This prevents the requested real-chain validation under the exact approved freeze.

## Verified before execution

- Branch: `research/scope`.
- Full approved request hash: **`8d8d699f144c0cff3bcd53215609772b3bedecf1e6670b9cbb4ce15f3a9a1bd4`**.
- Canonical request integrity, current toolchain/environment, compiler artifacts, bound execution sources and fee-sensitivity-review hashes match the freeze.
- Current human approval validates for `selected-input-conformance`, the exact request hash, the two A/D pairs and ordered four trial identifiers. Research-pilot approval was neither provided nor created.
- Type-2 fee settings remain both 2 gwei caps, chain 31337, 8,000,000 gas, empty access list and zero value. The declared observation profile remains direct receipt RPCs with 25 ms completion-spaced polling and the frozen timeout limits.

## Exact blocker

`web/scripts/scope-phase3-comparative-runtime.mjs` calls `requireApproval`, then unconditionally checks:

```javascript
check(!request.latency_profile, "candidate live conformance disabled pending separate approval/review");
```

`web/scripts/scope-phase3-comparative-bridge.mjs` also unconditionally checks:

```javascript
check(!request.latency_profile, "candidate live collection disabled pending separate approval/review");
```

The frozen request has a latency profile and `candidate_live_enabled: false`. Neither guard consults a valid conformance approval as a release condition. The preflight invoked both paths without a real transport and confirmed both rejections and **zero factory preparation calls**. No socket permission escalation, process launch, deployment, transaction or reset was attempted.

Removing or bypassing these statements would change the frozen execution-source hashes and no longer execute the exact `8d8d699f…a9a1bd4` version specified by the current scope. No source was modified, monkey-patched or substituted, and no replacement freeze was generated under that claim. The conformance approval itself is valid; the defect is in the candidate activation implementation.

Evidence: `activation-preflight.json`, `activation-preflight.log`, `verified-environment.json` and `conformance-approval.json`.

## Four-trial status and gas comparison

| Trial | Prior accepted diagnostic receipt gas | New receipt gas | New latency/economic/reset evidence |
|---|---:|---|---|
| `legitimate/c0/AD/A` | 86,721 | N/A | Not executed |
| `legitimate/c0/AD/D` | 139,080 | N/A | Not executed |
| `legitimate/c1/AD/D` | 139,080 | N/A | Not executed |
| `legitimate/c1/AD/A` | 86,709 | N/A | Not executed |

The old values are references from the earlier accepted conformance, not new observations and not new research samples. No gas differences, submission latency, receipt-observation latency, total-processing latency, polling jitter, mining time or new protected-state/reset result can be calculated for this task. No failed/incomplete observation was replaced with a success. `trial-status.json` retains all four planned slots and their exclusion reasons.

## Checks

- Full request/environment validation: PASS.
- Current conformance approval scope validation: PASS.
- Both live-hold rejection checks: confirmed; factory preparation count 0.
- **35/35 offline timing/driver/transport/fee regression tests passed**. They establish offline behavior, not real-chain conformance or actual journal-flush timing.
- Previously frozen evidence, datasets and production sources remain unchanged. Preservation checks verify all pre-existing protected files, original tracked files and Git refs; see `preservation.json`.

No selected or research transaction, full-corpus execution, additional cohort, SCOPE change, dependency/system change, push or merge occurred. Complete policy-only PEC and whole-program predicate NE remain N/A.

## Concrete correction proposed for separate approval

`activation-proposal-NOT-APPLIED.patch` is a minimal reviewable diff; it has not been applied:

1. Keep request integrity, exact trial/pair selection, source/environment matching and `requireApproval` checks.
2. Replace the unconditional latency-profile rejection with a **conformance-only** release condition after the matching human approval is validated.
3. Continue rejecting candidate research execution. Rename freeze metadata to distinguish approval-required conformance from disabled research execution.
4. Add positive activation tests with offline factories and negative tests for missing/wrong-purpose approval, altered hash/pairs/inputs and attempted research mode.
5. Produce a new versioned freeze that preserves the current freeze and binds these source changes. Compare all measurement, runtime, fee, deployment and input settings to `8d8d699f…a9a1bd4`; only activation/source metadata should differ.
6. Obtain scope approval for the new exact freeze before the same four real-Anvil conformance diagnostics. Then inspect gas, phased timing, persistence, 25 ms polling and economic/reset invariants as originally requested. Do not enable the research pilot.

Readiness is **not ready for research measurement**. Real-Anvil timing conformance is still outstanding. This task stops with the exact-freeze blocker and the unapplied correction proposal; no approval condition was silently waived.
