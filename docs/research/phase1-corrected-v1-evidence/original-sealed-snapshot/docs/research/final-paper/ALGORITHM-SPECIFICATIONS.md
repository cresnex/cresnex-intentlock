# Four source-derived algorithm specifications

The following accepted definitions are reproduced without changing their source evidence. They are descriptive specifications, not machine-checked proofs. See manuscript sections 6–9 and data/source-bindings.json.

# Source-derived paper algorithm definitions — paper-spec v1

**New paper terminology, not new contract implementations.** The user requested formal specifications for the existing components. This document prospectively assigns the labels below for manuscript organization. The prior 112-commit/local-document audit found no authoritative historical usage; these names must not be described as historical source names or evidence of novelty. Formal specification is not machine-checked formal verification or a production-security certificate.

| Paper label newly defined here | Proposed manuscript expansion | Existing implementation |
|---|---|---|
| SIVA | Signed Intent Verification Algorithm | V2 authentication/commitment-verification component |
| OBER | Ordered Bounded Execution and Rollback | V2 ordered isolated execution and outcome checks; “bounded” refers to declared counts and target-failure copying, not a universal per-target gas/memory bound |
| EBAQ | Evidence Binding and Agent Quarantine | V2 outer result classification, evidence/strike/quarantine component |
| SCOPE V1.1 | Existing accepted repository candidate name; no expansion invented | Frozen Swap membership-scan optimization |

The expansions are **newly assigned descriptive paper terms**, not independently established innovations. They add no permission or runtime logic. Publication should explicitly disclose this naming convention and retain exact source/build mappings.

## 1. Model and shared boundaries

Let `X=(m,C,P,sig)` be the manifest, ordered calls, policy and owner signature. Contract state is `S=(owner,agentState,U,V,T,B)`, where U is used intent nonces, V stored violation records, T quarantine threshold and B applicable successful-policy bookkeeping. Let W denote protected native/token balances, supplies, allowances and relevant target state. Environment Γ includes sender, account/chain identity, block/time, code and available gas.

`Ret(v,S',W')` denotes normal completion; `Rev(e)` denotes original EVM revert data. Reversion restores the reverted call frame’s state under EVM semantics. A completed, included outer transaction still changes the submitting EOA nonce and paid native fee; these envelope effects are not “unchanged protected state”. An outer OOG/revert can undo nonce/evidence/strike writes too. Persistence obligations are therefore conditional on outer completion, not promises under arbitrary resource failure.

Hashes/recovery are the actual pinned library operations. Binding/security reasoning assumes the declared cryptographic properties, trusted owner configuration and reviewed build; they are not proved here. Solidity decoder/library error behavior is preserved. Arbitrary gas-sensitive, reentrant, nonstandard or malicious token/target behavior is outside the small deterministic-mock equivalence model. This document specifies source behavior; it does not guarantee identical behavior for every EVM environment.

Original source: `contracts/src/CresnexIntentLockAccountV2.sol`; immutable validator `contracts/src/policies/Phase4PolicyValidator.sol`; types `contracts/src/IntentTypesV2.sol` and `contracts/src/interfaces/ICresnexIntentLockV2.sol`. The accepted isolated V1.1 account retains corresponding bodies, changing the immutable validator implementation/wiring and the reviewed Swap helper. Source identities are recorded in this package; baseline Git HEAD is not a committed candidate revision.

## 2. SIVA — verification relation

### Mapping, inputs and outputs

`_authenticate` (V2 lines 320–352), `hashExecutionCall`, `hashCalls` (177), `hashPolicy` (185), `hashIntent` (212), pinned ECDSA/EIP712 operations and validator `validateShape` (line 32). The enclosing `executeIntent` at 234 has `nonReentrant`/`whenNotPaused`; these modifiers are not silently moved into the internal view function.

`SIVA(S,Γ,X)` returns digest d or original `Rev(e)`. It is read-only with respect to contract state; it does **not** consume the intent nonce. Successful verification is not financial execution success.

