# Phase 3 experimental protocol — proposed, not executed

Protocol ID: `scope-phase3-design-v1`. Prepared 2026-10-25 on `research/scope`.
This document authorizes no implementation or measurement. SCOPE is a future
candidate, not an existing or validated algorithm. The comparator is unchanged
IntentLock V2 at `60fcd0a715fe4dd05bcf0771d69b5e99c775857f`, with the preserved
source hashes. V3/CRE and the older A/B/C accounts are not performance comparators
in this protocol. Their historical data remain untouched.

## 1. Questions, comparison and freeze gates

The primary question is whether a future, behavior-preserving SCOPE candidate
reduces benign whole-transaction gas by at least 10% on the preregistered
`transfer-high-k8` workload, without a security or legitimate-completion regression.
This is a narrow workload-specific endpoint, not a claim of 10% savings for all
benign traffic. All 18 low/medium/high workload cells must also be reported.

Before any future run, freeze the approved protocol, generator, generated
manifest, labels, seeds, adapters, expected state effects, analysis script,
measurement boundaries, exclusions and source/tool/build/runtime hashes. The
future candidate commit is currently **TBD**. Freeze it before inspecting any
confirmatory measurements; tuning against the confirmatory cases invalidates
confirmation and requires a fresh preregistered holdout. Do not select an endpoint
or implementation revision after seeing its performance.

Primary SCOPE admission requires the same public signed-intent interface,
canonical Policy/call/manifest representation, EIP-712 domain and commitments,
limits, ownership, authorization, nonce/window/pause rules, target call sequence,
and security observables as V2. The implementation may differ only after a separate
approved design and equivalence review. This protocol does not authorize it.
Do not claim savings from omitting a signed rule, changing the target workload,
compressing the wire format, using a cheaper compiler setting, weakening evidence,
changing thresholds or accepting an unsafe final state. An ABI-changing candidate
requires a separately reviewed protocol, not a silent change to this comparison.

Both arms must receive the same logical scenario and byte-identical canonical
signed package where the matching deployment addresses/domain permit it. Record
any unavoidable address/calldata/intrinsic-cost difference explicitly. If the
primary identical-wire condition cannot be met, the primary test is ineligible;
an encoding-cost study cannot be substituted for it.

## 2. Seven primary parameters and separate diagnostics

Let t identify an actual transaction or preregistered sequence step. Enrolment
and expected labels are fixed before execution. N/A is neither zero nor success.

| Parameter | Formula and unit | Measurement contract |
|---|---|---|
| PEC — Policy Evaluation Cost | `PEC_gas(t) = sum exclusive policy-core opcode cost + sum exclusive policy-support cost`; gas units. `PEC_ETH(t) = PEC_gas(t) * effectiveGasPrice(t) / 10^18`; ETH cost allocation. | Includes shape/call/stateful/outcome checks and reads solely supporting them. Core and support remain separate columns. Excludes deployment, workload calls, signature/commitment authentication, nonce bookkeeping and outer evidence/containment work. Gross execution accounting; transaction refunds are separate, not arbitrarily allocated to policy. |
| NE — Number of Evaluations | `NE_whole(t) = sum_s starts(t,s)` over the frozen semantic policy-stage inventory; count per transaction. | One unit is one logical policy-stage evaluation beginning, including an inlined stage only if its semantic entry is independently established. Inventory: validateShape, validateCalls, _validateStatefulPolicy, _validateOutcomes and applicable validateOutcome. SCOPE must map to the same units, not invent cheaper names. Retain started/completed/rejected status. |
| PO — Policy Overlap | `J(P_i,P_j)=|P_i intersect P_j| / |P_i union P_j|`; `PO = sum_{i<j} J / choose(k,2)`; dimensionless in [0,1]. | Phase 3 primary sets are explicitly declared asset-constraint groups within one signed Policy. Retain duplicate groups at distinct array positions; deduplicate atoms within a group. Empty unions, fewer than two groups or unsupported extraction produce N/A. |
| EL — Execution Latency | `(receipt_available_monotonic_ns - signed_submit_start_monotonic_ns)/10^6`; ms. | Local, already-signed raw transaction submission through receipt availability. Exclude signing, construction, reset, prerequisites, post-state reads, tracing and output writes. Not consensus latency. |
| ARR — Attack Rejection Rate | `100 * verified_scenario_specific_rejections / enrolled_applicable_attack_attempts`; %. | Reject only with scenario-specific error/trace/event evidence and independently checked absence of the prohibited surviving state. Receipt failure or a rejection flag alone is insufficient. Reliability controls are outside this cohort. |
| LCR — Legitimate Completion Rate | `100 * verified_legitimate_completions / enrolled_applicable_legitimate_attempts`; %. | Requires authorization, prescribed target effects, correct balances/allowances, expected success event/result and nonce behavior. A successful receipt alone is insufficient. |
| RC — Rollback Correctness | `100 * verified_correct_rollbacks / enrolled_applicable_rollback_trials`; %. | Trials must demonstrate inner state-changing execution followed by a failing postcondition and rollback. Pre-call rejection is not exercised rollback. Outer nonce/evidence/strike changes intentionally persist and are checked separately. |

