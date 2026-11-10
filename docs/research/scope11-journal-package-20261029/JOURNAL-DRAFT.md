# A bounded membership-scan optimization for Cresnex IntentLock: SCOPE V1.1

**Technical manuscript draft, 29 October 2026.** This is a source-grounded description and exploratory evaluation, not a claim of established novelty, an independent security audit or a completed seven-metric journal evaluation. No new transactions were collected to prepare this document. All gas/latency observations below come exclusively from the accepted six-action experiment. References are repository evidence anchors, not invented literature citations.

## Abstract

SCOPE V1.1 replaces two existential membership searches in IntentLock V2’s Swap policy-shape validation with one bounded calldata traversal. A two-bit witness mask records the presence of the input token and the required output-token/recipient pair. The optimization is limited to this pure shape helper; authorization, ordered-call binding, nonce protection, execution, financial postconditions and containment logic remain unchanged. Under an explicit ABI/compiler and control-flow model, a prefix invariant establishes equivalence of the two existential conditions. A six-transaction exploratory comparison on isolated local Anvil chains measured receipt-gas reductions of 1,171 gas (0.5266%) for a two-constraint legitimate Swap, 7,393 gas (2.4621%) for an eight-constraint late-witness legitimate Swap, and 3,072 gas (3.7983%) for an eight-constraint missing-input structural rejection. Matched protected-state observations and resets passed. Each scenario has one pair; these observations do not establish statistical significance, general gas superiority, attack-containment rates or precise mining latency. Complete policy-only PEC and whole-program NE remain N/A pending independent certification.

## 1. Scope, identities and evidence

Comparator: unchanged Original V2. Candidate: accepted isolated SCOPE V1.1; no V1.2 or production-source modification is involved. Baseline Git HEAD `60fcd0a715fe4dd05bcf0771d69b5e99c775857f` identifies the repository baseline, **not a committed SCOPE implementation**. Candidate identity is its frozen source/build hashes.

- Candidate freeze: `9cf8cdbfe0389bcd26dd596f4acd1393c444a81f0eb30a93afe3503a8b5b1bc8`.
- Accepted setup correction: `7e4e2f220e32b668b9afbf67cb2b443b15b27ea5cbae311720f35fb8241ae3c5`.
- Research freeze: `c8756d258702482b65d30d94ebe8345308e663352d6c6cafe4faf0e21a719590`.
- Accepted research evidence seal: `f5fcf6e56c272f1985164b20c19334ea1574e4192d5fe7fe593b2d5b521779ab`.

Implementation anchors: `contracts/research/scope-v1_1/ScopeV11PolicyValidator.sol::_hasSwapShapeAssets`, its unchanged `validateShape` callers, and `contracts/research/scope-v1_1/CresnexIntentLockAccountScopeV11.sol`. Original anchors: `contracts/src/policies/Phase4PolicyValidator.sol` and `contracts/src/CresnexIntentLockAccountV2.sol`. The index in this package resolves each observation to its original receipt, journal, signed packet, pre/post state, runtime map and timing record with SHA-256 bindings.

The old partial V2 measurement of 222,366 gas is preserved separately and is excluded from sample counts and every statistical table here. A new independent slot in the accepted six-action run also measured 222,366 gas; this equality is not an additional pooled replicate. The frozen Transfer primary endpoint is separate from this exploratory Swap study.

## 2. Original V2 and SCOPE V1.1 architecture

Both variants expose the same signed-intent interface and use an immutable validator. The account verifies agent registration/quarantine, version, account/owner/domain/window/nonce and count bounds. It calls policy shape validation before ordered-call/policy hash binding and owner signature recovery finish. After authentication, the intent nonce is consumed and execution proceeds through an external self-call. The isolated path checks permitted calls/stateful policy, snapshots protected state, performs ordered target calls and checks all required outcomes. A recognized policy violation reverts inner effects while the outer account records a violation, strike and possibly quarantine. An ordinary target failure has its distinct failure classification without a policy strike.

