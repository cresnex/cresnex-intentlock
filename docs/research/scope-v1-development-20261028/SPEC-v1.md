# SCOPE V1: same-phase pure predicate scan fusion

Local research candidate only. Original production V2 is preserved. This is one narrowly scoped optimization, not an implementation of a general policy-result cache or an audited production release.

## Concrete repeated work

In `Phase4PolicyValidator.validateShape`, Swap performs two existential searches over the same signed, immutable calldata asset-constraint array:

1. `_hasToken(policy, input)` asks whether any constraint names the input token.
2. `_hasAsset(policy, output, type(uint256).max, recipient, 0)` asks whether an output/recipient constraint exists.

The latter helper also compares uint256 `maxSpend <= uint256.max` and `minReceive >= 0`. For these particular actual arguments those comparisons are tautologies. They remain essential with other arguments and all other helper callers stay unchanged.

The historical partial profiles show source-identifiable validator work and unresolved surrounding costs. They justify inspecting this code path; neither those numbers nor predicate names/Jaccard scores establish equivalence or predict a certified saving. This candidate was chosen from the source semantics and then measured locally.

## Mechanism and pseudocode

Only the Swap **shape** branch delegates to a new private pure helper. General structural shape checks still run first, over every asset and allowance. Router/input/output/recipient nonzero checks and input != output remain exactly where they were.

```text
SCOPE_SWAP_SHAPE_ASSETS(assets, input, output, recipient):
    if len(assets) < 4:
        return ORIGINAL_HAS_TOKEN(input)
           and ORIGINAL_HAS_ASSET(output, UINT_MAX, recipient, 0)

    inputFound  := false
    outputFound := false
    for item in assets, in original order:
        if not inputFound and item.token == input:
            inputFound := true
        if not outputFound and item.token == output
                           and item.recipient == recipient:
            outputFound := true
        if inputFound and outputFound:
            return true
    return false
```

SCOPE V1 fuses two searches into one traversal and stops once both immutable facts are known. Booleans are local variables for this invocation only. There is no mapping, storage/transient cache, policy hash cache, phase-crossing memo or external result reuse.

## Safety preconditions and equivalence argument

Let A be the finite asset array, I the input token, O the output token and R the required recipient. The original condition is:

`(exists a in A: a.token = I) AND (exists b in A: b.token = O AND b.maxSpend <= UINT_MAX AND b.recipient = R AND b.minReceive >= 0)`.

All compared bounds are uint256. Consequently this equals:

`(exists a in A: a.token = I) AND (exists b in A: b.token = O AND b.recipient = R)`.

Induction over a processed prefix proves that `inputFound` equals input membership in that prefix and `outputFound` equals output/recipient membership in that prefix. They only move false → true. Early true is therefore sound; false at end is equivalent to a missing original witness. Array duplicates and witness ordering do not affect the existential conjunction. Matching a token without the correct recipient never proves output membership. General validation of all asset entries precedes the fused search, so early matches cannot hide a later zero token/recipient.

Both original searches and the fused search read only the same calldata in one pure shape invocation. No external call, storage read/write, time/price lookup or policy mutation occurs between these two facts. This is the basis of equivalence, not a policy-overlap score or a shared predicate name.

## Preserved security invariants

- EIP-712 name/version, manifest hashing/domain, owner recovery, registered-agent/time/chain/account checks are unchanged.
- Signed ordered calls and policy hash, nonce checks/consumption and batch restrictions are unchanged.
- The validator's call checks, stateful checks, all per-constraint financial/recipient/allowance postconditions and target execution are unchanged.
- Self-call isolation, rollback, target-failure handling, violation decoding, evidence hashes/storage/events, strikes and quarantine are unchanged.
- No decision is reused after an external call, for a new policy, in a later phase or across transaction boundaries.
- No new storage is introduced. Account storage layout/inheritance and existing external selectors remain unchanged. The isolated candidate constructor deploys its own modified immutable validator; it does not replace the validator of an existing V2 account.

`source-scope-review-final.json` checks normalized Solidity tokens including string literals: the account enforcement body is identical after only class/import/validator wiring changes; all validator code outside the Swap shape branch and new helper is identical. Differential tests additionally compare same-address execution decisions, exact revert/return/evidence bytes, logs and protected state.

## Fallbacks and explicit limits

Arrays shorter than four use the original two searches. Every non-Swap module, every other `_hasAsset` caller, all calls/stateful/outcome phases and all authentication/containment work use original logic. Invalid structure still fails the original guards. The account's original eight-asset maximum remains enforced; the pure validator helper does not add a different public limit.

No other predicate is eligible just because it looks similar. If the bounds were not UINT_MAX/0, data were mutable, a search consulted external/stateful inputs, or reuse crossed a call/phase/transaction, this rewrite would require a new proof and tests and must not be applied automatically. There is no automatic generalization in this implementation.

As with any gas optimization, gas available to subsequent calls changes. Tests use fixed ample gas and deterministic mock assets/targets. This is a predicate truth-value proof plus bounded differential evidence, not a formal proof of identical behavior for arbitrary gas-sensitive or out-of-gas contracts, unusual tokens or adversarial dependencies. Existing V2 security assumptions/limitations remain. The candidate is not approved for custody or production deployment.

## Gas mechanism and expected scope

For n constraints with input at n−2 and output at n−1, the original scans visit `(n−1)+n = 2n−1` entries; the fused scan visits n. Early witnesses can reduce traversal work less. All financial snapshots, target calls and postcondition checks still occur, so total-operation gains can be small. A length branch/helper adds overhead to short policies and can cause a regression. Deployment size/cost can increase.

No claim is made that semantic NE decreases: all required policy stages remain. Loop visits/comparisons are a supplementary work unit, not the paper's Number of Evaluations. Complete PEC and whole-program NE remain N/A.

## Mentor-ready explanation

“SCOPE V1 replaces two pure searches of one signed policy array with one search that tracks two precisely defined facts. It does not trust a cached authorization or skip postconditions. The original V2 still decides what must be true; the candidate avoids traversing the same immutable array twice to establish those facts. We compare both contracts with identical addresses, signatures, state and call gas, including attacks and rollback, then report measured call-level savings and regressions. This first version proves a small local optimization; it does not yet establish the paper's 10% target or certify PEC/NE.”
