# SCOPE V1.1 — local improvement and regression report

V1.1 preserves the accepted V1 and original V2 and implements a bounded, read-only calldata scan in a separate research candidate. All 22 existing diagnostic cases have comparable exact inputs, protected pre/post state and original-V2 runtime hashes. No observed case costs more than V1; unchanged cases are included below. These are Foundry account-call gas diagnostics, not transaction receipt gas, complete PEC or whole-program NE.

## Why V1 regressed: measured Foundry traces

Whole-account differences are exactly localized to the external pure `validateShape` frame. Target-address-filtered opcode recordings reproduce the same frame costs and return/revert data. Optimized internal helper arguments in the textual decoder can be misleading; they are not treated as trustworthy values. The V1 helper is inlined, so costs are reconciled from actual opcodes rather than invented private-call boundaries.

| Case | V2 shape frame | V1 shape frame | V1 overhead | V1.1 shape frame |
|---|---:|---:|---:|---:|
| short | 6,676 | 6,924 | +248 | 5,505 |
| missing-input | 14,726 | 17,061 | +2,335 | 11,654 |

Missing input: the original `_hasToken` search fails and short-circuits before searching for output membership. V1 continues maintaining/testing two witness flags, reindexes calldata and may decode/load a token again for the output predicate. Its extra per-iteration control and stack/data work outweigh fusion on this rejection path. Short array: V1 enters its wrapper, performs the length dispatch and then executes the same original searches; generated routing/stack/ABI-index work adds 248 gas.

The exact **net opcode-cost deltas** V1 minus V2 are:

| Group | Short policy delta | Missing-input delta |
|---|---:|---:|
| control_flow | +77 | +989 |
| stack_push_dup_swap_pop | +126 | +1,004 |
| calldata | +10 | +37 |
| arithmetic_comparison_bitwise | +35 | +305 |

Totals are exactly 248 and 2,335 gas. Missing-input V1 executes 60 additional JUMPI, 38 additional JUMP and 85 additional JUMPDEST operations; short V1 adds 4 JUMPI, 4 JUMP and 5 JUMPDEST. The full per-opcode deltas are in `trace-accounting.json`. Every executed opcode in these frames has a known fixed cost; an equal 9-gas dynamic residue remains separate in all six recordings. We do not assign that residue to policy or claim this diagnostic is complete PEC. Source-to-opcode ownership for the entire program is not certified.

## V1.1 algorithm and safety argument

Only the private Swap shape-membership helper changes. For account-reachable arrays of at most eight AssetConstraint entries, it reads the static ABI layout directly: five 32-byte words per entry, token at offset 0, recipient at offset 64, stride 160. A two-bit mask records input membership and correct output/recipient membership. No memory or storage writes occur inside assembly.

```text
if assets.length > 8:
    return original_hasToken(input) AND original_hasAsset(output, UINT_MAX, recipient, 0)
witnesses = 0
for each ABI entry in original order:
    token = address160(load_calldata(entry))
    if token == input: witnesses |= 1
    if token == output and address160(load_calldata(entry + 64)) == recipient:
        witnesses |= 2
    if witnesses == 3: return true
return false
```

As in V1, after each prefix, bit 1 means exactly that an input-token witness exists; bit 2 means exactly that an output-token witness with the required recipient exists. OR is idempotent, so duplicates and repeated matches cannot create a false witness. Returning true requires both original existential conditions. The uint256 comparisons against UINT_MAX/0 are the same proven tautologies used by V1, not removed financial limits. Required actual minReceive/maxSpend and all other postconditions still run unchanged.

Safety preconditions: this helper is private and reached only after the unchanged `validateShape` code has checked every asset token/recipient and allowance structurally. No external call or calldata mutation intervenes. Masking reproduces address160 values; raw dirty-word, truncated-encoding and mutated-field tests compare exact success/revert bytes against original V2. The array pointer is a compiler-validated calldata array; at most eight entries bound the pointer arithmetic to 1,280 bytes. Arrays above eight use the original typed searches, preserving the standalone public validator behavior; the account retains its original eight-entry limit.

