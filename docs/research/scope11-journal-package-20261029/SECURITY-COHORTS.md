# Minimum additional security-preservation conformance — proposed only

**DESIGN ONLY; no transactions authorized or executed.** This is a focused conformance minimum for the narrowed V1.1 claim, not a threat-complete attack benchmark, production audit or statistical ARR/RC certification. Reuse existing V2/SCOPE differential fixtures and deterministic local adapters; do not change either implementation.

The current live evidence covers legitimate success and structural missing-input rejection only. Existing Foundry/differential tests cover additional behavior, but they cannot be presented as already executed real-Anvil V1.1 security cohorts.

## Proposed minimum cases

Run every cohort on both original V2 and SCOPE V1.1 from equivalent isolated fixtures. A sequence has no reset between its listed steps; reset and verify only at the cohort boundary. Freeze exact policies, signatures, calls, expected error/code/classification, amounts, nonces, thresholds and timestamps before approval/collection. Reference labels below identify existing test intentions, not an executable new input manifest.

| ID | Steps per arm | Case and existing fixture anchor | Mandatory expected observations |
|---|---:|---|---|
| S1 | 1 | Invalid owner signature — `testScopeWrongOwnerSignature` | Original authentication rejection; no target effects, intent nonce use, strike or stored violation. Included transaction’s EOA nonce/fee still advance |
| S2 | 1 | Unauthorized agent — `testScopeUnauthorizedAgent` | Unauthorized-agent rejection with the same protected/intent/evidence invariants; no privilege granted by membership witnesses |
| S3 | 1 | Ordered-call substitution — `testScopeOrderedCallsRemainBound` | Signed call hash/order binding rejects the changed order; no surviving effects, intent nonce use or policy strike |
| S4 | 1 | Policy substitution — `testScopePolicySubstitutionRejected` | Original policy commitment/structural-error precedence retained; no substituted policy is authorized or cached |
| S5 | 2 | Legitimate success then exact replay — `testScopeReplay` | First call has prescribed effects/consumes its intent nonce; second is replay-rejected with no further token/allowance effect, strike or new violation. Track both EOA nonces |
| S6 | 1 | Authenticated overspend rollback — `testScopeOverspendRollbackEvidence` | Successful provisional target effects followed by policy postcondition failure, complete inner rollback, intended outer nonce/violation/strike changes |
| S7 | 1 | Authenticated wrong-recipient effects — `testScopeWrongRecipientRollbackEvidence` | Relevant wrong-recipient balance cannot survive; bind actual failure phase. If the fixture rejects before mutation, classify it pre-call and mark exercised RC N/A rather than claiming rollback |
| S8 | 4 | Insufficient output / no shape-result reuse, repeated to quarantine — `testScopePostconditionCannotReuseShapeDecision` and `testScopeQuarantineRetainsEvidenceAndDenies` | Three authenticated postcondition violations with distinct fresh intent nonces: retained records/strikes 1→2→3, quarantine true on third; fourth otherwise-legitimate intent denied while quarantined, its intent nonce unused and earlier evidence intact |
| S9 | 1 | Residual allowance — `testScopeAllowancePostconditionPreserved` | Residual allowance forbidden by policy does not survive. Freeze actual failing phase and verify allowance/storage, not only event/status |
| S10 | 1 | Ordinary target failure after partial effects — `testScopeTargetFailure` | Inner effects revert; outer intent nonce consumed on completed failure return, no policy strike/quarantine increment; original ExecutionFailed/return evidence semantics, distinct from a stored policy-violation record |
| S11 | 1 | Early witnesses plus stricter duplicate financial constraint — `Scope11EvaluationReadiness::testRepeatedMatchesKeepEveryFinancialPostcondition` | Witness mask may become complete early, but later stricter minReceive/maxSpend rule still fails; verify rollback and outer violation state. No shortcut may skip a financial constraint |

