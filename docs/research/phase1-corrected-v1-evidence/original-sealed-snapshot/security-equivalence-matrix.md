# Security equivalence matrix

Evidence labels: **MEASURED** = newly observed gas/measurement; **TESTED** = executed finite automated checks; **FORMALLY PROVED** = solver-verified with reviewed assumptions (none here); **INFERRED** = source/logic analysis; **NOT VERIFIED** = not executed, unavailable, or outside the tested model. Paper-reported results are not locally MEASURED.


| Obligation | Signature-only A | V2 | v1 | v1.1 | v1.2 candidate | Current evidence |
|---|---|---|---|---|---|---|
| Owner/agent/chain/account authorization | Narrow personal-sign authorization | TESTED | TESTED | TESTED | TESTED | Baseline + AlgorithmSecurity domain tests |
| Ordered target/value/calldata commitment | Not implemented | TESTED | TESTED | TESTED | TESTED | Matrix ordered/recipient mutation controls |
| Policy commitment | Not implemented | TESTED | TESTED | TESTED | TESTED | Policy-substitution rejection |
| Nonce replay rejection | TESTED | TESTED | TESTED | TESTED | TESTED | Matrix + stateful invariants |
| Accepted failure consumes nonce | No: failed target reverts nonce | TESTED | TESTED | TESTED | TESTED | Native target failure; warm router failure |
| Asset deltas and final allowance caps | Not implemented | TESTED | TESTED | TESTED | TESTED | Unit/differential/NFT tests |
| Unauthorized post-state rollback | No general policy layer | TESTED | TESTED | TESTED | TESTED | Overspend/wrong-recipient/postcondition scenarios |
| Ordinary failure does not strike | No strike system | TESTED | TESTED | TESTED | TESTED | Failure classification and nonce assertions |
| Durable policy evidence/strikes | Not implemented | TESTED | TESTED | TESTED | TESTED | Stored records + differential evidence/events |
| Third-strike quarantine/denial | Not implemented | TESTED | TESTED | TESTED | TESTED | Matrix and retained-evidence suites |
| Re-register/reset cannot clear quarantine | Not applicable | TESTED | TESTED | TESTED | TESTED | New cross-variant admin regression |
| Noncanonical ABI exact rejection | Different ABI | TESTED | Existing differential tests | TESTED | TESTED after F1 fix | Raw/truncated + combined-invalid regression |
| Reentrancy/callback containment | NonReentrant but weaker policy | Existing tests | NOT VERIFIED generally | NOT VERIFIED generally | TESTED NFT/admin inherited suite | No universal callback claim |
| Arbitrary token semantics/all external callees | NOT VERIFIED | NOT VERIFIED | NOT VERIFIED | NOT VERIFIED | NOT VERIFIED | Standard mocks are not a universal asset model |
| Universal formal nonce/quarantine/rollback guarantees | NOT RUN | NOT RUN | NOT RUN | NOT RUN | NOT RUN | Missing formal toolchain/key |

The controlled matrix asserts identical signed payload bytes, outer return/revert bytes (including evidence), recorded event hashes, selected protected state/storage and refunds for each of the four policy-account arms across 18 scenarios (72 arm observations). The selected-state digest is not a hash of the entire EVM; separate invariant/retained-record tests complement it. Logs are Foundry recorder observations, not newly mined receipts. 79 account-call observations include seven weaker-baseline A observations; 11 A scenario rows are explicitly NOT APPLICABLE.

The signature-only recipient-mutation control transfers 100e6 to the thief; all policy-account versions reject before execution. This demonstrates a deliberate baseline limitation and is not a newly found regression in IntentLock. Swaps/batches/quarantine are not fabricated for A's single-call interface.
