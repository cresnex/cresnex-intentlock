# SCOPE V1 local algorithm-development report — v1

**Implemented and validated:** one actual-contract optimization of Swap shape policy evaluation, preserving original V2. The best selected legitimate diagnostic saved **2,291 account-call gas (0.8573%)**. There are explicit regressions; this is a working local candidate, not a universal speedup, certified PEC/NE result or production approval.

## Algorithm and implementation

SCOPE V1 fuses the two pure asset-array existential searches in Swap shape validation into one traversal for arrays of at least four entries. It tracks input-token membership and output-token-plus-recipient membership within one immutable calldata Policy. It removes only the uint256-bound tautologies specific to these original Swap arguments. Two local booleans expire with the function invocation; no stateful cache, cross-phase result or external-call result is reused.

Full pseudocode, prefix-induction equivalence argument, preconditions, invariants, fallbacks and mentor explanation are in **SPEC-v1.md**. Predicate names or Jaccard scores play no role in the safety argument.

Implementation files:

- `contracts/research/scope-v1/CresnexIntentLockAccountScopeV1.sol`: isolated V2 account copy, wired at construction to its own immutable SCOPE validator.
- `contracts/research/scope-v1/ScopeV1PolicyValidator.sol`: isolated validator copy with only the Swap shape branch and private `_hasSwapShapeAssets` helper changed.
- `contracts/test/research/ScopeV1.t.sol`: actual candidate inherited-security suite, same-address differential tests, fuzz/exhaustive pure-shape tests and local gas diagnostics.

Original contracts, security tests, datasets, archived compiler artifacts and historical evidence were preserved. No existing account is upgraded or rewired. No production source imports this candidate. `candidate-v1.patch` is the complete original-to-candidate source diff. `source-scope-review-final.json` verifies exact Solidity tokens, including string literals, outside the declared wiring and optimization. All 46 public method selectors match V2. Storage declarations/inheritance remain unchanged.

## Specific computation eliminated

For late witnesses in n constraints, V2 scans n−1 input entries and n output entries: 2n−1 visits. SCOPE scans n entries once. At eight constraints this is 15 versus 8 array visits; at four it is 7 versus 4. These are source-level structural counts, **not certified NE or measured whole-program predicate totals**. All general structural checks, signature/manifest/call/policy binding, nonce checks, stateful checks, financial snapshots, target calls, postconditions and evidence/containment logic still run.

Small arrays retain the original search expressions, with dispatch overhead. Non-Swap modules and all other phases use unchanged source logic. Matching an output token with the wrong recipient cannot satisfy the combined condition. Early matches cannot skip structural validation of later entries. No policy result survives an external call or transaction boundary.

## Differential and security validation

Full local contract regression: **454 passed, zero failed/skipped**, comprising the previous 391 tests plus the 63-test SCOPE file. The SCOPE file contains 22 paired cases, 13 inherited checks run against the actual candidate, four pure-shape tests, and 24 inherited baseline checks in the supporting harnesses. Test-function counts include inheritance and are not independent research scenario counts.

Coverage includes legitimate Swap and Transfer, wrong chain, wrong owner signature, unauthorized agent, overspending, wrong recipient, residual allowance, replay, signed-policy substitution, ordered-call substitution, insufficient-output postcondition failure, rollback, ordinary target failure, cross-policy/cross-transaction reuse attempts, missing input/output witnesses and quarantine threshold/denial.

Pair methodology: snapshot before preparation; deploy the original; observe; restore the snapshot; deploy SCOPE at the **same account, child-validator, token and router addresses**; observe identical inputs. Assertions compare the exact signed-input-sequence hash, initial protected state, return/revert/evidence bytes, logs and protected final-state hash. Both arms are checked against expected effects as well as against each other. Candidate and baseline runtime hashes are distinct and recorded, proving that tests use the candidate contract path rather than an unused helper.