```mermaid
flowchart TD
  A[Signed manifest, ordered calls, policy, owner signature] --> B[Unchanged agent, domain, window, nonce and count checks]
  B --> C[Unchanged structural checks over all asset and allowance entries]
  C --> V2[Original V2 Swap shape: input membership search then output and recipient search]
  C --> S[SCOPE V1.1 Swap shape: bounded combined scan with two-bit mask]
  V2 --> D[Unchanged call and policy hashes, owner signature recovery]
  S --> D
  D --> E[Consume intent nonce; external self-call isolation]
  E --> F[Call/stateful validation; protected snapshots; ordered target execution]
  F --> G[Every required financial and recipient postcondition]
  G --> H[Success or original failure, rollback, evidence, strike and quarantine handling]
```

This is a comparison diagram: a deployment selects one of the two shape paths; it does not execute both. V3/CRE and earlier A/B/C baselines are outside this comparison. No cross-transaction cache, reordered target call, wire-format compression or authorization shortcut is introduced.

## 3. Exact optimized computation

Let the validated asset array be A, input token I, output token O and intended recipient R. Original V2’s specific Swap helper invocations require

`P(A,I) = exists a in A: a.token = I`, and

`Q(A,O,R) = exists a in A: a.token = O AND a.maxSpend <= UINT256_MAX AND a.recipient = R AND a.minReceive >= 0`.

All bound fields are unsigned uint256. At **this exact call site**, the numeric comparisons in Q are tautologies, giving `Q = exists a: a.token=O AND a.recipient=R`. This simplification is not valid for other `_hasAsset` calls with restrictive maximum/minimum arguments. It does not remove the later actual spend, receive, final-balance or allowance checks.

V1.1 uses mask bit 0 for P and bit 1 for Q. The mask is local stack state and starts at zero on every helper invocation. Bitwise OR makes duplicate witnesses idempotent. Early success is permitted only after both bits are set. The expected saving arises from scan fusion, fewer repeated entry loads/branches and a bounded direct calldata implementation; it does not arise from skipping any signed financial requirement.

### Algorithm 1: frozen helper semantics

```text
SCOPE11_SWAP_SHAPE(A, I, O, R):
    require caller is the unchanged Swap shape branch
    require all original structural/address checks have already passed
    require compiler-decoded calldata array under the frozen ABI/build

    if length(A) > 8:
        return ORIGINAL_HAS_TOKEN(A, I)
           AND ORIGINAL_HAS_ASSET(A, O, UINT256_MAX, R, 0)

    W := 0
    cursor := calldata_start(A)
    end := cursor + 160 * length(A)
    while cursor < end:
        token := address160(CALLDATALOAD(cursor))
        if token == I:
            W := W OR 1
        if token == O:
            if address160(CALLDATALOAD(cursor + 64)) == R:
                W := W OR 2
        if W == 3:
            return true
        cursor := cursor + 160
    return false
```

The actual source also masks I/O/R to 160 bits. Masking is safe only after the original typed canonicality checks; it is not an alternative to rejecting dirty encodings. The helper performs no memory/storage write, external call or log emission.

### Preconditions and fallback

`AssetConstraint` has five 32-byte ABI words: token at offset 0, maxSpend at 32, recipient at 64, minReceive at 96 and minFinalBalance at 128; stride is 160 bytes. This is calldata ABI layout, not packed storage layout. The compiler validates the array pointer/extent. The successful path through the preceding structural loop reads/checks token and recipient for every entry, including entries after early witnesses. No external call or mutable-data update intervenes before the scan.

For n<=8, the scanned extent is at most 1,280 bytes. Empty arrays return false. The standalone public validator falls back to original searches for n>8; the account’s unchanged count guard already rejects such a policy before this helper. Other modules retain original logic. A change to ABI layout, compiler, optimization settings, helper arguments or dominating checks invalidates this review and requires refreezing/revalidation. There is no adaptive cache or fallback that weakens security to save gas.