The scan retains V1’s per-entry input-then-output order and early completion rule. General shape checks, module-data checks, authentication/signatures, ordered-call and policy binding, nonces, execution, stateful guards, financial postconditions, rollback, evidence, strikes and quarantine are unchanged. Two booleans become two stack bits; no result is cached across calls, phases or transactions. No overlapping-name or Jaccard inference is used.

This lowering removes repeated generic array indexing/address-decoding and flag-management work. It does **not** bypass the mandatory structural pass: e.g. early matching witnesses cannot hide a later invalid asset. No new fields, external selectors or storage slots are introduced. Future changes to the ABI struct layout, array limit or helper call site invalidate the manual-layout proof and require re-review; this is pinned-build research code, not a general cache.

## Code and scope

- `contracts/research/scope-v1_1/CresnexIntentLockAccountScopeV11.sol`: isolated account copy wired to its own immutable V1.1 validator.
- `contracts/research/scope-v1_1/ScopeV11PolicyValidator.sol`: modified private pure membership helper; other validator code unchanged.
- `contracts/test/research/ScopeV11.t.sol`: copied existing differential/security assertions against the real V1.1 account, with raw-ABI tests and a separately run opcode recorder.

`V1-to-V1_1.patch` and `source-scope-review.json` delimit the change. Account tokens match V1 after name/import/wiring normalization, and validator tokens match outside the one private helper. Original V2, accepted V1 code/tests/artifacts, frozen research evidence and historical refs are preserved.

## Every existing gas case

Measurement remains `vm.lastCallGas().gasTotalUsed` for the external account call with exactly 5,000,000 gas forwarded, cold accounts/slots, identical addresses and signed inputs, matched refunds and expected protected state. Deployment, signing, setup, assertions and whole-test gas are excluded. This is not a real transaction receipt or policy-only allocation. For replay, cross-policy and quarantine sequences, values cover only the final call; earlier history is asserted but not summed.

Positive saving = V1 minus V1.1. Percentage uses V1 as denominator. All values are observed.

| Existing case | Original V2 | V1 | V1.1 | Saving vs V1 | Saving % |
|---|---:|---:|---:|---:|---:|
| residual-allowance | 386,649 | 384,358 | 379,256 | +5,102 | +1.3274% |
| swap-2-early-fallback | 198,482 | 198,730 | 197,311 | +1,419 | +0.7140% |
| swap-4-early | 221,728 | 221,615 | 220,557 | +1,058 | +0.4774% |
| swap-4-late | 224,062 | 223,223 | 220,817 | +2,406 | +1.0778% |
| swap-8-early | 260,230 | 260,117 | 259,059 | +1,058 | +0.4067% |
| swap-8-late | 267,232 | 264,941 | 259,839 | +5,102 | +1.9257% |
| swap-8-late-reverse-order | 267,232 | 264,941 | 259,839 | +5,102 | +1.9257% |
| transfer-fallback | 104,876 | 104,876 | 104,876 | +0 | +0.0000% |
| wrong-chain | 12,865 | 12,865 | 12,865 | +0 | +0.0000% |
| shape-missing-input | 35,146 | 37,481 | 32,074 | +5,407 | +14.4260% |
| cross-transaction-policy-change | 39,700 | 37,395 | 32,078 | +5,317 | +14.2185% |
| ordered-call-substitution | 44,508 | 42,217 | 37,115 | +5,102 | +12.0852% |
| shape-missing-output-recipient | 39,700 | 37,395 | 32,078 | +5,317 | +14.2185% |
| overspend-rollback | 381,220 | 378,929 | 373,827 | +5,102 | +1.3464% |
| policy-substitution | 58,390 | 56,099 | 50,997 | +5,102 | +9.0946% |
| postcondition-rollback | 384,535 | 382,244 | 377,142 | +5,102 | +1.3347% |
| quarantine-threshold-and-denial | 10,413 | 10,413 | 10,413 | +0 | +0.0000% |
| nonce-replay | 15,222 | 15,222 | 15,222 | +0 | +0.0000% |
| ordinary-target-failure | 195,416 | 193,125 | 188,023 | +5,102 | +2.6418% |
| unauthorized-agent | 10,378 | 10,378 | 10,378 | +0 | +0.0000% |
| invalid-owner-signature | 63,407 | 61,116 | 56,014 | +5,102 | +8.3481% |
| wrong-recipient-rollback | 386,361 | 384,070 | 378,968 | +5,102 | +1.3284% |