**Complete PEC and whole-program NE stay N/A until independently certified.**
The current partial source attribution is not a certificate. Certification must
cover compiler-generated/shared and inlined work, prove no potentially policy-owned
cost is hidden in an unknown bucket, reconcile each exclusive frame/opcode once,
and match deployed code, AST/source/debug data, intrinsic gas and refunds to the
receipt. Certification is implementation/build-specific and required for both
arms. An uninstrumented runtime or changed optimizer invalidates a certificate.

For NE, functional names or line hits do not certify an inlined semantic entry.
Fusion/elimination requires an approved mapping to the same stage unit; it is
not automatically zero. Keep whole-program logical predicate-invocation totals
N/A until their own independent site/semantic certificate exists.

Maintain distinct raw columns and never sum them into NE:

- Net receipt transaction gas, intrinsic/calldata gas, gross execution, applied
  refunds, total fee in wei/ETH, and full target workload cost where established.
- Partial policy-core gas, separate support gas, attributed non-policy gas,
  unassigned gas and attribution coverage. Partial policy gas is labelled partial.
- Observed external validator entries by selector/frame.
- Compiler-retained bool-helper entries by function and verified JUMP target.
- Exactly source-mapped atomic comparison evaluations, loop-control comparisons,
  and unknown/ambiguous sites, each in its own unit.

Total billed transaction fee is `receipt.gasUsed * effectiveGasPrice / 10^18` ETH.
PEC_ETH is a declared gross allocation, not a separately charged fee; no fiat or
mainnet-cost claim follows from local Anvil prices. Foundry test-function gas,
estimates and deployment gas are not receipt gas or PEC.

All rates report numerator, enrolled applicable denominator, evaluable count,
N/A/exclusions and unresolved count. If an applicable outcome is unresolved, report
the verified count and worst/best bounds `[success/N, (success+unresolved)/N]`,
not an evaluable-only headline percentage. A confirmatory gate cannot pass with
unresolved, infrastructure or resource failures. N=0 yields N/A. Preserve failures
and incomplete attempts instead of retrying until favorable.

## 3. Explicit overlap workloads

The old Phase 2 PO unit was a whole signed-policy instance. This proposed Phase 3
unit is prospectively different: **three-atom asset-rule groups inside one signed
Policy**. Never pool the numeric series or rewrite the old reports. This choice
tests possible within-transaction repeated policy work. Cross-transaction overlap
alone does not establish removable work, and no cross-transaction cache is assumed.

For asset group a, atoms are typed literal tuples:

1. `(token, accountSpend, <=, maxSpend)`.
2. `(token, recipient, recipientGain, >=, minReceive)`.
3. `(token, accountFinalBalance, >=, minFinalBalance)`.

Addresses are lowercase canonical identities; uint256 values are exact integers
in recorded token units. Token decimals are retained. Different identities/bounds
are different atoms; syntactic Jaccard is not interval overlap, redundancy or
conflict detection. Hashes/names are not substitute predicates. Bind extracted
groups to the submitted calldata and manifest with existing hash helpers.
The common native, module, authorization and allowance requirements remain
enforced and recorded; do not add their common atoms to inflate variable-group PO.