## 4. Conditional correctness argument

For prefix A[0..k), define `P_k = exists i<k: A[i].token=I` and `Q_k = exists i<k: A[i].token=O AND A[i].recipient=R`.

**Loop invariant:** `(W AND 1 != 0) iff P_k`, and `(W AND 2 != 0) iff Q_k`.

Base case k=0: both existential statements are false and W=0. Inductive step: each bit is ORed only when the corresponding predicate holds for entry k; no operation clears a bit or sets it from an unrelated fact. Thus the invariant is preserved, including repeated entries. If W=3, both original existential conditions hold. If traversal ends without W=3, at least one original existential condition is false. Cursor progression by a positive fixed stride over a bounded validated extent establishes termination.

This proves equivalence of the **helper’s Boolean condition under its preconditions**, not whole-program equivalence for every EVM environment or malformed byte string. Compiler/ABI checks, exact revert behavior and surrounding execution have supporting source/IR inspection, finite negative tests, differential/fuzz tests and local observations. They are not a machine-checked proof of all bytecode paths. Gas savings may change fuel forwarded to subsequent calls; arbitrary gas-sensitive or OOG targets/tokens are outside the proven context. The pilot uses deterministic mocks and ample fixed gas.

## 5. Complexity and measurement units

Both original searches and the combined scan are O(n); this is a constant-factor optimization, not an asymptotic improvement. In the late-distinct-witness arrangement, with input at n−2 and output/recipient at n−1, the original successful searches visit (n−1)+n=2n−1 entries, whereas the combined scan visits n. Early witnesses or missing witnesses have different visit counts; the original short-circuit may avoid the second scan entirely on a missing input. A theoretical visit count is not a measured whole-program policy-evaluation count.

The helper uses O(1) auxiliary state. The deployed account caps n at eight, giving at most eight optimized iterations. The unchanged complete shape function still checks all n asset and m allowance entries, and later outcome validation still checks every financial constraint. For variable bounds, those mandatory traversals remain O(n+m). No reduction in primary NE is inferred from fewer visits, helper entries or comparisons.

## 6. Security invariants and evidentiary status

The following are preservation obligations under the frozen build, trusted fixture/state model, adequate gas and absence of intervening owner reconfiguration. Only the helper invariant above has the stated mathematical argument. Whole-account obligations are supported by bounded tests/observations, not independently certified universal guarantees.

| Invariant | Required relation | Current evidence / boundary |
|---|---|---|
| Membership equivalence | `SCOPE_shape(A,I,O,R) = P(A,I) AND Q(A,O,R)` under the stated preconditions | Prefix argument; source/IR/ABI review; differential and malformed-input tests |
| Purity and lifetime | Scan leaves persistent state unchanged; W is discarded after this invocation | Assembly inspection; no writes/calls/logs; no reuse across calls, phases, policies or transactions |
| Structural dominance/order | Every original dominating check remains in the same order; early witnesses cannot skip later invalid entries | Unchanged validator control flow; targeted last-entry/address/offset tests; no unrestricted malformed-ABI proof |
| Authorization/binding | Same owner/EIP-712 domain, agent, validity, ordered-call hash and policy hash checks | Source identity and differential regressions; pilot uses correct signatures and explicit structural rejection |
| Intent nonce | Authentication rejection preserves intent nonce; when outer execution completes after authentication, nonce is consumed even if isolated execution fails | Existing tests; actual legitimate/rejection states. Included reverted transactions still advance the agent EOA nonce |
| All financial constraints | On accepted success, every signed spend/receive/final-balance/allowance condition holds; stricter duplicate rules cannot be skipped | Unchanged outcome loops; duplicate-stricter regression tests; actual pilot balance/allowance checks |
| Rollback isolation | Inner failure leaves protected inner effects rolled back; permitted outer nonce/evidence/containment changes follow original classification | Prior differential/Foundry evidence. Not exercised by the six-action live pilot |
| Failure distinction | Auth failure, structural rejection, policy violation and ordinary target failure retain different nonce/strike/evidence behavior | Existing regression tests; only success and structural rejection measured live here |
| Evidence persistence | Recognized policy violations retain correctly bound violation fields; event label alone is insufficient | Existing tests; further live cohort required. No new violation records were expected in this pilot |
| Quarantine | With threshold 3 and initial zero strikes, three policy violations quarantine; later execution is denied without consuming a new intent nonce | Existing tests; fresh live conformance sequence proposed separately |

