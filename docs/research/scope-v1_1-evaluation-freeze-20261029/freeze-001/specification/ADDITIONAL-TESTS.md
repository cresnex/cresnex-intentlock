# Exact additional tests — proposed, not implemented or executed here

Preserve the frozen candidate and existing tests. Add any approved cases in a new evaluation-readiness test file, then create a successor evaluation/test freeze. This does not require starting V1.2 or changing the algorithm.

## P0 before the first controlled Anvil run

1. `testSelectedScope11FixtureAndRuntimeBindings`: compare fixture constructor inputs, immutable patches and exact runtime hashes; negative cases use another build's AST IDs, wrong validator, wrong chain ID and wrong owner. Unknown IDs or mismatched templates must stop before selected actions.
2. `testSixActionSelectionAndFeesFailClosed`: accept only the proposed six action IDs/order; reject extra/missing/duplicated/reordered actions, altered calldata/value/sender/recipient, legacy type, wrong nonce, either fee cap changed, non-loopback/forked RPC, wrong freeze and stale pre-state. No collector is enabled by this preparation.
3. `testFixtureResetAndIncompleteReceipt`: verify all protected tokens/allowances, owner/agent configuration, replay state and EOA nonces after snapshot/revert; classify submitted-but-incomplete observations correctly. Failures stop later actions and retain evidence, without retry.

## P0 before broader research/security claims

4. `testRawDynamicOffsetsAndAliasingEquivalent`: mutate Policy head, assets/allowances/moduleData offsets to 0, 31, 32, 33, another tail, and UINT_MAX; mutate declared array length to 0, 1, 8, 9 and UINT_MAX without supplying matching data. Compare V2/V1.1 exact success/revert bytes at equal ample gas. Noncanonical encodings accepted by V2 are not automatically prohibited by the test; equivalence is the oracle.
5. `testRawBoundaryCutsEquivalent`: truncate at each head/tail boundary and one byte on either side; for every asset include token word end, recipient start/end, and 160-byte entry end, plus moduleData start/end. Existing cuts every 31 bytes are useful but not an exhaustive boundary proof.
6. `testAddressCanonicalityAllRelevantWords`: for token and recipient in every entry, and router/input/output/recipient moduleData words, set bits 160, 191, 200 and 255; combine with low-160-bit zero, valid and wrong identities. Exercise public validateShape and full signed executeIntent. Require original errors, unchanged nonces/strikes and no protected effects. Existing single high-bit and arbitrary-word fuzz cases do not exhaust this matrix.
7. `testFullAccountWitnessOrdering`: canonical policies at n=2,3,4,8 with output-before-input, input-before-output, first/last witnesses and late misses. Retain byte-identical signed inputs per pair. Check full economic effects, not only shape bools. Existing pure 190-position coverage does not replace these full-account cases.
8. `testRepeatedWitnessesWithStricterPostconditions`: multiple input witnesses; wrong-recipient output before a correct one; repeated matching output constraints; duplicates carrying different maxSpend/minReceive. A shape witness must not skip any later stricter financial constraint. Example: output constraints minReceive=0 and minReceive=2e18+1, actual output=2e18 must roll back; input maxSpend=100e6 and 50e6, actual spend=100e6 must roll back. Verify retained violation, nonce, strike and zero surviving unsafe effects.
9. `testFallbackCardinalityAndRejection`: standalone validator n=0,1,2,3,4,8,9,16 with present/missing/duplicate witnesses and typed uint256 extremes. Account n=9/16 must still reject under the original count guard before nonce use; standalone n>8 must preserve original searches/return data. Current n=9 test covers one successful shape, not every fallback failure.

## P1 and scope limitations

10. Test reentrant targets, target failure after partial effects, nonstandard ERC20 return data and gas-dependent balanceOf behavior under explicit assumptions. Record genuine V2/V1.1 behavioral differences rather than weakening assertions. The first small pilot excludes such dependencies and cannot support universal claims.
11. Extend boundary/property testing to fixed alternative seeds and independent reviewer-authored cases, retaining failed seeds and counterexamples. Keep typed policy-stage counts, external/helper entries and comparison counts separate; do not promote them to primary NE.

These are test requirements, not observed results. No new production checks, cache invalidation mechanism, broad transport or benchmarking framework is authorized by this document.