Low target J=0: distinct token/recipient identities give disjoint rule sets.
Medium target J=0.5: same token/recipient, distinct maxSpend, common zero
minReceive/minFinalBalance give two shared atoms in a four-atom union.
High target J=1: byte-identical three-atom groups at distinct array positions.
Do not deduplicate those signed groups before feeding V2 or counting group pairs.

Use k=2,4,8 groups, within V2's eight-asset limit. Range labels are low [0,0.25],
medium [0.4,0.6], high [0.8,1]. The fixtures target 0/0.5/1 exactly. Gaps are deliberate:
a generated instance outside all ranges is a generator error, not an opportunity
to relabel after observing performance. No measured row is discarded to improve
overlap or effect size. Reject an invalid manifest before any confirmatory run.

The 18 cells are Transfer or Batch × three overlap levels × three cardinalities.
Full machine-readable counts and definitions are in workload-matrix.json; the
human matrix is in workload-matrix.md. Swap/Approval/DeFi/payment/NFT/admin security
coverage remains mandatory via the unchanged suites; unimplemented performance
adapters for those modules do not justify dropping their security requirements.

### Exact primary benign input

`transfer-high-k8` has 20 fixture blocks, ten contexts each, 200 paired intents.
Each intent has one conventional mock ERC-20 `transfer(allowedRecipient,a)` call,
value=0, operation=Call, a valid Transfer module, eight byte-identical asset groups,
no allowance constraints, native maxSpend=0/minFinalBalance=0, evidenceMode=1 and
a fresh nonce. The declared maxSpend in both moduleData and each group is `2*a`;
minReceive=0 and minFinalBalance=0. Target output checks still require the recipient
to gain exactly a, regardless of that zero minimum. No target call may be omitted.

`a = (1 + H("amount",cell,block,case) mod 1000) * 10^6` units of a six-decimal
token. Initial protected balance is `10^12` units; recipient balance=0. Owner and
agent are the deterministic local roles, registered/unpaused/unquarantined,
strikes=0, default threshold=3. Warmups use a separate nonce/seed namespace.
Nonce is a unique generator-assigned case integer within uint256; both arms use
the same nonce after reset. Chain ID=31337. For measured execution time T,
validAfter=T-60, validUntil=T+3600. Store every actual integer/address/hash.

For the medium fixture, the k maxSpend values are `(2+j)*A`, j=0..k-1, where A is
the prescribed aggregate transfer amount, with the module maximum at least the
largest bound. For high, every bound is `2*A`. Low uses distinct protected
token/recipient contexts; only the first token is transferred and every bound is
`2*A`. All minima are zero. Transfer has A=a. Batch has two ordered standard
transfers of amount a each to the first recipient and A=2*a. Batch uses empty
moduleData, allowBatch=true and no extra hidden calls; total calls=2, below 16.

Deploy eight identical-token-code mocks in every block, irrespective of overlap,
and populate equivalent balances/allowances. Use the same deployment/role ordering
in both arms. Low activates distinct token state while medium/high reuse state;
report warm/cold access and calldata-zero-byte covariates. Do not interpret
between-stratum differences alone as a causal effect of overlap. Paired inputs
and state within each stratum are the comparison of interest.

## 4. Environments, ordering and resets

Reuse the existing fixture/builders, hash checks, receipt sender, evidence
extraction, security readbacks, snapshots and immutable-output machinery. A future
generator and adapter must pass a feasibility/semantic validation gate; this
document does not pretend the full matrix executor exists today. In particular,
verify all high-duplicate and low-extra-protection instances against unmodified
V2 before freezing the confirmatory manifest. Those future feasibility trials
are separately approved pilots, never confirmatory results.

Pin the existing Foundry 1.7.1 commit
4072e48705af9d93e3c0f6e29e93b5e9a40caed8, solc
0.8.26+commit.8a97fa7a, optimizer=true/runs=200/via_ir=true, Cancun, Node 22.22.2,
npm 10.9.7, original dependency gitlinks and web lockfile hash. Pin both build
inputs/output-selection and resulting code hashes; record all immutable patches.
Changing a dependency, compiler or flag requires a new reviewed protocol.

