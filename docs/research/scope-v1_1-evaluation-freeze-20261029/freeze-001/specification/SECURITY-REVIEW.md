# SCOPE V1.1 security and semantic review

Review status: conditional local research readiness; not an independent production audit or whole-program formal verification. No observed counterexample in accepted tests or the fresh 520-pass confirmation. The candidate is not approved for custody, public-network deployment or general gas-sensitive dependencies.

## Findings

| ID | Finding and evidence | Disposition |
|---|---|---|
| R1 | Hard-coded ABI stride 0xa0, recipient offset 0x40 and address160 mask match current AssetConstraint. Struct/source hashes and compiler settings are frozen. | Maintenance-critical assumption. Any layout/source/compiler change invalidates this review; never silently reuse the binary or proof. |
| R2 | Assembly masks addresses, whereas arbitrary dirty words must not be accepted by masking alone. Existing structural reads dominate the helper. Optimized IR `read_from_calldatat_address` rejects words unequal to their 160-bit value. | Reviewed under the actual control flow. Keep every structural check. Additional targeted offset/aliasing tests remain important before broader evaluation. |
| R3 | Compiler array-tail decoder bounds length and extent; the helper's optimized branch bounds n <= 8. Empty arrays return false; above eight uses the original searches. | No observed out-of-bounds/wraparound issue in the frozen build. Preserve the compiler-validated pointer and fallback; no arbitrary raw pointer entry point. |
| R4 | Prefix mask invariant proves exactly two existential conditions; duplicate witnesses are idempotent and wrong recipient alone cannot set output membership. | Correct under the specified preconditions. No inference from predicate names or overlap scores. Stronger duplicate financial constraints must still all run afterward. |
| R5 | Account enforcement matches V1 after only class/import/immutable-validator wiring; validator matches outside the one helper. Differential decisions, logs, nonces, storage, balances and violations match original V2. | Authorization, ordered calls, spend/recipient bounds, rollback, evidence and quarantine remain unchanged. Local tests do not prove arbitrary external-program equivalence. |
| R6 | Changed available gas can affect gas-sensitive or OOG targets/tokens. | Known residual limitation. First Anvil proposal uses deterministic standard mocks and ample fixed gas; no broad production claim. |
| R7 | Current artifact cache may contain EIP712 ASTs from a different compiler invocation. An offline proposal attempt correctly rejected an unknown immutable ID. | Immutable references must be resolved using the matching compiler output/AST context; never guess or ignore an unknown ID. Resolved for this proposal using a 34-source compiler context: creation bytecode, deployed templates and immutable offset groups match the accepted artifacts exactly. Runtime hashes remain predictions until real Anvil verification. |
| R8 | Historical methodology text contains both semantic-stage and logical-predicate NE terminology. The active methodology amendment leaves primary NE uncertified. | Keep whole-program NE N/A. Stage entries/helper entries/comparisons remain distinct supplementary units; do not silently settle this by relabeling counters. |
| R9 | The active primary paper endpoint is Transfer, while V1.1 only changes Swap shape evaluation. | Proposed Swap pilot is exploratory. It cannot replace the Transfer endpoint or establish the >=10% primary claim. |

## Compiler-backed checks

`ScopeV11PolicyValidator.optimized.yul` is emitted by the pinned compiler with unchanged sources/settings and additional diagnostic output selection. The deployed bytecode exactly matches the accepted validator artifact. Useful review anchors are `read_from_calldatat_address`, `access_calldata_tail_array_struct_AssetConstraint_calldata_dyn_calldata`, the complete preceding asset loop and `fun_hasSwapShapeAssets`. Address canonicality is checked before masking can be reached; the array-tail decoder uses the 0xa0 stride and checks the extent against calldatasize.

The first IR diagnostic omitted Foundry's auto-resolved remappings and was rejected by the compiler; its files remain preserved. The successful `review-compiler-input-002.json` records the exact artifact remappings. No errored output is counted as validation. Diagnostic output selection changes reporting, not the accepted runtime; equality is checked on complete bytecode, not merely source names.

## Reviewed security outcomes

The same-address differential tests check actual protected state as well as decisions/events. Legitimate operations have prescribed token effects and zero residual allowances. Authenticated postcondition failures roll inner effects back while the intended nonce/evidence/strike changes persist. Ordinary target failure consumes its nonce without a strike. Three retained violations cross the quarantine threshold; a later legitimate operation is denied without consuming its new intent nonce. Malformed policies, wrong owner/chain, changed policy/call order and replay preserve the original failure semantics.

These are bounded observed tests, not population ARR/LCR/RC estimates. A rejection event or receipt status alone is insufficient. Complete PEC and whole-program NE remain N/A. Additional tests are specified separately; none are falsely marked executed in this preparation.
