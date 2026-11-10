# Independent draft review — round 2 delta

Verdict remains **NOT ACCEPTED FOR PROOF / NOT RUN**. This is a review of the final draft delta, not a typecheck or prover execution. Round 1 was written to draft-review-round1.md before these changes.

Reviewed current quarantine.spec and rollback.spec. The author addressed the round-1 storage-comparison robustness concern:

- Quarantine now asserts reversion separately from direct storage equality.
- Returned-failure rollback now calls executeIntent with default non-reverting semantics, restricts the result with a documented `require !success`, and uses direct storage-equality assertions for both token instances and native balances.

This restriction matches the named rule's conditional claim: authenticated outer calls that return failure, rather than top-level reverts or success. It does not assume rollback itself. The separate containedFailureIsReachable obligation remains necessary, together with rule sanity checks, because an always-reverting setup otherwise removes all paths in the default-call rule. It still does not witness a nonzero attempted transfer; retain that limitation.

No additional concrete syntax error or source-level contradiction was found by review. All remaining round-1 limitations persist: absent local typecheck and prover, incomplete call-resolution scene, implicit scene-token restriction on address-based balanceOf calls, no full general-token/NFT/vault coverage, and no successful-execution allowance/native-bound obligations. The author will report these as partial coverage; they must not be converted into a complete asset-policy proof claim.

The eight round-1 criteria and 23-guideline review continue to apply, with criterion 2's nested storage-comparison issue now addressed. Closure still requires actual typechecking, reviewed autosetup imports/resolution and full proof/sanity/reachability results for V2, SCOPE v1 and SCOPE v1.1. No production/spec files were modified by the reviewer.
