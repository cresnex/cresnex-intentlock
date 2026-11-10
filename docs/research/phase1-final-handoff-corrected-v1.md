# Cresnex IntentLock — Phase 1 final academic handoff

> Documentation-only corrected edition v1. The original handoff and its seal remain untouched. Use `phase1-corrections-v1.md` for the five-issue resolution table, verification instructions and dependency inventory. The original 537-file manifest is a **selective source/evaluation freeze**, not a fully hermetic compiler/library/runtime/build snapshot. This edition contains no new experimental results. **Formal verification NOT RUN.**


**DEMO READY** for the tested offline academic demonstration. Formal verification: **NOT RUN**. SCOPE v1.2: **experimental**. Readiness is limited to the frozen local prototype, not production custody or a research-superiority claim.

## Exact package and reproducibility state

Working copy: `$HOME/Documents/Codex/2026-11-09/referenced-chatgpt-conversation-this-is-an/outputs/intentlock-sdk-phase1/development`. Branch `research/sdk-phase1`, HEAD `60fcd0a715fe4dd05bcf0771d69b5e99c775857f`. This HEAD alone does not identify the candidate: the tree includes uncommitted and untracked research/SDK files. `phase1-final-evidence/git-status-before.txt` and `git-status-after.txt` preserve full status; `frozen-artifacts.sha256.json` binds **537 existing source/evaluation/artifact files**. The original manifest checksum and original three handoff documents/scripts/logs are sealed in `handoff-checksums.sha256.json`. This corrected edition has a separate `phase1-corrected-v1-evidence/corrected-v1-inputs.sha256.json` and `corrected-v1-handoff-seal.sha256.json`; it does not replace the original seal. These hashes detect changes, not authorship or cryptographic release provenance.

Internal package: `@cresnex/intentlock@0.0.1-rc.0`; `private: true`; ESM only. Tarball: `sdk/release-evidence/cresnex-intentlock-0.0.1-rc.0.tgz`, **16,267 bytes**, SHA-256 **`af4137fa842b3cbe6aa86e4e735417b6f0f76331b9817f2348dd7f36f79fcab1`**. It has 19 allowlisted files. No source contracts, benchmark CSV, archived reports or existing receipt evidence was changed by this handoff. No commit, push, PR, registry publication or network deployment was performed.

## Single-command demonstration and dry-run

For future execution, first preserve/verify the original snapshot and create a disposable full working copy as instructed in `phase1-corrections-v1.md`. Run the command below from that disposable copy, not the preserved development root:

```bash
bash scripts/phase1-demo.sh
```

This uses an in-process Foundry EVM, existing dummy fixtures and an installed compiler; no RPC, browser wallet, Anvil startup, broadcast, registry request or credentials. Git subprocess configuration skips copied submodule initialization; repository configuration is not changed. Foundry may print “Installing now,” followed by “Skipping submodule”; no dependency installation is performed by the accepted runner. Compiler network access is disabled with `--offline`.

Actual successful sequence:

1. `python3 scripts/phase1/verify.py`: **537 frozen hashes matched**, archived gas rows/32-group/36-receipt evidence checked.
2. Forge `test --root <working-copy>/contracts --offline --match-contract Phase1DemoTest --match-test testPhase1Demo -vv`: **2 passed**, covering eight named stage markers across V2 and SCOPE v1.2.
3. Forge `test --root <working-copy>/contracts --offline --match-contract ScopeV12PerformanceTest -vv`: **1 passed**.
4. Node `sdk/tools/verify.mjs`: strict build/typecheck and **43 assertions passed**.
5. Frozen hashes checked again: **537 matched**. Final output: `DEMO READY`.

Complete accepted transcript: `phase1-final-evidence/dry-run.log`; stage assertions: `security-demo.log`; separate validator check: `scope-validator-check.log`; SDK results: `sdk-check.log`. The initial dry-run had an overly restrictive test-name filter and attempted submodule bootstrap against existing copied directories; its log is retained as `initial-root-selection-failure.log`. Only the new runner was corrected. No active blocker remains.