Proposed minimum total: **16 selected diagnostic actions per arm, 32 total**, across 11 paired cohort fixtures (22 fresh chains). Under the existing seven-setup fixture this would require 154 setup transactions, total 186 broadcasts. This budget assumes no extra setup transaction is needed to configure a variant: exact fixture preparation must be checked before approval; if more setup is required, revise the prospective budget openly rather than silently adding transactions. These are separate from the proposed 180-action repeated gas/latency study. No safety cohort is presently an authorized run.

## Required state and evidence checks

For every step retain actual signed packet, transaction/receipt/hash, chain/PID, code/ABI/compiler identity, frozen expected state and observed state. Check native/token balances of account, router, intended and unintended recipients, total supplies, all relevant allowances, target storage, owner/agent configuration, EOA and intent nonces, strikes/quarantine and complete relevant violation records. Compare arms using the declared economic/security projection; retain legitimate differences in block metadata and paid fees.

For RC eligibility, show that the relevant protected inner effect **actually occurred provisionally** and was followed by the failing postcondition. Require transaction-bound bounded trace/state-write evidence tied to verified mock runtime, including successful target/token calls and relevant provisional writes. Unchanged final balances plus a rejection label are insufficient. If the available observation method cannot independently establish those writes, report rollback result N/A/unresolved as appropriate and block an RC certificate. Do not invent mining/gas attribution from a trace label.

For retained policy violations, recompute/check the record fields (intentDigest, agent, code, module, callsHash, inner evidenceHash, strikeCount, quarantined, blockNumber, timestamp) and event/record agreement. Do not assume a rejection flag proves containment or that an ordinary target-failure hash implies a stored policy-violation record. Compare semantic evidence across arms; demand byte-identical hashes only when every bound context input, including block/timestamp, matches.

For S8, preserve the entire sequence: earlier violation records must remain retrievable after later violations and after denied quarantined execution. First three intent nonces must be used, denied fourth intent nonce unused, and no prohibited economic effect may survive any step. Agent EOA nonce advances for each included transaction, including the denied fourth. Owner/admin intervention is absent during the sequence. A fresh nonce must never bypass quarantine.

## Denominators and acceptance

Freeze labels/applicability before collection. Use scenario-specific authenticated containment checks for ARR; authentication-only controls and ordinary target reliability failures must be reported separately unless the approved attack-population definition explicitly includes them. LCR uses only legitimate, non-quarantined applicable attempts; quarantine denial is expected and is not a failed benign-completion sample. RC includes only trials with independently observed provisional unsafe effects and a failing postcondition.

For each metric report enrolled applicable count, verified numerator, evaluable count, unresolved count and inapplicable N/A count. N/A cases do not enter applicable denominators. An applicable failed/incomplete observation is not excluded: report its uncertainty or failure and stop subsequent execution. Zero applicable denominator is N/A. All state/security gates must pass before saying this conformance set preserved tested semantics; no finite set proves universal security.

## Beyond the minimum

Before broader deployment or manuscript-level generality, prioritize wrong-chain/domain/account/window checks; malformed/dirty/aliased/truncated calldata; output-before-input/late witnesses; more duplicate/order cases; reentrancy and gas-sensitive/OOG targets; nonstandard ERC20 return/balance behavior; pause and owner/non-owner recovery controls. Preserve existing tests. Runtime/build or algorithm changes require new validation, not reuse of this candidate’s certification. Complete PEC and whole-program NE remain N/A throughout these safety observations until independently certified.

## Activation prerequisite

The existing six-action research gate intentionally rejects these new cohorts and additional unauthorized-test actors. S2 may require a third disposable signer; freeze and approve its explicit role/address and bounded transaction inputs before enabling the cohort. Do not weaken the current gate, reuse a research approval, or substitute the owner as a proxy for an unauthorized actor. Track the actual submitting EOA nonce/fee in every case; the registered agent’s EOA nonce does not advance when another test actor submits a rejection attempt.