Protected state checks include owner/pending owner/pause/threshold; first 32 account storage slots; registered/quarantined/strike fields; nonces 0–7; native account balance; actual violation-record getter bytes; three mock tokens’ total supplies, account/recipient/thief/router balances and their router allowances. Every authenticated violation additionally checks the stored agent, intent digest, inner evidence, strike count and quarantine flag. Three violations retain their records and consume distinct nonces; the next legitimate operation is denied without consuming nonce 4. Postcondition failures leave input balances, target balances, output supply and approvals rolled back while outer nonce/evidence/strike changes persist. Ordinary target failure consumes the nonce without a strike.

Pure validation: 256 configured fuzz runs compare success/revert bytes for counts 0–8, varied token/recipient witnesses and uint256 fields. An exhaustive test covers all **190** input/output position combinations for lengths 4–8, including coincident/missing witnesses and UINT_MAX bounds. A later zero-token constraint remains invalid despite early successful witnesses. These are local synthetic unit tests, not execution of the frozen 1,000-scenario research corpus.

Formatting/build, SDK tests, frontend lint, typecheck and production build passed. Existing nonfatal Foundry timestamp lint/read-only signature-cache and Node module-type warnings remain. The initial `first-tests.log` selected no tests before the test file existed; it is retained and not counted as validation. Authoritative results are `candidate-tests-003.log`, `full-contract-regression.json` and `gas-security-diagnostics.json`.

## Development gas measurement definition

Each value is the actual Foundry **`vm.lastCallGas().gasTotalUsed` of the external account call**, with exactly 5,000,000 gas forwarded. The test explicitly verifies that forwarded limit. `vm.cool` resets each account and its storage-slot warmth for the account, validator, input/output/filler tokens and router before each operation. Inputs/signatures and state are prepared outside the measured call. Baseline/candidate use identical addresses, signed calldata and initial protected state. Cold-access conditions and ample fixed call gas are controlled.

These values are **not transaction receipt gas**, not the whole test-function gas (which includes two deployments and assertions), and not isolated policy-only PEC. Reported Foundry call refunds are retained separately; no receipt/net-fee estimate is constructed from them. No Anvil, public RPC, public fork or real asset was used. No wall-clock latency result is reported.

For multi-operation replay, cross-policy and quarantine sequences, the gas row is the **final call only**, not a sum of the setup/history operations. The history is still validated. All 22 rows and runtime/input/state hashes are retained in `development-gas-results.json` and `.csv`; raw emitted observations are in `gas-security-diagnostics.json`.

### Legitimate operations

Positive saving means V2 minus SCOPE; negative means SCOPE costs more.

| Operation | V2 account-call gas | SCOPE account-call gas | Saving gas | Saving % |
|---|---:|---:|---:|---:|
| swap-2-early-fallback | 198,482 | 198,730 | -248 | -0.1249% |
| swap-4-early | 221,728 | 221,615 | +113 | +0.0510% |
| swap-4-late | 224,062 | 223,223 | +839 | +0.3744% |
| swap-8-early | 260,230 | 260,117 | +113 | +0.0434% |
| swap-8-late | 267,232 | 264,941 | +2,291 | +0.8573% |
| swap-8-late-reverse-order | 267,232 | 264,941 | +2,291 | +0.8573% |
| transfer-fallback | 104,876 | 104,876 | +0 | +0.0000% |

The eight-constraint late-match result is identical with SCOPE first and V2 second. All observed per-arm refunds match (22,700 for the legitimate Swaps, 2,800 for Transfer). The whole test function can exceed 16 million gas because it deploys two systems and asserts state; that number is deliberately excluded from this table.

### Security/failure paths — all expected decisions and state checks passed