This corrected edition reports the previously recorded dry-run; no demo or tests were rerun during documentation correction. The recorded dry-run validates technical execution. The 6½-minute delivery below is an estimated presentation schedule, not a measured human rehearsal.

## Architecture and mechanism verification

Owner → canonical manifest/calls/policy → EIP-712 signature → bound agent → account authentication → consumed intent nonce → external self-call → policy/call checks → ordered target calls → measured outcomes → commit or isolated rollback → outer evidence/strike/quarantine classification.

| Mechanism | Actual source role | Evidence exercised now | Limits |
|---|---|---|---|
| **SIVA — Signed Intent Verification Algorithm** | `contracts/src/CresnexIntentLockAccountV2.sol::_authenticate`, hashing and signature recovery; chain/account/owner/agent/nonce/window/call/policy binding | Valid owner execution; wrong-owner signature blocked with unused intent nonce in both demo variants; SDK checks also cover tampering/replay/domain fields | EIP-712 alone is not replay protection; application nonce enforcement is required |
| **SCOPE** | Experimental pure Swap shape/membership validation in `contracts/research/scope-v1_2/ScopeV12PolicyValidator.sol`, connected through candidate account | Candidate completes the same four-stage security demo; separate pure-validator comparison passes | Scan fusion retains mandatory validation; finite equivalence checks are not exhaustive equivalence proofs |
| **OBER — Ordered Bounded Execution and Rollback** | `executeIsolated`, onlySelf isolation, ordered bounded call package, pre/post state checks | Insufficient-output swap restores input/output balances, output supply and allowance while outer failure handling completes | “Bounded” does not mean arbitrary external code has a universal gas/memory bound; caller still pays transaction fees |
| **EBAQ — Evidence Binding and Agent Quarantine** | Outer `executeIntent` classification, violation mapping, strike state and quarantine gate | Evidence survives inner rollback; strikes 1→2→3; quarantine persists; next intent rejected with nonce unused | Ordinary target failures are non-punitive; outer revert/OOG can undo the outer state too |

These names are source-derived research labels for components of one account execution path, not four independently established novel algorithms. SIVA/OBER/EBAQ expansions were assigned for manuscript organization. Do not invent a historical SCOPE acronym expansion. Tests support behavior within the tested scope; no algorithm is formally proved.

## Research comparison and selected base paper

