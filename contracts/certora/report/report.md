# IntentLock formal verification preparation — 9 November 2026

## Outcome
The Certora AutoProver skill is installed project-locally, and draft formal specifications are prepared. **No formal property is proved or disproved.** The mandatory preflight blocks typechecking and proof execution. No cloud jobs, uploads of IntentLock sources, or paid prover runs were started.

| Requested security property | V2 | SCOPE v1 | SCOPE v1.1 |
|---|---|---|---|
| Nonce replay prevention | NOT RUN | NOT RUN | NOT RUN |
| Quarantine enforcement | NOT RUN | NOT RUN | NOT RUN |
| Rollback of unauthorized asset transfers | NOT RUN | NOT RUN | NOT RUN |

These are NOT RUN rather than INCONCLUSIVE because the formal engine never executed. Draft review and supporting Foundry results do not change that status. There is no proof URL, solver result, or counterexample to report.

## Isolated installation and preservation
Original checkout: `[LOCAL_PATH]`.
Fresh isolated project: `[LOCAL_PATH]`.
Isolated contracts: `[LOCAL_PATH]`.
Installed skill: `[LOCAL_PATH]`.

The fresh copy includes the original untracked research/test trees, libraries and existing build artifacts. All 54 original src/research/test source hashes match both the original checkout and their copied versions at completion (analysis/preservation-check.json). Only new files under isolated certora/ and the local skill were written. The previous test fix was not silently applied to this fresh copy. There were no production edits, resets, cleans, commits, pushes or deployments.

Skill: Certora/autoprover-skill, version 0.6.6. All nine installed skill files match Git blob hashes at upstream commit `76dda05a698caeacfc1d4504aaac6c74090ff24b` (analysis/skill-upstream-integrity.json). Its tool pin is AutoProver `3fbe960cab30e0f184471148689dc983bac178f0`. The downloaded instructions were inspected before use.

## Codex compatibility
Static compatibility validated: YAML name/description present, supporting references intact, project-local .agents/skills layout used. Certora's current INSTALL.md explicitly supports any agent with skills; no Claude-only execution dependency was identified. The agent-neutral workflow defines both independent-agent and sequential review modes.

The installed skill is available on the next turn when working in the isolated project. Automatic discovery in a fresh Codex session was not exercised. End-to-end operational compatibility remains **unvalidated** because the runtime prerequisites are absent. This is not a claim that AutoProver successfully ran under Codex.

