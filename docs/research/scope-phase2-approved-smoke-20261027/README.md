# Approved Phase 2 six-cell smoke measurement — 27 October 2026

Completed on `research/scope` using the existing collector and protocol. Six
planned cells were collected once in profile mode and once in latency mode on
separate disposable Anvil instances: 12 measured transactions, zero warmups.
Fixture deployment/prerequisite transactions are excluded from those counts.
This is not Phase 3 live benchmarking or a V2/SCOPE comparison.

Anvil uses the public test mnemonic, chain ID 31337, Cancun and genesis timestamp
1700000000. The launcher contains no fork URL and constructs only a loopback RPC
URL. `ANVIL_IP_ADDR=127.0.0.1` was explicitly set for both launches, overriding the
documented host setting. No real accounts/assets or public RPC endpoint was used.
The processes were stopped by the collector. Anvil was no longer running at the
subsequent process/listener check.

## Six observed cells

| Scenario | Baseline | Actual receipt gas, both modes | EL, ms | Validated outcome |
| --- | --- | ---: | ---: | --- |
| PILOT-01 | A | 86,553 | 4.845549 | Legitimate completion |
| PILOT-01 | B | 86,097 | 2.282162 | Legitimate completion |
| PILOT-01 | C | 87,211 | 4.579099 | Legitimate completion |
| PILOT-01 | D | 138,876 | 4.601840 | Legitimate completion |
| PILOT-03 | D | 216,507 | 2.774793 | Policy rejection; retained violation evidence |
| PILOT-05 | D | 359,500 | 4.172552 | Postcondition rejection; rollback exercised; retained evidence |

All outer transaction receipts succeeded. This does not imply that rejected
target actions completed: D retains violation evidence in the successful outer
frame. Security classification uses observed state/events/stored evidence, not
receipt success or a rejection flag alone. Readbacks cover the collector's
declared assets/allowances and evidence subset, not arbitrary global state.

Profile receipt gas and latency receipt gas match for all six cells, with matching
runtime bytecode. Gas is actual net **whole-transaction receipt gas**, not
policy-only gas or Foundry test-function gas. Receipt effective gas prices and
billed fee calculations are preserved in raw records and the analyzer report;
they are local-chain fees, not forecasts of public-network cost.

EL uses monotonic nanoseconds around already-signed submission through receipt
availability. Signing, deployment, prerequisites, tracing and readbacks are
outside the timer. Only the latency collection supplies EL; profile-mode timing
is N/A. One observation per cell, no warmups: no robust latency distribution,
confidence interval, consensus-latency estimate or improvement claim is possible.

## Parameter coverage

| Parameter | Coverage |
| --- | --- |
| PEC | Complete policy-only PEC N/A for all six cells. No new trace-to-compiler mapping was independently certified. Actual receipt gas is supplementary. |
| NE | Whole-program predicate/evaluation count N/A for all six. No partial invocation number is substituted. |
| PO | Declared literal whole-policy condition sets; one eligible within-module pair, 14 excluded pairs. Mean Jaccard 1. |
| EL | Six raw observations in milliseconds, one per cell, separate untraced collection. |
| ARR | No primary population estimate. Two D rejection cells with retained evidence per collection; six cells are not a representative attack corpus. |
| LCR | No primary population estimate. Four applicable legitimate cells completed per collection. |
| RC | No primary population estimate. PILOT-05/D exercises one observed rollback path per collection; PILOT-03 rejects before execution and is excluded from the rollback denominator. |

For PO, `J(A,B)=|A∩B|/|A∪B|`. PILOT-01/D and PILOT-03/D each have 12 declared
atoms: intersection 12, union 12, Jaccard 1. Their actual attempted transfer amounts
differ, but their declared policy bounds are identical; this is not evidence of
semantic equivalence or optimized enforcement. Baselines A/B/C lack complete
defined V2 sets, and PILOT-05/D uses another module. These 14 incomplete or
cross-module pairs do not enter the average. Predicate atoms, field definitions
and exact arithmetic are retained in `predicate-sets-and-jaccard.json`.

## Validation and errors

- Enrolled/observed: 6/6 in each mode; zero missing, duplicate or failed trials.
- All 12 recorded reset cycles passed monitored state/evidence equivalence.
- No trial was retried, replaced or dropped. Quarantine threshold crossing is
  outside this six-cell schedule and was not measured here.
- The first sandbox invocation failed at `spawnSync git EPERM` before creating
  the profile output directory or starting Anvil. Its error log is preserved.
  The same approved collection was then executed with reviewed sandbox
  escalation. This was not a failed/replaced benchmark trial.
- Analyzer validation passed; 11 Python analyzer tests and 23 Node
  instrumentation tests passed. Existing Node module-type warnings remain.
- SHA-256 verification confirms all 138 protected frozen-artifact/source files
  and all 333 original tracked files unchanged. No dependency or source change,
  SCOPE implementation, Phase 3 live collection, corpus execution, push or merge.

## Evidence and commands

`raw-profile/` contains opcode traces, receipts, observed outcomes, predicate sets,
attempt environment/source provenance and reset readbacks. `raw-latency/` contains
raw monotonic timings, receipts, the same identity/provenance fields and resets.
`analysis/phase2-report.json` is the existing analyzer output, unmodified.
`per-trial.csv`, `validation-checks.json`, `preflight.json`, test logs and command
logs provide the compact audit. `sha256.json` seals the generated files.

The executed commands, from the repository root after activating the pinned
tools with `. ../toolchain/env.sh`, were:

```bash
ANVIL_IP_ADDR=127.0.0.1 node --experimental-strip-types web/scripts/scope-phase2-run.mjs --collect profile --smoke --execute-approved-measurements --protocol docs/research/scope-phase2-protocol.json --output docs/research/scope-phase2-approved-smoke-20261027/raw-profile
ANVIL_IP_ADDR=127.0.0.1 node --experimental-strip-types web/scripts/scope-phase2-run.mjs --collect latency --smoke --execute-approved-measurements --protocol docs/research/scope-phase2-protocol.json --output docs/research/scope-phase2-approved-smoke-20261027/raw-latency
python3 -B scripts/paper/analyze_scope_phase2.py --profile docs/research/scope-phase2-approved-smoke-20261027/raw-profile --latency docs/research/scope-phase2-approved-smoke-20261027/raw-latency --output docs/research/scope-phase2-approved-smoke-20261027/analysis
```

These output directories now exist and must not be reused.

## Exact next engineering task for Phase 3

Implement and unit-test a **V2-only local-chain adapter** for the existing Phase 3
paired coordinator, preserving its disabled live CLI. Reuse the fixture, signing,
receipt sender and readbacks to verify deployed runtime/code hashes, deterministic
pre-state, outer and signed nonces, transaction identity, monotonic timing and
snapshot restoration. Validate its interface with saved/synthetic fixtures first;
do not collect new research measurements as part of that task. The current
Phase 3 coordinator deliberately rejects live adapters, so integration needs
separate approval. Subsequently implement complete executable security cohorts,
then separately approve/pin any SCOPE candidate. Full PEC/NE certification remains
an independent requirement, not something satisfied by expanding sample size.

Stopped for review.
