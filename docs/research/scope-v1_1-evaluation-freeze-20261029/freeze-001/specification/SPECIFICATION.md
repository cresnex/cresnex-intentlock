# Frozen SCOPE V1.1 specification

Status: accepted locally validated research candidate, prepared for bounded evaluation. No V1.2 or production change. Complete policy-only PEC and whole-program NE remain N/A.

## Scope and exact semantic condition

Only Swap shape membership is optimized. Other modules and phases retain the original validator logic. All asset/allowance structural validation runs before the helper, and router/input/output/recipient checks retain their order. For asset array A, input I, output O and recipient R, original V2 requires:

`(exists a in A: a.token = I) AND (exists b in A: b.token = O AND b.maxSpend <= UINT256_MAX AND b.recipient = R AND b.minReceive >= 0)`.

Since those bound arguments are specifically UINT256_MAX and zero, and the fields are uint256, this equals `exists input-token witness AND exists output-token/recipient witness`. This simplification is not valid for arbitrary helper arguments. Every actual spend, receipt, allowance and final-balance postcondition is still enforced separately.

## Formal pseudocode

```text
SCOPE11_SWAP_SHAPE(A, I, O, R):
    # Called only by the unchanged Swap branch after structural checks.
    if |A| > 8:
        return ORIGINAL_HAS_TOKEN(A,I)
           AND ORIGINAL_HAS_ASSET(A,O,UINT256_MAX,R,0)

    input  := address160(I)
    output := address160(O)
    recipient := address160(R)
    cursor := compiler_validated_calldata_start(A)
    end := cursor + 160 * |A|
    witnesses := 0
    while cursor < end:
        token := address160(CALLDATALOAD(cursor))
        if token == input:
            witnesses := witnesses OR 1
        if token == output:
            if address160(CALLDATALOAD(cursor+64)) == recipient:
                witnesses := witnesses OR 2
        if witnesses == 3:
            return true
        cursor := cursor + 160
    return false
```

No witness survives the helper invocation. No cache crosses an external call, policy phase, changed policy or transaction. The fallback above eight preserves the standalone public validator's behavior; the account itself still rejects more than eight assets under its unchanged guard.

## Correctness argument

After processing prefix A[0..k), bit 0 is set iff that prefix contains an input-token witness, and bit 1 iff it contains an output-token witness with the required recipient. This holds initially for the empty prefix. Each iteration ORs exactly the fact established by that entry; OR is idempotent, so duplicates neither invalidate a witness nor invent one. Early success requires both witnesses. If the loop ends without both, an original existential condition is false. The loop terminates because cursor increases by 160 within a finite validated array.

The mandatory preceding shape loop checks every token/recipient using typed calldata reads. If token is zero, it rejects before the helper; otherwise it also reads/checks recipient. Thus every successful path to the assembly has checked both address fields of every entry. The optimized IR confirms address canonicality checks, array bounds and stride. The IR diagnostic's entire deployed validator bytecode matches the accepted artifact exactly; it is not a different implementation.

## Assumptions and invariants

1. Pinned Solidity 0.8.26, optimizer 200, via-IR, Cancun, dependency commits and source bytes are part of the freeze.
2. AssetConstraint ABI is exactly five 32-byte words: token +0, maxSpend +32, recipient +64, minReceive +96, minFinalBalance +128; stride 160. This is calldata ABI layout, not packed storage layout.
3. The pointer/length is a compiler-decoded calldata array. The generated decoder bounds length and requires the array extent within calldata. On the optimized path n <= 8, multiplication is at most 1,280 bytes; the validated extent prevents end/cursor wraparound. Assembly performs no memory/storage writes, calls or logs.
4. Canonicality/structural checks dominate the helper call. No external call or data mutation occurs between those checks and the pure scan. Masking cannot serve as permission to accept dirty address encodings.
5. Owner verification, EIP-712 domain, ordered calls/policy binding, nonce protection, batch controls, stateful checks, execution, all financial/recipient postconditions, rollback, failure classification, retained evidence, strikes and quarantine remain unchanged.
6. Equal semantic results assume ample equal gas and the declared deterministic mocks. Optimizing gas changes fuel available to later calls; identical behavior for arbitrary gas-sensitive/OOG dependencies is not proven.
7. A future change to the struct, helper call site, canonicalization, dependencies, optimizer or compiler invalidates this frozen review and requires a new freeze. The >8 fallback preserves semantic behavior, not a universal gas guarantee.

## Complexity

For variable n, original V2 performs up to two membership scans, O(n); V1 and V1.1 also remain O(n). V1.1 changes constants, not asymptotic order. Late distinct witnesses at n-2/n-1 require 2n-1 original scan visits versus n in the fused scan. Duplicate/early witnesses can reduce either path. The helper uses O(1) auxiliary stack state. With the account's fixed n <= 8 bound, this helper has a constant maximum of eight iterations. The whole shape function still performs its mandatory O(n+m) asset/allowance structural passes. No claim of reduced semantic NE follows from fewer instructions or visits.

## Mentor-ready explanation

“SCOPE V1.1 answers two exact policy membership questions in one bounded, read-only traversal. A two-bit mask records whether the required input token and correct output-token/recipient witnesses have appeared. We prove those bits equivalent to the original existential checks, retain all authorization and financial/security checks, and bind the implementation to the compiler and ABI layout that were reviewed. Local gas diagnostics improve all changed cases in the accepted set, but remain exploratory call-level measurements rather than certified policy-only cost or a representative research result.”
