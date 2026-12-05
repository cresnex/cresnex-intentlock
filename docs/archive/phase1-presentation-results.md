# Phase 1 presentation results

## Defensible statement
**TESTED:** IntentLock's corrected baseline reproduces at 543 passing Solidity tests, no failures and one optional skip; research baseline is 177/0/1. The expanded package passes 676 tests with no failures and 2 optional skips. The new candidate's combined-invalid ABI regression was found and fixed, with its assertion preserved.

**MEASURED:** A new isolated SCOPE v1.2 candidate fuses mandatory Swap asset validation and membership checks. In the controlled cold late-eight-asset successful swap, account-call gas is V2 274,132, v1.1 266,739, candidate 264,272: **3.60% below V2**, **0.92% below v1.1**. Two runs reproduce identical gas/outcome rows.

**Tradeoffs:** Some non-Swap paths cost +95 gas; CREATE-region gas is +14,461 higher than v1.1. The optimization is not universally cheaper. Signature-only measurements are a weaker-security reference, not equivalent protection.

**INFERRED and TESTED:** SIVA/OBER/EBAQ behavior was preserved; authorization, nonce handling, outcome rollback, evidence and quarantine agree in tested scenarios. These component names do not establish four new published algorithms.

**NOT VERIFIED:** Formal proofs (0 executed), current receipt gas, transaction latency, full preregistered corpus execution and superiority over published systems. Certora remains blocked by uv/toolchain/key prerequisites. Historical six pilot flags are not six new executed rollback cases.

## Suggested spoken claim
“We preserved the original source and reproduced the corrected test baseline. We then built a small Swap-validation candidate, caught and fixed a malformed-input equivalence regression, and measured a workload-specific gas reduction while retaining the tested authorization, rollback and quarantine behavior. We also measured slower paths and higher creation cost. Formal verification and matched receipt-level evaluation remain pending.”

## Next milestones
1. Reproduce this package using the Foundry, SDK, and frontend commands in README.md, then review the archived source/log bindings.
2. Run a reviewed V2 nonce proof, then quarantine and rollback across variants; complete assumptions and reachability.
3. Extend neutral matched experiments before claiming broader performance/security superiority. Do not use CPU overhead, call gas, receipts or mining latency interchangeably.
