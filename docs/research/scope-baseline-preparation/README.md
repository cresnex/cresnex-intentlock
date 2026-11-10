# Paired A/B/C/D coordinator and security-cohort preparation

Implemented and validated on `research/scope`. **No new Anvil process, network
transaction or research measurement was executed.** The coordinator accepts only
explicit synthetic adapters. The existing V2/SCOPE research collector, its
configuration and primary endpoint remain unchanged and disabled.

This is a separate secondary baseline-preparation protocol. It does not replace
the primary V2/SCOPE high-overlap experiment, certify security equivalence, or
provide evidence for a 10% reduction claim.

## Implementation

| File | Responsibility |
| --- | --- |
| `web/scripts/scope-phase3-baseline-plan.mjs` | Deterministic contexts/pair ordering, baseline fixture recipes, existing ABI builders, offline test signatures and independent binding checks |
| `scripts/paper/scope3_baselines.py` | Strict plan validation, paired and cohort orchestration, protected-state invariants, isolation, failure journals and denominator checks |
| `scripts/paper/scope3_baseline_fixtures.py` | Hand-authored synthetic state/receipt fixtures and fault injection; not an EVM or estimator |
| `scripts/paper/prepare_scope_baselines.py` | Offline-only validation/report command; no live collection action |
| `web/scripts/scope-phase3-baseline-plan.test.mjs` | Planner, signature/ABI, replay, ordering, N/A and integrity tests |
| `scripts/paper/test_scope3_baselines.py` | State/security, reset, provenance, incomplete-record and paired-equivalence tests |

Existing Phase 2 `buildSimplePilotTransaction`, pilot definitions/amendments and
local test roles are reused. D uses the verified V2 deterministic fixture and
immutable-aware runtime-hash generator. A/B/C derive expected runtime hashes from
their original compiler artifacts and immutable owner. The coordinator reuses
Phase 3 canonical integrity/output helpers and receipt validation. Saved actual
V2 integration evidence is checked read-only through the existing coordinator
reader; it is never mixed with synthetic A/B/C records.

`config.json`, `security-cohorts.json` and `outcome-rules.json` are explicit new
definitions. They do not change frozen pilot or corpus data. New context amounts,
caps, nonces, validity windows and Transfer minimum-output scenarios are declared
additive inputs, not silently relabelled historical pilot observations. The
Transfer postcondition cohort is not the old PILOT-05 Swap workload.

## Equivalence boundaries and N/A

Comparable pairs share exact inner transfer bytes, token/recipient/amount, value,
intent nonce, time and a declared financial starting-state projection. Baselines
run in separate disposable fixture recipes with the same predicted account/token
addresses. Outer ABI, signature scheme/authorization scope, code, storage layout,
contract CREATE nonce, full state roots and security capability differ. **Full
transaction and security-policy equivalence are explicitly false.**

The projection compares owner/agent/account identities, all declared token
balances and allowances, native starting balances, intent/outer nonces, chain,
block number and timestamp. Each arm must independently match its own expected
code hashes and complete protected footprint. Raw state/block hashes remain in
the record and must match exactly on that arm's reset; they are not asserted
equal across different contract implementations. Agent fee differences are
excluded from post-effect comparison only after independently checking each
actual/synthetic fee debit in its original record.

The D fixture deploys a validator internally and registers its agent in the
eighteenth owner transaction. A/B/C lack that registration. Their proposed
eighteenth transaction is an excluded zero-value owner-to-owner nonce-padding
transaction, preserving owner nonce 18, agent nonce 0 and setup block 18 at
1700000018. This is an unexecuted A/B/C setup recipe, not live certification.
Different contract CREATE nonces/code/state roots remain structural differences.

The default plan contains four contexts per cohort:

