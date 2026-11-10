# SCOPE V1.1: A Bounded Policy-Membership Optimization for Signed-Intent Smart Accounts

**Journal-neutral research draft — 30 October 2026.** Author identities, affiliations, funding, competing interests and target-journal declarations require author confirmation before submission. This manuscript reports a frozen research prototype and limited local evidence; it is not a production security certification.

## Abstract

Smart accounts that execute agent-proposed transactions must preserve signed authority and financial postconditions while controlling validation overhead. This study examines a narrow optimization of Cresnex IntentLock V2 rather than weakening its enforcement policy. SCOPE V1.1 combines two Swap-policy membership searches into one bounded, read-only calldata scan with a two-bit witness mask. The optimization applies after mandatory structural validation, retains the original standalone-validator fallback, and introduces no cache across calls, state changes, policy phases or transactions. A prefix invariant establishes Boolean equivalence under the pinned ABI and control-flow assumptions; finite differential tests provide additional implementation evidence. In an exploratory local-Anvil study, the two legitimate Swap contexts reduced whole-transaction receipt gas from 222,366 to 221,195 and from 300,276 to 292,883, corresponding to 0.5266% and 2.4621%. A separate missing-input structural-rejection context reduced gas from 80,878 to 77,806 (3.7983%). Six counterbalanced validation pairs reproduced those context-specific gas values, but represent repeated controlled states rather than independent workloads. Total processing latency increased in four of those six pairs. Replay conformance and two invalid-signature diagnostics passed; matched live rollback, evidence and quarantine evaluation remains incomplete after a trace-size guard stopped a subsequently approved batch. Complete policy-only cost, whole-program evaluation counts and precise mining latency remain unavailable. The findings support a small, reproducible constant-factor improvement under the tested conditions, without establishing general gas superiority, a ten-percent endpoint, statistical significance or universal security equivalence.

**Keywords:** smart accounts; signed intents; runtime policy enforcement; Ethereum; gas optimization; differential testing; reproducibility.

## 1. Introduction and motivation

Delegating transaction construction to a software agent does not make the agent a trusted authority over assets. A transaction can carry a valid authorization yet produce an undesirable outcome if the authorized envelope is underspecified or execution changes relevant state. Conversely, adding checks without measuring their actual cost can lead to an optimization narrative that mistakes harness overhead or test-function gas for deployed transaction cost.

Cresnex IntentLock uses owner-signed manifests, ordered call commitments, policy validation, isolated execution, outcome checks and agent containment. We examine the original V2 account and a separately preserved SCOPE V1.1 research candidate. The candidate changes a pure membership helper on the Swap shape-validation path. It does not introduce a different authorization model, remove financial constraints or replace required outcome checks with a cached Boolean.

The motivation for an enforcement boundary is consistent with empirical work on agent context manipulation [cryptoland]. That work does not establish the adequacy of this particular boundary: an agent can still request harmful actions that an owner signs, and an incomplete owner policy remains incomplete after optimization. The problem investigated here is narrower: whether a redundant traversal inside an existing policy validator can be reduced while preserving its tested security behavior.

Three research questions govern the present evidence. RQ1 asks whether the bounded scan implements the same local membership relation as the original typed searches. RQ2 asks whether this change lowers actual receipt gas for the exact frozen Swap contexts. RQ3 asks what source, differential-test and local-chain evidence supports preservation of authentication, replay protection and containment behavior, and where that evidence stops. These questions do not require a claim that repeated identical contexts are independent experimental samples.

The contributions are a source-derived specification of the account pipeline, an ABI-specific scan-fusion candidate with an explicit correctness argument, and an auditable account of favorable and unfavorable observations. The accompanying package preserves raw observations, source bindings and failures. Naming the account components is an organizational contribution to this paper, not evidence of algorithmic novelty.

## 2. Problem statement and research gap

Let a policy contain an ordered array of asset constraints. The Swap shape check requires that an input-token entry exists and that an output-token entry exists with the prescribed recipient. The original validator evaluates these requirements through separate generic searches. At this exact call site, the numeric arguments passed to the second helper are the maximum unsigned integer and zero. Their comparisons impose no extra restriction on an unsigned field; the actual spending and receipt bounds are enforced elsewhere and remain required.

The optimization opportunity is therefore repeated membership traversal and generated indexing/decoding work. It is not inferred from names of predicates, overlap scores or an assumption that two policies are semantically equal. Reusing a result after an external call or a financial state change would require a different proof and is outside SCOPE V1.1.

The research gap claimed here is an implementation question within this particular account: the cost and observed compatibility of a bounded membership scan under a fixed compiler and ABI. We do not claim that signed authorization, postcondition enforcement, runtime monitoring or scan fusion is newly invented. Nor do we claim an exhaustive literature gap. The previously mentioned 75-paper corpus, 30-paper shortlist and base-paper file were not located in the accessible project evidence. Consequently, no numerical superiority comparison against an unidentified base paper is made.

## 3. Related work and positioning

EIP-712 defines typed structured hashing and domain separation, while explicitly leaving replay protection outside its scope [eip712]. ERC-4337 specifies a UserOperation and EntryPoint architecture with account-defined validation [erc4337]. These standards motivate careful authority and nonce boundaries, but this evaluation does not demonstrate that IntentLock implements ERC-4337. ERC-8196 directly addresses policy-bound agent-wallet execution and delegation [erc8196]; therefore policy-bound agent execution cannot itself be presented as an unoccupied research category.

