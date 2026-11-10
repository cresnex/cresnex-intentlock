# SIVA / OBER / EBAQ: independent code-to-algorithm naming audit

**Offline audit, separate from the validation measurements.** No algorithm definition, acronym expansion or novelty claim is created here. Source mappings and pseudocode below describe real implemented V2 components; assigning those components to the user’s three labels remains an author-confirmation question.

## Audit result and scope

`algorithm-history-audit.json` records searches of **112 unique commits reachable from local refs**, historical README/docs/system-artifact and implementation/script paths, and current project text excluding the new mapping/review documents and generated artifacts. There were **zero historical exact-label matches and zero current exact-label matches** for SIVA, OBER or EBAQ in that scope. Source hashes and commit list are retained.

This does not prove the names have never existed in an external paper, private notes, binary document or remote-only history. It means no authoritative name/specification-to-code mapping was found in the available searched repository evidence. Thus:

| Label | Formal name/specification support | Implemented component that can be described without adopting the label | Classification |
|---|---|---|---|
| SIVA | No authoritative expansion, formal definition or explicit source mapping found | Signed-intent authentication and commitment verification | **Unsupported as an established repository label**; component mapping below is descriptive/provisional only |
| OBER | Same | Ordered isolated execution, outcome checks and bounded failure-data handling | **Unsupported as an established repository label**; component mapping descriptive/provisional only |
| EBAQ | Same | Policy-violation evidence recording, strike progression and quarantine | **Unsupported as an established repository label**; component mapping descriptive/provisional only |

None is established as a separately named formal algorithm or novel contribution by naming alone. Author-approved definitions and mapping review are required before manuscript sections assert “SIVA implements X”, “OBER proves Y” or “EBAQ was evaluated”. Do not retroactively relabel old measurements as per-algorithm evaluations.

## 1. SIVA label: descriptive authentication-component candidate

### Exact implemented mappings

All below are in `contracts/src/CresnexIntentLockAccountV2.sol`:

- `hashCalls` line 177; `hashPolicy` line 185; `hashIntent` line 212.
- `executeIntent` line 234 invokes `_authenticate`, then writes the intent nonce at line 241.
- `_authenticate` lines 320–352 is an **internal view** function, not a standalone state-mutating algorithm entry point.
- It calls immutable `Phase4PolicyValidator.validateShape` in `contracts/src/policies/Phase4PolicyValidator.sol` line 32 and uses pinned OpenZeppelin `ECDSA.recover`/EIP-712 support.

These are exact code mappings for the **descriptive component**, not an authoritative mapping of the SIVA name. The frozen isolated V1.1 account retains the corresponding authentication body; its validator shape helper differs only in the reviewed SCOPE path.

### Inputs / outputs

Inputs: manifest m, ordered calls C, policy P, owner signature, sender/account/chain/time and owner/agent/nonce/configuration state. Output: typed intent digest if checks pass, otherwise the original revert; the helper itself does not consume the nonce. The enclosing account consumes the intent nonce after successful authentication, provided outer execution does not later revert.

### Source-derived pseudocode (not a new named specification)

```text
AUTH_COMPONENT(m, C, P, signature):
    read agent state for msg.sender
    reject sender/registration/quarantine mismatch
    reject wrong version, evidenceMode, account, owner or chain
    reject invalid/not-yet-valid/expired validity window
    reject used intent nonce; invalid call count/batch mode
    reject excessive asset/allowance counts
    immutable_validator.validateShape(P, this_account)
    for each ordered call: reject zero/self target or unsupported operation
    reject hashCalls(C) != m.callsHash
    reject hashPolicy(P) != m.policyHash
    digest := hashIntent(m)  # existing typed domain/commitment
    reject recover(digest,signature) != current owner
    return digest
# enclosing executeIntent then sets usedNonces[m.nonce] = true
```

