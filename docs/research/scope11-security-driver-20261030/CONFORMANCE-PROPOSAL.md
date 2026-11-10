# Proposed minimal authentication / containment conformance — NOT APPROVED

Review final **auth-containment-freeze-002**:
`2702f54bb455702d3784b5771d263e6b6d6d9224531689530ea620aa84944ad7`.

Ten selected diagnostics /28 deterministic owner setup transactions /four fresh disposable chains. This is the smallest batch within the preserved separate-cohort inputs and three-strike threshold covering one invalid-owner authentication plus three policy violations and a post-quarantine denial for each implementation. It is not a claim of globally minimum setup cost or complete attack coverage.

Exact sequence order:

1. `auth/V2`: `auth/bad-owner-signature`, nonce 41001, outer nonce 0.
2. `auth/V1.1`: same economic/signing-negative fixture.
3. `containment/V2`: `containment/1-overspend`, `/2-wrong-recipient`, `/3-insufficient-output`, `/4-quarantined-legitimate-denied`, signed nonces 51001..51004 and EOA nonces 0..3.
4. `containment/V1.1`: same four inputs/transitions.

First action per chain: block 8/time 1700000100; containment continues through block 11/time 1700000103 without a reset. Seven setup packets per chain are exactly the accepted deterministic deployment/mint/register plan. Every chain uses 127.0.0.1, chain 31337/Cancun, no fork, mock assets/test actors, genesis 1700000000, base fee zero, type-2 transactions with 8M gas limit, both caps 2 gwei, zero value and empty access list. No extra security action or transaction may be added to make a failed trial pass.

## Required separate approval and gate

The false approval template freezes exact MODE, profile, sequence/action IDs, candidate, complete freeze hash, caps, no-retry and research=false fields. A future explicit grant must match all fields exactly. Do not modify the template or accepted package; record a separate grant. Old replay/research grants and the optional target profile are invalid for this batch. Missing/wrong grants and forged live factories reject before process/transport creation. Review any activation/source change separately and make a successor freeze when a covered file changes.

Before execution verify full current source/environment/compiler/dependency/binary identities, accepted replay evidence, runtime predictions and Node/Foundry checks. Use the same resource-limited single-job workflow and a fresh dedicated child under `docs/research/scope11-security-conformance-runs/`. Keep measured values separate from expectations and setup diagnostics.

Passing requires actual deployment receipts/runtime identities, native funding map, expected root/isolated return/revert data, raw protected storage and token/allowance restoration, independently observed provisional writes, nonce semantics, retained record hashes/fields, strikes 1→2→3 and final denial with unchanged three records. Verify both fixture and genesis resets and PID/listener shutdown. Stop on first mismatch; preserve every planned disposition, original transaction hash and partial observation without retry/resubmission.

## Optional ordinary-target conformance — separate scope

`target-failure-freeze-002`:
`5eb365f06cc57dd494640ca0c60211007a62afe0b50016378caa70054fd841be`.

This optional, separately approved profile has **two** selected `target-failure/revert-after-input` diagnostics (V2 then V1.1), signed nonce 61001/outer nonce 0, **14** setup transactions and two fresh chains. It must establish nonce consumption, actual inner transfer/revert/restoration, exact failure hash, ExecutionFailed, no strike/evidence/quarantine effects and direct vacancy of the would-be policy record. It is not silently appended to the primary ten. Both profiles are currently unapproved and unexecuted.

## Unsupported / remaining limits

Previously accepted replay evidence covers its own four actions; neither this new batch nor the descriptive catalog authorizes rerunning or merging it. The combined 14/16-action catalog has no execution grant. Third-party sender, wrong-chain/time, malformed/raw ABI, call/policy substitution, ordinary failures other than the defined mock, nonzero native transfers, residual allowance, arbitrary nonstandard/reentrant/gas-sensitive targets, other modules, admin recovery and threshold/overflow boundaries are not matched live cases here. Some have existing contract tests; mark unsupported live comparisons N/A rather than inventing results.

No Anvil execution occurred in this task. Actual EIP-1898/trace capture, security outcomes and incomplete-observation behavior must still be established by the separately approved real conformance. Complete PEC, whole-program NE and precise mining latency remain N/A. No research benchmark, publication claim, V1.2, push or merge is authorized.