```text
SIVA(S, Γ, m, C, P, sig):
    a := agents[Γ.sender]
    require Γ.sender == m.agent AND a.registered; require NOT a.quarantined
    require m.version == 2; require m.evidenceMode == 1
    require m.account == this AND m.owner == owner() AND m.chainId == chainid
    require validUntil > validAfter
    require validAfter <= timestamp <= validUntil
    require NOT U[m.nonce]
    require 1 <= |C| <= 16; require |C| <= 1 OR m.allowBatch
    require |P.assets| <= 8 AND |P.allowances| <= 8
    immutable_validator.validateShape(P, this)
    for c in C: require c.target != zero AND c.target != this
                require c.operation == Call
    require hashCalls(C) == m.callsHash
    require hashPolicy(P) == m.policyHash
    d := hashIntent(m)
    require ECDSA.recover(d, sig) == owner()
    return d
```

`require` abbreviates the original ordered checks/errors, not a single generic error. Decoder/ECDSA errors remain possible. Shape runs before commitments/signature recovery; do not reorder checks in pseudocode or implementation. `executeIntent` separately writes `U[m.nonce]=true` after SIVA returns.

### Contract and invariants

Under adequate resources, if `SIVA=Ret(d,S,W)`, every displayed predicate holds and d is the implemented typed commitment. No state is changed by the view component. On verification rejection, no target execution is initiated and the intent nonce remains unused. Collision resistance/signature assumptions support binding; no independent crypto proof is asserted. Tests cover failed owner/agent/domain/window/replay/binding/shape and malformed cases, but finite tests are not an exhaustive proof over arbitrary calldata.

Complexity: O(k+n+m+encoded byte lengths) endogenous hashing/loops for k calls, n assets, m allowances, plus fixed-model signature recovery and the validator’s applicable shape cost. Bounds on k/n/m do not make arbitrary calldata length or external behavior globally constant-cost. No primary NE/PEC count is certified by this decomposition.

## 3. OBER — isolated ordered execution relation

### Mapping, inputs and outputs

`executeIntent` lines 243–249 issues the external self-call; `executeIsolated` lines 298–318 enforces onlySelf, validates calls/stateful policy, snapshots and executes; `_validateStatefulPolicy` line 566; `_validateOutcomes` lines 791–840; `_boundedCall` lines 967–988; validator `validateCalls` line 225 / applicable `validateOutcome` line 268. Commented legacy `_validateModule`/outcome bodies are not executable mappings.

Input: authenticated C/P and the current isolated state, after the outer intent nonce write. Output: successful isolated state or original TargetCallFailed/PolicyViolation/other EVM failure to the self-call boundary. EBAQ handles that result outside this boundary.

```text
OBER(S, W, Γ, C, P):
    require msg.sender == this
    validator.validateCalls(C,P,this)
    validate applicable stateful policy
    snapshot native balance and each asset's account/recipient balance
    for i := 0 .. |C|-1, in order:
        ok, failureHash := boundedCall(C[i])
        if NOT ok: revert TargetCallFailed(i,failureHash)
    for native conditions: check spend and final balance
    for EVERY asset constraint i:
        spent := max(accountBefore[i]-accountAfter[i],0)
        received := max(recipientAfter[i]-recipientBefore[i],0)
        require spent <= maxSpend[i]
        require received >= minReceive[i]
        require accountAfter[i] >= minFinalBalance[i]
    for EVERY allowance: require finalAllowance <= maxFinalAllowance
    perform applicable validator module outcome checks
    return success
```

On any reverted isolated frame, its protected side effects are reverted according to EVM semantics; the outer nonce/evidence state is a different frame. To **measure** rollback, independently establish provisional effects and their failure provenance, not merely a flat final balance.

`_boundedCall` forwards current available gas via CALL, with exact target/value/data; failure hashing copies at most 256 return bytes plus the original size. It is not an independent fixed gas budget. The enclosing low-level self-call materializes its returned bytes; bounded target-failure copying must not be generalized into a bound on every revert-data allocation or all gas-sensitive paths.

### Invariants and complexity

Preserve onlySelf, signed target/order/value/operation, all required financial/recipient/allowance constraints and original failure phase. Successful execution satisfies every applicable checked rule under the declared token/state model. Early membership witnesses never replace later financial checks; repeated stricter constraints still apply. Outer completion/resource assumptions govern retained state.

Endogenous traversal is O(k+n+m) plus calldata/snapshot/return-data handling and all external target/token/validator costs. There is no universal O(k+n+m) bound on adversarial callee computation. Reverting inner state does not imply zero outer EOA fee/nonce effects.

## 4. EBAQ — outer result transition

### Mapping and outputs