Order matters: shape validation occurs **before** commitment comparison and owner recovery. The helper does not imply successful financial execution. The outer executeIntent modifiers nonReentrant/whenNotPaused are separate from this internal view helper and must not be attributed to its pseudocode. A valid owner signature alone does not bypass agent, nonce, shape or binding checks.

### Conditional preservation obligations and tests

Same sender/domain/window/nonce/batch/count rules; unchanged ordered-call and policy binding; auth rejection leaves intent nonce and protected contract state unchanged. Included reverted transactions still advance the submitting EOA nonce/pay gas. No cache survives policy/transaction boundaries.

Evidence anchors: `contracts/test/unit/CresnexIntentLockAccountV2.t.sol::testAuthenticationAndMalformedPolicyFailuresDoNotStrikeOrConsumeNonce`, `testBatchBindsOrderAndAggregateOutcome`, `testReplayExpiryQuarantineAndOwnerControls`; `contracts/test/research/ScopeV11.t.sol::testScopeWrongOwnerSignature`, `testScopeUnauthorizedAgent`, `testScopePolicySubstitutionRejected`, `testScopeOrderedCallsRemainBound`, `testScopeReplay`. These are component/regression tests, not tests labelled SIVA. No new authentication attack cohort is executed in the present 12-action batch.

## 2. OBER label: descriptive ordered-isolation component candidate

### Exact implemented mappings

`CresnexIntentLockAccountV2.sol::executeIntent` lines 243–255 creates the external self-call and distinguishes successful versus failed isolated execution. `executeIsolated` lines 298–318 is **external onlySelf**; `_validateStatefulPolicy` line 566 handles applicable stateful modules; `_validateOutcomes` lines 791–840 checks financial conditions; `_boundedCall` lines 967–988 performs each target call and bounds copied failure data. `Phase4PolicyValidator.validateCalls` line 225 and optional `validateOutcome` line 268 supply module-specific checks.

Do not cite the old commented-out `_validateModule` / legacy helper blocks as executable implementations. The source retains historical comments beside the live immutable-validator path.

### Inputs / outputs

Inputs: authenticated ordered calls and policy, isolated account state and permitted mock/target behavior. Successful output: completed target effects satisfying every applicable postcondition. Failure output: original `TargetCallFailed` or `PolicyViolation` revert to the enclosing self-call boundary. Outer handling determines nonce/evidence/strike behavior separately.

```text
ISOLATED_EXECUTION_COMPONENT(C, P):
    require msg.sender == this_account
    immutable_validator.validateCalls(C,P,this_account)
    validate applicable stateful policy
    snapshot native balance and each required account/recipient token balance
    for call in C, in signed order:
        ok, failureHash := boundedCall(call)
        if not ok: revert TargetCallFailed(index,failureHash)
    validate native spend/final balance
    for every asset constraint:
        compute nonnegative spend/recipient gain from its snapshots
        enforce maxSpend, minReceive and minFinalBalance
    for every allowance constraint: enforce maxFinalAllowance
    perform applicable additional module outcome checks
    return successfully
```

`_boundedCall` uses EVM CALL with current available gas, target/value/data; it does **not** impose a fixed independent per-target gas budget. On failure it copies at most MAX_REVERT_DATA_COPY (256) bytes and hashes the original returndata size together with that bounded prefix. “Bounded” here must not be misreported as universal resource or arbitrary gas-sensitive-target equivalence.

### Conditional obligations and tests

Preserve signed order/target/value/operation, self-call access control, every financial/recipient/allowance check and atomic rollback of inner effects on failure. Early shape witnesses cannot skip later stricter constraints. Nonstandard/gas-sensitive/OOG targets remain explicit limitations. A rollback claim requires observed provisional effects and relevant state restoration, not a final rejection label alone.

