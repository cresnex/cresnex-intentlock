# Phase 1 read-only baseline analysis

Run from the repository on `research/scope`, with Python 3.10 or later:

```sh
python3 -B -m unittest discover -s scripts/paper -p 'test_analyze_scope_baseline.py' -v
python3 -B scripts/paper/analyze_scope_baseline.py --output /tmp/scope-new-report
```

Choose a new output path for each run. Existing directories and paths inside
`paper-artifacts` are refused. The script does not deploy, sign, submit, reset or
retry any transaction. It requires the migrated Git history and refuses to run
on another branch or with changes to frozen baseline inputs. New analysis code
and documentation are allowed. It reuses `generate_corpus.validate_existing`;
it does not regenerate or overwrite the frozen corpus.

Outputs are `baseline.md` (report, coverage matrix and prioritized research gaps),
`baseline.json` (counts, evidence-qualified per-baseline metrics, path summaries,
input and analyzer hashes, source/toolchain provenance), and `metric-coverage.json`.
The checked-in derived example is under `docs/research/scope-phase1`.

The seven primary parameters are **PEC, NE, PO, EL, ARR, LCR and RC**. PEC
policy-only gas/ETH, internal NE counts and PO are explicitly missing in this
pilot. Transaction counts and receipt transaction gas are available but are not
substitutes for policy evaluation instrumentation. No policy condition-set
protocol was preregistered, so the reporter does not invent a Jaccard calculation.

ARR requires evidence of scenario-specific rejection and unchanged observed
asset/allowance state, not just a rejection flag. B/C unknown guard classifications
remain unresolved, making their ARR percentages unavailable. LCR needs successful
receipt and final-state evidence, plus the V2 execution event where applicable.
RC includes only traced postcondition-failure trials; a rejection before execution
is not evidence that rollback was exercised. RC checks stored/event agreement,
rollback observations and limited asset/allowance state readback. Authentication
nonce consumption and persistent containment intentionally differ from asset
rollback. All rates describe this small pilot; no real-world or full-corpus
claim follows from them.

The reporter verifies persisted evidence consistency, not independent live-chain
truth. The historical pilot used local Anvil; gas/latency values and journal
flags cannot prove arbitrary unmeasured side effects were contained. Toolchain
lock and historical recorded verification are checked; current executables are
reported separately. Current Foundry/Node/npm tools are absent, so the existing
JS validator, contract formatting/build/tests, and frontend lint/typecheck/build
were not rerun. Existing source and correctness artifacts retain their original
historical status. No production security code or frozen artifact is changed.
