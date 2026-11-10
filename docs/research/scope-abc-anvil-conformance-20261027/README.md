# Actual A/B/C adapter conformance — 27 October 2026

**Result: PASS for all supported prepared cohorts.** Two independent conformance
passes produced byte-identical observation files and identical initial state per
baseline. Each pass used three fresh owned Anvil processes, all bound explicitly
to `127.0.0.1`, chain 31337/Cancun, the pinned genesis timestamp, public disposable
test accounts, mock tokens and no fork. Actual listener/PID and null-fork evidence
is retained in each baseline's RPC log. All six processes were stopped.

This is independent adapter correctness validation, **not comparative research
collection**. No paired gas estimate, reduction percentage, population security
rate or SCOPE result is calculated. Both comparative-collection configuration
guards and the synthetic-only paired coordinator execution guard remain closed.

## Exact implementations and capabilities

| Baseline | Original contract | Intended authorization/enforcement |
| --- | --- | --- |
| A | `contracts/src/baselines/SignatureOnlyAccount.sol` | Immutable owner signs chain/account/agent/nonce/expiry; generic target call. No target, calldata, recipient, spend or post-state commitment. |
| B | `contracts/src/baselines/SpendLimitGuardAccount.sol` | Immutable owner also signs token/maximum; checks requested ERC-20 amount against the maximum. Recipient and post-state are not committed/enforced. |
| C | `contracts/src/baselines/PathAndSpendGuardAccount.sol` | Immutable owner signs target/selector/maximum; checks 68-byte transfer-shaped calldata, selector and decoded amount. Recipient and post-state are not committed/enforced. |

None provides IntentLock's agent registry, retained violation records, strikes or
quarantine. The sender is bound by its signed authorization; it is not read from
a nonexistent registration mapping. Unsupported containment/evidence fields are
N/A (`null`), not manufactured zero-strike observations.

The original source files, runtime immutable values and compiler artifacts are
used unchanged. This suite validates the prepared standard mock ERC-20 Transfer
cohorts; it does not claim exhaustive testing of arbitrary calldata, malformed
selectors, recipient mutation, native calls or nonstandard-token behavior.

## What was verified against actual Anvil

- Chain/client/hardfork, absence of a fork, owned loopback endpoint and process.
- Exact runtime Keccak hashes of each account and all eight mock tokens, including
  the immutable owner and token-decimal bytes; deployment addresses; actual owner
  getter; and contract CREATE nonce 1.
- The shared deterministic setup: eighteen owner transactions, token balances,
  zero allowances, normalized test native balances, owner/agent outer nonces
  18/0, and block 18 at timestamp 1700000018. A/B/C's final setup transaction is
  the explicit excluded owner-to-owner nonce-padding transaction.
- Each prepared authorization digest agrees with the actual contract's
  `authorizationHash` result. Recovered signer is the immutable owner for normal
  calls and the deliberately wrong test signer for the authentication case.
- Actual mined sender/target/calldata/value/chain/outer nonce, receipt identity,
  gas/fee and block/timestamp; token balance and allowance readbacks for the full
  declared footprint; all prepared `c0` intent nonces; and raw account slots 0–15.
  Mapping entries are checked through their actual getters, not inferred from
  the mapping root slot. Contract-specific code/storage layouts are not assumed
  equivalent across baselines.
- Exact protected post-state, token event ordering where a transfer completes,
  no surviving effects/logs on rejection, and exact reset equality after every
  sequence. Replay intentionally preserves prerequisite state inside its group.

Actual receipts and state drive classification. No successful rejection label,
expected verdict or event boolean substitutes for the balance/allowance/storage
and nonce checks. Ordinary target failure is separate from authentication and
spend-precondition rejection.

## Actual conformance receipt gas

The table contains whole-transaction receipt gas diagnostics, not policy-only PEC
or comparative performance estimates. Both passes match exactly.

| Diagnostic | A | B | C |
| --- | ---: | ---: | ---: |
| Legitimate transfer | 86,721 | 86,253 | 87,391 |
| Wrong-owner signature rejection | 36,693 | 36,172 | 37,099 |
| Spend-precondition rejection | N/A | 36,179 | 37,366 |
| Replay's legitimate prerequisite | 86,709 | 86,253 | 87,379 |
| Exact signed-packet replay rejection | 32,421 | 31,887 | 32,698 |
| Ordinary target failure | 62,556 | 61,883 | 63,238 |