Account-level pre- and post-execution checks also exist in Safe Guards [safe]. Safe documentation highlights the availability consequences of a broken guard. IntentLock's isolated execution and outer containment must be assessed on their actual code and assumptions rather than described as the first use of checks around an account transaction.

Runtime contract-protection research provides further context. Sereum monitors reentrancy [sereum]. SODA separates information collection, detection and reaction in an EVM-level framework [soda]. ContractGuard embeds intrusion detection based on execution paths [contractguard]. These systems differ in integration, threat model and observed quantities, so their reported overhead cannot be placed beside our receipt-gas percentages as if the measurements were commensurate.

Solythesis instruments Solidity with user invariants and optimizes checking through delta update and delta check techniques [solythesis]. It is close prior art for the general objective of preserving validation while reducing implementation overhead. SCOPE addresses a particular pair of pure existential searches, with no claim to subsume invariant synthesis or general instrumentation optimization.

Static approaches such as Oyente [oyente], Securify [securify] and ZEUS [zeus] analyze contract behavior under specified models. They complement runtime enforcement and do not make our finite tests a formal verification result. The Ethereum attack survey [sok] likewise provides a taxonomy, not proof of coverage of all its attack classes. SmartOracle studies likely invariants inferred from historical transactions [smartoracle], whereas our policy conditions are explicitly supplied. A recent agent-payment framework discusses authenticity and intent in a qualitative architecture [payments]; its preprint status and different evidence are explicit.

The reference set contains verified publication types and version notes. Preprints are not described as peer-reviewed articles. A related-work matrix accompanies this manuscript. Metadata validation and targeted reading do not constitute a systematic review of the unavailable corpus. Our conservative positioning is an application-specific engineering and evaluation case study.

## 4. Threat model and assumptions

The owner configures the account and signs a manifest binding the agent, account, chain, validity window, intent nonce, ordered calls and policy. The agent may submit invalid signatures, replay an intent, substitute a call or policy, overspend, route output to an incorrect recipient, or induce insufficient output. A target may fail. The required response depends on the failure phase; an authentication error is not the same event as an authenticated policy violation.

The owner key and trusted configuration are assumed uncompromised. Hash binding and signature recovery rely on the pinned cryptographic library and standard cryptographic assumptions. The threat model does not show that the owner intended a good economic policy, that a price feed is accurate, or that an off-chain model is aligned. Arbitrary tokens with misleading balance functions, adversarial reentrancy, gas-sensitive behavior and insufficient-gas executions require separate analysis. The local live experiments use deterministic mocks and ample fixed gas.

EVM rollback is frame-scoped. A reverted inner frame can restore token and target changes while a successfully completed outer account call retains the used intent nonce and a violation record. The included transaction still consumes the submitting EOA nonce and pays gas. If the outer call itself reverts or exhausts gas, outer containment writes may also revert. We make no unconditional persistence claim under arbitrary outer failure.

The direct calldata scan assumes the pinned five-word AssetConstraint layout, a compiler-validated array pointer, and the unchanged dominating structural checks. These are correctness assumptions, not conveniences to discard during future refactoring. A changed struct layout, helper arguments or control-flow phase invalidates this justification and requires renewed review.

## 5. System architecture and source identities

Original V2 is `contracts/src/CresnexIntentLockAccountV2.sol`, with shape and module validation in `contracts/src/policies/Phase4PolicyValidator.sol`. The candidate is `contracts/research/scope-v1_1/CresnexIntentLockAccountScopeV11.sol`, wired to `ScopeV11PolicyValidator.sol` in the same isolated research directory. V1 is retained separately. Production sources are not replaced.

Both account paths proceed through authentication, intent-nonce consumption, an external self-call for isolated execution, outcome validation, and outer result classification. The candidate changes the membership implementation in shape validation, not the architecture. The immutable validator identity differs as expected; runtime hashes must therefore be verified per implementation rather than required to be identical. Address/domain equivalence is established through deterministic separate chains and signed-input verification, not by ignoring authorization bindings.

The source anchor is Git HEAD `60fcd0a715fe4dd05bcf0771d69b5e99c775857f`. The candidate and evidence include uncommitted research files, so HEAD alone is not their identity. The SCOPE V1.1 candidate freeze is `9cf8cdbfe0389bcd26dd596f4acd1393c444a81f0eb30a93afe3503a8b5b1bc8`; independent source-file hashes and evidence manifests are required. Figure 1 shows the preserved and optimized boundaries.

![Figure 1. Original V2 and SCOPE V1.1 share authentication, execution and containment; only the pure Swap membership helper differs.](figures/architecture.png)

## 6. SIVA: signed-intent verification methodology

SIVA is newly assigned paper terminology for the existing verification component, expanded here as Signed Intent Verification Algorithm. It is not an authoritative historical function name. Its executable mapping is `_authenticate`, the call/policy/manifest hashing functions and pinned EIP-712/ECDSA operations. `executeIntent` separately applies pause/reentrancy checks and later consumes the intent nonce.