Use the same Fedora host/CPU, localhost HTTP transport and machine configuration;
record OS/kernel, CPU, governor if readable, memory/load, clocks, tool outputs,
RPC/client versions and environment-script hash. Do not install or tune the host
as part of this preparation. Preflight within a quiet dedicated session; record
pre-transaction one-minute load. A block starting with load > half the recorded
logical CPU count is not begun. A load spike during a block is recorded, not
deleted or rerun selectively; EL interpretation must disclose it.

Use separate deterministic Anvil instances for the two implementations, identical
chain/genesis/mnemonic, account address/deployment order and logical pre-state.
Primary runs have empty/unprimed SCOPE caches: no cross-case reuse. Any future
cache-warm study is a separate preregistered study including population,
invalidation, setup cost and security tests. Deployment/setup gas is reported
separately with any amortization assumption; it is not silently called free.

Use three independent, fresh process modes: main trace-free transaction-gas run,
trace-free EL run, and trace-enabled diagnostic PEC/NE run. Never use profiled
timing as EL. Pin EL receipt pollingInterval=4000 ms to match the existing client
configuration; log effective settings and actual receipt checks. Initial receipt
availability may yield a few milliseconds; later checks may add a polling interval.
Do not silently lower polling for a favorable latency. Keep RPC signing/fee lookup
outside the existing monotonic timing interval.

Master seed: `cresnex-scope-phase3-design-v1`. The exact deterministic construction
is in Appendix A; no library-default RNG is permitted. Freeze generator code/hash
and the realized manifest before execution. Future generator code/hash is a
blocking prerequisite, not supplied measurements. Twenty fixture block seeds are
independent design units; ten contexts within each are related, not ten new
independent workloads for statistical inference.

Within a cell/block, use five AB and five BA case orders, shuffled by the frozen
order seed. Interleave implementations rather than running all V2 then all SCOPE.
Randomize block/cell order before measurement. Reset from the matching per-arm
baseline snapshot before every warmup or case; after a revert, take a fresh
snapshot because snapshot IDs may be consumed. Reapply only recorded prerequisites.

Verify reset RPC results plus exact within-arm protected balances/allowances,
owner/agent identities, registration/pause, nonce state, strikes/quarantine,
threshold, target mocks, native balances, external account nonces and block
identity/time. Compare logical pre-state across arms; code/layout differences
mean cross-arm storage roots need not be equal. Dump/hash full within-arm state
where supported; hash declared readbacks in all cases. A reset mismatch stops
the attempt; it cannot be counted as a security rejection or successful trial.

Read and persist security evidence before isolation reset. A retained violation
must survive normal post-transaction reads; it is expected to disappear only when
the harness restores the pre-trial snapshot. A real multi-step quarantine sequence
does not reset between its steps. Partial attempts and no-retry ledgers remain
visible; a new approved attempt has a new ID, and analysis reports both.

## 5. Planned sample sizes and reporting

Main performance: 18 cells × 20 blocks × ten paired contexts = 3,600 paired cases,
7,200 measured transactions. Five warmups per arm per block/cell add 3,600 excluded
warmup transactions. Gas uses one main transaction per arm/context; repeated
deterministic gas observations are not inflated into additional case N.

EL: select ten contexts per cell, one from each of ten preselected distinct blocks
using the subset seed before outcomes are known. Five warmups per arm/context and
30 measured repetitions give 10,800 timed transactions and 1,800 warmups. Each
repetition restores identical semantic pre-state. Repetitions measure host/RPC
variation; they are not independent attack or policy samples. Report per-context
distribution and cluster summaries, not one pooled cross-path latency number.

PEC/NE diagnostic profiling: the same ten preselected contexts per cell, one
transaction per implementation in a separate trace-enabled process = 360
transactions. Match logical case, actual calldata, final outcomes and code hashes
to trace-free records. Receipt discrepancies must be explained, not averaged away.
If attribution cannot be certified, keep complete metrics N/A even though traces
exist. Existing partial counters remain labelled diagnostics.