The legitimate and replay-prerequisite packets have different signed nonces and
authorization bytes; they are not identical-gas repetitions of the same packet.
Raw receipts include actual effective gas prices; `diagnostic-receipts.csv`
includes the resulting local billed fees. They are not public-network forecasts.

All supported cohorts pass:

- A: legitimate execution, wrong-owner signature, replay and ordinary target
  failure — four isolated groups, five transactions per pass.
- B/C: the same plus spend-precondition rejection — five groups and six
  transactions per baseline per pass.
- B returns `SpendExceeded`; C returns `PathRejected` for the declared overspend.
  Both leave the intent nonce unused and protected state unchanged.
- Replays return `InvalidAuthorization`, preserve the already-used intent nonce
  and do not repeat token effects. The mined outer sender nonce and fee still
  advance, as expected.
- Ordinary target failures are `ExecutionFailed` on A/C and the propagated
  `ERC20InsufficientBalance` on B. These revert, including the tentative intent
  nonce write; no target effects survive. They are not attack-rejection counts.
- Minimum-output rollback, evidence and quarantine are N/A on A/B/C. A's spend
  condition is also N/A in this comparison. No IntentLock features were invented.

Each pass has 17 observed transactions, 14 verified group resets and ten explicit
unsupported arm/cohort slots. Two passes total **34 diagnostic calls, 108 excluded
setup transactions, 28 verified resets and six stopped chains**. Only prepared
context index 0 was exercised. No full corpus or 192-slot pair schedule was run.

## Updated eligibility/exclusion matrix

`pair-eligibility.json` and `pair-eligibility.csv` overlay the accepted offline
plan without changing it. Its 192 slots still have **88 conditional action pairs
and 104 N/A exclusions**; no comparison is fully transaction/security equivalent.

The current evidence distinguishes:

| Same-input conformance status | Slots |
| --- | ---: |
| Unsupported or non-equivalent: N/A, reason retained | 104 |
| A/B/C common-action `c0` inputs actually checked | 13 |
| Other prepared A/B/C contexts not executed | 39 |
| D-inclusive inputs awaiting D from this exact prepared plan | 36 |

The thirteen checked slots are eligibility checks over independently collected
conformance records, not paired performance samples. All `performance_result`
fields remain N/A. The older D real-Anvil suite used different amounts, nonces
and recipient, so it is not silently reused as the missing half of a new pair.
The original plan's historical "offline A/B/C" readiness fields are preserved;
this new overlay records the subsequent actual conformance.

Explicit criteria for any candidate pair:

1. Identical inner target/value/selector/calldata, scenario parameters, nonce and
   intended action, with supported capabilities on both arms.
2. Compatible expected classification, outer status, intent-nonce consumption
   and protected target effects. Hence B/C overspend may be conditionally paired;
   B/D and C/D overspend are N/A because D consumes nonce/retains evidence while
   B/C revert. D target failure also differs from A/B/C nonce/receipt semantics.
3. The same declared financial starting projection: identities, token inventory,
   balances/allowances, native starting balances, nonce epoch, chain, block number
   and timestamp. Each arm independently verifies its own code/deployment and
   restores its complete monitored state. Full code, storage/CREATE nonce and
   block/state roots are explicitly not asserted equivalent.
4. Independently account for each fee debit before excluding it from comparison
   of protected post-effects. Retain the original state and fees in evidence.
5. Preserve differing outer ABI/signature/authorization scopes. Conditional
   architectural baseline diagnostics cannot stand in for the V2/SCOPE primary
   endpoint or an equal-security optimization claim.

## Implementation, tests and discrepancies

New implementation files:

- `web/scripts/scope-phase3-abc-adapter.mjs`
- `web/scripts/scope-phase3-abc-conformance.mjs`
- `web/scripts/scope-phase3-abc-adapter.test.mjs`
- `scripts/paper/scope3_abc_conformance.py`
- `scripts/paper/scope3_abc_report.py`
- `scripts/paper/test_scope3_abc_conformance.py`

