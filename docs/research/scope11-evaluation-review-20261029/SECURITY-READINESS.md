# Security-cohort readiness review

**No new security execution approved or performed.** `security-readiness.csv` records 13 review rows: 11 proposed focused cohorts plus explicit malformed-calldata and boundary/fallback families. Existing test source is evidence of source-level fixture availability, not a completed matched live V2/V1.1 comparison for that cohort.

## What is currently supported

Accepted live candidate evidence: legitimate Swap success, shape-invalid missing-input rejection and deterministic setup/reset conformance. Their matched observed economic states/runtime bindings are verified. They do not establish exercised rollback, retained violation evidence under attack or quarantine transitions. Existing original-V2 live diagnostics must not be relabelled candidate-paired security results.

Foundry sources provide candidate/original differential fixtures for authentication, overspend, recipient restrictions, replay, postconditions, target failure, evidence, strikes/quarantine, commitment binding and stricter duplicates. Malformed/address/offset/truncation and n=0/1/2/3/4/8/9/16/order/fallback tests are present in `ScopeV11.t.sol` and `Scope11EvaluationReadiness.t.sol`. This review reads the existing evidence and source; it does not rerun those contracts or extend their coverage.

**Current matched live readiness for all additional rows: N/A / not bound in the fixed candidate collector.** Do not invent results for unsupported rows. Missing exact manifests, state/trace readbacks, actor scope and failure classifiers are execution blockers. Current six-action gates must continue rejecting them.

## Required matching obligations

For each future paired cohort, freeze exact inputs, expected error/phase and all applicable protection mechanisms. Require same prescribed decisions and relevant protected-state projections across arms; raw code hashes intentionally differ. Retain actual balances/total supplies for account/router/intended and unintended recipients, all relevant allowances and target storage, owner/agent/pause/configuration, EOA and intent nonces, record/event evidence, strikes and quarantine. Gas-payer fees and block metadata are explicit retained exceptions to projection equality, not reasons to omit protected effects.

- Authentication, commitment and replay failures must preserve protected effects and follow original intent-nonce/strike/evidence semantics. Included reverted transactions still spend gas and advance the actual submitting EOA nonce.
- Spending/recipient/allowance violations must not leave prohibited effects. Exact failure phase matters: pre-call rejection is not an exercised rollback.
- For postcondition RC, independently establish actual provisional state-changing execution followed by the failing outcome check and restoration of protected inner state. A status/error label or flat final balances alone is insufficient. Bind bounded traces/writes to the exact transaction and runtime; unknown evidence leaves RC N/A/unresolved and blocks certification.
- For retained policy evidence, check record fields and their binding to digest/agent/module/calls/inner evidence/strikes/quarantine/block/time, and record/event agreement. Ordinary target failure has different semantics and is not a stored policy-violation certificate.
- Quarantine sequence: three fresh authenticated violating intents produce strikes 1→2→3 and records; fourth otherwise-legitimate call is denied, its intent nonce remains unused, and all earlier evidence persists. No reset or owner intervention between these four steps; reset only at sequence boundary. Record all EOA nonce/fee changes.
- Stricter duplicate constraints after early witnesses must still be checked; the witness mask cannot replace financial postconditions or authorize later transactions.
- Malformed ABI must match original return/revert behavior and precedence, not a fabricated universal InvalidPolicy code. Some decoding errors precede account/validator logic. Standalone validator n>8 fallback is different from the account’s n>8 rejection; mark unsupported path comparisons N/A.

Additional disposable actors, including an unauthorized test signer, require explicit scoped authorization and exact packet binding. The registered agent’s EOA nonce does not advance when another test actor submits a rejection. Do not weaken the existing signer/network gate or substitute an owner call.

## Applicability and next gate

ARR, LCR and RC require separate predeclared applicable populations. Structural rejection, authentication-only controls, target reliability failure and quarantine denial are not interchangeable. Count inapplicable N/A cases outside the applicable denominator, but retain incomplete applicable attempts with uncertainty/failure accounting. No finite focused set certifies universal safety. Complete PEC, whole-program NE and precise mining latency remain N/A.

The earlier proposed 11-cohort/32-action focused set is still a design, not an executable freeze. Malformed/boundary families have no frozen finite live packet budget yet. Before approval, specify exact fixture setup and total transactions; the earlier 154-setup estimate depends on reuse of a seven-transaction fixture and may need explicit revision. Source-level coverage is available; matched live execution readiness is not established.
