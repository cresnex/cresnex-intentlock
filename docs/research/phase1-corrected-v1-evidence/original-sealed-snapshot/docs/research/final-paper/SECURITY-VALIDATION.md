# Security validation and consumed execution approval

The 10-action / 28-setup batch was explicitly approved in this chat. Freeze `2702f54bb455702d3784b5771d263e6b6d6d9224531689530ea620aa84944ad7` matched its unchanged driver and configuration. Activation used a separate exact-scope approval file, without changing covered source. Preflight passed. Only owned disposable loopback Anvil instances, test accounts and mock assets were used; no fork/public network.

## All ten planned dispositions

| Exact action | Disposition |
|---|---|
| V2/auth/bad-owner-signature | OBSERVED_VALIDATED |
| V1.1/auth/bad-owner-signature | OBSERVED_VALIDATED |
| V2/containment/1-overspend | SUBMITTED, FAILED_INCOMPLETE: security trace size limit |
| V2/containment/2-wrong-recipient | NOT_EXECUTED |
| V2/containment/3-insufficient-output | NOT_EXECUTED |
| V2/containment/4-quarantined-legitimate-denied | NOT_EXECUTED |
| V1.1/containment/1-overspend | NOT_EXECUTED |
| V1.1/containment/2-wrong-recipient | NOT_EXECUTED |
| V1.1/containment/3-insufficient-output | NOT_EXECUTED |
| V1.1/containment/4-quarantined-legitimate-denied | NOT_EXECUTED |

Actual execution: 21 setup transactions and 3 selected submissions, 24 broadcasts total. No silent retry, resubmission or replacement. Three owned chains were used and shut down. Reset/cleanup verification passed. Seven actions are not successful measurements. Their precomputed expected hashes, if present in FAILED.json, are **planned hashes**, not proof of submission. The derived CSV distinguishes these fields.

Two authentication diagnostics verified expected signature rejection, unchanged signed-intent nonce and protected token/allowance/storage state, with EOA nonce/fee changes accounted separately. This is one matched failure case, not an exhaustive authentication proof. Their identical transaction hashes on different isolated chains are indexed by arm/instance.

## Trace guard failure and interpretation

The first overspend retained submitted hash `0xe933778c19b5212c5fc44cdaeb3514371a280756f2dfbdbd14f5fe509a770c29`, its receipt and post-state in the raw journal. The guard serializes a combined callTree/opcodes object with pretty indentation and enforces a 16,000,000-byte ceiling. The opcode object alone occupies 15,854,516 pretty-serialized bytes versus 8,661,097 compact bytes, with 31,163 structLog entries; wrapping it inside another object increases indentation overhead. Offline exact JavaScript reserialization gives 17,608,877 combined bytes, exceeding the frozen limit by 1,608,877; see qa/trace-size-root-cause.json. Comparing only compact trace size with the combined pretty serialization is invalid.

This is an instrumentation-size failure, not a demonstrated security mismatch. It also is not a validated rollback: phase/frame and provisional-write verification did not complete. Do not infer containment from a receipt flag, event or unchanged final state. The applicable overspend remains enrolled/unresolved. All subsequent selected actions stopped. Cleanup and shutdown succeeded. The consumed approval grants no retry.

## Evidence hierarchy and remaining readiness

| Obligation | Source/Foundry evidence | Matched real-Anvil status |
|---|---|---|
| Legitimate Swap economics | Differential protected state tests | Both contexts validated in exploratory/validation runs |
| Bad owner signature | Existing and exact-cohort tests | One matched case passed |
| Intent replay | Differential nonce tests | Initial success and replay denial in both arms passed |
| Overspend containment | Source plus offline tests | V2 submitted but incomplete; V1.1 not executed |
| Wrong-recipient containment | Source plus offline tests | Not executed in approved batch |
| Insufficient-output rollback | Source plus offline tests | Not executed in approved batch |
| Retained evidence and key binding | Source plus offline sequence tests | Matched live sequence incomplete |
| Strike progression 1/2/3 | Source plus offline sequence tests | Matched live sequence incomplete |
| Threshold-three quarantine and denial | Source plus offline tests | Matched live sequence incomplete |
| Ordinary target failure without strike | Source plus offline tests | Not part of this live approval |
| Arbitrary malformed ABI / token behavior | Specific fixture/fuzz tests only | General assurance unsupported |

Full driver invariants remain: distinct outcome phases; native balances reconciled as transfers plus actual fee, not frozen fee cap; signed-intent nonce distinct from EOA nonce; every relevant token balance/allowance/storage field checked; prior evidence persisted across sequence steps; no reset inside a sequence; equivalent reset before a separate implementation sequence; code/chain/actor/input identities checked. These requirements are not relaxed because observation is incomplete.

## Smallest next step (not executed)

1. Offline review of trace representation and byte accounting. Preserve the entire failed run.
2. Implement bounded trace processing that proves completeness of required frames/writes, with negative tests for truncation and inconsistent evidence. Do not merely enlarge/remove the cap or accept missing trace data.
3. Create a successor diagnostic freeze; review exact diff and approval scope.
4. Request a separately authorized fresh-chain conformance sequence. Do not continue from the incomplete chain or reuse this consumed approval.

Live security evidence is diagnostic, not a population ARR/RC estimate. Complete PEC, whole-program NE and precise mining latency stay N/A.

The incomplete receipt is indexed in data/incomplete-containment-observation.json. Its observed gas is diagnostic only; no completed latency/security measurement is invented.