| Final observed operation | V2 call gas | SCOPE call gas | Saving gas | Saving % |
|---|---:|---:|---:|---:|
| residual-allowance | 386,649 | 384,358 | +2,291 | +0.5925% |
| wrong-chain | 12,865 | 12,865 | +0 | +0.0000% |
| shape-missing-input | 35,146 | 37,481 | -2,335 | -6.6437% |
| cross-transaction-policy-change | 39,700 | 37,395 | +2,305 | +5.8060% |
| ordered-call-substitution | 44,508 | 42,217 | +2,291 | +5.1474% |
| shape-missing-output-recipient | 39,700 | 37,395 | +2,305 | +5.8060% |
| overspend-rollback | 381,220 | 378,929 | +2,291 | +0.6010% |
| policy-substitution | 58,390 | 56,099 | +2,291 | +3.9236% |
| postcondition-rollback | 384,535 | 382,244 | +2,291 | +0.5958% |
| quarantine-threshold-and-denial | 10,413 | 10,413 | +0 | +0.0000% |
| nonce-replay | 15,222 | 15,222 | +0 | +0.0000% |
| ordinary-target-failure | 195,416 | 193,125 | +2,291 | +1.1724% |
| unauthorized-agent | 10,378 | 10,378 | +0 | +0.0000% |
| invalid-owner-signature | 63,407 | 61,116 | +2,291 | +3.6132% |
| wrong-recipient-rollback | 386,361 | 384,070 | +2,291 | +0.5930% |

**Regressions are retained:** the two-constraint fallback adds 248 gas (+0.1249% cost). A missing-input policy adds 2,335 gas (+6.6437% cost): V2 rejects after its first search, whereas the fused loop maintains both facts. Successful early-match larger arrays save only 113 gas. Wrong-chain, unauthorized-agent, replay and quarantine-denial paths show zero saving in these diagnostics. The candidate does not dominate V2 on all inputs.

## Remaining limitations

- This is a narrow local optimization, with a best selected legitimate saving below 1%. It does not demonstrate the paper’s ≥10% paired receipt-gas target or a statistically representative benefit. No confidence interval or publication claim is made.
- Complete policy-only PEC, whole-program NE and primary-metric certification remain N/A. The same semantic policy stages remain required; fewer array visits are not a reduced policy-stage NE.
- No real transaction receipts were collected in this sprint. Existing four-call pilot receipts remain separate, untouched baseline evidence. These gas figures cannot be pooled into that research pilot.
- Sufficient gas and deterministic mocks are assumed for differential behavior. Reduced evaluation gas changes fuel available to later calls. Arbitrary gas-sensitive/OOG targets, unusual tokens and every possible external dependency are not covered by a whole-program equivalence proof. Postconditions remain unchanged, but this is not a security audit.
- The array-length threshold is a small implementation choice, not a proven universally optimal dispatch rule. Missing-input rejection is slower. Additional deployment/code size is not amortized into call savings. The validator runtime grows from 14,412 to 14,683 bytes (+271); account runtime remains 15,420 bytes. Creation/deployment gas was not separately measured.
- The candidate intentionally copies V2 because its immutable validator has no injection/override hook. Future original fixes require explicit resynchronization and scope review. It is not merged or a recommended production replacement.

## Reproduction

Run from the repository contracts directory with the pinned local toolchain; use a fresh output directory for a new run. These are local Foundry commands, not research-collector activation.

```bash
. ../../toolchain/env.sh
forge test --offline --match-path test/research/ScopeV1.t.sol \
  --out ../docs/research/scope-v1-rerun-NEW/artifacts \
  --cache-path ../docs/research/scope-v1-rerun-NEW/cache -vv
forge test --offline \
  --out ../docs/research/scope-v1-rerun-NEW/artifacts \
  --cache-path ../docs/research/scope-v1-rerun-NEW/cache --json
```

The sprint used isolated artifact/cache paths so original `contracts/out` and `contracts/cache` remained byte-identical. Compiler/tool versions and artifact/settings hashes are in `environment-and-artifacts.json`. Both arms use Solidity 0.8.26, optimizer 200, via-IR and Cancun. The analysis script only reads saved results.

## Mentor-ready explanation and stop

“SCOPE V1 avoids scanning one signed policy array twice to answer two pure membership questions. We prove those questions can be evaluated together without changing what must be true, retain every authorization and financial/security check, and verify identical decisions, logs and protected state across both contracts. The working candidate saves 2,291 call-level gas on the selected eight-constraint legitimate Swap, but adds cost on short policies and missing-input rejection. It is a concrete algorithm-development result, not yet a broad optimization or certified research result.”

Original production sources, all preserved experiments/pilot evidence and historical refs remain unchanged. No full corpus, public-network or Phase 3 deployment, push or merge occurred. **Stopped after local implementation, validation and reporting.**