| Cohort | Supported baseline slots | Conditional pair slots | Important distinction |
| --- | --- | ---: | --- |
| Legitimate transfer | A/B/C/D | 24 | Same target effects; differing outer authorization |
| Wrong-owner signature | A/B/C/D | 24 | Baseline-specific error; nonce and protected state preserved |
| Spend precondition | B/C/D | 4, B/C only | B/C revert with nonce unused; D retains code-1 evidence and consumes nonce |
| Minimum-output rollback | D | 0 | A/B/C cannot represent this output requirement: N/A |
| Exact signed replay | A/B/C/D | 24 | Success prerequisite, then same calldata/signature rejected |
| Evidence persistence | D | 0 | Two distinct violations retain both stored records |
| Quarantine | D | 0 | Three postcondition violations, then deny a fresh authorized attempt |
| Ordinary target failure | A/B/C/D | 12, within A/B/C | D consumes nonce with ExecutionFailed; A/B/C revert; never an attack rejection |

Totals: **32 contexts, 128 arm slots (88 prepared, 40 N/A), and 192 pair slots
(88 conditionally comparable, 104 N/A)**. Full reasons are in `cohort-matrix.csv`,
`pair-matrix.csv` and `plan.json`. Some baselines can mechanically execute a
transfer while lacking the required security condition. Such cases are N/A in
this stricter security comparison; original pilot applicability is preserved.

N/A is fixed before execution. A missing or failed eligible observation remains
failed/incomplete; it cannot be reclassified N/A to shrink a denominator. Each
cohort/pair retains its identity, plan/context/input/fixture hashes and reason.

## Security invariants and orchestration

`outcome-rules.json` defines the exact expected classification, outer status,
intent nonce effect, token effect, error and violation code for every supported
step. The coordinator checks complete state transitions rather than trusting
events or a `verified` flag. In particular:

- Authorization rejection preserves intent nonce, balances, allowances, evidence
  and containment. Sender nonce/fee still change for a mined reverted call.
- B/C spend rejection preserves the intent nonce; D authenticated rejection
  consumes it, increments exactly one strike and retains matching event/storage
  evidence without unsafe effects.
- D postcondition rollback additionally requires bound trace-fixture writes
  before the isolated revert and restored protected state. This validates
  collector logic on synthetic fixtures, not a new live rollback experiment.
- Replay retains exactly the initial signed packet, observes its successful
  prerequisite and preserves the already-consumed intent nonce on rejection.
- Evidence records survive subsequent violations without modification. The
  quarantine sequence reaches strike 3, retains all three records and denies
  a fresh nonce without adding a strike or consuming that intent nonce.
- Ordinary target failure remains a separate reliability outcome. It is not
  classified as authenticated policy rejection merely because execution fails.

There is one independent setup/snapshot/reset per arm/cohort execution. Replay,
evidence and quarantine steps intentionally retain state within their sequence.
Pair AB/BA order is deterministically balanced 2/2 per cohort/pair and all case,
pair and nonce ordering is seeded and reproducible. Each paired arm starts from
the verified financial projection; full raw state must return exactly to its
own snapshot before continuing. A reset failure stops the run. No automatic
retry or replacement result is implemented.

Journals persist pending raw observations and pre/post readbacks before outcome
classification. Failures and reset failures remain explicit, including partial
receipts and arm/pair aborts. Final ledgers revalidate protected transitions,
sequential continuity, both arms, expected step counts, resets and provenance.
Missing/duplicate rows and post-hoc exclusions fail or remain incomplete.

## Validation evidence and measurement limits

The final offline pipeline is in `validation-sealed/`:

- All 120 prepared supported step bindings passed ABI, authorization-digest and
  signer-recovery checks. These are test owner-authorizations, not signed/broadcast
  outer EOA transactions. SHA-256 packet hashes provide record integrity; the
  contracts' authorization commitments use their existing Ethereum hashes.
- 88 conditional pairs validated using synthetic adapters; all 104 N/A slots
  retained. Zero missing/failed slots in the successful fixture ledger.
- 88 supported arm/cohort sequences validated, 40 unsupported arm slots retained;
  120 synthetic steps. Pair validation separately exercises 224 synthetic steps.
  These are software-test counts, not policy NE or measured research executions.