No regression was observed versus V1 in these 22 cases. Transfer, wrong-chain, unauthorized-agent, replay and quarantine-denial cases are unchanged and not omitted. The eight-constraint late-match saving versus original V2 is 7,393 gas (about 2.77%); versus V1 it is 5,102 gas (about 1.93%). Reverse-order diagnostics agree. This does not establish the paper’s 10% paired receipt-gas endpoint or a population/statistical result. Larger standalone-validator arrays, unusual encodings and unobserved workloads are not covered by a universal performance claim.

## Differential testing and reproducibility

Existing assertions compare exact same-address signed inputs, protected pre/post state (including direct storage slots), returns/reverts, logs, violation records, nonce usage, balances, allowances, strikes and quarantine. Cases cover success, invalid authentication, overspend, wrong recipient, replay, postcondition rollback, ordinary target failure, evidence persistence, threshold denial and unsafe cross-policy/phase reuse attempts. Candidate inherited checks remain in place.

The final default run passed 520 tests, including every one of the accepted 454 methods; the optional opcode diagnostic skips by default and passed separately with explicit opt-in. Thus 521 unique test methods were validated. The opt-in adds only a diagnostic guard in the test contract, not an enforcement change.

Additional tests cover mutated raw asset words with arbitrary uint256 values, dirty token/recipient upper bits, truncated calldata and nine-entry standalone-validator fallback. Typed shape fuzzing and raw-word fuzzing each use 256 configured runs; the existing 190 position/boundary combinations are retained. Test counts include inherited tests and are not research scenario counts. Exact final pass counts and original-454 membership proof are in `validation-results.json`.

Compiler remains Solidity 0.8.26, optimizer 200, via-IR/Cancun; dependencies are unchanged. Output/cache files are isolated in this new directory. Normal regression tests use one job without global `--decode-internal`; the opcode diagnostic runs separately with `SCOPE_V11_OPCODE_TRACE=1` and the required `-vvv` initialization. It is skipped in default runs to prevent accidental expensive capture. Temporary user scopes impose 4 GiB hard memory limits and zero swap. Commands/logs are retained; no Anvil or public RPC is used.

## Memory incident and failed diagnostic attempts

At 05:28:45 local time the kernel killed Forge PID 19644 with roughly 11.7 GiB resident RAM during the unbounded trace-heavy run. The memory graph’s low value is after the kill. Global internal tracing plus a large suite is consistent with retained-trace pressure; exact per-test heap allocation was not profiled. This was a tooling resource failure, not a passed validation result. Empty/interrupted outputs remain preserved and are not counted.

The first two textual trace selections matched no tests because of an overly strict signature regex; corrected selections are the `*-trace-actual.log` files. The first bounded opcode probe at `-vv` failed because Foundry requires a tracer (`-vvv`); the separately initialized probe passed unchanged. These attempts are retained. None are silently relabeled successful measurements.

No persistent system configuration was changed. The scoped memory limits apply to the command and its compiler children, not to the host generally. The compiler soft throttle was adjusted within its temporary scope while the hard 4 GiB cap remained.

## Limitations and journal-ready explanation

Assembly requires careful layout maintenance and independent review. A prefix-invariant proof and broad local differential evidence do not constitute a production security audit. Gas-sensitive/OOG dependencies can observe changed available gas, as with V1; all tested executions use ample equal gas and deterministic mocks. No certified complete PEC/NE, transaction-fee saving, full-corpus result or statistical confidence claim is made.

“SCOPE V1.1 preserves two exact Swap-policy membership conditions but evaluates them using a bounded, read-only calldata traversal and a two-bit witness mask. Structural validation remains mandatory before the scan, and authorization, call binding, financial postconditions and containment are unchanged. Opcode traces explain the original regressions as extra control, stack and calldata-indexing work. The revised implementation removes those regressions in all existing local cases while retaining matching security decisions and protected state. Reported savings are call-level development measurements, not certified policy-only cost or a completed research endpoint.”

Local implementation and validation only. No push, merge, production change, historical evidence rewrite or research collector activation. Stop after reporting.
