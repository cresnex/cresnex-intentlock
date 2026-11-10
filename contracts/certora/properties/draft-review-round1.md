# Independent draft review — round 1

Verdict: **NOT ACCEPTED FOR PROOF / NOT RUN**. This is a source-and-documentation review of unvalidated drafts, not a Certora typecheck or a prover verdict. The required executables and API key are absent. No cloud job, setup or installation was performed by this reviewer. Scope: nonce.spec, quarantine.spec, rollback.spec, mappings, V2 control flow and outcome checks, token fixtures and V2 configuration template. Account failure-control flow is shared with the SCOPE variants, but each configuration still needs its own typecheck and full proof run.

## 1. Code smells
No tautological security assertion found. The quarantine methods block declares unused usedNonces; remove that entry for clarity (it is envfree, so not the prohibited useless unsummarized/non-envfree pattern). Reachability checks are useful but currently demonstrate only an accepted attempt or any contained failure, not successful nonzero transfer or an attempted transfer later rolled back. A later proof report must not call these strong exploit-path witnesses.

## 2. Guideline compliance
Reviewed all 23 bundled guidelines. Terminal assert/satisfy is present (1); typing remains unvalidated (2); integer array index and Solidity return types are appropriate while computed differences use mathint (3–4); environment arguments are supplied and usedNonces is explicitly envfree (5–6); no preserved blocks/dispatch lists or receiver aliases in methods blocks occur (7–8); no value reassignment, bitwise expressions, ghosts, nested method declarations, quantified calls, CVL functions, void returns, invariant preconditions, persistent ghosts or magic numeric tolerances occur (9–15, 18–23). Return values from @withrevert are guarded by the captured reverted value before they influence a safety obligation (16); no non-envfree/no-summary declarations appear (17). lastReverted is captured before subsequent getters overwrite it.

Robustness finding: the official expression reference describes nested storage equality comparisons as experimental. rollback combines them with `reverted || success || ...`; quarantine combines equality with `reverted && ...`. Prefer direct equality assertions inside a branch for the applicable case, plus an unconditional final boolean assertion to retain guideline 1. This is not a demonstrated parser error. Structs qualify the actual defining library IntentTypesV2; the local typechecker must confirm support for the nested dynamic struct parameters and library scene entry. CurrentContract direct field reads match documented primitive direct-storage syntax, subject to implementation support.

## 3. Precondition validity
Used-nonce and quarantine predicates define the property cases and do not assume the conclusion. The rules start from arbitrary state, not constructor-reachable state; report this explicitly. State invariant requirements must be determined from real counterexamples after autosetup, not guessed or inserted to make proofs pass. Read-call models and validator immutables must be consistent. Unknown calls can havoc state, producing setup counterexamples; do not replace side-effecting calls with NONDET to hide them.

## 4. Overconstrained inputs
Explicit requires identify used nonce, quarantined caller/manifest agent, existing asset index and its token. No signature-success premise, fixed nonce, fixed caller, bounded spend tolerance or restricted call array was introduced. However, `address token; token.balanceOf(...)` implicitly restricts that token to compatible implementations present in the scene, according to the official expression docs. This is a real coverage boundary even without an explicit require. It must not be described as all possible ERC20 implementations. The successful-asset rule also assumes observable balanceOf calls return normally; the supplied ordinary token fixtures meet that intent, while nonstandard token behavior is outside this draft scene.

## 5. Trivializing summaries
No authentication, validator, transfer, executeIsolated or token-state summaries were added. Good. Mandatory autosetup base summaries and resolution imports are absent because setup is blocked; that prevents completion, rather than granting permission to invent a proof configuration. The .conf.draft extension and warning accurately signal this.

## 6. Manifest errors
No clear contradiction with the inspected V2 code found. Nonces are marked before isolation; authenticated failures retain nonce consumption. Quarantined callers reject before authentication reaches a nonce write. Isolated reverts should restore token and native state while persistent containment changes account storage. Comparing only token storage and native balances for returned failure correctly avoids demanding that the nonce/violation storage also revert. Token fixtures are exact-pragma, separate declarations, without changes to production account code.

## 7. Meaningful contract interaction
All safety rules read real account outputs/storage or before/after asset state. The parametric monotonicity rule invokes currentContract.f, intentionally covering account entry points rather than unrelated scene contracts. No rule substitutes free-variable arithmetic for the contract behavior. Stronger reachability needs real signing/execution paths and nonzero attempted movement; the present contained-failure satisfy alone can be fulfilled by a failure before any transfer occurs.

## 8. Property coverage
Nonce: rejection, consumed-on-completion and monotonicity are sensible complementary obligations. Quarantine: current caller and manifest-agent rejection are covered, but quarantine creation/threshold and owner unquarantine are separate properties not claimed here. Rollback: failed returned execution checks all storage slots of the two explicit token instances plus native balances. Successful execution additionally checks per-asset maxSpend/minReceive/minFinalBalance. Successful native constraints and maxFinalAllowance constraints are absent; add them before claiming complete signed asset-policy enforcement. NFTs, vault shares at other addresses, malicious/nonstandard tokens, arbitrary external targets and oracle behavior remain outside the current scene. No security tolerance was introduced. The mappings are complete for the draft named rules, but cannot be accepted until typecheck, reachability/sanity checks and full unfiltered prover runs pass for all three variants.

## Minimal next changes

1. Replace boolean-nested storage equalities with direct equality assertions inside the failure/revert branch, retaining a final unconditional assertion.
2. Add successful-execution native and allowance constraints, or expressly mark these as unresolved coverage gaps in the report.
3. Strengthen reachable-path evidence with authenticated successful nonzero transfer and ordinary/policy failure after attempted transfer, without bypassing signatures or summarizing away writes.
4. After prerequisites exist, run installed skill autosetup, confirm compiler/immutable/external/self-call resolution, import generated sanity summaries, then locally typecheck and run full specs. Preserve NOT RUN until a job actually starts; a tool/setup failure is not DISPROVED.

## Documentation checked

- [Expressions: calls, implicit address receiver constraints, storage comparison and direct storage](https://docs.certora.com/en/latest/docs/cvl/expr.html)
- [Types: user-defined struct qualification and environments](https://docs.certora.com/en/latest/docs/cvl/types.html)
- Bundled cvl-writing.md (23 guidelines and 8 review criteria) and cvl-pitfalls.md.

No source/spec changes were made by the reviewer. This file is the written review artifact before any author corrections.