```text
SIVA(manifest m, ordered calls C, policy P, signature sig):
  require sender equals m.agent and sender is registered
  require sender is not quarantined
  require supported version and evidence mode
  require bound account, current owner and chain
  require valid ordered time window containing current time
  require signed-intent nonce unused
  require original call/asset/allowance limits and batch permission
  validator.validateShape(P, this)  // all structural checks preserved
  for each call in original order:
    require valid non-self target and original Call operation
  require hashCalls(C) == m.callsHash
  require hashPolicy(P) == m.policyHash
  digest := hashIntent(m)
  require recover(digest, sig) == owner
  return digest
```

Each `require` denotes its original ordered error path, not a new common error. In particular, shape validation precedes commitment/signature recovery. This matters to both rejection gas and malformed-input semantics. SIVA returns a digest or the original failure; its view component does not mark an intent nonce used. Authentication success is a necessary condition for execution, not proof of financial success.

The principal invariants are actor/domain/commitment binding, freshness within the specified window and unused intent nonce. Assuming the stated cryptographic properties, accepted commitments bind the ordered calls and policy. Verification failure starts no target execution and consumes no signed-intent nonce; the EOA envelope is accounted for separately. Complexity includes traversal and hashing of calls, policy and encoded bytes, plus shape validation and signature recovery. Bounded entry counts do not imply globally constant cost for arbitrary calldata.

## 7. OBER: outcome-bound execution and rollback

OBER, expanded prospectively as Ordered Bounded Execution and Rollback, describes the existing external-self-call execution relation. “Bounded” refers to declared counts and bounded target-failure copying; it does not assert a universal per-target gas or memory bound. `executeIsolated`, `_validateStatefulPolicy`, `_validateOutcomes`, `_boundedCall` and applicable validator methods implement this component.

```text
After SIVA succeeds:
  outer account marks intent nonce used
  outer account invokes executeIsolated through external self-call
Inside executeIsolated:
  require onlySelf
  validate call policy and applicable stateful policy
  snapshot applicable native and token balances
  execute all signed calls in order with exact target/value/data
  on failed target: revert original TargetCallFailed
  check native spend and final balance
  for every asset constraint:
    require spent <= maxSpend
    require recipient gain >= minReceive
    require account final balance >= minFinalBalance
  for every allowance constraint: require final allowance <= limit
  check applicable module outcome conditions
  return success
```

All actual financial constraints are checked after the membership optimization. A witness that an asset entry exists is never substituted for its spending, recipient or final-balance check. Repeated constraints, including stricter duplicates, remain meaningful and are not deduplicated.

If the isolated frame reverts, its effects revert according to EVM semantics, while the outer frame can classify the failure. Measuring rollback additionally requires evidence that the unsafe effects were attempted in the relevant execution frame; unchanged final state alone is insufficient. The bounded target-failure helper forwards available gas and copies at most the source-defined prefix of failed return data. It does not cap all adversarial callee computation or outer return-data materialization.

For k calls, n assets and m allowances, endogenous traversal is O(k+n+m), in addition to calldata, snapshot, hashing and all external costs. This decomposition is explanatory and does not certify exclusive policy gas or whole-program evaluation counts.

## 8. EBAQ: evidence binding and quarantine

EBAQ, expanded here as Evidence Binding and Agent Quarantine, is a new descriptive label for V2's outer result handling. It maps to `executeIntent`, the violation decoder, agent/violation mappings and quarantine checks. It introduces no new implementation in this study.

```text
EBAQ(authenticated digest, manifest, policy, isolated result):
  if isolated call succeeded:
    preserve original successful-policy bookkeeping
    emit original success event; return (true, zero)
  if result is not recognized PolicyViolation:
    derive original execution-failure hash
    emit ExecutionFailed; return (false, hash)
    // no policy strike or stored violation record here
  decode original violation code and inner evidence
  increment original uint64 strike counter as implemented
  quarantine if strikes >= configured threshold
  bind digest, agent, code, module, calls, inner evidence,
       strikes, quarantine, block number and timestamp
  store original violation record and emit original event
  return (false, evidenceHash)
```

An ordinary target failure therefore differs from an authenticated policy violation. A failure hash is not automatically a persisted policy-violation record. Authentication rejection occurs earlier and must not incorrectly add strikes. For a completed recognized violation with adequate resources, stored fields and events must match the digest, calls and agent state. Prior records must remain readable after later violations and post-quarantine denial.

From zero strikes, threshold three and no intervening owner action, three completed recognized violations reach quarantine. A subsequent otherwise-valid execution is denied before using its intent nonce. The implementation uses an unchecked unsigned strike increment; we do not infer an unbounded mathematical counter theorem. Malformed-result fallback and allocation costs also prevent a universal constant-cost evidence claim.

## 9. SCOPE V1.1 algorithm

The optimized relation is precisely the conjunction of an input-token witness and an output-token/recipient witness at the Swap shape helper's fixed arguments. Let A be the constraint array, I the input token, O the output token and R the required recipient. Define Input(A) as existence of an entry with token I and Output(A) as existence of an entry with token O and recipient R. The original helper arguments make its extra unsigned bounds tautological at this site; they are not general tautologies for other policies or calls.

```text
SCOPE_SWAP_MEMBERSHIP(A, I, O, R):
  // Unchanged validateShape checks have already visited EVERY entry.
  if length(A) > 8:
    return original_hasToken(A,I) AND
           original_hasAsset(A,O,UINT_MAX,R,0)
  W := 0
  for i from 0 to length(A)-1, preserving order:
    p := validated_calldata_array_start + 160*i
    token := address160(calldataload(p))
    if token == I: W := W OR 1
    if token == O and address160(calldataload(p+64)) == R:
      W := W OR 2
    if W == 3: return true
  return false
```