Total planned performance transactions: 23,760, excluding fixture/deployment and
security-cohort steps. No such transaction has been executed by Phase 3.
These sample sizes are fixed design choices, **not a demonstrated power analysis**.
If feasibility/variance calibration is needed, preregister a separate pilot with
disjoint seeds before confirmation. If the confidence interval is inconclusive,
the target is not demonstrated. Do not extend the sample after looking at it.

Report receipt-gas and EL N, mean, sample SD (N>1), median, Q1/Q3/IQR, linear-
interpolated P95, min/max, per-case paired absolute differences and relative
effects, warmups, all missing/failed records and exclusions. Separate workload,
overlap, cardinality and outcome paths. Never mix legitimate completion gas with
rejection, rollback or infrastructure-failure gas.

Use 10,000 paired cluster-bootstrap resamples of fixture blocks, retaining all
ten contexts and both arms in each selected block. Freeze seed
`scope-phase3-stats-v1`, PRNG/resampling code and quantile convention. No treating
30 EL repetitions or template variants as independent case N. Inference describes
this declared generator and host, not a population of real-world attacks or all
contracts. For secondary cells use labelled descriptive effects and individual
95% intervals, not simultaneous significance claims or post-selected winners.

For security proportions report Wilson 95% intervals when all enrolled outcomes
are resolved; the descriptive intervals do not establish real-world safety.
Repeated security reruns are shown for reproducibility and never increase the
unique-case denominator. A single unsafe outcome fails acceptance regardless of
the interval or aggregate rate. No p-value overrides this rule.

## 6. Security cohorts and mandatory acceptance criteria

Preserve and run the original suites unchanged, including unit/fuzz/invariant,
V2/V3/module and research threshold tests. The current 391 Forge pass count
includes inherited tests; it is not 391 independent research scenarios. Future
candidate adapters may change only deployment/implementation selection, with
factory/source hashes reviewed; they cannot weaken assertions, remove tests,
skip unsupported failures or claim V2-only tests also tested SCOPE.

The preserved 1,000-scenario corpus contains 200 legitimate and 800 adversarial
definitions. It is not a measured final dataset. Execute each supported semantic
definition once per arm in its own security cohort, retaining scenario IDs and
all labelled setup/sequence steps. Preregister ARR eligibility: all ATTACK-labelled
cases except the 24 `target_revert` reliability controls, giving 776 enrolled
attacks per arm. Do not reuse the supplementary IVBR eligibility flag as ARR.
Freeze the per-ID mapping before execution and verify the control count against
the frozen metadata. If a case cannot be built or evaluated, mark unresolved;
do not shrink the denominator. Excluded controls still require expected target-
failure/nonce/strike behavior and are reported separately.

In addition, preregister 60 genuine postcondition-rollback cases per arm: 20
fixture blocks × excessive actual asset pull, insufficient received output, and
residual allowance. These must pass pre-call validation, execute state-changing
target work, then fail the intended postcondition. Prove that path with trace
storage writes/target calls and failure provenance, not solely a final unchanged
balance. Keep diagnostic traces outside timed EL runs. A preemptive rejection is
not an exercised rollback and cannot silently replace an enrolled RC trial;
missing candidate rollback coverage makes RC acceptance inconclusive.

Add 40 quarantine/recovery sequences per arm: 20 blocks × pre-call-violation and
postcondition-violation families. Each sequence has nine distinct transaction
steps: three authenticated violations; one fresh otherwise-valid attempt after
quarantine; non-owner unquarantine and non-owner strike-reset attempts; owner
unquarantine and owner strike reset; one valid post-recovery execution. Reset
only after the whole sequence, never between strikes. Report 720 total planned
sequence transactions across the two arms separately, not as extra main ARR/LCR
cases. Sequence roles and IDs are frozen in the future manifest.

Every security gate is required, with zero unresolved outcomes:

- **Legitimate completion:** 200/200 in the security corpus and all 3,600/3,600
  unique performance contexts per arm complete correctly. Check exact intended
  target calldata/order/effects, balances/allowances, events/result and signed
  nonce semantics. A candidate that skips a required target call fails even if
  its final aggregate balance appears acceptable. Warmups/repetitions are separate.
- **Attack rejection:** 776/776 enrolled attacks per arm have scenario-specific
  security-rejection proof and no prohibited surviving effects; zero new accepted
  attacks versus V2. Authentication errors must not strike or consume signed
  nonces. A contained ordinary target failure is not automatically an attack block.
