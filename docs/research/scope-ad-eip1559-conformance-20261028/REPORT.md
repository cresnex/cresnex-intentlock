# Deterministic EIP-1559 correction and exact-input A/D conformance

**PASS for the four approved local conformance diagnostics. No comparative research benchmark was run or authorized.** Work stayed on `research/scope`. Complete policy-only PEC and whole-program predicate NE remain N/A.

## Root cause and correction

The previous bridge froze a 2 gwei transaction price but checked Anvil's changing `eth_gasPrice` recommendation as if it were the submitted price. Its shared signing path then used that recommendation in a legacy transaction. Deterministic deployment changed base fees, so the guard correctly stopped before any selected action. Earlier failed-run evidence and freezes are unchanged.

The selected-action path now signs an explicit **EIP-1559 type-2** envelope with:

| Field | Frozen value for both A and D |
|---|---|
| `type` | `eip1559` / serialized prefix `0x02` |
| `chainId` | 31337 |
| `maxFeePerGas` | 2,000,000,000 wei |
| `maxPriorityFeePerGas` | 2,000,000,000 wei |
| `gas` | 8,000,000 |
| `accessList` | Empty |
| `value` | 0 |
| Agent outer nonce | 0 for each isolated action |

The effective price is `baseFee + min(maxPriorityFeePerGas, maxFeePerGas - baseFee)`. Equal 2 gwei caps preserve an identical 2 gwei effective price for these eligible blocks; actual priority paid differs with each baseline's base fee. Both caps are explicitly signed, not inferred from the receipt or an RPC recommendation. This follows the [EIP-1559 specification](https://eips.ethereum.org/EIPS/eip-1559).

Before submission, checks bind the parsed signed envelope to the exact recipient account, calldata, zero value, chain, nonce, gas, type and fee fields, and recover the disposable agent signer. They verify the frozen pending base fee and parent block, reject base fees above the cap, and repeat the pending-parent/base-fee check immediately before submission. After mining, checks independently validate actual transaction fields, type, block identity, actual base fee, receipt type, effective price and priority-fee arithmetic. Any mismatch still stops the session; no guard was bypassed. Original signed bytes, mined transaction objects, blocks and receipts are journaled.

Setup retains the previous legacy deployment path and its recorded recommendations so deployment headers remain unchanged. These transactions are separately categorized and excluded. The saved RPC audit confirms **no `eth_gasPrice` lookup after setup for any selected action**: 18 setup-only lookups per chain, 72 total.

## Patch summary

- New `web/scripts/scope-phase3-fixed-fees.mjs`: explicit configuration, typed signing, signed-byte verification, base-fee compatibility, mined-fee validation and saved-evidence checks.
- Updated `web/scripts/scope-phase3-v2-driver.mjs`: opt-in frozen-fee preparation for selected bridge actions; the existing Phase 2/default signing and setup paths are preserved. Fee readback/validation happens outside the latency interval.
- Updated `web/scripts/scope-phase3-comparative-runtime.mjs`: uses the new frozen fee option and preserves fee evidence; removes the invalid comparison with an RPC recommendation.
- Updated `web/scripts/scope-phase3-comparative-bridge.mjs`: versioned type-2 freeze, fee-review hash, full fee-evidence acceptance checks and unchanged selection/approval gates.
- Updated synthetic fixtures and bridge tests; added `scope-phase3-fixed-fees.test.mjs`.
- Updated `scripts/paper/scope3_comparative.py` with independent type/numeric fee checks for the new schema, preserving historical v1 reader compatibility; added `test_scope3_fixed_fees.py`.

No production contract or enforcement algorithm changed. No dependency was upgraded. Pre-change instrumentation source snapshots are retained under `source-before/`.

## Fee-sensitive behavior review

`fee-sensitivity.json` records source and compiled-artifact review for SignatureOnlyAccount (A), IntentLock V2 (D), Phase4PolicyValidator and MockERC20. Production Solidity sources have no reviewed fee-input matches. The deployed-bytecode scan excludes CBOR metadata and skips PUSH immediate data; it finds no `GASPRICE`, `BASEFEE`, `BLOBBASEFEE`, `COINBASE` or `GASLIMIT` opcode reads in these four runtimes. Artifact hashes are bound into the new freeze.

