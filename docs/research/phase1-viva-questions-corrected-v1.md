# Phase 1 — 15 faculty viva questions and answers

> Documentation-only corrected edition v1. The original handoff and its seal remain untouched. Use `phase1-corrections-v1.md` for the five-issue resolution table, verification instructions and dependency inventory. The original 537-file manifest is a **selective source/evaluation freeze**, not a fully hermetic compiler/library/runtime/build snapshot. This edition contains no new experimental results. **Formal verification NOT RUN.**


1. **What precise problem does IntentLock address?**  
It binds an agent's execution to owner-signed calls and policy constraints, checks declared outcomes, and records contained policy violations. Authorization alone does not ensure the intended recipient, spending limit or output. Safety still depends on the owner expressing the right policy.

2. **What is the selected base paper?**  
Akhtar et al. (2024), *Blockchain Based Auditable Access Control for Business Processes With Event Driven Policies*, DOI 10.1109/TDSC.2024.3356811. It is the selected conceptual policy-enforcement base. IntentLock does not implement its composite-policy construction or use it as a measured baseline.

3. **Are SIVA, SCOPE, OBER and EBAQ four proven novel algorithms?**  
No. They organize source-derived mechanisms in one account execution path. SIVA/OBER/EBAQ names were assigned for academic explanation. The substantiated experimental result is a specific policy-validator optimization with tested behavior, not proof of four independent innovations.

4. **What exactly is signed?**  
The typed manifest binds version, account, owner, agent, chain ID, ordered-calls hash, policy hash, nonce, time window, batch permission and evidence mode. Calls bind targets, values, calldata and operation; constraints bind declared spending, recipients, outputs and allowances. Alteration invalidates commitments/signature authorization.

5. **Does EIP-712 prevent replay by itself?**  
No. It defines typed signing/domain separation. IntentLock checks and consumes an account-wide intent nonce and checks the time/domain bindings. The submitting EOA's transaction nonce is a different counter.

6. **When is the intent nonce consumed?**  
After authentication, before isolated execution. A completed policy violation or ordinary target failure consumes it. Authentication rejection leaves it unused. An outer transaction revert, including out-of-gas, can undo the outer nonce write. The offline demonstration covers authentication rejection, policy rollback and quarantine. Separate tests and archived Anvil runs cover other failure categories, including ordinary target failure and a mined expiry-related transaction revert. Outer out-of-gas behavior follows implementation/EVM semantics; it was not experimentally demonstrated by this offline demo.

7. **How can evidence survive rollback?**  
Target calls and outcome checks run in an external self-call. A failure reverses that inner frame. The outer caller classifies the result and can write evidence and strike state if it completes successfully. Reverting the entire outer transaction would also undo those writes.

8. **What distinguishes an ordinary target failure from a policy violation?**  
An ordinary failure returns false, emits ExecutionFailed and consumes the authenticated nonce, but does not add a policy strike or store a policy-violation record. A classified policy violation adds a strike and durable violation evidence in the completed outer call. This avoids penalizing an agent for every target revert.

9. **What triggers quarantine, and is it universally three strikes?**  
The account compares persistent strikes with its configured threshold. The demo uses the existing threshold of three. A quarantined agent is rejected during authentication; its next intent nonce remains unused. Owner administration can manage containment, so trusted owner actions remain part of the threat model.

10. **What is the measured SCOPE improvement?**  
The matched cold Swap workload contains eight asset-constraint entries involving three distinct token contracts. Six entries reference the same filler token. For this late-match workload only, account-call gas fell from 274,132 to 264,272: 9,860 / 274,132 ×100 = 3.596807…%, rounded to 3.60%. It is not whole-transaction gas, mainnet fee saving, latency improvement or a universal result.

11. **Why show a separate 10,775→8,281 gas result?**  
That is the pure validateShape frame comparing v1.1 with v1.2, freshly exercised by the demo. The 274,132→264,272 result compares whole account-call frames against V2 and comes from the frozen matched benchmark. The boundaries and baselines differ; they cannot be substituted or added.

12. **What are the optimization tradeoffs?**  
The candidate fuses mandatory Swap asset validation and membership work while retaining rejection checks. Some non-Swap calls cost 95 gas more, and the measured CREATE region costs 14,461 more than v1.1. Different asset positions and workloads can have different savings. Finite equivalence testing does not cover every malicious target or gas environment.

13. **What do the test counts establish?**  
The recorded baseline has 691 passing Solidity tests, 43 SDK tests, 61 frontend checks and 32 passing Anvil scenario groups with 36 actual receipts: 20 deployment/setup and 16 intent-execution receipts, comprising 14 successful outer transactions and 2 reverted transactions. Some SDK rejection scenarios do not broadcast transactions. The previously recorded final offline demo reran two security tests, one validator test and 43 SDK assertions. Counts include inherited tests and are not counts of independent attacks defeated, proof obligations or coverage percentages.

14. **Is the SDK the security boundary, and is this formally verified?**  
The contract is the authorization boundary; JavaScript checks can be bypassed. SDK checks help reject malformed/tampered input and interpret results correctly. Formal verification is NOT RUN. A zero-known-vulnerability dependency audit is a point-in-time package check, not a proof of contract or application security.

15. **What remains before a production claim?**  
Review specifications and assumptions, execute formal proofs, extend adversarial-token/concurrency/finality tests, validate browser wallets and supported runtime versions, and run neutral matched comparisons. Owner policy completeness, token behavior, resource exhaustion and trusted RPC/receipt interpretation remain risks. SCOPE v1.2 stays experimental; the private internal RC is not approved for production custody or publication.