The struct occupies five 32-byte ABI words; the token and recipient are at offsets zero and sixty-four. The scan writes neither storage nor memory. A local mask replaces separate flags and repeated typed array indexing. For each prefix of length j, bit zero is set exactly when Input holds in that prefix; bit one is set exactly when Output holds. Initialization satisfies the empty-prefix invariant. Each iteration adds exactly its observed witnesses, and OR is idempotent. Consequently duplicates cannot manufacture a missing witness. Returning on both bits is equivalent to the original conjunction, and exhaustion with a missing bit returns false.

This argument requires canonical layout and the original structural pass over all entries before the helper. Early witnesses must not hide a later invalid token/recipient. The unchanged account limits optimized reachability to eight entries. Larger standalone-validator arrays use the original searches. Other modules retain their original paths. There is no cross-call, cross-phase or cross-transaction cache, and no result is reused after an external call.

Both original and optimized searches remain O(n) time with O(1) auxiliary state. When distinct witnesses occur late, two separate searches can visit almost twice as many entries; this is a local traversal argument, not a certified NE result. Compiler output, branch behavior and calldata access determine the observed constant factor. A changed ABI, numeric helper argument or dominating check invalidates the proof obligation. Gas-sensitive targets can observe changed remaining gas, so local Boolean equivalence is not universal whole-program observational equivalence.

## 10. Experimental methodology and reproducibility

### 10.1 Environment and isolation

The preserved environment uses Solidity 0.8.26 with optimizer enabled, 200 runs, via-IR and Cancun, Foundry 1.7.1, Node.js 22.22.2 and npm 10.9.7. Pinned Solidity dependencies and runtime hashes are recorded in the freezes. Heavy validation runs use a single-job workflow with a four-GiB memory cap and no swap allocation for the scoped process. Toolchain identity and source hashes, rather than a tool's unverified presence on PATH, define the build.

Live observations use disposable Anvil instances bound to 127.0.0.1, chain ID 31337, deterministic test identities and mock assets, without a public-network fork. Reset verification checks relevant state and nonces rather than trusting a reset acknowledgement. Setup transactions are retained separately from selected actions. No result from the generated 1,000-scenario corpus is inferred: generation is not execution.

Selected transactions are type 2 with maxFeePerGas and maxPriorityFeePerGas each fixed at 2,000,000,000 wei. Signed fields and actual receipt prices are independently checked, rather than inferred from dynamic provider recommendations. Receipt fees equal gasUsed multiplied by effectiveGasPrice. Base-fee compatibility and transaction semantics follow EIP-1559 [eip1559]. These local test fees are not a forecast of economic savings on a public network.

### 10.2 Studies and enrollment

The exploratory study contains three matched contexts and six selected transactions: legitimate early matches with two asset constraints, legitimate late matches with eight constraints, and missing input membership with eight constraints. Their IDs are `scope11/swap-k2-early`, `scope11/swap-k8-late` and `scope11/reject-missing-input-k8`. The rejection context is reported separately from legitimate financial execution. The earlier partial 222,366-gas observation is preserved but is not counted again as a completed-study replicate.

A subsequent small validation batch contains six pairs in frozen blocks 1 and 11: one AB and one BA pair per context, with A original V2 and B SCOPE V1.1. These are twelve selected actions and a separate validation study. Their main-study credit is zero. They are not silently pooled into a completed ninety-pair confirmatory study. Order is balanced per context in this subset, while scenario-position imbalance is documented in the reviewed protocol.

Replay conformance contains four diagnostics and fourteen setup transactions, with a successful execution and rejected replay in each implementation. The newly authorized authentication/containment batch planned ten diagnostics and twenty-eight setup transactions. It stopped after three selected submissions and twenty-one setup transactions. Only its first two authentication diagnostics were fully validated; the containment observation is incomplete and seven actions were not executed. All studies retain distinct provenance and denominators.

### 10.3 Timing and observation boundaries

Submission latency runs from dispatch/broadcast start to the RPC acknowledgement. Receipt-observation latency runs from that acknowledgement to the first observed receipt response. Total processing latency spans preparation through signing, submission, receipt observation and adapter post-state validation. Monotonic timestamps retain the observable phases. Receipt availability is not exact block-inclusion or mining time.

The observer schedules the next receipt query no earlier than twenty-five milliseconds after the previous response. Deadline-based waits handle early wakeups with bounded additional waits, retaining a thirty-two-wakeup limit and hard deadlines. Setup receipt observation uses the original transaction hash and its bounded ten-second deadline; a temporarily null receipt never authorizes resubmission. Failure after submission is retained as submitted-but-incompletely-observed.

Journal records are buffered during measured intervals and flushed afterwards. Persisting records, trace collection and setup observation are not silently added to selected-action receipt latency. Host scheduling, RPC response time, polling discretization, validation work and process startup still affect observations. A millisecond latency difference is therefore not an estimate of EVM instruction execution time.

## 11. Seven primary parameters and denominator rules

The seven research parameters retain their original names. Supplementary gas/counter fields never replace a missing primary measurement.

