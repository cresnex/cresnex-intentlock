# Exact-input A/D live conformance — blocked before selected actions

The frozen bridge stopped at its gas-price integrity guard. **No selected A/D action transaction was sent; exact-input live conformance did not pass.** The comparative research pilot was not executed or authorized. All four enrolled slots remain excluded/unmeasured. Complete PEC and whole-program predicate NE remain N/A.

Work stayed on `research/scope`. The request hash is `1e4290c5932b49d4a4748eafdcc34099354b8724455d114f701385a58eb3d0a9`, from the unchanged `scope-comparative-bridge-20261028/freeze-002/request.json`. No implementation or frozen request was edited to bypass the guard.

## Attempts and discrepancy

1. `attempt-001`: sandbox denied binding `127.0.0.1` (`listen EPERM`) before any Anvil process or transaction. Result and raw failure journal retained.
2. `attempt-002`: retried only that infrastructure startup with authorized local-socket access in a fresh directory. Two disposable Anvil chains started for A/c0 and D/c0. Both completed 18 deterministic owner setup transactions. Before the first A action, the bridge raised `frozen gas price mismatch`, reverted its sole action-isolation snapshot, stopped both owned processes with exit code 0 and excluded all four trial slots. No selected transaction was retried or replaced.

The frozen request requires **2,000,000,000 wei** transaction gas price. The bridge runtime compares that value to `publicClient.getGasPrice()`, while the shared sender obtains its signing fee from that same dynamic RPC recommendation. Setup blocks change base fees: A's observed recommendation at the action gate was **1,094,659,043 wei**. Anvil's initial `nodeInfo.environment.gasPrice` of 2,000,000,000 is not a guarantee that later `eth_gasPrice` responses remain fixed. The mismatch is a real fee-preparation discrepancy that the fixed-price synthetic fixtures did not expose.

No fee was changed, no guard was relaxed and no updated request or pilot approval was generated. The legacy bridge origin string contains `PILOT_OBSERVATION`; the actual mode is `selected-input-conformance`. `diagnostic-purpose.json` explicitly classifies this run as non-research diagnostics.

## Observed coverage

| Selected trial | Live preparation | Selected action receipt/effects | Isolation reset |
|---|---|---|---|
| `legitimate/c0/AD/A` | Verified | Not sent: fee gate mismatch | Snapshot reverted; readback verified |
| `legitimate/c0/AD/D` | Verified | Not sent: preceding gate aborted pair | N/A: no action snapshot |
| `legitimate/c1/AD/D` | Not started | Not sent | N/A |
| `legitimate/c1/AD/A` | Not started | Not sent | N/A |

For the two prepared c0 actors, saved RPC evidence independently verifies:

- PID-owned listeners on `127.0.0.1`, chain ID 31337, Cancun, no fork URL and no forking reset arguments. Both owned chains were stopped.
- Exact deterministic owner-signed deployment/setup transactions, 18 successful receipts per arm, disposable owner identities, mock-token code, and all expected runtime hashes (A: 9 addresses; D: 10 addresses).
- Frozen block-18 headers, timestamp 1700000018, owner outer nonce 18, agent nonce 0 and unused selected intent nonces.
- All declared balances across eight mock tokens and four holders, 24 zero allowances per arm, exact normalized native balances and applicable owner configuration.
- A's 16 raw storage slots were unchanged through its verified snapshot/revert. D's named storage readbacks include owner, pending owner, validator, pause status, agent registration/strike/quarantine tuple, threshold and nonce mappings. No full-storage or whole-chain equivalence is claimed for D.

Action bytes, actors, recipients, amounts, policy/signature bindings and deployment hashes still match the frozen request offline. **Live legitimate economic effects, consumed nonces, selected transaction receipts, selected gas and selected latency remain unverified/N/A.** A/c1 and D/c1 were not deployed. A signs agent/nonce/expiry without D's signed-action/policy, postcondition, evidence or quarantine mechanisms; successful setup does not establish security equivalence.

`excluded-setup-receipts.json` preserves all 36 actual setup receipt gas/fee records, labeled `EXCLUDED_SETUP_NOT_ACTION_NOT_RESEARCH`. They are not action measurements, comparative performance data or estimates. No means, reduction percentages or confidence bounds are calculated.

## Validation and evidence

- **25/25** bridge tests passed, including rejection of unapproved baselines/pairs/scenarios, modified calldata/hash/environment, invalid or widened approval scopes, stale state, missing receipts/timing, incorrect classifications and reset failures.
- **3/3** independent reader tests passed.
- **21/21** read-only diagnostic integrity checks passed on the saved actual RPC records. These validate setup/failure evidence, not successful action conformance. See `diagnostic-audit.json` and `diagnostic-audit-003.log`.
- The independent comparative validator rejects this incomplete result (`incomplete comparison evidence`), as recorded in `incomplete-evidence-rejection.json`.
- Two earlier offline audit-script runs exposed reader normalization issues (`--hardfork` mistaken for a fork flag and viem empty transaction data represented as undefined). The reader was corrected and its logs retained; raw execution evidence was untouched and no chain was rerun.
- All **575** pre-existing protected files and **333** original tracked files match their pre-task hashes. All Git refs are unchanged. Production sources, frozen datasets, prior evidence and research-disable flags remain unchanged. No dependencies were upgraded, no SCOPE implementation was started, and nothing was pushed or merged.

Primary evidence: `attempt-002/raw-journal.jsonl`, `attempt-002/result.json`, `verified-environment.json`, `diagnostic-audit.json`, `selected-trial-status.json`, `eligibility-matrix.json`, `preservation.json`. All outputs use new diagnostic paths; the prior frozen reports were preserved.

## Required correction before further live validation

Propose a narrowly scoped engineering change, not implemented here:

1. Give the comparative signing path an explicit fixed legacy transaction gas price from the frozen request (2 gwei), resolved before timing. Preserve existing Phase 2 default behavior outside this bridge.
2. Stop treating a dynamic RPC fee recommendation as the frozen signed transaction fee. Independently decode/check the signed transaction and mined transaction/receipt against the frozen 2 gwei, gas limit, chain ID, nonce and calldata; require that the fee covers the applicable base fee. Do not merely delete the guard or accept arbitrary gas prices.
3. Add regression fixtures with a changing post-setup `eth_gasPrice`, ensuring explicit signing still binds the requested fee and missing/mismatched actual fee evidence is rejected. Keep nonce, isolation and security gates unchanged.
4. Review the fee preparation changes in `scope-phase3-comparative-runtime.mjs`, `scope-phase3-v2-driver.mjs` and, if needed, the opt-in transaction preparation API. Regenerate the environment/source-frozen request in a new directory, preserving this failed request and evidence.
5. Obtain approval scoped to that revised request and rerun only the same selected-input conformance validation. Only after four actual action conformance records pass can a separate research pilot approval be considered.

The final proposed four-call measurement protocol is in `PROPOSED-PILOT.md`. It remains **blocked and not approved**, and cannot use this failed result as conformance proof.