## 7. Experimental methodology

The accepted exploratory selection comprises three frozen contexts: two constraints with early witnesses (V2 then V1.1); eight constraints with six filler entries and late witnesses (V1.1 then V2); and eight constraints with the input witness absent (V2 then V1.1). The last is a structural-rejection cohort and is analyzed separately. These are selected engineering contrasts, not random or representative workloads and not the 1,000 generated scenarios.

Each selected action used a new owned loopback-only Anvil process: chain ID 31337, Cancun, genesis timestamp 1700000000, 30M block gas limit, zero genesis/selected base fee, no public fork or real assets. Seven owner setup transactions deploy the account (including its validator), three mock tokens and router, mint 1,000,000,000,000 raw input units and register the agent. Forty-two setup transactions are distinct from the six selected research transactions. Native test balances are normalized as declared. A selected transaction is block 8 at timestamp 1700000100. Each complete pre-state/runtime projection is verified, snapshotted, restored and rechecked before process shutdown.

The deterministic addresses and local identities permit **byte-identical signed transaction packets within each pair** despite different deployed account/validator code. Packets include exact owner-signed intent/policy/calls, recipient/amounts, chain/domain, nonce and fixed type-2 fee fields. Each uses agent EOA nonce 0, value zero, gas limit 8M, empty access list, maxFeePerGas=maxPriorityFeePerGas=2 gwei. Actual effective price was 2 gwei at base fee zero. Signed bytes/mined fields and actual receipts were checked; no provider fee recommendation substitutes for submitted fees. Identical transaction hashes recur across independent chains, so index identity uses freeze+slot rather than hash alone.

Environment: Solidity 0.8.26+commit.8a97fa7a, optimizer 200, viaIR, Cancun; Foundry/Anvil 1.7.1 commit 4072e48705af9d93e3c0f6e29e93b5e9a40caed8; Node 22.22.2, viem 2.55.8. Pinned dependency commits/binary hashes and compiler-context-correct immutable runtime predictions were verified. Tests ran memory-capped with one Foundry worker; chains were used sequentially. Historical evidence does not contain a complete contemporaneous hardware/CPU-governor/load record, so current host data must not be backfilled as if recorded for this run.

### Timing

Submission latency is broadcast_start→RPC acknowledgement. Receipt-observation latency is acknowledgement→receipt_observed. Total processing is preparation_start→post_state_validation_end and includes signing, guards, fee checks and many protected-state RPC reads. Per-phase monotonic timestamps are retained.

The observer performs an immediate receipt query and later queries no earlier than 25 ms after the preceding response, with a 10-second acknowledgement-anchored deadline, per-RPC budget at most 1 second and bounded 32-wakeup waits. It observes the original transaction hash without resubmission. Setup has its own diagnostic timeline. Selected journal/child-output writes are buffered until after timing; two rejection traces were captured after timing. Receipt visibility is not exact mining time.

## 8. Results

### Legitimate Swap cohort: one matched pair per context

| Context | Original V2 receipt gas | SCOPE V1.1 receipt gas | Gas saved | Saving / V2 |
|---|---:|---:|---:|---:|
| Two constraints, early witnesses | 222,366 | 221,195 | 1,171 | 0.5266% |
| Eight constraints, late witnesses | 300,276 | 292,883 | 7,393 | 2.4621% |

All four legitimate selected transactions produced the required economic effects: account input fell by 100,000,000 raw units, router input rose by that amount, and the intended recipient/output supply rose by exactly 2,000,000,000,000,000,000. Final allowance was zero. Required intent nonce use, zero strikes, no quarantine change and unchanged non-applicable evidence state were checked independently of events.