| Parameter | Operational definition and unit | Present evidence and limit |
|---|---|---|
| PEC | Sum of independently attributed exclusive policy-evaluation gas; ETH conversion uses a declared realized price | Complete policy-only PEC: N/A. Whole-transaction receipt gas is supplementary and measured. |
| NE | Count of policy evaluations over a specified enrolled workload using a certified site/unit inventory | Whole-program NE: N/A. External entries, helper entries and comparison counts remain distinct supplementary quantities. |
| PO | Mean pairwise Jaccard, J(Pi,Pj)=intersection size/union size, of explicit inter-policy condition sets | Earlier declared-set example available; no SCOPE overlap-improvement claim. Empty union/incomplete sets are N/A. |
| EL | Submission, receipt-observation and total-processing latency in milliseconds | Observed locally with fixed boundaries; precise mining latency N/A. |
| ARR | Verified rejected/contained applicable attack attempts divided by applicable enrolled attack attempts, times 100 | Cohort-specific diagnostics only; general ARR not established. Incomplete applicable attempts remain unresolved. |
| LCR | Verified legitimate completions divided by enrolled legitimate attempts, times 100 | Study-specific observed counts; no population guarantee. |
| RC | Verified rollback cases divided by applicable enrolled rollback attempts, times 100 | Matched live containment batch incomplete; complete RC N/A. |

A truly inapplicable case is excluded from its applicable denominator. An attempted applicable observation that lacks evidence is not converted to N/A in order to improve a rate: it remains enrolled and unresolved. Never-executed slots are displayed separately from actual attempts. Missing-input shape rejection does not exercise postcondition rollback and therefore cannot supply an RC numerator.

The earlier Phase 2 declared-set calculation has one eligible same-module pair with twelve common atoms and twelve union atoms, giving J=1. Fourteen pairs were excluded for the recorded applicability/completeness rules. This is literal field-condition overlap for that restricted pair, not a global workload result, semantic equivalence proof or evidence that SCOPE reduces inter-policy overlap. Within-policy constraint-group overlap is a different supplementary concept. Explicit predicate definitions and source bindings are included in the data appendix.

For the exploratory study, legitimate completion is four of four actions; the validation study has eight of eight; replay conformance has two of two first executions. These figures describe separate deterministic cohorts. Replay rejection is two of two replay attempts, and invalid-signature rejection is two of two completed authentication diagnostics. Neither focused ratio is promoted to a general attack-containment rate. The submitted overspend remains one unresolved applicable containment/rollback attempt.

## 12. Gas results

Table 1 reports actual receipt gas from the complete exploratory experiment. Positive differences denote V2 minus SCOPE V1.1. All percentages use original V2 as the denominator. The missing-input row is a structural rejection endpoint, not benign execution or evidence of successful attack containment.

| Context | V2 receipt gas | V1.1 receipt gas | Saving (gas) | Saving (%) |
| --- | --- | --- | --- | --- |
| swap-k2-early | 222,366 | 221,195 | 1,171 | 0.5266 |
| swap-k8-late | 300,276 | 292,883 | 7,393 | 2.4621 |
| reject-missing-input-k8 | 80,878 | 77,806 | 3,072 | 3.7983 |

![Figure 2. Whole-transaction receipt gas for the three exploratory contexts; the structural rejection is separated from the two legitimate Swap contexts.](figures/receipt-gas.png)

The legitimate savings are small and context-dependent. More constraints with late witnesses produced a larger observed saving in the selected contexts, but the experiment does not isolate every cause of that difference. It does not justify a monotonic law over arbitrary policies, an asymptotic advantage or a ten-percent improvement claim. No unfavorable gas row is removed from the development appendix.

The six validation pairs reproduced exactly the same receipt-gas values for their corresponding contexts in both orders. Deterministic gas under identical code and state is useful reproducibility evidence. Repetition alone does not create new workload diversity or reduce uncertainty about untested asset/token behavior. Table 2 retains every validation pair, including total-latency increases.

| Block/context | V2 gas | V1.1 gas | V2 total (ms) | V1.1 total (ms) | V1.1 minus V2 (ms) |
| --- | --- | --- | --- | --- | --- |
| block-01 / reject-missing-input-k8 | 80878 | 77806 | 556.567 | 671.147 | +114.580 |
| block-01 / swap-k2-early | 222366 | 221195 | 510.742 | 546.698 | +35.955 |
| block-01 / swap-k8-late | 300276 | 292883 | 502.543 | 616.277 | +113.734 |
| block-11 / swap-k2-early | 222366 | 221195 | 462.199 | 516.786 | +54.587 |
| block-11 / swap-k8-late | 300276 | 292883 | 526.042 | 501.235 | -24.807 |
| block-11 / reject-missing-input-k8 | 80878 | 77806 | 504.334 | 458.662 | -45.672 |

Foundry account-call diagnostics are a different quantity. The corresponding original/candidate values are 198,482/197,311 for the two-constraint case, 267,232/259,839 for eight late constraints, and 35,146/32,074 for missing input. Their absolute savings match these receipt differences, but their denominators and included work differ. Deployment, signing, setup and assertions are excluded from those external-call measurements; whole Foundry test-function gas is another distinct category. The full twenty-two-case V2/V1/V1.1 table is provided in `DEVELOPMENT-COMPARISON.md` and its CSV.