The owned Anvil launcher, deterministic signing/setup driver and baseline ABI
builders are reused. The existing coordinator's transition validator was
extracted into a shared read-only helper in `scope3_baselines.py`. Its public
offline validator and execution factory retain their synthetic-only guard; a
separate reader checks actual conformance records while preserving their origin.
The prior coordinator source is archived with its original SHA-256.

Ten new Node tests and six new Python tests cover positive classifications,
wrong code/owner/chain/fork, unsafe endpoints, unregistered drivers, failed or
inconsistent resets, unsupported classification, tampered state/provenance,
missing/duplicate observations, false N/A exclusions and reproducibility.
All **92 Python tests**, the existing planner/binding/adapter/instrumentation
Node tests, six SDK tests and **391 contract tests** pass. Formatting/build and
frontend lint/typecheck/build pass. Existing module-type and optional Foundry
cache/lint warnings remain unchanged.

No contract/adapter behavioral discrepancy was found for the supported paths.
The final adapter added explicit endpoint/plan/receipt checks, storage-readback
completeness, setup and index guards. These added checks did not change the
observed outcomes or gas. Exact implementation source versions for both passes
are preserved in their `source-snapshot/` folders and match their source ledgers.

The initial automatic execution-permission review timed out before any process
started. The permitted single retry succeeded; no failed contract trial was
replaced. That tool-layer event is recorded separately. Raw evidence is separate
from frozen artifacts, and all prior data remain unchanged.

## Evidence and reproducibility

`attempt-001/` and `attempt-002/` contain per-baseline initial states/fixture
recipes, complete raw RPC logs, process/listener proof and receipts observed
before classification, plus validated observations, N/A and reset ledgers.
`reproducibility.json`, independent-reader reports, CSVs, environment metadata,
test logs and the source/evidence manifest provide the audit index. Private
credentials are not recorded; only the already-public disposable test mnemonic
and public signatures/transactions are used.

The final command, from the repository root after `. ../toolchain/env.sh`, was:

```bash
node --experimental-strip-types web/scripts/scope-phase3-abc-conformance.mjs \
  --approved-abc-conformance \
  --output docs/research/scope-abc-anvil-conformance-20261027/attempt-002
```

The output exists and must not be reused. The command has no pair, sample-count,
endpoint, fork or general research-collection option. Its fixed context-index-0
suite is distinct from the still-disabled comparative collector.

## Exact remaining blockers for a small controlled comparison

1. Implement/review an approval-scoped real-adapter/coordinator execution bridge
   and fixed pair/context allowlist. Current research orchestration still rejects
   live adapters; actual records are connected through read-only validators.
   Do not bypass that guard by relabelling real observations as synthetic.
2. Freeze the selected pair IDs, input versions, AB/BA order, enrolled sample
   denominator, resets, stop-on-error and fresh-output rules before collection.
   Contexts other than `c0` were not executed here and must not be advertised as
   observed evidence. Existing completed conformance is not itself measurement
   authorization.
3. Pin and record the full comparison environment, including block gas limit,
   base-fee/gas-price policy, transaction limits, relevant block context and any
   timing methodology. Conformance logs retain actual values; architectural
   setup costs can affect fee context and full EVM states are not identical.
4. For D-inclusive pairs, validate D's bindings and state/readback schema using
   the **same selected prepared inputs**. Earlier D conformance is valuable but
   does not supply unmeasured current-plan observations. ABC-only selections do
   not need to fabricate a D arm.
5. Keep full PEC and whole-program NE N/A until independently certified. A small
   receipt-gas diagnostic can retain those N/A fields; it cannot certify the
   primary policy metrics, broad ARR/LCR/RC or a SCOPE improvement. Broader threat
   coverage and a separately approved/pinned SCOPE candidate remain requirements
   for those broader claims, not evidence produced by this suite.
6. Obtain separate approval for the precise controlled measurement. No production
   contracts, frozen datasets, V3/CRE or historical branches were changed; no
   SCOPE optimization, full corpus execution, push or merge occurred.

Stopped after conformance validation for review.
