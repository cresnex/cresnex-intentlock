# Confirmed findings

Evidence labels: **MEASURED** = newly observed gas/measurement; **TESTED** = executed finite automated checks; **FORMALLY PROVED** = solver-verified with reviewed assumptions (none here); **INFERRED** = source/logic analysis; **NOT VERIFIED** = not executed, unavailable, or outside the tested model. Paper-reported results are not locally MEASURED.


## F1 — newly introduced malformed-input priority regression: FIXED
**TESTED; candidate-only, not an existing V2/v1/v1.1 vulnerability.**

Location: `candidate helper`. The initial fused implementation loaded both token and recipient before rejecting either zero address. V2 short-circuits on token==0 before loading/decoding recipient. With zero token and noncanonical recipient in the same asset, V2 returned `InvalidPolicy` selector `0xd06b96b1`; the candidate returned empty `0x` ABI decoder data. Both rejected, and no authorization or asset movement occurred, but exact observable equivalence failed.

Before-failing regression: `ScopeV12EncodingPriority.t.sol`. `audit-evidence/candidate-encoding-priority-before.log` records `0xd06b96b1 != 0x`.

Minimal correction: reject zero token first; only then load/decode recipient and reject zero recipient. The original test assertion was unchanged. `candidate-encoding-priority-after.log` records the passing verbose trace. `candidate-before-encoding-fix.sol` preserves the rejected candidate. Security/full suites and final gas measurements use the corrected source.

## F2 — duplicate Swap validation work: measured optimization opportunity
**MEASURED; performance issue, not a vulnerability.**

Location: v1.1 `validateShape` full asset loop followed by `_hasSwapShapeAssets` in `contracts/research/scope-v1_1/ScopeV11PolicyValidator.sol`; new fused helper at `ScopeV12PolicyValidator.sol`.

A no-op candidate clone failed the declared performance regression: 10,775 >= 10,775 frame gas. `candidate-before-performance.log` preserves that failure. After fusion and F1 correction, it uses 8,281 gas; `candidate-after-performance-final.log` preserves the passing test. Predicate checks and complete canonical asset validation remain mandatory.

## F3 — performance and deployment regressions: OPEN tradeoffs, not hidden
**MEASURED.** Candidate token transfer 104,371 vs V2/v1.1 104,276 (+95 gas). Similar overhead occurs on several other non-Swap paths. CREATE region 6,175,836 vs v1.1 6,161,375 (+14,461 gas). SCOPE v1's two-asset successful swap is slower than V2. These results prevent a general “cheaper everywhere” claim. Candidate remains opt-in research code; no existing implementation is replaced.

## F4 — historical recorder test assumption: carried-forward correction
**TESTED baseline, previously diagnosed root cause; not a new production fix.** Original `contracts/test/research/ScopeSecurityDriverConformance.t.sol:231` required a reverted-frame Transfer to appear in getRecordedLogs. The known correction is imported from the earlier safe copy; it retains state/nonce/evidence/strike/quarantine/outer-event checks. Added ScopeFailureRegression covers all three historical variants with exact event-field and replay assertions. Original source is preserved at audit-evidence/original-conformance.sol; baseline-test-correction.patch records the minimal diff. This task does not relabel the prior failing trace as a fresh unfixed execution.

## F5 — unsupported breadth in historical claims
**INFERRED from inspected artifacts; NOT VERIFIED as current experiments.** The 4.17% result reproduces only for warm eight-asset ordinary target failure: 184881 → 177179 gas, 4.1659%. In the new cold late-eight-asset successful swap, v1.1 saves 2.6969%, not 4.17%.

The historical journal contains 27 observations and six V2 rows flagged rollbackVerified: four policy-stage rejections and two postcondition-stage rows carrying traceEvidence. These are not six freshly replayed nonzero-transfer rollback traces. Corpus metadata explicitly marks 1000 definitions PREREGISTERED_UNEXECUTED_SCENARIO_DEFINITIONS; do not count them as executed experiments. Other frozen documents mention different accepted test counts; only the newly reproduced baseline and expanded runs are current evidence here.

## Remaining limitations
No unresolved observed security mismatch remains in the final tested candidate. This is finite evidence, not proof of absence of defects. Formal nonce/quarantine/rollback properties remain NOT RUN, with unknown-call/asset-model and reachability gaps in the existing drafts. Receipt gas, transaction latency, new pilot execution and matched experiments against published systems remain NOT VERIFIED. No unsupported superiority or production-readiness claim is made.