Tests: original `testSwapBlocksOverspendInsufficientOutputWrongRecipientAndUnlimitedApproval`, `testOrdinaryTargetFailureConsumesNonceWithoutStrike`, `testRemovingAgentPreservesStrikeHistoryAndOnlySelfIsEnforced`; V1.1 differential `testScopeOverspendRollbackEvidence`, `testScopeWrongRecipientRollbackEvidence`, `testScopePostconditionCannotReuseShapeDecision`, `testScopeTargetFailure`, `testScopeAllowancePostconditionPreserved`; readiness `testRepeatedMatchesKeepEveryFinancialPostcondition`. The present batch covers success/structural rejection only and adds no live rollback certificate.

## 3. EBAQ label: descriptive evidence/containment component candidate

### Exact implemented mappings

`CresnexIntentLockAccountV2.sol`: `agents` mapping line 63; `violations` line 65; `quarantineThreshold` line 73; `executeIntent` failure handling lines 252–295; `_decodePolicyViolation` lines 990–999; `_boundedBytesHash` lines 1001–1004; quarantine denial in `_authenticate` line 328. Agent/ViolationRecord types and violation codes are defined in `contracts/src/interfaces/ICresnexIntentLockV2.sol`. Owner-only threshold/reset/recovery APIs remain original and outside the no-owner-intervention sequence model.

### Inputs / outputs

Inputs: already-authenticated intent digest/manifest, isolated call success/result bytes, original agent/threshold state and block context. Output: original success/failure return/event and, only for the recognized policy-violation branch, stored violation record plus strike/quarantine changes. The intent nonce was written before isolated execution; an outer catastrophic revert can still roll back all state, so persistence is conditional on outer completion.

```text
OUTER_RESULT_COMPONENT(digest, m, P, isolated_ok, result):
    if isolated_ok:
        record applicable successful-policy bookkeeping
        emit IntentExecuted; return (true, zero_hash)
    if result selector != PolicyViolation:
        h := hash(digest, callsHash, boundedBytesHash(result))
        emit ExecutionFailed; return (false, h)
        # no policy strike / stored policy-violation record added here
    code, innerEvidence := decodePolicyViolation(result)
    # invalid length/code follows original PolicyModuleFailure fallback
    increment agent.strikes under original uint64/unchecked semantics
    if strikes >= threshold:
        set quarantined; emit AgentQuarantined
    h := hash(digest, agent, code, module, callsHash, innerEvidence,
              strikes, quarantined, block.number, block.timestamp)
    store violations[h] with those original bound fields
    emit IntentViolation; return (false, h)
```

### Conditional obligations and tests

Keep authentication failures, ordinary target failures and policy violations distinct. Under the frozen threshold 3, initial zero strikes and no intervening owner changes, three completed policy violations yield strikes 1/2/3 and quarantine; later execution is denied without consuming a new intent nonce. Verify all retained records survive later steps. Event labels alone are not containment evidence. The source’s unchecked increment must not be transformed into an invented unbounded-counter proof; owner operations, overflow/resource assumptions and gas failures need explicit scope.

Tests: original `testOrdinaryTargetFailureConsumesNonceWithoutStrike`, `testReplayExpiryQuarantineAndOwnerControls`, `testRemovingAgentPreservesStrikeHistoryAndOnlySelfIsEnforced`; V1.1 differential `testScopeOverspendRollbackEvidence`, `testScopeQuarantineRetainsEvidenceAndDenies`, `testScopeTargetFailure`. These establish bounded tested behavior, not universal formal EBAQ guarantees. No additional evidence/quarantine security sequence is executed in this validation batch.

## Manuscript disposition

The implemented authentication, ordered isolation/outcomes and evidence/containment mechanisms can be described accurately now under descriptive headings and exact source anchors. **The labels SIVA/OBER/EBAQ remain unsupported as established formal algorithm names in searched evidence.** If the author confirms those intended correspondences, version the definitions, review pseudocode/phase boundaries/invariants against these anchors and classify the naming as descriptive unless stronger original specification/proof exists. Naming alone supplies no novelty, independence or per-algorithm gas measurement.

Complete PEC, whole-program NE and precise mining latency remain N/A. This audit authorizes no source changes, new attack cohorts or research execution beyond the separately approved validation batch.