V2 `executeIntent` lines 246–295; `agents` mapping 63; `violations` 65; threshold 73; `_decodePolicyViolation` 990–999; `_boundedBytesHash` 1001–1004; quarantine denial in `_authenticate` 328. Types/enums/events are in ICresnexIntentLockV2. Original owner-only threshold/reset/unquarantine APIs remain separate trusted administration.

Input: authenticated digest d, m/P, self-call `(ok,result)`, existing agent/record/threshold state and block context. Output: original `(success,evidenceHash)`, event(s) and permitted bookkeeping/containment transition, conditional on outer completion.

```text
EBAQ(d,m,P,ok,result,S,Γ):
    if ok:
        record applicable successful-policy bookkeeping
        emit IntentExecuted(d,agent,callsHash)
        return (true,0)
    if selector(result) != PolicyViolation:
        h := keccak256(abi.encode(d,callsHash,boundedBytesHash(result)))
        emit ExecutionFailed(d,agent,callsHash,h)
        return (false,h)  # no policy strike or V[h] added here
    code, inner := originalDecodePolicyViolation(result)
    strikes[agent] := original unchecked uint64 increment
    if strikes[agent] >= T:
        quarantined[agent] := true; emit AgentQuarantined
    h := keccak256(abi.encode(d,agent,code,P.module,callsHash,inner,
                             strikes,quarantined,block.number,block.timestamp))
    V[h] := original ViolationRecord with those fields
    emit IntentViolation(d,agent,code,P.module,h,strikes,quarantined)
    return (false,h)
```

The decoder requires the source’s 68-byte encoding and code range or follows its original PolicyModuleFailure/hash fallback. This is a source-faithful description, not a proof that arbitrary error injection is impossible. Ordinary target failure and policy violation must remain distinguishable; an ExecutionFailed hash alone is not a stored policy-violation record.

### Invariants and complexity

For a completed recognized policy-violation branch, bind record/event to digest, agent, module, calls, inner evidence, strike/quarantine and block context. From zero strikes/T=3 with no owner intervention, three such completions yield strikes 1/2/3 and quarantine; a new otherwise-valid intent is denied before its intent nonce use. Verify prior records persist after later steps. EOA nonce/fees still advance for included denial transactions.

Do not invent an unbounded strike theorem: the implementation uses unchecked uint64 increment. Do not claim persistence under outer OOG/revert. Valid fixed-size policy records involve bounded local fields, but malformed-result fallback can hash full result bytes and outer result allocation costs are not universally bounded. `_boundedBytesHash` bounds its prefix handling, not all previously incurred allocation. No complete PEC/NE or gas guarantee follows.

## 5. SCOPE V1.1 — unchanged fourth algorithm

Use the accepted frozen specification. At the specific Swap helper arguments, `_hasToken(A,I) AND _hasAsset(A,O,UINT256_MAX,R,0)` equals an input-token witness AND an output-token/recipient witness. For n<=8, one calldata scan with stride160/recipient+64 maintains two local bits; return true iff both bits are set. Every structural canonicality check dominates it; n>8 standalone fallback uses original searches; account count bounds are unchanged.

Prefix invariant: after k entries bit0 iff the input witness occurred in that prefix; bit1 iff the output/recipient witness occurred. Initialization, OR updates and early termination establish Boolean equivalence under frozen ABI/build/control-flow assumptions. Complexity remains O(n), O(1) auxiliary state, max eight optimized account entries. It is not cross-call/phase/transaction caching. Source/test evidence and gas observations do not establish arbitrary gas-sensitive whole-program equivalence, novelty or certified primary NE/PEC.

## 6. Implementation/test correspondence and status

`algorithm-test-matrix.csv` and `test-evidence.json` bind all four definitions to existing source functions and passing records in the accepted 551-pass/one-optional-skip regression output. Authentication/binding/replay tests support SIVA obligations; ordered/financial/target-failure/onlySelf tests support OBER; retained-record/strike/quarantine tests support EBAQ; shape/ABI/duplicate/fallback tests support SCOPE. These tests were historically run under the frozen build; this readiness package checks their source/result correspondence and does not relabel them as new named-algorithm experiments.

Classification: **implemented components with newly assigned descriptive paper specifications**, not historically named algorithms or machine-verified new contributions. New exact security fixtures are offline-prepared and unexecuted. Matched live rollback/evidence/quarantine certification remains missing; source specification is not such a measurement. Literature/novelty review and author adoption of the terminology remain manuscript tasks.
