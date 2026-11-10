# Phase 3 offline harness

Active specification: [methodology amendment](methodology-amendment-v1.1.md)
and [configuration](offline-config.json), read with the historical experimental
protocol, workload matrix and validation checklist. The amendment resolves
conflicting definitions without editing the historical draft.

This implementation prepares inputs and validates orchestration with synthetic
fixtures. It has no live collection command, RPC transport or SCOPE algorithm.
All statistical outputs are explicitly synthetic and cannot accept a scientific
endpoint. No new research benchmark results were collected.

## Reproduce offline checks

Run from the repository root on `research/scope`. Activate the already installed
pinned tools; do not install or upgrade dependencies. Output paths must be new,
their parent must exist, and frozen `paper-artifacts` output is refused.

```bash
. ../toolchain/env.sh
python3 -B -m unittest discover -s scripts/paper -p 'test*scope*.py' -v
node --experimental-strip-types web/scripts/scope-phase3.test.mjs
node --experimental-strip-types web/scripts/scope-phase2.test.mjs

node --experimental-strip-types web/scripts/scope-phase3-bind.mjs \
  --fixture --output /tmp/scope3-public-fixture.json
python3 -B scripts/paper/scope3_cli.py prepare \
  --fixture /tmp/scope3-public-fixture.json --output /tmp/scope3-inputs
node --experimental-strip-types web/scripts/scope-phase3-bind.mjs \
  --manifest /tmp/scope3-inputs/workloads.json \
  --output /tmp/scope3-signed-inputs.json
python3 -B scripts/paper/scope3_cli.py validate-offline \
  --manifest /tmp/scope3-inputs/workloads.json \
  --bindings /tmp/scope3-signed-inputs.json \
  --output /tmp/scope3-offline-validation
```

The binding utility uses only the existing public local-test role and predicted
deployment addresses. It independently recovers signatures and regenerates all
bindings during validation. These are unexecuted inputs, never production keys
or deployed-address assertions. Preparation verifies the branch, pinned tool
versions/submodule commits/package lock/compiler artifact, original corpus and
unchanged production Solidity sources before writing an environment manifest.

## Implemented files

| File | Responsibility |
| --- | --- |
| `scripts/paper/scope3_common.py` | Strict input loading, cross-language canonical hashes, output safety, explicit-set Jaccard |
| `scripts/paper/scope3_workloads.py` | Deterministic 18-cell matrix, 200 distinct contexts/cell, 2,700 independent warmup definitions, security cohort declarations |
| `web/scripts/scope-phase3-bind.mjs` | Existing SDK/ABI binding, test signatures and independent verification; no provider |
| `scripts/paper/scope3_harness.py` | Paired ordering, isolated snapshot/reset/readbacks, receipt/EL/security collector contracts, synthetic adapter |
| `scripts/paper/scope3_analysis.py` | Paired ratio-of-sums, exact rational cluster-bootstrap bound, overlap columns, saved-V2 compatibility |
| `scripts/paper/scope3_cli.py` | Offline-only coordinator and environment/provenance manifests |
| `scripts/paper/test_scope3.py`, `web/scripts/scope-phase3.test.mjs` | Synthetic, integrity, statistical, security-gate and ABI/signature regression tests |

Existing Phase 2 predicate extraction, SDK hashing/signing, strict decoder,
latency summaries and saved smoke artifacts are reused. Original contract tests
and benchmark infrastructure remain unchanged. New profile execution is rejected
by the synthetic adapter: it does not fabricate opcode traces. Diagnostic fields
for partial policy gas, external entries, helper entries and source comparisons
remain separately named; synthetic fixture rows leave them N/A.

## Acceptance and readiness

- Primary endpoint: paired **total receipt transaction gas** ratio-of-sums.
  Both point reduction and predefined one-sided nominal 95% lower bound must be
  at least 10%, with every security gate satisfied. Bootstrap resamples whole
  paired ten-context blocks, not individual arms. This is not an assurance of
  finite-sample coverage or power.
- The 200 primary contexts vary amount and recipient within one ERC-20 template.
  They are not 200 independent structural workloads. Timing repetitions and
  warmups do not increase distinct-context N.
- Base-paper inter-policy PO and within-policy group PO have separate columns.
  Low/medium/high names refer only to the latter. Full PEC and whole-program
  logical-predicate NE remain N/A pending independent certification.
- Equivalent pre-state, identical signed inputs, protected post-state, target
  event ordering, nonces, fee bookkeeping and reset readbacks are hard checks.
  Rejection flags alone never establish containment. Rollback requires observed
  writes followed by the identified postcondition revert plus restored state;
  violation event/stored record agreement and quarantine/recovery are separate
  gate tests. Synthetic evidence checks validate collector logic only.

Readiness is **offline validation only**. Before any measured comparison:

1. Approve and implement a SCOPE candidate separately; pin its commit, bytecode,
   unchanged transaction semantics and exact environment/deployment recipe.
2. Implement and independently verify the real chain transport, state/code-hash
   readbacks, reset/nonces, monotonic EL timer and trace attribution adapters.
   No such transport is shipped here.
3. Implement executable builders/readbacks for all original 1,000 security
   definitions, additional 60 rollback cases and 40 nine-step quarantine/recovery
   sequences per arm. These are declared plans, not completed live cohorts.
4. Independently certify complete PEC/NE before publishing those metrics;
   otherwise retain N/A. Preserve transaction/partial gas and invocation units.
5. Review the protocol and obtain separate measurement approval. No command in
   this document authorizes live collection, pushing, merging or publication.

Validation evidence is in `../scope-phase3-offline-validation/`. Synthetic raw
rows are preserved there as deterministic gzip. Large regenerable signed inputs
remain under the recorded temporary paths; hashes and compact reports are
recorded separately. Temporary inputs are not durable archives.
