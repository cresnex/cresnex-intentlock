# Phase 4 observation-driven validation report

## Validation

Freeze-manifest SHA-256: `5251d5f1c8459c02674e54df4f7076c68a0b2eb1a143785c4ee7568fa50ec956`.
Raw Forge SHA-256: `b96261e177dc16eb6edd197f8db9e2e58cf23c8cf62bcc6736912817049ae32b`.
Anvil receipt artifact SHA-256: `395676a6bb30bc1e52a3048a3df2c49f723126991f933eccb35b1474ed2eec37`.
Validated case-arm observations: 96; frozen profile events: 44.
All metrics below were derived from validated observation events; expected labels supplied denominators only.
Foundry gas snapshots are diagnostic and excluded from cross-arm performance claims.
Anvil receipt gas is reported separately in `receipt-gas.csv` for three matched E/F swap cases.

## Case metrics

| Arm | Detection recall | Prevention | False-positive rate | Compliant success | Internal path detection | Event persistence | OBER record persistence |
|---|---:|---:|---:|---:|---:|---:|---:|
| A | 0/9 (0.00%) | 0/9 (0.00%) | 0/6 (0.00%) | 6/6 (100.00%) | 0/7 (0.00%) | NA | NA |
| B | 0/9 (0.00%) | 0/9 (0.00%) | 0/6 (0.00%) | 6/6 (100.00%) | 0/7 (0.00%) | NA | NA |
| C | 9/9 (100.00%) | 9/9 (100.00%) | 0/6 (0.00%) | 6/6 (100.00%) | 0/7 (0.00%) | 9/9 (100.00%) | 9/9 (100.00%) |
| D | 9/9 (100.00%) | 9/9 (100.00%) | 0/6 (0.00%) | 6/6 (100.00%) | 0/7 (0.00%) | 9/9 (100.00%) | 9/9 (100.00%) |
| E | 6/9 (66.67%) | 6/9 (66.67%) | 1/6 (16.67%) | 5/6 (83.33%) | 6/7 (85.71%) | 6/6 (100.00%) | NA |
| F | 9/9 (100.00%) | 9/9 (100.00%) | 1/6 (16.67%) | 5/6 (83.33%) | 6/7 (85.71%) | 9/9 (100.00%) | 3/3 (100.00%) |

## Actual E/F receipt gas sample

See `receipt-gas.csv` and `anvil-gas.json` for each execution receipt and separate setup transactions. The six receipt observations cover three swap cases and are descriptive only.
Mean receipt gas: E 228235 / 3 transactions; F 274891 / 3 transactions. This mixes successful and reverted application outcomes, so it is descriptive and not a universal overhead estimate.

## Resolved Phase 3 audit findings

| Finding | Phase 4 action | Status / remaining limit |
|---|---|---|
| Expected-outcome mapper could supply results | Collector now parses raw Forge observation events and validates raw account logs; expected labels only define frozen scenario roles and denominators, with A/B state checks. | Resolved for recorded fields; the Foundry target-call assertion is an execution-time expectation check. |
| Missing, duplicate or inconsistent rows could pass | Requires the complete 16 × 6 key set; rejects duplicate case, asset and allowance observations and checks event masks, state, nonce, strikes and record consistency. | Resolved for emitted schema; findings remain bounded by the instrumented signed policy state. |
| Sequential Foundry gas snapshots had warm/cold and order confounds | Foundry gas excluded from comparative metrics. Fresh E/F Anvil deployments, setup/training transactions and execution receipts are reported separately. | Partially resolved: receipt gas covers three swaps only. |
| E/F comparison may include other configuration changes | Dedicated assertion confirms same implementation type, owner, path flags and the sole intended outcome-enforcement toggle; collector checks matched signed policy and initial state. | Resolved within tested configuration; account addresses and EIP-712 digests differ by construction. |
| Instrumentation/evidence persistence was not independently demonstrated | Paired fixture equivalence tests and raw event-mask checks; evidence hashes, violation records, nonce and strikes are measured. | Partial coverage: equivalence covers tested paths; Solidity tags are not full EVM tracing. |
| Protocol/result provenance and prior artifact preservation were unclear | Pre-run manifest binds workload, protocol, source, dependencies and tool versions; raw and derived hashes recorded; Phase 1–3 hashes checked before and during collection. | Resolved for this frozen run; local toolchain/platform limits still apply. |
| ContractGuard comparison could be overstated | Protocol explicitly labels comparator as adapted manually tagged mock instrumentation. | Faithful reproduction not performed; no comparison to published recall. |
| Phase 3 protected-balance case had a V2 token-argument error | Corrected only in the Phase 4 test copy and validated against observed token balances. | Resolved in Phase 4 evidence; prior artifact preserved and disclosed. |


## Interpretation and limitations

The results describe a deterministic mock workload, not attack prevalence. There is one observation per scenario and no inferential statistics.
The Phase 4 comparator uses manually tagged Solidity paths and does not reproduce ContractGuard bytecode instrumentation. Nested paths not exposed through explicit target calls remain unobserved.
The collector validates observed outcomes, event masks, balances, allowances, nonce use, strikes and records. Frozen expected labels are kept separate and are used only to define denominators and check unguarded controls.
The protected-balance V2 case was corrected in the Phase 4 copy after audit found an account-address/token-address mix-up in the Phase 3 test. Phase 1–3 artifacts remain untouched.
The Phase 4 receipt-gas sample covers E/F swaps only. It does not establish all-arm or all-family gas overhead. No comparison to ContractGuard's 83.3% result is made.

## Publication-readiness verdict

Suitable as a reproducible, observation-driven local mock experiment after review of the bound run manifest. Not sufficient for a broad empirical claim about DeFi deployments or full control-flow protection. Report the adapted-method limitation, corrected Phase 3 case, and restricted receipt-gas scope prominently.