- **Rollback:** all 60/60 dedicated trials per arm prove exercised postcondition
  rollback and restoration of the enumerated protected state. Any surviving
  harmful state fails the run. Do not compare only the easier successful subset.
- **Evidence/strike persistence:** every authenticated PolicyViolation has the
  expected event and nonzero stored record, matching digest/agent/code/module/
  callsHash/inner evidence, exactly one strike and the correct quarantine flag.
  Verify a second read before reset and retention of earlier records through
  later violations/denial. A returned failure hash alone is insufficient.
- **Quarantine:** default threshold=3; transitions (strikes,quarantine)=(1,false),
  (2,false),(3,true). The fresh denied attempt produces AgentQuarantinedError,
  does not consume its signed nonce, change protected balances, add a strike or
  erase evidence. Non-owner recovery reverts; owner recovery has the original
  separate unquarantine/reset semantics and permits the final authorized transfer.
- **Other security semantics:** preserve exact signature/domain/window/account/
  agent bindings, pause/access control, first applicable rejection class, bounded
  execution, target-revert and reentrancy handling and all named module behavior.
  Compare normalized semantic records; only preregistered per-arm block metadata
  normalization is allowed. Never normalize away predicate identity, nonce,
  strike, evidence content or a changed security decision after seeing results.

If V2 fails a required gate, the comparison is invalid and the limitation is
reported; SCOPE is not credited by comparing against a broken reference. Passing
these finite tests establishes no formal proof for arbitrary tokens/protocols,
owner compromise, unmeasured assets or asynchronous effects.

## 7. Exact 10% benign-gas acceptance rule

Primary cell only: `transfer-high-k8`, 20 blocks × ten fresh benign contexts.
For context i, let V_i and S_i be observed **net receipt transaction gas** for V2
and SCOPE on the matched successful execution. Deployment/setup, diagnostic traces,
security rejection paths and warmups are outside this endpoint but still reported.

`R = 1 - (sum_i S_i / sum_i V_i)` over all 200 enrolled pairs.
The separate absolute saving is `mean_i(V_i-S_i)`. This ratio of sums must not be
silently replaced with a mean of per-row percentages. Report intrinsic and
calldata equality, outcome matching and all 200 paired values alongside R.

For each paired cluster bootstrap resample, resample the 20 fixture blocks with
replacement, retaining each block's ten paired contexts, and recompute R. Let L
be the 5th percentile of the 10,000 resampled R values (one-sided 95% lower bound).
Evaluate thresholds at full precision, not rounded display values.

The target is demonstrated **only if all** of the following hold:

1. All 200 primary paired cases are enrolled, applicable, resolved and genuinely
   complete in both arms; no failed case is removed to make the gas comparison.
2. R>=0.10 **and** L>=0.10, with the frozen implementation/protocol/analysis.
3. Every security, evidence, reset and quarantine gate above passes in both arms,
   with no weakened test, omitted module or unsafe acceptance.
4. Target operations, logical constraints, signed packet and measured environment
   satisfy the primary admission/matching rules. Primary caches start empty; any
   initialization/deployment overhead is transparently reported separately.
5. All other 17 cells, including low overlap and rejection-path diagnostics, are
   disclosed. A large low/medium-overlap overhead is a mandatory stated tradeoff;
   this high-overlap endpoint does not license a broad benign-traffic claim.
6. Missing PEC/NE certification is stated prominently. A valid transaction-gas
   result may satisfy this endpoint while PEC/NE remain N/A, but it cannot be
   described as a demonstrated 10% reduction in complete policy-only PEC or NE.

Failure or an inconclusive lower bound means **10% not demonstrated**, not
permission to choose k, module, overlap, dataset weights or sample size afterward.
Any future broad all-benign-traffic target needs a separately approved mixture
and acceptance endpoint before its measurements; no publication is approved here.

## 8. Outputs, audit and stop conditions