V1, the accepted predecessor, had regressions of 248 gas for its short-array path and 2,335 gas for missing-input rejection relative to V2. Prior opcode diagnostics localized these costs to extra control, stack and calldata-indexing work in the shape frame. V1.1 removed those observed regressions in the existing measured cases; unchanged Transfer, wrong-chain, unauthorized-agent, replay and quarantine-denial cases remain visible. This historical diagnostic explains the implementation choice without relabeling account-call gas as certified PEC.

## 13. Latency and statistical analysis

| Study/context | Arm | Submission (ms) | Receipt observation (ms) | Total (ms) |
| --- | --- | --- | --- | --- |
| exploratory / swap-k2-early | V2 | 8.363 | 40.214 | 462.310 |
| exploratory / swap-k2-early | V1.1 | 7.921 | 39.479 | 387.223 |
| exploratory / swap-k8-late | V1.1 | 8.556 | 46.620 | 523.721 |
| exploratory / swap-k8-late | V2 | 8.621 | 43.882 | 378.223 |
| exploratory / reject-missing-input-k8 | V2 | 8.161 | 34.154 | 397.602 |
| exploratory / reject-missing-input-k8 | V1.1 | 8.168 | 33.037 | 436.822 |

![Figure 3. All six validation-pair total-latency differences; positive values indicate slower SCOPE processing.](figures/latency-differences.png)

In the exploratory study, total processing latency was higher for SCOPE in two of three pairs. In the validation study it was higher in four of six. These unfavorable observations are compatible with lower deterministic receipt gas because the total interval includes host/RPC/adapter work. Neither submission nor receipt observation is a direct measure of precise mining latency, and no speedup in public-network confirmation is claimed.

The primary present analysis is descriptive: each context's receipt gas, absolute paired difference and ratio, together with all latency observations and their order. The repeated states do not support a claim of independent sampling from a policy population. A bootstrap over identical records would return a misleadingly narrow uncertainty interval for an unspecified population; no such interval or significance test is reported.

A future confirmatory design must first define its estimand. For gas, diversity should come from distinct controlled workloads rather than merely rerunning the same state. For local latency, independent sessions, host load, warmup rules and randomized/counterbalanced order may provide a justified sampling unit, but observations within a session remain dependent. Any resampling must preserve the context pair and relevant session/block clusters. The existing ninety-pair schedule is a prepared protocol, not completed evidence. Remaining pairs need separate execution approval and cannot retrospectively convert this validation into an untouched confirmatory dataset.

## 14. Security evaluation

### 14.1 Source and differential evidence

The candidate preserves the authentication pipeline, ordered-call binding, intent nonces, actual spending/recipient/final-balance/allowance checks, external-self-call rollback and outer evidence/quarantine handling. The source-derived algorithms specify these obligations. Historical differential tests compare returns/reverts, logs, protected storage, balances, allowances, nonce use, evidence fields, strikes and quarantine. The accepted latest driver-preparation record reports 553 Foundry passes and one optional diagnostic skip, 224 Node passes and 78 Python passes. Those are historical validation records, not newly measured research scenarios or independent security guarantees.

Raw ABI and boundary tests are particularly relevant to the assembly lowering: truncated calldata, dirty upper address bits, mutated words, unusual ordering, repeated matches, strict duplicate constraints and the greater-than-eight standalone fallback. An existential witness is safe only for its exact pure condition; it does not permit skipping a later structurally invalid entry or financial rule. Tests do not establish correctness over every malformed encoding or adversarial token.

### 14.2 Successful replay and authentication conformance

In replay conformance, each implementation completed its initial legitimate execution, then rejected the reused intent. The intent nonce changed from unused to used and remained used; the submitting EOA nonce advanced for both included transactions. Replay caused no additional protected token or allowance effect and added no strike or violation record. Both implementations had the expected matching financial outcome in their isolated sequences. Gas and timing are diagnostic observations, separate from the exploratory research measurements.

The next approved batch validated one bad-owner-signature diagnostic per implementation. These rejections preserved the unused intent nonce, protected economic state and zero-strike/non-quarantine state after separately accounting for the EOA transaction envelope. The evidence supports this exact authentication cohort, not all possible authentication failures.

### 14.3 Incomplete containment batch

The next action, `V2/containment/1-overspend`, was submitted and a receipt and post-state were retained. The driver then stopped at `security trace size limit`. Its complete phase/frame validation did not finish. The remaining V2 and V1.1 containment/quarantine actions were not executed. Cleanup reset and chain shutdown passed, and no retry or replacement observation was made.

The guard bounds the combined pretty-serialized call-tree/opcode representation. The saved opcode trace alone is 15,854,516 pretty-serialized bytes; outer nesting and indentation increase the combined serialization. This differs from a compact JSON size. An offline reserialization of the saved combined object occupies 17,608,877 bytes, exceeding the 16,000,000-byte guard. The failure is an observation-capacity problem, not demonstrated proof of an enforcement defect. It is equally not a passed rollback result. Post-hoc state inspection cannot silently promote it after the frozen validator failed.

The intended sequence progresses through overspend, wrong recipient, insufficient output and post-quarantine denial, with threshold three. It requires provisional inner-effect evidence, actual restored token/storage/allowance state, retained earlier records, correct strike increments, and final denial without consuming a new intent nonce. Those matched live obligations remain incomplete. A future bounded trace-processing correction requires offline tests, a successor freeze and separate approval before further execution.

## 15. Discussion and threats to validity

