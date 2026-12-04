# Formal verification status

Evidence labels: **MEASURED** = newly observed gas/measurement; **TESTED** = executed finite automated checks; **FORMALLY PROVED** = solver-verified with reviewed assumptions (none here); **INFERRED** = source/logic analysis; **NOT VERIFIED** = not executed, unavailable, or outside the tested model. Paper-reported results are not locally MEASURED.


| Security property | V2 | v1 | v1.1 | v1.2 candidate |
|---|---|---|---|---|
| Nonce replay prevention | NOT RUN | NOT RUN | NOT RUN | NOT RUN |
| Quarantined-agent rejection | NOT RUN | NOT RUN | NOT RUN | NOT RUN |
| Failed-postcondition asset rollback | NOT RUN | NOT RUN | NOT RUN | NOT RUN |

**FORMALLY PROVED: 0. DISPROVED: 0. INCONCLUSIVE: 0. NOT RUN: all requested formal properties.** No solver job executed and no formal counterexample exists; a missing engine is NOT RUN rather than INCONCLUSIVE.

The prior project-local Certora skill and draft package were inspected, preserved and copied into this development project. Static skill-layout compatibility was checked previously; that is not end-to-end Codex/Prover validation. Drafts cover nonce monotonicity/consumption, quarantine entry rejection, modeled token-storage/native-balance rollback and successful listed-asset bounds. They have not passed the Certora parser/typechecker or scene/sanity gates. Existing .conf.draft files target V2/v1/v1.1; the new candidate still needs its own reviewed scene/configuration before any proof.

Current preflight: uv, certoraRun, certora-autosetup, solc-select and CERTORAKEY unavailable; Java/Foundry available. Slither, Aderyn and Halmos are also unavailable and **NOT RUN** (audit-evidence/tool-status.json). No credentials were requested in chat, read, exposed or changed; only key presence was checked. No cloud submission or source upload occurred.

The installed `Certora skill` Phase 0 requires stopping when uv is absent and says “Never download and run an installer yourself.” The task's restriction on unreviewed installers is respected. No alternative hand-rolled proof setup or guessed proof verdict was substituted.

## Assumptions and unvalidated modeling
- EOA owner/signature correctness; owner policy completeness and intended administrative recovery.
- Two explicit ordinary ERC20 scene fixtures; nonstandard, third-party and arbitrary external asset behavior is outside the draft token model.
- Full token-storage equality covers modeled allowances/supply/holders on returned failure, but successful-execution native and allowance-bound obligations remain incomplete in the old draft.
- Existing reachability witnesses do not yet establish nonzero attempted movement for each violation class; an always-reverting or trivially nonexecuting scene must not be accepted.
- External/self-call resolution, immutable validator linking, crypto/library models, reentrancy, resource bounds and any generated summaries require actual autosetup and independent review.
- No authentication/transfer/postcondition summaries were added by this audit. No NONDET state-changing summary, optimistic loop/fallback, or unproved invariant was used to earn a pass.

## Exact next milestone
Use the approved local process to make uv and the pinned Certora toolchain available and configure CERTORAKEY securely in the execution environment. Start with the strict V2 nonce specification; run local typechecking, sanity/reachability, full unfiltered prover run and independent result review. Then repeat v1/v1.1/candidate, quarantine, and rollback with a complete explicit asset/callee model. Preserve counterexamples and distinguish a real bug from a model/spec defect. Do not weaken a rule merely to obtain PROVED.

Until then, Foundry's 676 passing tests and stateful/fuzz checks are **TESTED**, never FORMALLY PROVED.