**Selected policy-enforcement base:** Ahmed Akhtar, Masoud Barati, Basit Shafiq, Omer Rana, Ayesha Afzal, Jaideep Vaidya and Shafay Shamail (2024), *Blockchain Based Auditable Access Control for Business Processes With Event Driven Policies*, IEEE TDSC 21(5), 4699–4716, DOI [10.1109/TDSC.2024.3356811](https://doi.org/10.1109/TDSC.2024.3356811). Bibliography and method were checked against the [author-institution repository](https://orca.cardiff.ac.uk/id/eprint/165872/).

This is the user's selected conceptual base for the current academic framing. Historical implementation lineage from this paper is not established. IntentLock does not implement its automata/composite-policy/weighted-set-cover algorithm. It is not a matched experimental baseline here.

| Existing primary work | Mechanism supported conceptually | Relation to IntentLock | Direct implementation / comparative evidence |
|---|---|---|---|
| **Akhtar et al. (2024)**, above | SCOPE: cheaper auditable policy evaluation; EBAQ: auditability context | Selected base paper; composite policies for event-driven workflows differ from signed asset-bound smart-account policies | Conceptual comparison only; no copied implementation, theorem transfer or matched benchmark claimed |
| [EIP-712](https://eips.ethereum.org/EIPS/eip-712) — standard, not a paper | SIVA: typed signed commitments and domain separation | Actual standard used by account/SDK | Direct technical basis; nonce replay protection is added by the account |
| Li, Choi and Long, [Solythesis, PLDI 2020](https://www.cs.toronto.edu/~fanl/papers/solythesis-pldi20.pdf), DOI 10.1145/3385412.3385982 | OBER: runtime checking of stated invariants; SCOPE: checking-cost motivation | Their compiler instrumentation differs from this account's declared outcome constraints | Retrospective conceptual alignment; compiler/delta-check algorithms not implemented |
| Chen et al., [SODA, NDSS 2020](https://www.ndss-symposium.org/wp-content/uploads/2020/02/24449-paper.pdf), DOI 10.14722/ndss.2020.24449 | EBAQ: runtime observation/classification; SIVA/OBER context | EVM-monitoring framework differs from account-local evidence and containment | Conceptual background only; does not establish this three-strike quarantine design or its correctness |
| [EIP-140](https://eips.ethereum.org/EIPS/eip-140) — standard, not a paper | OBER: failed-frame state reversal | EVM semantics underlying the external-self-call boundary | Direct platform semantics; IntentLock did not invent EVM rollback |

“Supports” means relevant literature or platform basis, not proof, historical influence or novelty attribution. No cited paper was locally reimplemented. Their runtime/CPU/deployment metrics are not comparable to the account-call gas measurement below. Citation verification records are in `phase1-final-evidence/references.json`.

## Actual performance result and correct boundary

| Matched cold Swap workload with eight asset-constraint entries (three distinct token contracts; six entries reference the same filler token; late input/output matches) | Account-call gas |
|---|---:|
| V2 | **274,132** |
| SCOPE v1.2 candidate | **264,272** |
| Difference | **9,860** |
| Reduction | **3.596807…% ≈ 3.60%** |

Matched cold Swap workload with eight asset-constraint entries involving three distinct token contracts. Six entries reference the same filler token. Input/output matches are at the final two constraint positions.

Source: frozen `gas-comparison.csv`, workload `swap-8-late`, measurement `account_call_cold_5M_frame`. The subtraction uses the V2 denominator. This frame excludes setup, signing, deployment and transaction intrinsic/calldata cost; refunds are separately recorded (19,900 in both cited rows). It is not a mainnet receipt-gas, fee, latency or general workload result. Both cited executions succeeded with zero strikes/no quarantine under the comparison's checked state/event conditions.

The current dry-run **separately** observed pure `validateShape` frames of **10,775 gas (v1.1)** and **8,281 gas (v1.2)**. That is not the 274,132→264,272 account-call boundary. The whole test's gas total includes fixture creation and must not replace either measurement. Some non-Swap paths previously cost +95 gas; candidate CREATE-region cost is +14,461 versus v1.1. These tradeoffs prevent a universal optimization claim.

## 6½-minute faculty presentation script

### 0:00–0:40 — Problem

“Delegating a transaction requires more than checking who signed it. An authorized agent might submit the wrong recipient, spend too much, or produce less output than the owner intended. My Phase 1 question is whether a smart account can bind the exact requested action, check its financial outcome, and preserve useful evidence when execution is contained. Cresnex IntentLock is a tested prototype for that question, rather than a claim that arbitrary contracts become safe.”

### 0:40–1:15 — Existing research

“My selected base is Akhtar and colleagues' 2024 work on auditable, event-driven blockchain access policies. It motivates policy enforcement and its evaluation cost. Solythesis provides runtime-invariant context, while SODA provides runtime-detection context. These systems have different goals and instrumentation. I have not reproduced their implementations, and I do not claim IntentLock is faster than them.”

### 1:15–1:55 — Architecture

“The owner constructs and signs a typed manifest containing the account, chain, agent, nonce, validity window and hashes of the ordered calls and policy. The agent submits it to the account. Authentication precedes nonce consumption. Targets execute through an external self-call, allowing the inner effects to revert while the successful outer call records the result. This boundary is essential: a successful outer receipt can represent a contained policy violation rather than a successful transfer.”

### 1:55–2:55 — Four components

“I organize the implementation into four descriptive mechanisms. SIVA verifies authorization and binds the signed package; replay protection comes from the contract nonce. SCOPE evaluates policy shape and includes an experimental scan-fusion optimization. OBER preserves ordered execution and checks measured outcomes inside the rollback boundary. EBAQ binds violation evidence, adds policy strikes and quarantines agents at the configured threshold. These are components of one execution path. The labels are not evidence of four novel algorithms, and testing is not a formal proof.”

### 2:55–4:30 — Live demonstration

[Run `bash scripts/phase1-demo.sh`; allow the audience to read the four markers for each variant.]

“ALLOW shows the intended transfer and nonce consumption. BLOCK shows a wrong-owner signature rejected before consuming its intent nonce. ROLLBACK executes a swap fixture with insufficient output: the test asserts restored balances, output supply and allowance. Its outer policy failure still consumes the nonce and records a strike. Repeating that violation reaches three strikes. QUARANTINE then blocks the next signed intent without consuming its nonce. Both V2 and the experimental candidate pass the same demonstration. The assertions inspect state, not merely printed events.”

[Point to the freeze verification and the 43 SDK assertions. Keep the complete log available for questions.]

### 4:30–5:20 — Measured results

“The matched cold Swap workload has eight asset-constraint entries involving three distinct token contracts. Six entries reference the same filler token, followed by the input/output entries. For this workload only, V2 used 274,132 account-call gas and the candidate used 264,272. The saving is 9,860, approximately 3.60 percent. This is not whole-transaction receipt gas or a general saving. Some other paths and creation cost regress. The frozen package also records 691 passing Solidity tests, 43 SDK tests, 61 frontend checks and a previous local Anvil run with 32 passing scenario groups and 36 actual receipts: 20 deployment/setup receipts and 16 intent-execution receipts, comprising 14 successful outer transactions and 2 reverted transactions. Some SDK rejection scenarios do not broadcast transactions. Those counts represent tests and scenarios, not independent vulnerabilities prevented.”

### 5:20–6:30 — Limits and future work

“Formal verification has not run. The local results depend on the specified policies, conventional token behavior, deterministic fixtures and adequate outer-call resources. A bad owner policy cannot express an unstated safety requirement. The JavaScript SDK is not the on-chain authorization boundary. SCOPE v1.2 remains experimental, and the package is private and unpublished. Future work is reviewed nonce/quarantine/rollback proofs, adversarial token and concurrent-submission tests, browser-wallet and Node-version coverage, and neutral comparisons with equivalent guarantees. Phase 1 establishes reproducible implementation evidence and explicit limits; it does not establish universal superiority or production safety.”

## Evidence status and final checklist

- [x] Exact branch/HEAD plus dirty-tree status captured; artifact/source checksums frozen.
- [x] Internal RC integrity checked; 537 frozen files match before/after dry-run.
- [x] Two offline security demos and separate SCOPE validator test pass; 43 SDK assertions pass.
- [x] Earlier 691/43/61/32-group/36-receipt evidence remains preserved; Anvil is not rerun here.
- [x] Workload-specific gas arithmetic checked; no benchmark artifacts rewritten.
- [x] Base-paper identity and literature distinctions verified; no unsupported novelty claim.
- [x] Runbook and 15 viva answers prepared.
- [x] No network deployment, publication, commit, push, reset or clean performed.
- [ ] Human presentation pacing rehearsal: not measured; rehearse the estimated 6½-minute script.
- [ ] Formal verification, production readiness, browser-wallet coverage and remote CI: not established.

**Final declaration: DEMO READY.** No active technical blocker for this offline academic demonstration. Residual risks and prerequisites are detailed in `phase1-demo-runbook-corrected-v1.md` and the existing SDK release-readiness report.