No fee-input-dependent contract branch was identified for these selected legitimate Transfer actions. Sender native-fee debits remain fee-dependent and are explicitly checked against actual receipt gas and effective price. Miner priority payments/burn and whole-chain roots are outside action equivalence; realized tips differ because baseline deployment histories produce different base fees. This is a bounded static review of these fixed runtimes/inputs, not whole-program PEC/NE certification or a claim about arbitrary target contracts.

## New freeze and approval scope

- Directory: `docs/research/scope-ad-eip1559-conformance-20261028/freeze-001/`
- Schema: `approval-scoped-ad-pilot-v2-eip1559`
- Request SHA-256: **`f7e4e5c927829fbed8952ddcaa5c7ab84acdffcd180230f9b53b97cbcb2bb0a0`**
- Reviewed runtime/compiler settings, actors, exact calldata/signatures, amounts, recipients, nonces, deployment transactions, initial headers and applicable action inputs match the previous freeze. See `freeze-diff.json`.
- The current user's approval was recorded against this new request for `selected-input-conformance` only. Both general research collection flags remain false. Pilot approval templates remain `approved: false`; no pilot approval was created.
- `offline-001` contains the new synthetic-only validation, separate from actual records in `live-001`.

Earlier `scope-comparative-bridge-20261028/freeze-002` and `scope-ad-exact-conformance-20261028` evidence were not edited. Their old source hash requirements intentionally distinguish them from the corrected implementation.

## Actual local-Anvil results

Four fresh PID-owned Anvil chains bound to `127.0.0.1` were used, with chain 31337, Cancun, no fork, disposable accounts and mock tokens. Exactly 18 owner setup transactions per chain were followed by one selected agent action. No additional scenario, security cohort, warmup, replacement trial or research collection was run. All four chains stopped with exit code 0.

**The following are actual conformance diagnostics, not research estimates or benchmark results.**

| Trial | Transfer amount (mock units) | Receipt gas | Submit-to-receipt ms | Actual base fee (wei) | Actual priority paid (wei/gas) | Conformance/reset |
|---|---:|---:|---:|---:|---:|---|
| `legitimate/c0/AD/A` | 1,000,000 | 86,721 | 14.616055 | 94,659,043 | 1,905,340,957 | PASS/PASS |
| `legitimate/c0/AD/D` | 1,000,000 | 139,080 | 4,024.068868 | 100,299,110 | 1,899,700,890 | PASS/PASS |
| `legitimate/c1/AD/D` | 1,001,000 | 139,080 | 4,019.590364 | 100,299,110 | 1,899,700,890 | PASS/PASS |
| `legitimate/c1/AD/A` | 1,001,000 | 86,709 | 9.645496 | 94,659,043 | 1,905,340,957 | PASS/PASS |

All four mined transactions and receipts are type 2, with both signed caps exactly 2 gwei and actual effective price exactly 2 gwei. Raw per-transaction fees, hashes and observations are in `selected-diagnostic-observations.csv` and `live-audit.json`; all 72 setup receipts are separately categorized inside the audit. Selected-action denominator: 4 enrolled, 4 valid, 0 excluded. Counts do not certify policy evaluation NE, complete PEC, population LCR/ARR or rollback rates.

Each action used the frozen token `0xe7f1725e7734ce288f8367e1bb143e90bb3f0512` and recipient `0x3c44cdddb6a900fa2b585dd299e03d12fa4293bc`. The independently observed account debit and recipient credit equal the prescribed amount; other monitored balances and all 24 allowances per arm are unchanged. The shared selected nonce transitions false→true→false through execution/reset; agent outer nonce transitions 0→1→0. Owner and deployment identity, runtime code hashes and frozen block environments pass.

A's 16 raw storage slots are unchanged except separately observed nonce mapping/economic effects outside that slot window. D's named account storage verifies owner, pending owner, validator, paused status, agent registration, strikes, quarantine, threshold and nonce mappings. Registered D agents remain non-quarantined with zero strikes and no violation evidence after legitimate success. Every full declared protected snapshot returns exactly to its pre-state after its single-use reset. These checks cover declared storage/protected state, not every chain slot.

A and D match applicable action inputs and the declared financial starting projection. They **do not provide equivalent security mechanisms**: A signs agent/nonce/expiry; D additionally binds calls/policy and enforces registered-agent policy/postconditions, evidence and quarantine. No attack-containment or rollback-path conclusion follows from these legitimate-only actions. Previously accepted security tests and acceptance gates remain unchanged.