Sources: [Certora installation instructions](https://github.com/Certora/autoprover-skill/blob/76dda05a698caeacfc1d4504aaac6c74090ff24b/INSTALL.md), [official Codex skill documentation](https://learn.chatgpt.com/docs/build-skills). Local snapshots/checks: analysis/upstream-INSTALL.md and analysis/skill-compatibility.json.

## Preflight blocker
Available: Java OpenJDK 25.0.2, Foundry at `[LOCAL_PATH]`; resolved compiler plan is solc 0.8.26.
Unavailable: uv, certoraRun, certora-autosetup, solc-select; CERTORAKEY is absent from the execution environment. Only credential presence was checked; no secret was read or printed.

The installed skill's Phase 0 says: “If [uv] is not [on PATH], stop” and “Never download and run an installer yourself.” Consequently the mandatory prover setup stopped. Its instruction also forbids substituting a hand-rolled setup after an installation failure; the supplied .conf.draft files are explicit planning templates, not an executable substitute for autosetup. Independent specification preparation requested by the user continued, without any formal-result claims.

## Prepared specifications
- specs/nonce.spec: consumed-nonce rejection; nonce consumption on every completed accepted attempt, including returned failure; monotonic consumption across all account entry points; accepted-attempt reachability obligation.
- specs/quarantine.spec: a quarantined caller must revert and preserve the entire modeled state; a quarantined manifest agent cannot execute. Owner-authorized unquarantine remains intentionally allowed.
- specs/rollback.spec: a non-reverting outer call returning failure must restore whole storage of both explicit ERC20 token fixtures and all native balances. Whole-token equality covers every holder, allowance and total supply. Separate draft rule checks successful listed-asset maxSpend, minReceive and minFinalBalance bounds. A companion witness requires a returned failure.
- harnesses/FormalTokens.sol: two distinct declarations inheriting the existing MockERC20, allowing two token instances in the prover scene; no account or production implementation changed.
- confs/: nine .conf.draft templates, one property/variant pair each. They preserve optimizer 200 and via-IR settings, identify the appropriate immutable validator, request sanity checks, and contain no optimistic loop or transfer/authentication shortcuts. They require autosetup integration, typechecking and scene review before use.
- properties/: property-to-rule mappings and independent review (draft-review-round1.md and draft-review-round2.md). The draft review is not an acceptance gate for proof and does not stand in for a typechecker.

## Assumptions and remaining coverage obligations
1. No proof result exists; draft CVL and configuration templates have NOT been typechecked. No cloud job was submitted.
2. Run separately on unchanged V2, SCOPE v1 and SCOPE v1.1; no cross-version proof result may be inferred.
3. Owner may intentionally unquarantine an agent; quarantine enforcement is evaluated at executeIntent entry, not permanent administrator lockout.
4. Non-reverting accepted attempts include returned ordinary/policy failure and must consume their nonce; authentication reverts must not be mistaken for accepted attempts.
5. Rollback token storage equality covers two explicit ordinary ERC20 fixtures (all balances, allowances and supply), plus nativeBalances. Arbitrary third-party token implementations, NFTs, rebasing/fee-on-transfer assets, vaults and oracle behaviors are not covered by this draft scene.
6. Direct token.balanceOf calls on symbolic token addresses implicitly select implementations in the verification scene; this is a scene restriction, not universal arbitrary-token coverage.
7. No authentication, ECDSA, validator, external-self-call or asset-transfer summaries/stubs were added. Linking, library/crypto semantics, unknown callees, callback behavior and sound summaries must be validated by autosetup and actual proof reports.
8. No optimistic loop/recursion/fallback configuration is enabled. Loop soundness, call-resolution and immutable-validator links must be checked before any claim.
9. Companion satisfy rules require an accepted attempt and a returned contained failure. They do not yet establish a path with nonzero attempted movement or each policy-violation class; additional movement witnesses are required before accepting the rollback proof.
10. Successful execution rule covers listed ERC20 maxSpend, minReceive, minFinalBalance. Successful final-allowance bounds and native max-spend/final-balance rules remain missing obligations; failure-rollback assertions include allowances and native balances.
11. No inductive reachable-state invariants have been assumed or proved. Guard rules intentionally examine arbitrary prestates; any later invariant must be independently justified and proved.
12. Foundry tests and Solidity fixture compilation provide supporting evidence only and are not formal proofs.

The stated security requirements were not weakened to obtain a pass: there is no formal pass. Token-scene scope and missing obligations are explicit coverage gaps, not hidden assumptions or proved substitutes for the requested broad properties.

## Observed supporting checks
Ran selected existing replay, quarantine, overspend/wrong-recipient/postcondition rollback, ordinary-failure and V2 security tests across the existing suites: **67 passed, 0 failed, 0 skipped**, across 19 suites. Exact test names and results are in logs/supporting-foundry.log. These are concrete Foundry executions only. No new full-suite rerun or gas claim is made for this task. The previously diagnosed original provisional-log assertion remains unchanged in this fresh copy and was not selected by this test command.

FormalTokens.sol: solc 0.8.26 compilation passed; initial formatting mismatch was fixed, and targeted format check passed. Existing production contracts were not modified. No frontend changes; npm is still unavailable, so no frontend checks were run.

`certoraRun --version`: could not start, executable absent (logs/certora-cli-attempt.log). All nine planned property/variant proof attempts are recorded NOT RUN in logs/proof-preflight-results.json; they are preflight records, not submitted jobs. CVL parse/type validation: NOT RUN.

## Resume requirements
1. Make uv available in the execution environment using the user's normal installation process: [official uv installation instructions](https://docs.astral.sh/uv/getting-started/installation/). This task did not download/run a uv installer.
2. Configure CERTORAKEY securely in the environment used by Codex; do not paste credentials into chat or store them in this project. The installed skill lists the required Certora permissions.
3. Resume the installed certora-autoprover skill in the isolated project. It must install its pinned ai-composer/certora-cli toolchain, solc-select 1.2.0 and solc 0.8.26, then run autosetup without LLM calls. The user's current installation authorization is already recorded; no production edits are authorized.
4. Complete the scene/summary review and missing coverage obligations, validate the compiler plan, merge autosetup imports/configurations, and typecheck all drafts. Do not run the .conf.draft templates as validated configurations.
5. Run sanity/reachability checks and full unfiltered proofs separately for each variant; inspect counterexamples and unresolved calls, and obtain independent review before changing any status to PROVED. If a property is violated, preserve the counterexample and classify actual bug vs model/spec problem without weakening it.

The user has authorized available proof execution. Hosted jobs upload the scene's source to Certora; no such upload occurred here. Account credit availability and key permissions have not been checked.

Final artifact checks: all JSON records and nine draft configuration templates parse as JSON; three final CVL draft hashes recorded in analysis/final-spec-hashes.json. JSON parsing is not CVL/Certora validation. Independent round-two review found no further concrete source/syntax contradiction; it explicitly did not accept the drafts as proof.
