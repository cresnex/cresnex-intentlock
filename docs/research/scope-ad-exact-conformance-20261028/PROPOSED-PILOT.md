# Proposed four-call research measurement protocol — NOT APPROVED / NOT READY

This is a secondary common-action A/D engineering pilot. It does not implement SCOPE, test the paper's 10% primary endpoint, certify full PEC/whole-program NE, establish security equivalence or estimate population attack/rollback rates.

## Prerequisites

First correct and regression-test the fixed-fee signing discrepancy described in `REPORT.md`, produce a new source/environment-frozen request and obtain scoped approval for exact-input conformance. All four selected action conformance records must then pass independent receipt, economic-state, authorization and reset validation. This task's failed conformance result is ineligible. Research execution subsequently requires a **separate pilot approval** bound to the revised request hash and the exact ordered four IDs. The current conformance approval must not be repurposed as pilot approval.

## Selected inputs and ordering

| Order | Trial ID | Mock-token transfer amount |
|---|---|---:|
| 1 | `legitimate/c0/AD/A` | 1,000,000 units |
| 2 | `legitimate/c0/AD/D` | 1,000,000 units |
| 3 | `legitimate/c1/AD/D` | 1,001,000 units |
| 4 | `legitimate/c1/AD/A` | 1,001,000 units |

No additional scenarios, baseline combinations, replacements, repeats or warmups. Recipient is `0x3c44cdddb6a900fa2b585dd299e03d12fa4293bc`; token is `0xe7f1725e7734ce288f8367e1bb143e90bb3f0512`. Use the already declared context-specific nonce, timestamp, owner/agent, policy and exact calldata bytes from the reviewed frozen request. Cross-baseline outer ABI/signature scopes intentionally differ; only matching inner action and declared initial financial state are compared.

Each arm uses a fresh PID-owned disposable loopback Anvil chain: chain 31337, Cancun, no fork, public disposable test mnemonic, mock tokens, deterministic 18-transaction setup, native balance normalization and reviewed runtime hashes. No real assets or public endpoint. Four chains entail 72 excluded setup transactions plus exactly four selected action transactions. Initial state is block 18/time 1700000018, owner outer nonce 18, agent nonce 0, all selected intent nonces unused, initial account token balances 10^12 units and all monitored allowances zero. Prepare both actors of each pair, check equal action inputs and applicable authorization, then verify common financial starting projections before sending either action.

## Collection and acceptance

For each selected action: validate pinned runtime/deployment identities and protected pre-state; take a single-use isolation snapshot; sign the exact frozen transaction, including a correctly bound 2 gwei fee and 8,000,000 gas limit; record raw submission/receipt and monotonic submit-to-receipt timing; independently inspect token balance deltas, unchanged allowances/configuration, selected nonce consumption, outer nonce increment and actual fee debit; verify expected legitimate classification with applicable authorization and D containment/evidence unchanged; revert the snapshot and compare the restored protected state. Stop on any inconsistency. Close every chain and retain PID/listener/lifecycle/RPC provenance.

Use the same action receipt for actual total receipt gas and local timing, clearly labeled a small engineering pilot. No trace RPC, signing, deployment, snapshots, readbacks or file writes inside the timing interval. Preserve 4000 ms polling and current server `--steps-tracing` configuration; server tracing overhead and OS scheduling remain limitations. Freeze all version/compiler/settings/code/deployment/input details before execution. Individual fee debits must pass before excluding their differences from paired economic-effect comparison.

Retain all four enrollment slots and original observations. Missing data, failure, reset failure or non-equivalence is excluded with a reason, never replaced by a successful rerun. Complete policy-only PEC, whole-program predicate NE and unobserved security rates remain N/A. Summaries may list the four actual values and descriptive paired differences only; no improvement, confidence-bound or publication claim follows from two contexts. These two controlled amounts do not satisfy the larger distinct-workload design or security-cohort validation required for a V2/SCOPE study.

## Future command template

No runnable new request or pilot approval exists. After the prerequisites and **separate human approval**, the command shape is:

```bash
. ../toolchain/env.sh
python3 -B scripts/paper/comparative_bridge.py execute-pilot \
  --request "$REVIEWED_NEW_REQUEST_JSON" \
  --approval "$SEPARATELY_APPROVED_PILOT_JSON" \
  --conformance "$PASSING_EXACT_INPUT_CONFORMANCE_RESULT_JSON" \
  --output docs/research/scope-ad-exact-conformance-20261028/future-pilot-001
```

Use a fresh diagnostic/measurement output path and explicit files bound to the new reviewed request; unresolved variables must not be filled with the current failed result or conformance-only approval. The old `freeze-002` command remains blocked by its known fee inconsistency. General Phase 3 collection flags stay false, and this pilot must not activate the full collector or corpus.