### Structural rejection cohort: one matched pair

| Context | Original V2 receipt gas | SCOPE V1.1 receipt gas | Gas saved | Saving / V2 |
|---|---:|---:|---:|---:|
| Eight constraints, input witness missing | 80,878 | 77,806 | 3,072 | 3.7983% |

Both actual transactions reverted with trace-confirmed InvalidPolicy selector `0xd06b96b1`. Shape rejection preceded owner recovery and intent-nonce consumption. Token balances/supplies, allowances, intent nonces, strikes and evidence stayed unchanged; agent EOA nonce and paid gas advanced as prescribed. This is neither an exercised rollback nor an authenticated attack-containment demonstration. It cannot be averaged into benign-completion savings.

Savings are `(G_V2−G_V11)/G_V2×100`. All six planned slots were observed; there were no exclusions, retries, unexpected failures, timeouts or incomplete trials. Six resets and clean shutdowns passed. Two intentional preflight eth_call error responses are retained separately from actual transaction outcomes. Prior failed preparation/partial evidence remains preserved and is not silently erased by this successful run.

### Latency: all six slots, in execution order

| Slot / context / implementation | Submission ms | Receipt-observation ms | Total processing ms |
|---|---:|---:|---:|
| 1 / k2 early / V2 | 8.363430 | 40.213587 | 462.309975 |
| 2 / k2 early / V1.1 | 7.921477 | 39.478771 | 387.223135 |
| 3 / k8 late / V1.1 | 8.555656 | 46.620076 | 523.720917 |
| 4 / k8 late / V2 | 8.620590 | 43.881596 | 378.222899 |
| 5 / missing input / V2 | 8.161439 | 34.154413 | 397.602005 |
| 6 / missing input / V1.1 | 8.167789 | 33.037232 | 436.821769 |

Each selected receipt was initially null and then present: 12 queries and six waits. Minimum observed response-to-next-query gap was 25.159270 ms. No RPC timeout occurred. V1.1 total processing was higher in the late-eight and rejection contexts; these unfavorable observations are retained. One-shot RPC/scheduling/JIT/host effects and differing verification durations prevent a latency-improvement claim. No error bars or inferred mining timings are invented.

### Comparison with historical development gas

Historical Foundry external account-call gas was 198,482→197,311; 267,232→259,839; and 35,146→32,074 for the same selected labels. Absolute savings match receipt deltas in this run, but historical percentages (0.5900%, 2.7665%, 8.7407%) differ from receipt percentages because of different measurement boundaries and denominators. These figures are not Foundry whole-test gas.

Known intrinsic charges are 36,584; 43,244; 43,232 gas from the actual calldata. Receipt-minus-historical-call offsets are 23,884; 33,044; 45,732 in each arm. Residuals after subtracting intrinsic are −12,700; −10,200; +2,500 gas. Call-envelope, storage-warmth, fixture and refund accounting have not been independently reconciled. Residuals are not policy cost, measured refunds or omitted security work.

## 9. Seven primary parameters and coverage

This section records current meanings without editing historical protocols. An earlier prospective protocol used stage-entry NE terminology and within-policy constraint-group Jaccard. The active `docs/research/scope-phase3/methodology-amendment-v1.1.md` explicitly supersedes those definitions: primary PO is inter-policy and whole-program logical-predicate NE remains uncertified. Those historical texts remain unchanged. This draft follows the amendment; a complete independently certified operational site/unit inventory is still required before reporting primary NE.

