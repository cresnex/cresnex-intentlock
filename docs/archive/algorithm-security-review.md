# Algorithm security review

Evidence labels: **MEASURED** = newly observed gas/measurement; **TESTED** = executed finite automated checks; **FORMALLY PROVED** = solver-verified with reviewed assumptions (none here); **INFERRED** = source/logic analysis; **NOT VERIFIED** = not executed, unavailable, or outside the tested model. Paper-reported results are not locally MEASURED.


## Scope and safety
Original `[LOCAL_PATH]` on `research/scope`, HEAD `60fcd0a715fe4dd05bcf0771d69b5e99c775857f`. The isolated directory is `[LOCAL_PATH]`. The copy preserves the untracked research tree; excludes .git metadata, node_modules, .next and live .env secrets (audit-evidence/excluded-paths.json). The earlier corrected copy and Certora package were inspected first and remain unchanged. The known recorder-assumption correction and its three-version regression were carried into this copy as an explicit baseline test patch.

The four names refer to interacting components of the existing account, not four newly invented independent protocols. Historical documents expand OBER as “Ordered Bounded Execution and Rollback” and EBAQ as “Evidence Binding and Agent Quarantine”; the user's outcome/audit names map to the same functions here. These naming differences do not establish novelty.

## SIVA — authorization
**TESTED:** domain/call/policy/agent/nonce rejection paths in baseline tests; new all-four-variant cross-chain and cross-account tests; signed-manifest account rewriting cannot reuse an old signature; malformed signatures; inclusive validAfter/validUntil endpoints; expiry; ordered-call mutation and policy substitution. Authentication reverts leave the nonce unused. Non-reverting accepted attempts consume it even when execution returns failure.

**INFERRED:** `_authenticate` checks caller registration and quarantine, version/evidence mode, account/owner/chain, validity window, nonce, bounded counts, pure shape, target/operation, ordered calls hash, policy hash, and ECDSA owner recovery. `OpenZeppelin EIP712` binds chain and verifying contract and invalidates its cached domain if the chain changes. The explicit manifest checks and EIP-712 domain bind different fields and preserve distinct error behavior; none were removed as supposedly redundant.

**NOT VERIFIED:** universal cryptographic correctness or arbitrary-calldata formal safety; ERC-1271 contract-owner support is not implemented by this ECDSA-only owner flow. Owner signing mistakes/compromise and an incomplete owner-signed asset policy remain outside agent-authorization protection. EIP-712 itself excludes replay protection; the application's nonce ledger supplies it. [Official EIP-712](https://eips.ethereum.org/EIPS/eip-712).

**Change:** none. **Verdict: READY FOR RESEARCH EVALUATION**, under the stated EOA-owner model and finite evidence; formal verification remains blocked.

## SCOPE — policy validation
**TESTED:** V2, v1, v1.1 and the v1.2 candidate make identical decisions, return/revert evidence bytes, recorded event hashes, selected protected state and refunds over 18 controlled scenarios. Existing candidate differential tests cover every tested membership position, uint boundaries, duplicate identities, zero addresses, truncated/dirty calldata, early matches followed by invalid assets, public arrays above the account limit, changed policies and repeated transactions. Additional malformed module/allowance fuzzing and the combined zero-token/dirty-recipient regression are retained.

**INFERRED:** V2 has separate Swap input/output searches; v1 fuses membership searches; v1.1 uses a bounded assembly membership scan after a full canonical asset pass. The new `candidate entry point` and `fused helper` combine mandatory asset-address validation with the two membership predicates. Every asset is still visited; there is no early return after finding witnesses, persistent cache, external call, policy bypass or token/recipient deduplication. Module ABI decoding remains after asset/allowance validation. The candidate initially changed dirty-ABI error priority; this was detected and corrected before acceptance.

**MEASURED:** validator frame 10,775 → 8,281 gas for declared late-eight-asset case. Full cold account call 274,132 V2 / 266,739 v1.1 / 264,272 candidate: 3.5968% below V2, 0.9249% below v1.1. Some non-Swap paths cost 95 more gas; deployment also increases. This candidate is not a universal optimization.

**NOT VERIFIED:** exhaustive equivalence for all raw ABI encodings and gas limits; formal scene validation; production adoption. **Verdict: READY FOR RESEARCH EVALUATION** as an isolated, workload-specific candidate. Broad “always cheaper” claim: rejected.

## OBER — outcome enforcement and rollback
**TESTED:** successful transfer/native/approval/swap/batch controls; overspend, wrong recipient and insufficient-output postconditions; allowance restoration; ordinary target failure; NFT missing/wrong delivery and callback/reentrancy tests against the candidate; existing stateful invariant handlers. Candidate/V2 differential traces show attempted transfer/mint effects are reverted while outer containment survives.

**INFERRED:** `executeIsolated` remains external onlySelf; it validates calls and stateful policies, snapshots balances, executes signed calls in order, then applies `outcome checks`. It measures native maxSpend/final balance, each listed token's account loss and recipient gain/final balance, and final allowances. Failure of the external self-call rolls back its subtree. No account source behavior was changed in the candidate.

**NOT VERIFIED:** arbitrary token semantics, fee-on-transfer/rebasing/malicious balance-reporting assets, all external protocol behaviors or assets omitted from the signed policy. Net deltas do not describe every intermediate flow. Counts are bounded, but calldata size and forwarded target gas are not a universal resource bound. Full outer OOG/revert rolls back the outer nonce/evidence too; persistent containment assumes adequate gas for outer completion. No per-target gas guarantee is claimed.

**Change:** none. **Verdict: READY FOR RESEARCH EVALUATION** for modeled assets/protocols, not a universal custody-safety certificate.

## EBAQ — evidence and quarantine
**TESTED:** exact failure/violation evidence binding; nonce consumption after accepted failure; zero strikes for ordinary target failure; stored records and strikes for policy violations; third-strike quarantine and fourth-intent denial; records retained; agent re-registration and strike reset do not clear quarantine; authorized unquarantine restores use while unauthorized unquarantine fails.

**INFERRED:** `outer classification` distinguishes non-PolicyViolation self-call failure from authenticated policy violations. Ordinary failures emit ExecutionFailed and return a bound key without a violations mapping record or strike. Policy violations persist a record containing digest, agent, code, module, calls hash, inner evidence, strike/quarantine and block/time; emitted and returned keys bind that context. Removing those writes would weaken the intended durable-evidence contract, so no write-elision change was made.

Bounded target-revert evidence includes original return-data length plus a copied prefix, not a collision-resistant transcription of every suffix byte. Log recorder behavior is distinct from canonical receipt evidence. Owner may intentionally reset strikes/unquarantine; administrative recovery is not an agent bypass. uint64 strikes increment unchecked; overflow after an astronomically long/admin-restored history is a boundary for future formal modeling, not a newly demonstrated practical exploit or optimized regression.

**NOT VERIFIED:** forced evidence persistence under whole-transaction OOG; exhaustive enum/state-boundary proofs; complete forensic reconstruction from bounded hashes alone. **Verdict: READY FOR RESEARCH EVALUATION**, subject to these explicit semantics.

## Current test evidence
Corrected baseline: 543 passed / 0 failed / 1 optional skip. Expanded suite: 676 passed / 0 failed / 2 optional skips. Research suite: 281 passed / 0 failed / 2 skips. Formal proofs: **0**. Detailed logs and all eight deliverables are listed in README.md.