## Tests and independent validation

- **27 bridge tests passed**, including rehashed fee-config changes and existing exact selection, approval, stale-state, outcome, evidence and reset rejection checks.
- **21 fee tests passed**, covering dynamic-recommendation independence, explicit signed fields, wrong fee/tip/type/gas/chain/nonce/calldata, incompatible base fees, actual mined-field/receipt mismatches, canonical JSON evidence and driver-level rejection before broadcast.
- **97 Python tests passed**, including independent fee arithmetic/type/identity corruption cases and historical evidence readers.
- **62 existing Node adapter/binding tests passed**.
- Existing offline contract formatting/build and **391 contract tests passed**. These are unit tests, not additional live benchmark/security cohorts.
- SDK tests, frontend lint, typecheck and build passed. Existing Node module-type and read-only Foundry signature-cache warnings remain; dependencies/configuration were not changed to silence them.
- Actual four-record Python validation: `live-001/validation.json` **PASS**.
- Read-only saved-RPC audit: **26 integrity checks passed**, verifying all 76 signed sends, 72 excluded setup receipts, four selected receipts, fee fields, actors, no selected fee recommendations, nonces, reset lifecycle and chain shutdown.
- **11 saved-actual-evidence tests passed**, including nine corruption cases and rejection of a research-pilot attempt using only the conformance approval. No network or transaction was used by those tests.

An intermediate offline bridge suite (`bridge-tests-001.log`) detected source-hash changes while implementation was still being edited and failed six freeze checks. Its log is retained. The subsequent stable-source bridge/fee suites passed before refreezing and before any selected action. The new live run passed once with no failed or substituted selected action.

## Preservation and remaining blockers

`preservation.json` confirms all **606** pre-existing protected files and **333** original tracked files are unchanged, all Git refs are unchanged and the new frozen execution-source hashes still match. Frozen research artifacts, old failed evidence, production sources and historical branches were preserved. No push or merge occurred.

The two selected A/D pairs now have exact-input legitimate conformance evidence under this freeze. `eligibility-matrix.json` preserves all 192 pair slots, 104 design N/A exclusions and all out-of-scope restrictions. Only these two selected pairs gain conformance status; 34 other D-inclusive prepared pairs remain unverified. Research execution is still unauthorized for every pair.

Remaining limitations: D's approximately 4-second latency observations are consistent with a receipt-polling wait; local receipt polling at 4000 ms, OS scheduling and server `--steps-tracing` can dominate timing. These four values do not isolate EVM execution time or support performance claims. Complete policy gas, whole-program predicate counts and security population metrics remain N/A. No SCOPE implementation or V2/SCOPE primary improvement claim exists. A future research pilot needs separate explicit approval and cannot reuse these diagnostic observations as research samples.

## Future four-call research pilot — NOT EXECUTED / NOT APPROVED

The proposed pilot remains the same order: `legitimate/c0/AD/A`, `legitimate/c0/AD/D`, `legitimate/c1/AD/D`, `legitimate/c1/AD/A`. It would use four new disposable chains, identical frozen type-2 fees, zero warmups, 72 excluded setup transactions and exactly four new selected actions, with the same state/receipt/reset gates. Original observations and any failures would be retained without replacements. It would be a secondary small common-action pilot, not the 200-context primary V2/SCOPE experiment or an assessment of 10% reduction.

Only after separate approval, a matching `paired-pilot` receipt could be created from `freeze-001/pilot_template.json`. The proposed command is:

```bash
. ../toolchain/env.sh
python3 -B scripts/paper/comparative_bridge.py execute-pilot \
  --request docs/research/scope-ad-eip1559-conformance-20261028/freeze-001/request.json \
  --approval /tmp/scope-eip1559-paired-pilot-approved.json \
  --conformance docs/research/scope-ad-eip1559-conformance-20261028/live-001/result.json \
  --output docs/research/scope-ad-eip1559-conformance-20261028/research-pilot-001
```

That approval file does not exist. This command was not run. General Phase 3 collection remains disabled and current conformance approval cannot satisfy the pilot-purpose gate. Stop here pending separate human approval for research measurements.
