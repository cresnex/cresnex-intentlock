# Updated manuscript structure and completion review

This is an offline structural review of the accepted `scope11-journal-package-20261029/JOURNAL-DRAFT.md`. It does not alter that frozen draft or add measurements. Evidence remains the accepted six-action exploratory study and preserved source/test artifacts. The proposed 90-pair study and security cohorts have not run.

## 1. Abstract

Use actual scope and outcomes: bounded Swap-shape scan fusion, original V2 versus frozen V1.1, one pair per each of three selected contexts, two legitimate reductions of 1,171/7,393 gas (0.5266%/2.4621%), and a separate structural-rejection reduction of 3,072 gas (3.7983%). State matched observed states and the n=1/context limitation. Complete PEC/NE/mining latency remain N/A. Do not advertise a complete seven-parameter evaluation, statistically significant improvement, universal security, production readiness, 10% endpoint or novelty proof.

**Ready:** narrow evidence-based abstract in accepted draft. **Missing:** confirmatory/repeated results and approved claim scope for submission.

## 2. Introduction and research gap

Describe the project-local problem supported by source: Original V2 performs two existential membership searches at the specific Swap shape call site; bounded fusion can change execution cost without removing financial checks. State research questions prospectively: deterministic receipt-gas repeatability in the selected legitimate contexts; separate rejection behavior; observed security equivalence under declared fixtures; latency characterization without mining-time claims.

**Citation required C1:** broader smart-account enforcement/gas motivation. **Citation required C2:** related policy/predicate optimization context. A literature-wide gap such as “no prior system does this” is unsupported and must not appear. The local code opportunity is not proof of research novelty.

## 3. Related work

Create a primary-source literature matrix covering signed intent/domain/commitment verification; smart-account authorization; transaction isolation, postconditions and containment; policy/predicate evaluation/scan fusion; gas-cost measurement and workload/statistical reproducibility. Record each verified source, exact claim, scope and difference from this implementation.

**Missing citations C3–C7:** actual selected sources and accurate comparison text. No literature search/bibliography was completed in this offline review, and no paper titles, results or novelty contrasts are invented. Library/specification references must be verified before citation. A target journal/style remains to be selected.

## 4. System architecture

Reuse the accepted comparison diagram: unchanged account/immutable validator, structural checks, variant membership helper, unchanged signed-call/policy binding, nonce consumption, isolated target execution, financial outcomes and original failure/evidence/quarantine handling. Show real trust boundaries and transaction phases; do not draw both helper alternatives as sequential stages.

Source anchors: `contracts/src/CresnexIntentLockAccountV2.sol`, `contracts/src/policies/Phase4PolicyValidator.sol`, and isolated `contracts/research/scope-v1_1/` counterparts. Candidate identity is source/build freeze, not an invented candidate Git commit. V3/CRE and prior A/B/C implementations are outside this V2/V1.1 comparison.

**Ready:** source-grounded architecture/draft. **Missing:** journal-formatted final figure, independent reviewer sign-off and citation context.

## 5. SIVA, OBER, EBAQ and SCOPE algorithms

### 5.1 SIVA — authoritative specification missing

The user names SIVA, but no authoritative acronym expansion, algorithm specification or explicit code mapping was found in the available repository text searched for this review. Keep this subsection **UNRESOLVED**. Do not equate it with `_authenticate` or EIP-712 verification merely because those components exist.

Required before completion: author-approved name/definition; input/output and state model; exact pseudocode; assumptions/invariants; implementation/build mapping; tests/evidence; complexity; literature/novelty scope.

### 5.2 OBER — authoritative specification missing

Keep **UNRESOLVED** for the same reason. `executeIsolated`, ordered-call execution and outcome checks are real components, but assigning any of them to OBER without a verified definition would invent a mapping. Require the same specification/evidence fields as SIVA.

### 5.3 EBAQ — authoritative specification missing

Keep **UNRESOLVED**. Stored violation records, strike progression and quarantine exist in source, but this does not establish that their algorithm is named EBAQ or validate an acronym expansion. Require the same specification/evidence fields as SIVA, including exact failure-classification and evidence semantics.

### 5.4 SCOPE V1.1 — source-grounded candidate