**Construct validity.** Receipt gas includes the whole included transaction and applicable gas/refund rules. It is not exclusive policy-evaluation gas. Compiler-generated shared instructions, storage warming, nested calls and refunds make complete PEC attribution nontrivial. A policy entry count is not a whole-program count of policy evaluations. The study preserves N/A values rather than guessing these quantities.

**Internal validity.** Equivalent signed inputs, runtime identities, deterministic deployment and state resets reduce avoidable confounding. Different validator bytecode is intentional. Identical transaction hashes can occur on separate deterministic chains and must be indexed with study, arm and instance, not globally deduplicated. Fixed fees control a local input but do not remove gas-sensitive target differences or prove arbitrary-context equivalence.

**Measurement validity.** The receipt observer has corrected deadline-based waits and buffered journaling. Polling introduces observation granularity, and RPC/OS scheduling can dominate small differences. Setup and trace collection remain separate from selected-action timing. The failed containment observation demonstrates that evidence capture itself can be an experimental limitation. Its incomplete state is preserved rather than discarded.

**External validity.** Two legitimate Swap contexts and one structural rejection do not represent all modules, real tokens, routers, markets, L2 gas schedules, compiler versions or production workloads. The frozen Transfer primary endpoint is separate and was not replaced with a favorable Swap endpoint. The result supports only the tested application-specific cost reduction. There is no certified complete-corpus attack rate, rollback rate or general gas-superiority result.

**Statistical validity.** Identical-state repetitions are reproducibility checks, not independent workload samples. Small deterministic cohorts cannot justify population confidence intervals by changing the unit label. Local latency has variation, but its distribution is not established by a few observations from a single host. All unfavorable latency pairs are retained.

**Security validity.** Boolean scan equivalence relies on a fixed ABI and dominating validation. It does not prove that arbitrary gas-sensitive external behavior remains identical. Finite differential tests are not a production audit or a theorem about every reentrant/nonstandard asset. The model also assumes trusted owner administration; authorized recovery and strike-counter extremes require separate treatment.

**Literature validity.** The targeted verified references establish relevant prior work, including direct agent-wallet policy standards. The unavailable corpus and base paper prevent an exhaustive novelty review or a methodology-matched numerical comparison. Naming SIVA, OBER and EBAQ creates no novelty entitlement. The strongest current claim is transparent implementation and evidence for a narrow constant-factor optimization.

## 16. Limitations and future work

The immediate scientific gap is matched live containment/quarantine validation, currently blocked by the trace-size guard. The next engineering step is to define a bounded representation or streaming validation method that retains the necessary frame/write evidence without weakening rejection of incomplete traces. It must be independently fixture-tested and frozen before new execution approval. No automatic retry is appropriate for the consumed run.

Performance evaluation should then prioritize diverse legitimate workloads and relevant fallback/rejection boundaries over simply increasing identical-state repetition. A smaller preregistered session-level latency study may be justified if latency is a research question. Otherwise the existing repeated gas observations already demonstrate deterministic reproducibility for these exact contexts, and the remaining eighty-four pairs add little about generality.

Complete PEC requires compiler-backed runtime/source alignment, explicit exclusive phase/frame ownership, reconciliation of gross opcode costs, shared costs, storage effects and receipt refunds, and independently checked calibration. NE requires an explicit evaluation unit and complete logical-site inventory, with entries, helper calls and comparisons kept separate. Neither quantity can be certified merely because SCOPE performs one local scan.

Publication work includes retrieval and review of the claimed literature corpus, an author-approved novelty statement, venue selection, independent security review, author metadata and reproducible-artifact access decisions. These tasks are reported as submission blockers rather than hidden as completed work. No additional research transactions are authorized by the manuscript itself.

## 17. Conclusion

SCOPE V1.1 is a bounded scan-fusion optimization of an existing Swap membership check. A two-bit witness mask preserves the local existential relation under explicit ABI and control-flow assumptions, while the required authorization, financial and containment paths remain in place. The frozen exploratory evidence shows small receipt-gas reductions in the selected legitimate contexts and a separate structural-rejection saving. Counterbalanced validation reproduced those gas values but also retained unfavorable latency outcomes. Authentication and replay diagnostics passed; matched live rollback/evidence/quarantine evidence remains incomplete after a fail-closed instrumentation stop. The manuscript therefore supports a narrow reproducible engineering result, with complete PEC, whole-program NE, precise mining latency and broad security/performance claims left unasserted.

## Data and artifact availability

The accompanying `docs/research/final-paper/` package contains source-bound CSV/JSON, full development comparisons, figures and their data, algorithm specifications, security dispositions, reference metadata, reproducibility instructions and QA outputs. Raw accepted evidence remains in its original versioned directories and is indexed by path and SHA-256. No public artifact-release or repository-push permission is implied. The complete literature corpus and base-paper file are unavailable in this package.

## References