| Primary parameter | Definition / formula and unit | Status in this evidence package |
|---|---|---|
| PEC — Policy Evaluation Cost | Exclusive, non-double-counted certified policy-attributable gas; cost allocation `gas×effectiveGasPrice/10^18` ETH | Complete PEC **N/A**; transaction gas/fees are separate measured endpoints |
| NE — Number of Evaluations | Count of whole-program logical policy-predicate evaluations over a specified workload, using an independently certified site/unit inventory | Whole-program NE **N/A**; stage entries, predicate invocations, helper entries and comparisons must remain separate diagnostics |
| PO — Policy Overlap | Mean inter-policy pairwise Jaccard `sum(i<j) |P_i∩P_j|/|P_i∪P_j| / choose(k,2)` from explicitly declared policy condition sets | Primary inter-policy PO **not measured**. Asset count and witness positions are not PO; within-policy group overlap is supplementary and cannot replace it |
| EL — Execution Latency | Declared monotonic time difference in ms; submission, receipt observation and total processing are separately named here | Six observed local timings with the boundaries above; precise mining time **N/A** |
| ARR — Attack Rejection Rate | `100×verified applicable attack rejections / applicable enrolled attack attempts` | **N/A as a general attack metric**; no enrolled authenticated attack population in this pilot |
| LCR — Legitimate Completion Rate | `100×verified legitimate completions / applicable enrolled legitimate attempts` | Descriptive selected count **4/4**, not a general rate estimate or confidence guarantee |
| RC — Rollback Correctness | `100×verified exercised correct rollbacks / applicable enrolled rollback trials` | **N/A (0 applicable rollback trials)**; structural rejection is not rollback |

N/A cases are excluded from applicable denominators and are never coded as zero cost or success. An applicable but unresolved attempt remains in its enrolled denominator with uncertainty/failure bounds; it is not relabeled N/A and dropped. Zero applicable denominators yield N/A. Receipt counts, the 42 setups, three distinct contexts and 1,000 generated scenarios are not NE or measured execution counts for a larger corpus.

## 10. Threats to validity

**Internal:** one pair per context; order/JIT/host drift; deterministic zero base fee; setup normalization; private Anvil rather than a public network; differing implementation code can affect gas forwarded to later gas-sensitive calls. Guard/journal/verification costs affect recorded local processing time. No complete historical hardware/load manifest supports a fully specified EL environment.

**Construct:** whole receipt gas is not PEC; call visits are not NE; receipt visibility is not mining; asset count/within-policy groups are not inter-policy PO. Structural rejection is not evidence of rollback or authenticated containment. Mathematical helper equivalence is narrower than whole-account security equivalence.

**External:** three hand-selected mock Swap contexts, one owner/agent fixture, pinned compiler/runtime and no public mempool, finality, gas-sensitive tokens, nonstandard ERC20 behavior or reentrancy campaign. No representative workload distribution or full corpus was measured. No universal production or financial-safety conclusion follows.

**Conclusion/statistical:** gas is deterministic for identical local context, so a repeated zero-variance gas series would show repeatability only, not generality across workloads. Current n=1 per scenario supports no empirical confidence interval or significance claim. A percentage endpoint/10% target cannot be selected after observing these outcomes. The existing Transfer primary endpoint remains unchanged.

**Evidence integrity:** hashes and read-only files detect content change relative to the local seal. They are not external notarization, a trusted clock or proof that no fabrication was possible. Reviewers should independently rebuild pinned sources, inspect raw journals and rerun only under a new approved freeze.

## 11. Defensible present conclusion and remaining work

The accepted candidate implements a bounded scan-fusion optimization with an explicit conditional correctness argument. The controlled exploratory observations show lower whole-transaction gas in two specified legitimate Swap contexts and one specified structural-rejection context with matching observed protected outcomes. This is the supported empirical statement. Novelty relative to prior work, broad security preservation, certified PEC/NE and statistically general performance are not established.

Next: execute a preregistered repeated-pair repeatability study only after approval; independently validate additional security cohorts; certify the measurement constructs; select a journal and conduct a primary-source literature/positioning review before making novelty/comparison claims. `REPEATED-PROTOCOL.md`, `SECURITY-COHORTS.md` and `SUBMISSION-TASKS.md` contain the prospective plan. No part of this document authorizes execution.