Use the accepted helper pseudocode and prefix witness-mask invariant. State exactly the two existential questions, uint256-bound simplification at this call site, 160-byte calldata stride/recipient offset 64, dominating canonicality checks, n<=8 bound and original n>8 standalone fallback. All financial/authorization/containment logic stays unchanged. Complexity remains O(n), O(1) auxiliary state; bounded account maximum does not imply an asymptotic research breakthrough.

**Ready:** implementation, helper-level conditional argument, pinned compiler/ABI review and bounded tests. **Missing:** independent proof/security review and broader context validation. Do not call local finite tests a universal formal security guarantee.

## 6. Experimental methodology

Maintain exact frozen identities, two legitimate contexts plus separate rejection, six actual selected transactions /42 setups, local disposable chains, same signed inputs, fee controls, verified code and equivalent protected initial state. Preserve per-trial record identity distinct from recurring transaction hash.

Document seven primary parameters PEC/NE/PO/EL/ARR/LCR/RC and N/A policy. Use the active methodology amendment: primary inter-policy Jaccard versus supplementary within-policy overlap; no stage/helper/comparison count substitution for complete NE. Whole receipt gas is a separate measured endpoint from PEC.

Describe the proposed repeated protocol as **future**, 90 pairs over three contexts, not 90 distinct workloads. Record exact arm balance, position imbalance, zero warmups and no-resubmission/stop gates. Prospective host freeze is incomplete; do not backfill historical hardware data.

## 7. Results and statistical analysis

**Actual evidence only:** two legitimate gas rows (222,366→221,195 and 300,276→292,883); separate rejection row (80,878→77,806); all six local timing observations including slower V1.1 total times in two contexts. Preserve historical call-gas comparison with different boundaries/unattributed residuals. Retain original partial observation separately, not as another replicate.

No repeated measurements exist. No n=30 confidence interval, p-value, general superiority or 10% claim is justified. Use `STATISTICAL-PLAN.md` for prospective descriptive analysis and uncertainty restrictions. Mark repeated results **NOT COLLECTED**, not zero or inferred from deterministic expectations.

## 8. Security evaluation

Separate mathematical helper equivalence, preserved Foundry/differential evidence, actual matched live success/rejection evidence and future security conformance. Include the readiness matrix. Rollback/evidence/quarantine live cohorts and malformed candidate-paired paths are not completed; unsupported comparisons/metrics remain N/A. Require actual protected effects/provisional writes and record checks, not event labels alone.

## 9. Discussion, limitations and threats to validity

Keep the original explicit limits: hand-selected three mock contexts; n=1 observed pair each; no representative workload sampling; local zero-base-fee setup; host/JIT/RPC/scheduling variation; missing full historical hardware context; gas-sensitive/OOG/nonstandard token/reentrancy scope; compiler/layout assumptions; helper-level proof versus whole-program security; absent PEC/NE certification; repeated hashes and local hash seals not external notarization.

Explain that repeated identical inputs test reproducibility, not population generality. AB/BA balancing does not guarantee independent time blocks or full position balance. The frozen Transfer primary endpoint remains separate; changing a manuscript primary question after exploration requires a prospective amendment and approval.

## 10. Conclusion

Supported wording: “A bounded combined membership scan preserved the specified helper condition under explicit assumptions and reduced measured receipt gas in two selected legitimate Swap contexts and one separate structural-rejection context, with matching observed protected outcomes. General performance, population security rates, precise mining latency and complete PEC/NE remain unestablished.”

Do not state SIVA/OBER/EBAQ are specified, implemented or evaluated under those names until their authoritative mappings exist. Do not describe proposed repeats/security cohorts as performed. No unsupported novelty conclusion.

## 11. Data availability, reproducibility and submission checklist

Retain source/compiler/runtime/seal identifiers, six-action index, raw receipts/journals, signed input and state/timing references, test-result origins, figure CSV/captions and independent verification instructions. Link reviewed future plans separately with execution-disabled status. Hash integrity supports local reproducibility but is not external notarization or proof of a trusted collection clock.

`manuscript-checklist.csv` records completion/blockers. Before submission: resolve the three algorithm definitions; verify literature citations and journal fit; independently review the proof/measurement constructs; obtain approved repeated/security results; finalize figures/claims/template. Any public push/publication action still needs separate authorization.