- `saved-v2-compatibility.json` independently rechecks the prior actual V2
  success record and requires its runtime hashes to match the prepared D pins.
  Its integration origin is retained and it is not used as paired A/B/C data.

Synthetic gas, receipts, transaction/block hashes and opcode snippets are
hand-authored fixtures, not estimates or observations from deployed A/B/C.
They must never be pooled with saved real V2 measurements. Full PEC and
whole-program NE stay N/A; no policy gas, latency, PO or population ARR/LCR/RC
result is inferred from this task. No SCOPE reduction estimate is calculated.

Tests: **12 planner/signature tests and 86 Python tests pass**, including 21 new
coordinator tests. Existing V2 adapter tests (35), Phase 2 tests (23), binding
tests (5), SDK tests (6), and all 391 contract correctness tests pass. Formatting,
compilation, frontend lint/typecheck/build pass. Existing Node module-type and
optional Foundry cache/lint warnings remain; dependencies were not upgraded.

All 389 pre-existing protected source/research-evidence files and all 333 original
tracked files remain unchanged. Only new preparation code/definitions/evidence
were added. V3/CRE and historical branches were not modified. No push or merge.

## Reproduce offline validation

From `[LOCAL_PATH]`, with the existing dependencies:

```bash
. ../toolchain/env.sh
node --experimental-strip-types web/scripts/scope-phase3-baseline-plan.test.mjs
python3 -B -m unittest discover -s scripts/paper -p 'test_scope3_baselines.py' -v
python3 -B scripts/paper/prepare_scope_baselines.py --validate-offline \
  --plan docs/research/scope-baseline-preparation/plan.json \
  --output /tmp/scope-abcd-new-offline-validation
```

Output directories must be new and cannot resolve into frozen artifacts. The
preparation CLI has no collection, host, live-backend or benchmark option.
The original V2/SCOPE live guard/configuration stays closed. The generated plan,
cohort rules, all new source files and final validation evidence are sealed by
`manifest.json`.

## Readiness for the first controlled paired experiment

**Ready for review of offline orchestration; not approved or ready for live
paired research collection.** Before a controlled paired experiment:

1. Implement/review A/B/C live adapter conformance and the V2-to-pair record
   bridge using the owned loopback-only transport. Validate actual A/B/C runtime
   hashes, immutable owners, baseline-specific authorization/error decoding,
   the nonce-padding recipe and all state/readback/reset checks in narrowly
   approved correctness tests. Only D currently has verified real Anvil evidence.
2. Freeze the declared equivalence projection and exclusions. Record/pin actual
   base fee, gas-price policy, gas limit, block environment and transaction
   ordering, not merely chain ID and balances. Full ABI/auth/security equivalence
   must remain false for these architectural baseline comparisons.
3. Approve a fixed pair-ID/context allowlist, enrolled denominator, immutable
   outputs and stop-on-error rules before enabling a dedicated controlled
   collector. Do not remove this offline coordinator's synthetic-only guard or
   relabel synthetic records to bypass it. A reasonable first diagnostic proposal
   is the two legitimate contexts `legitimate/c0/AD` and `legitimate/c1/AD`, four
   enrolled outer calls with isolated resets, after A's live conformance passes.
   Their balanced order must be frozen from the generated plan. This proposal is
   not authorization to execute them or a SCOPE primary-endpoint experiment.
4. Confirm broader security requirements separately: this task covers standard
   mock ERC-20 Transfer, not the full corpus, original Swap rollback workload,
   nonstandard assets, arbitrary hidden state or owner/non-owner recovery gates.
   Further cohorts and real execution evidence remain prerequisites for broad
   security certification.
5. Keep full PEC/whole-program NE N/A until independently compiler-certified.
   Require a separately approved untraced timing protocol before EL collection.
   For the primary V2/SCOPE experiment, separately approve implementation and pin
   a candidate; the 200-context/high-overlap protocol and its statistical gate
   remain unexecuted and do not accept these secondary A/B/C/D diagnostics.

Stopped after validation; separate approval is required for measurement execution.
