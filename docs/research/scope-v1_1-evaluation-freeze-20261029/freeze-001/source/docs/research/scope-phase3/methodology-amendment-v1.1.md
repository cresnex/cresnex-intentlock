# Phase 3 methodological corrections and offline implementation contract

This amendment supersedes the conflicting definitions in the prepared v1 draft.
The original protocol/matrix/checklist and their manifest remain historical
inputs; none of the frozen pilot or smoke data is edited. Active offline
configuration: `offline-config.json`, protocol `scope-phase3-offline-v1.1`.
There is no execution approval, candidate SCOPE commit or live transport.

## Endpoint and inference

The sole primary cell remains `transfer-high-k8`. Let V_i and S_i be net **total
receipt transaction gas** of matched successful V2/SCOPE transactions. The
effect is `R=1-sum(S_i)/sum(V_i)`, not a mean of row percentages and not partial
policy gas. Preserve each context's two arms, canonical signed input, starting
state and semantic outcome. Main gas has one observation per arm/context.

Use exactly 20 fixture clusters with ten contexts each. Resample 20 entire paired
clusters with replacement, keeping all ten contexts and both arms together,
10,000 times. Use the draft Appendix A SHA-256 rejection-sampling stream and
`scope-phase3-stats-v1`. The one-sided nominal 95% lower bound is the linearly
interpolated fifth percentile. Implementation uses rational arithmetic for gas
ratios, quantiles and the 1/10 decision boundary; display rounding cannot pass a
failed threshold. R and the lower bound must both be >=1/10 and all security
gates must pass. This is a predefined procedure, not a power guarantee or proof
that a 20-cluster bootstrap has exact finite-sample coverage.

Offline statistical fixtures may exercise passing/failing arithmetic, but every
result remains SYNTHETIC_TEST_NOT_MEASURED, with scientific_endpoint_accepted=false.
Saved V2 profiles versus V2 latency samples are never relabelled as V2/SCOPE pairs.

## Distinct contexts, not 200 structural templates

The 200 primary cases are distinct controlled parameter contexts of **one ERC-20
transfer template**. They are not 200 independent programs or threat templates.
They differ in actual transfer amount and recipient identity, as well as nonce
and timestamp. The ten contexts inside a fixture block remain related. Statistical
reporting is conditional on this declared generator; it cannot generalize to all
benign traffic or real-world attacks.

Replace the draft amount-with-replacement formula as follows. For each cell,
sort candidates a=1..1000 by `(H("amount-pool",cell,0,0,a),a)` and take the first
200. Assign them in lexicographic (block,case) order and multiply by 10^6 token
units. This makes all 200 amounts distinct per cell. H is the draft Appendix A
compact JSON/SHA-256 function; the final index for this namespace is 1..1000,
rather than only the asset-group index range. This changes the generated-input
version and is frozen before any real experiment, not selected after results.

Main warmups have separate `warmup-main-N` nonce tags/IDs; EL warmups have separate
`warmup-el-N` tags/IDs. Measured EL repetitions reuse the exact restored case and
signed package; they do not increase distinct-case N. EL pair order alternates
AB/BA by repetition, starting with the frozen case order, giving 15 of each at
30 repetitions. Cases, warmups, sample subsets and ordering are deterministically
regenerable. All nonces are checked for collisions before execution.

## Two overlap measures, different units

**Base-paper PO_inter remains the primary paper parameter:** average pairwise
Jaccard over explicit whole-policy condition sets of distinct policy instances,
within compatible module/cell strata. Use the existing SDK hash bindings and
Phase 2 declared-condition extractor. Exclude repeated timing observations and
warmups from instance N. Store the actual sets and their hashes.

**PO_within is a workload descriptor/sensitivity factor**, not a replacement for
PO_inter. It is the mean pairwise Jaccard of the three-atom asset groups inside
one signed policy; repeated array positions remain distinct. Low/medium/high cell
names refer only to PO_within targets 0/0.5/1. Do not describe a high-PO_within
workload as high base-paper PO_inter without calculating the latter. Shared
global/module conditions are not inserted into PO_within to inflate it.

Both columns are emitted. Neither is inferred from scenario names, signature
hashes or the other overlap measure. No numeric series is pooled with old Phase 2
results after silently changing its unit.

## Certification and security constraints

Full policy-only PEC and whole-program logical-predicate NE remain N/A. Earlier
stage-evaluation terminology is retained only as a diagnostic unit, separately
from external validator entries, retained bool-helper entries, source-identified
comparisons and loop controls. None of those counts certifies a complete primary
NE. The offline harness cannot turn a supplied partial count or a boolean flag
into an independent certificate.

Canonical packets use the unchanged V2 ABI and EIP-712 domain `Cresnex IntentLock`,
version 2, chain 31337. Both future arms must use the same packet and equivalent
declared blockchain pre-state. The binding utility signs with the existing local
test role, recovers the signer and can independently regenerate/verify all bound
inputs. It constructs no RPC client and submits nothing.

Primary caches begin empty. Every trial—including warmups—has an independent
verified snapshot/restore cycle. Pairing checks include packet/semantic hashes,
starting-state hash and semantic post-state hash. Native gas fees and block
metadata are retained even where excluded from cross-arm semantic equality.
The defined future fixture deploys the account and eight tokens, mints eight
balances and registers the agent (owner nonce 18); agent nonce 0, threshold 3,
unpaused/registered/unquarantined, no used intent nonces. Account native balance
is 0 and owner/agent native balances are set to 10^22 wei in excluded setup.
Live implementation must verify this recipe, not assume a synthetic snapshot is
evidence about a real chain.

Authorization errors, financial postconditions, target call/event ordering,
rollback with observed writes and postcondition provenance, retained event/record
agreement, strike transitions, quarantine denial and owner/non-owner recovery
remain hard gates. Missing or inconsistent evidence stops a run; receipts already
obtained and reset failures remain in the attempt journal. Unknown cases are not
removed to improve percentages. The unchanged original tests remain intact.

The offline coordinator uses explicit adapters so orchestration and validation
can be tested without executing contracts. The shipped CLI accepts only generated
inputs and synthetic adapters, and a separate saved-V2 compatibility reader. A
real candidate, chain adapter, complete security-cohort builder/readbacks,
deployment/code-hash verification, independent metric certificates and measurement
approval remain prerequisites. Offline passing fixtures are not SCOPE security,
gas or latency results.
