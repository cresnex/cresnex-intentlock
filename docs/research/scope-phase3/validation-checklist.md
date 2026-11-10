# Phase 3 validation checklist

**Preparation only.** Checked design items below do not mean that measurements
or a future SCOPE implementation have passed. Execution gates remain open.

## Design prepared for review

- [x] Seven primary parameters are PEC, NE, PO, EL, ARR, LCR and RC, with formulas,
  units, applicability, unresolved handling and explicit measurement boundaries.
- [x] Complete PEC/whole-program NE remain N/A until independently certified.
  External entries, retained helpers, comparisons, loops and partial gas are
  separately named; no diagnostic is substituted for a complete parameter.
- [x] Proposed Phase 3 PO uses asset-group sets within a signed policy. The
  changed granularity is explicit; Phase 2 historical PO is not pooled or edited.
- [x] Low/medium/high constructions, k=2/4/8, module/call limits, primary cell,
  seed derivation, ordering and future sample counts are specified.
- [x] The 10% claim is explicitly limited to `transfer-high-k8`; no blanket
  benign-traffic, PEC-only, NE or publication claim is authorized.
- [x] Warmups, resets, mode separation, environment/polling, cluster units,
  bootstrap and no-post-selection rules are specified.
- [x] Security, evidence, exercised rollback, threshold/recovery and preserved-test
  gates are defined. Test pass counts are not scenario counts.
- [x] Draft workload JSON/count consistency and preservation hashes checked;
  evidence is in preparation-validation.json and protocol-manifest.json.

## Blocking review/freeze gates before any future execution

- [ ] User approves the protocol and prospective predicate-group PO unit.
- [ ] User separately approves SCOPE implementation work; candidate code exists,
  is reviewed, and has a frozen commit/build/runtime/interface hash.
- [ ] V2 sources remain byte-identical to the accepted baseline; unchanged
  threshold/rollback/evidence/authorization behavior is demonstrably preserved.
- [ ] Shared adapters select implementation only; canonical signed packets,
  workloads and expected effects stay identical. Unsupported cases are unresolved,
  not dropped. No target operations are optimized away.
- [ ] Proposed generator implements Appendix A exactly; its code, full manifest,
  constraints, expected roles/labels and actual PO values are independently checked.
- [ ] Separate approved feasibility pilot proves generated policies are valid
  under unchanged V2, within eight assets/16 calls, and both arms complete benign
  cases correctly. Pilot seeds/results are excluded from confirmation.
- [ ] All 18 cells and 200 paired cases per cell are frozen before seeing results;
  the 20 fixture blocks remain the statistical clusters.
- [ ] The unchanged 1,000-definition security corpus has a frozen adapter/eligibility
  manifest: 200 legitimate, 776 ARR attacks and 24 target-revert controls per arm.
- [ ] The extra 60 exercised-rollback cases and 40 nine-step quarantine sequences
  per arm have explicit prerequisites, ordered step roles and evidence expectations.
- [ ] Toolchain, gitlinks/lockfiles, code/settings, host, transport, clock and
  polling settings match the approved manifest; no dependency upgrades occur.
- [ ] Full PEC and logical NE/predicate maps have independent certificates before
  those metrics receive values. If not certified, values remain N/A even if the
  separately approved receipt-gas study proceeds.
- [ ] User explicitly approves the measurement scope and new output directories.

## Per-attempt integrity and isolation

- [ ] Immutable attempt ledger written before any measured transaction; all
  failures/partials retained; no same-ID retry or overwrite.
- [ ] Trace-free main gas, trace-free EL and trace-enabled profiling use distinct
  processes/output namespaces. Actual source/build/protocol/raw hashes recorded.
- [ ] AB/BA order, warmup labels, case/repetition identity and selected subsets
  match the manifest; no rerun is promoted into a more favorable observation.
- [ ] Reset RPC and exact within-arm state/block/nonce/readback hashes pass before
  each independent trial. Cross-arm semantic pre-state is equivalent.
- [ ] Stateful quarantine sequences reset only after the entire sequence.
- [ ] Every observed transaction matches its receipt/calldata/signed commitments,
  actual timestamp, implementation and expected semantic context.
- [ ] Event/stored evidence is read and persisted before resetting. Isolation
  clearing a prior record is distinguished from failure to retain it on-chain.
- [ ] All unknown, infrastructure and resource failures are visible and block
  confirmatory acceptance, rather than shrinking the denominator.

## Gas, counts, predicates and latency

- [ ] Exclusive opcode/frame category sums reconcile to gross gas; intrinsic,
  calldata and refund accounting reconcile to receipt gas; no nested CALL
  forwarding is double-counted.
- [ ] Unknown/potential-policy gas stays explicit. Test-function gas and estimates
  never populate receipt gas/PEC. Deployment/setup and fee allocation are separate.
- [ ] Complete stage/predicate counts have their own independent proof; physical
  helper entries, comparisons and loops remain separately reported.
- [ ] Extracted groups have exact typed literal atoms and submitted-input bindings;
  duplicates are retained as distinct array positions, not deduplicated groups.
- [ ] Low/medium/high PO matches 0/0.5/1 targets and the declared range; all pair
  intersections/unions/counts are retained. Unsupported/empty cases are N/A.
- [ ] EL timing boundary, polling metadata, host load and reset state match the
  protocol. Signing, tracing, readbacks and disk output are outside EL.
- [ ] Repetitions describe timing variability, not additional independent scenarios.

## Security acceptance — all required

- [ ] Original suites pass unchanged on V2 and equivalent assertions pass on the
  future candidate, including all named modules and threshold/recovery behavior.
- [ ] All 200 security-corpus legitimate cases and 3,600 performance contexts per
  arm complete with prescribed calls/effects, nonce and event/result semantics.
- [ ] All 776 enrolled attacks per arm have scenario-specific rejection proof and
  no prohibited surviving state; zero candidate-only unsafe acceptances.
- [ ] Every one of 60 dedicated rollback cases per arm shows attempted state
  mutation, intended postcondition failure and restored protected state. Pre-call
  rejection is not counted as exercised rollback.
- [ ] Every authenticated policy violation retains correct event/stored evidence,
  one strike and proper nonce/quarantine state; authentication and ordinary target
  failures retain their original different strike/nonce rules.
- [ ] Every quarantine sequence shows strikes 1/2/3 and false/false/true flags;
  subsequent otherwise-valid execution is denied without consuming its nonce,
  changing balances, adding strikes or erasing earlier evidence.
- [ ] Non-owner recovery is denied; original owner unquarantine/reset behavior
  allows the final valid transaction with the specified state.

## 10% endpoint and reporting

- [ ] All 200 primary pairs complete; no selection by gas or successful outcomes.
- [ ] Primary R is the ratio-of-sums reduction, not mean per-row percentages.
- [ ] R and its one-sided 95% lower bound are both at least 0.10 at full precision.
- [ ] Bootstrap resamples 20 paired fixture clusters, retaining ten contexts in
  each; draw indices/seed/quantile and code are reproducible.
- [ ] Every security gate passes with zero unresolved outcomes. Otherwise the
  gas target cannot be accepted even if observed savings exceed 10%.
- [ ] All 18 cells/tradeoffs, sample counts, raw rows, exceptions and uncertainties
  are reported. A failed or inconclusive endpoint is labelled not demonstrated.
- [ ] All seven parameter statuses and remaining N/A fields are explicit; no
  whole-transaction result is described as a complete policy-only PEC result.
- [ ] Original pilot, corpus, smoke and security sources still match their hashes.
  No push, merge or publication occurs without separate authorization.