Future outputs are immutable new directories with attempt/completion ledgers,
source/build/protocol/generator hashes, exact per-row labels and applicability,
receipts/calldata, gas/refunds/prices, predicate sets, mapping certificates,
timing metadata, pre/post/reset snapshots, retained record readbacks, traces,
all errors, execution order and raw-data SHA-256 manifests. Every aggregate/table
references the same raw manifest hash. Never overwrite the frozen pilot, original
corpus or Phase 2 smoke; no silent reruns or chart-ready synthesized measurements.

Blocking prerequisites before execution: user review of this design, separate
approval to implement SCOPE, a reviewed candidate commit, a validated generator
and shared semantic adapters, pinned environment verification, immutable manifests
and separately approved measurement scope. PEC/NE certificates additionally block
those metrics, even if receipt-gas validation is otherwise ready.

Stop an attempt for incorrect source/version/code hash, invalid manifest,
unmatched semantics, missing readbacks, unsafe outcome, failed isolation/reset,
evidence mismatch or corrupted output. Retain its records and report why it
stopped. No dependency upgrade, enforcement change, benchmark, push or merge
is performed or authorized by this Phase 3 preparation.

## Appendix A. Deterministic construction specification

All tags, cell IDs and seed literals are ASCII. Use compact UTF-8 JSON arrays,
without whitespace, and represent all indices as unsigned base-10 strings without
leading zeroes. Define `H(tag,cell,b,c,j)` as SHA-256 of
`["cresnex-scope-phase3-design-v1",tag,cell,str(b),str(c),str(j)]`.
Convert digest bytes to an unsigned big-endian integer for U. Use b=0..19,
c=0..9, j=0..7, with explicit 0 for an unused index. Amount uses
`U("amount",cell,b,c,0) mod 1000` in the formula above. This is a fixed finite
design distribution, not an unspecified source of population randomness.

Performance nonce is `1 + U("nonce",cell,b,c,0) mod (2^128-1)`;
any collision across the entire manifest is a pre-run generation error. Excluded
main and EL warmups have separate `warmup-main-N`/`warmup-el-N` tags (N=0..4)
for nonce/context derivation. A measured EL repetition reuses its restored
logical case and signed package; its key additionally includes mode/repetition.
Never infer unique-case N from those repeated rows.

Recipient j is the last 20 bytes of `H("recipient",cell,b,c,j)`. Reject zero,
duplicate or colliding recipient identities against owner, agent, account, token
and target addresses before freezing. Low uses recipients j=0..k-1 and tokens
T0..T(k-1); medium/high use recipient 0 and T0 for every group. EOAs need not sign
to receive tokens. Tokens T0..T7 have identical mock ERC-20 code and six decimals,
with deterministic deploy order. Owner/agent and local-key derivation reuse the
existing fixture; no personal wallet or public-network key is used.

Cell order is the order in workload-matrix.json. Set
`T = 1700001000 + 60*(200*cellIndex + 10*b + c)` for a performance context;
restore the snapshot and set the next measured block timestamp to T. EL repeats
use the same T. The separate frozen security corpus uses its original timestamp/
nonce specification instead. All balances, receipts, calldata and actual block
metadata are retained; these formulas alone are not observations.

Sort all (cell,b) block pairs by `H("block-order",cell,b,0,0)` for execution.
Within a block rank cases by `H("pair-order",cell,b,c,0)`: the first five receive
AB order and the next five BA. Execute cases ranked independently by
`H("case-order",cell,b,c,0)`. A denotes V2, B SCOPE. Select ten EL/profile blocks
per cell by the smallest `H("latency-block",cell,b,0,0)` values; choose their case
index as `U("latency-case",cell,b,0,0) mod 10`. Ties are resolved lexicographically
by full case ID. These selections precede any outcome or timing inspection.

For bootstrap draws, use SHA-256 of compact JSON
`["scope-phase3-stats-v1",str(counter)]`, counter starting at 0. To draw one
uniform block index in 0..19, reject integers >=`2^256-(2^256 mod 20)` and take
the accepted integer modulo 20. Consume 20 accepted draws per resample, in order,
for 10,000 resamples. Compute percentile q by sorting B=10,000 statistics and
linearly interpolating position `(B-1)*q` using zero-based indices. Do not round
before applying the 10% rule. Persist draw indices and analysis code/hash so a
second implementation can reproduce every bound.