- [sereum] Michael Rodler; Wenting Li; Ghassan O. Karame; Lucas Davi. 2019. **Sereum: Protecting Existing Smart Contracts Against Re-Entrancy Attacks**. NDSS. conference paper. DOI: 10.14722/ndss.2019.23413. [Primary source](https://www.ndss-symposium.org/wp-content/uploads/2019/02/ndss2019_09-3_Rodler_paper.pdf).

- [soda] Ting Chen; Rong Cao; Ting Li; Xiapu Luo; Guofei Gu; Yufei Zhang; Zhou Liao; Hang Zhu; Gang Chen; Zheyuan He; Yuxing Tang; Xiaodong Lin; Xiaosong Zhang. 2020. **SODA: A Generic Online Detection Framework for Smart Contracts**. NDSS. conference paper. DOI: 10.14722/ndss.2020.24449. [Primary source](https://www.ndss-symposium.org/wp-content/uploads/2020/02/24449-paper.pdf).

- [contractguard] Xinming Wang; Jiahao He; Zhijian Xie; Gansen Zhao; Shing-Chi Cheung. 2020. **ContractGuard: Defend Ethereum Smart Contracts with Embedded Intrusion Detection**. IEEE Transactions on Services Computing 13(2), 314–328. journal article. DOI: 10.1109/TSC.2019.2949561. [Primary source](https://ieeexplore.ieee.org/document/8883087/).

- [solythesis] Ao Li; Jemin Andrew Choi; Fan Long. 2020. **Securing Smart Contract with Runtime Validation**. PLDI, 438–453. conference paper. DOI: 10.1145/3385412.3385982. [Primary source](https://www.cs.toronto.edu/~fanl/papers/solythesis-pldi20.pdf).

- [securify] Petar Tsankov; Andrei Dan; Dana Drachsler-Cohen; Arthur Gervais; Florian Bünzli; Martin Vechev. 2018. **Securify: Practical Security Analysis of Smart Contracts**. ACM CCS, 67–82. conference paper. DOI: 10.1145/3243734.3243780. [Primary source](https://www.sri.inf.ethz.ch/publications/tsankov18securify).

- [zeus] Suukrit Kalra; Seep Goel; Mohan Dhawan; Subodh Sharma. 2018. **ZEUS: Analyzing Safety of Smart Contracts**. NDSS. conference paper. DOI: 10.14722/ndss.2018.23082. [Primary source](https://www.ndss-symposium.org/wp-content/uploads/2018/02/ndss2018_09-1_Kalra_paper.pdf).

- [oyente] Loi Luu; Duc-Hiep Chu; Hrishi Olickel; Prateek Saxena; Aquinas Hobor. 2016. **Making Smart Contracts Smarter**. ACM CCS, 254–269. conference paper. DOI: 10.1145/2976749.2978309. [Primary source](https://eprint.iacr.org/2016/633.pdf).

- [sok] Nicola Atzei; Massimo Bartoletti; Tiziana Cimoli. 2017. **A Survey of Attacks on Ethereum Smart Contracts (SoK)**. POST, LNCS 10204, 164–186. conference survey. DOI: 10.1007/978-3-662-54455-6_8. [Primary source](https://link.springer.com/chapter/10.1007/978-3-662-54455-6_8).

- [smartoracle] Jianzhong Su; Jiachi Chen; Zhiyuan Fang; Xingwei Lin; Yutian Tang; Zibin Zheng. 2024. **SmartOracle: Generating Smart Contract Oracle via Fine-Grained Invariant Detection**. arXiv:2406.10054v1. preprint. DOI: 10.48550/arXiv.2406.10054. [Primary source](https://arxiv.org/abs/2406.10054v1).

- [cryptoland] Atharv Singh Patlan; Peiyao Sheng; S. Ashwin Hebbar; Prateek Mittal; Pramod Viswanath. 2025. **AI Agents in Cryptoland: Practical Attacks and No Silver Bullet**. Cryptology ePrint 2025/526. preprint. DOI: not assigned/verified for this record. [Primary source](https://eprint.iacr.org/2025/526).

- [payments] Vivek Acharya. 2025. **Secure Autonomous Agent Payments: Verifying Authenticity and Intent in a Trustless Environment**. arXiv:2511.15712v1. preprint. DOI: 10.48550/arXiv.2511.15712. [Primary source](https://arxiv.org/abs/2511.15712v1).

- [eip712] Remco Bloemen; Leonid Logvinov; Jacob Evans. 2017. **EIP-712: Typed structured data hashing and signing**. Ethereum Improvement Proposals. standard. DOI: not assigned/verified for this record. [Primary source](https://eips.ethereum.org/EIPS/eip-712).

- [erc4337] Vitalik Buterin; Yoav Weiss; Dror Tirosh; Shahaf Nacson; Alex Forshtat; Kristof Gazso; Tjaden Hess. 2021. **ERC-4337: Account Abstraction Using Alt Mempool**. Ethereum Improvement Proposals. standard. DOI: not assigned/verified for this record. [Primary source](https://eips.ethereum.org/EIPS/eip-4337).

- [eip1559] Vitalik Buterin; Eric Conner; Rick Dudley; Matthew Slipper; Ian Norden; Abdelhamid Bakhta. 2019. **EIP-1559: Fee market change for ETH 1.0 chain**. Ethereum Improvement Proposals. standard. DOI: not assigned/verified for this record. [Primary source](https://eips.ethereum.org/EIPS/eip-1559).

- [erc8196] Leigh Cronian; Chris Johnson. 2026. **ERC-8196: AI Agent Authenticated Wallet**. Ethereum Improvement Proposals. standard. DOI: not assigned/verified for this record. [Primary source](https://eips.ethereum.org/EIPS/eip-8196).

- [safe] Safe documentation contributors. n.d.. **Safe Guards**. Safe technical documentation. technical documentation. DOI: not assigned/verified for this record. [Primary source](https://docs.safe.global/advanced/smart-account-guards).

