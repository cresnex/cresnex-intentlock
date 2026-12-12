# Cresnex IntentLock: bounded evidence for signed intent and outcome enforcement

**Manuscript evidence draft, 12 December 2026.** The account is security-critical research code, not a production custody system. This document reports local observations with exact denominators. SIVA, OBER, and EBAQ are descriptive names for parts of one account execution path, not independently proven novel algorithms. The implementation of interest is the V2 account; controlled toggles and comparison fixtures live under `contracts/research`.

## Abstract

IntentLock binds an ordered call list and a financial policy to an owner-signed EIP-712 intent, rejects used nonces, executes targets inside an external self-call, and evaluates measured postconditions before the isolated frame can commit. A policy violation reverts that frame while the outer frame can preserve a nonce, evidence, and an agent strike. In a frozen, local 12-scenario matched comparison, baseline, adapted per-transfer TOU, and OBER prevented 0/4, 1/4, and 4/4 observed account-spend violations, respectively; false positives were 0/6, 1/6, and 0/6. A separate frozen OBER-on/off evaluation prevented 10/10 versus 0/10 in-scope violations, with 0/9 false positives in either arm. These are deterministic mock-policy results, not estimates for real exploits. An attempted direct historical Trace2Inv comparison stopped at an eligibility gate: 0/27 incidents met the account-level threat-model requirement, and no historical EVM cases were replayed.

## 1. System and trust boundaries

The owner registers an agent and signs a manifest binding account, chain, agent, validity window, nonce, ordered calls, and policy. The agent submits the exact tuple. The account checks the signature and schema, consumes the nonce, and calls its own `onlySelf` execution entry. A stateless, immutable Phase 4 validator checks policy shape and module call semantics. The isolated frame measures balances and allowances around ordered target calls; a policy violation reverts target state. The outer frame classifies the revert and records evidence and containment state. Ordinary target failures return an `ExecutionFailed` event without a policy strike. The SDK and browser are submission/observation clients, not on-chain authorities. [V2 source](../../contracts/src/CresnexIntentLockAccountV2.sol); [validator](../../contracts/src/policies/Phase4PolicyValidator.sol); [architecture guide](../../docs/architecture.md).

```mermaid
flowchart LR
    O[Owner] -->|register agent; sign EIP-712 intent| P[Signed manifest, ordered calls, policy]
    A[Registered agent] -->|submit exact package| X[V2 account outer frame]
    P --> X
    X -->|SIVA + nonce check and consume| I[onlySelf isolated frame]
    I -->|shape and call checks| V[Immutable Phase 4 validator]
    I -->|ordered ordinary calls| T[External targets and tokens]
    T -->|balance and allowance observations| I
    I -->|success or revert result| X
    X -->|success event or failure evidence / strike / quarantine| R[On-chain records and events]
    R --> C[SDK / browser / indexer]
```

The validator is deployed by the account constructor; target contracts and tokens are untrusted. The account performs no arbitrary `delegatecall` or upgrade dispatch in the tested V2 path. A true transaction-level out-of-gas or outer revert can also revert the evidence frame.

![Standalone source-derived system architecture](figures/architecture.svg)

### Mechanism pseudocode

The pseudocode abstracts exact ABI encoding and module-specific policy rules while preserving V2 ordering. Source anchors: [hashing and authentication](../../contracts/src/CresnexIntentLockAccountV2.sol), [isolated execution](../../contracts/src/CresnexIntentLockAccountV2.sol), and [policy validator](../../contracts/src/policies/Phase4PolicyValidator.sol).

```text
SIVA(manifest m, calls C, policy P, signature sig, caller):
    require caller == m.agent and agent is registered and not quarantined
    require version, account, owner, chain, validity window, evidence mode valid
    require 0 < |C| <= MAX_CALLS; require batch permission when |C| > 1
    require policy array bounds, policy shape, target addresses, CALL operations
    require m.callsHash == hash(length and ordered hashes of every target/value/data/operation)
    require m.policyHash == hash(module, all asset and allowance constraints,
                                 native limits, module data)
    digest := EIP712_domain_hash(m)
    require ECDSA.recover(digest, sig) == owner
    return digest

REPLAY AND ENTRY(m, C, P, sig):
    digest := SIVA(m, C, P, sig, msg.sender)   // checks usedNonces[m.nonce] == false
    usedNonces[m.nonce] := true                 // before isolated self-call
    (ok, result) := address(this).call(executeIsolated(C, P))
    if ok: record successful stateful policy use; emit IntentExecuted; return (true, 0)
    else: return EBAQ(digest, m, P, result)

OBER / executeIsolated(C, P), callable only by this account:
    validate signed calls and stateful policy restrictions
    snapshot native, configured account and recipient token balances
    for each call in signed order: execute bounded ordinary CALL; revert on target failure
    compare final native balance, configured asset balances, recipient receipts,
            allowances, and applicable module-specific outcomes against signed P
    on violation: revert PolicyViolation(code, innerEvidence)
    // EVM reverts the whole isolated frame, including earlier target effects

EBAQ(digest, m, P, revertData):
    if revertData is not PolicyViolation:
        emit ExecutionFailed(digest, agent, callsHash, bounded_failure_hash)
        return (false, failure_hash)           // no strike
    decode policy violation code and inner evidence
    increment agent strikes; quarantine when threshold is reached
    bind digest, agent, code, module, callsHash, inner evidence, strike state,
         block number and timestamp into evidenceHash
    store ViolationRecord[evidenceHash]; emit IntentViolation
    return (false, evidenceHash)
```

The nonce is single-use even when an authenticated inner execution fails. V2 also has module-specific successful-payment registries and owner cancellation controls; these are additional replay/budget state, not substitutions for the intent nonce. This pseudocode describes V2; V1 classifies failures differently.

## 2. Threat model and assumptions

The in-scope adversary is a registered agent or hostile target attempting a state change contrary to an **owner-signed, expressible** account policy. The owner signing key, policy choice, EIP-712 domain, and account deployment are trusted. The agent cannot forge the owner signature; targets and token return values are untrusted. Outcome enforcement relies on the observed token/native balances and allowances corresponding to meaningful state. Nonstandard token accounting, lying balance readers, unlisted assets, external victim balances, oracle manipulation outside a signed module rule, compromised owner keys, and protocol-wide invariants outside the account's observation set are not covered by a generic account-spend claim. Adequate gas is needed for the outer failure handler to persist evidence. The test fixtures use deterministic local state and are not deployed production protocols.

## 3. Study register and methods

| Evidence class | Study | Design and unit | Appropriate use |
|---|---|---|---|
| Final controlled comparison | [Matched TOU–OBER](../../reports/matched-tou-ober-confirmatory/validation-report.md) | Frozen 12 scenarios × A/B/C; four baseline-realized in-scope spend violations, six controls, one third-party effect, one ordinary target failure; snapshot-restored paired starts; common signed account path; only B enables adapted token-hook TOU, only C enables OBER | Primary bounded three-arm result |
| Confirmatory OBER evaluation | [Final IntentLock audit](../../reports/confirmatory-intentlock/final-validation-report.md) | Frozen 23 cases × OBER off/on; 10 valid in-scope violations, nine controls, one valid out-of-scope harm, one invalid out-of-scope scenario, and separate failure/no-op cases; one deterministic run | Independent bounded OBER on/off result, never pooled with matched study |
| Paired ablation | [OBER outcome ablation](../../reports/ober-outcome-ablation/validation-report.md) | 15 reused cumulative cases × outcome enforcement off/on; 10 violations and five controls | Mechanism attribution for cumulative post-execution rollback; not new independent attacks |
| Prior adapted baseline | [60-case adapted TOU workload](../../reports/adapted-tou-ober-workload-validation.md) | 60 designed configurations × two unmatched authorization implementations; 30 signed-policy violations and 30 controls | Prior descriptive adapted-method evidence; confounded as a strict matched comparison |
| Exploratory control-flow comparison | [ContractGuard Phase 4](../../reports/contractguard-phase4/validation-report.md) | 16 local mock scenarios × six research arms; nine financial violations, six controls; one additional case outside these denominators | Exploratory adapter evidence only; manually tagged paths, not ContractGuard reproduction |
| Historical screening | [Trace2Inv eligibility report](../../reports/trace2inv-final-confirmatory/final-validation-report.md) | 42 subject JSONs, 27 unique incident transactions; zero eligible for direct IntentLock account-level replay | Feasibility result only; historical EBR undefined |
| Published literature | [Chen et al., FSE 2024, Table 5](https://www.cs.toronto.edu/~fanl/papers/trace2inv-fse24.pdf) | Trace2Inv, 42 victim contracts and 27 distinct exploits | Context only; different threat model and denominator |

### Workload rules and metrics

The matched primary study uses signed `maxSpend` as the policy oracle, and the baseline arm's measured net account debit establishes whether each in-scope case actually violates it. A prevention requires no prohibited final debit; a compliant false positive is a rejected baseline-successful control. Net spend is the account-balance decrease, so same-token inflow offsets outflow for this specific policy. Four violation mechanisms are: a 101 transfer against historical/signed 100, a 60 transfer against signed 50 and historical 100, two 60 transfers against signed 100, and 110 outflow with 20 inflow against signed 50. Controls test equality, below-bound, higher owner cap, cumulative equality, and 110 outflow with 60 inflow. An unrelated holder rebase is reported separately, as is an ordinary target revert. [Frozen protocol](../../reports/matched-tou-ober-confirmatory/protocol.json); [raw trace](../../reports/matched-tou-ober-confirmatory/raw-trace.txt).

The B-arm TOU profile is `max([40,75,100]) = 100` or `max([40,80,120]) = 120`. The research ERC-20 hook rejects each outgoing transfer whose amount exceeds the learned maximum; it does not aggregate transfers and does not recreate Trace2Inv's parser, function/type grouping, instrumentation, or original historical training data. The hook has an unrestricted configuration setter and is a controlled fixture, not a deployable guard. [Semantics audit](../../reports/matched-tou-ober-confirmatory/tou-semantics-audit.md); [fixture source](../../contracts/research/MatchedTOUFixture.sol).

For the separate confirmatory OBER study, the frozen seed generates boundary cases with deliberate above/at/below relations and includes hostile-token mechanisms. The one invalid spoofed-balance case targeted `address(0)` and reverted before realizing its planned effect; it remains in the 46-row record and outside both prevention denominators. The valid third-party rebase reduced victim balance 100 to 40 and was accepted by OBER. [Frozen protocol](../../reports/confirmatory-intentlock/frozen-protocol.json); [audited observations](../../reports/confirmatory-intentlock/audited-observations.csv).

All rates below are exact observed proportions, without confidence intervals or population inference. A case is the unit; paired arms and repeated Foundry execution do not add independent cases. A successful outer EVM transaction can return `(false, evidence)` from `executeIntent`; receipt status alone is insufficient to classify policy success.

## 4. Results

### Final controlled matched TOU–OBER comparison

| Metric | A: common baseline | B: adapted TOU | C: OBER |
|---|---:|---:|---:|
| In-scope policy violations prevented | 0/4 (0%) | 1/4 (25%) | 4/4 (100%) |
| Compliant controls rejected | 0/6 (0%) | 1/6 (16.67%) | 0/6 (0%) |
| Compliant controls successful | 6/6 | 5/6 | 6/6 |
| Observed post-execution policy rollbacks | not applicable | not applicable | 4/4 |
| Valid out-of-scope third-party effects prevented | 0/1 | 0/1 | 0/1 |

![Exact matched-study counts](figures/matched-comparison.svg)

All 36 observations used the same account source, agent, owner key, nonce value per case, signed semantics, validator path, and matched measured starting balances; account addresses and corresponding EIP-712 signatures differ. The trace contains 36 `executeIntent`, `executeIsolated`, signature-recovery, and `validateCalls` frames. The test emits `prechecksPassed` and `targetReached` as literal `true`; passing `expectCall` assertions and the raw call trace, rather than those flags alone, support target entry. Four C-arm policy violations occur after target execution and restore measured account and recipient balances while recording a `MaxSpendExceeded` violation and one strike. Router balance is not part of the stored observation schema, so “all state restored” is broader than the measured balance claim. Nonce consumption is observed; exact replay denial is established by separate account tests, not this comparison. [Independent audit context](../../reports/matched-tou-ober-confirmatory/validation-report.md); [test source](../../contracts/test/research/MatchedTOUOBERConfirmatory.t.sol).

### Separate confirmatory OBER evaluation

| Metric | OBER off | OBER on |
|---|---:|---:|
| Valid in-scope policy violations prevented | 0/10 | 10/10 |
| Compliant false positives | 0/9 | 0/9 |
| Compliant successes | 9/9 | 9/9 |
| Post-execution policy rollbacks | 0 | 10 |
| Valid out-of-scope harms prevented | 0/1 | 0/1 |

![Exact confirmatory OBER counts](figures/confirmatory-ober.svg)

The ten violations comprise eight cumulative boundary cases, one fee-on-transfer short receipt, and one residual allowance. The enabled arm's ten in-scope cases reached target execution, then rolled back with policy evidence. The false-return no-op is a separate semantic target failure, and the malformed spoofed-balance scenario is a retained invalid case. Neither is counted as a prevented attack or compliant false positive. [Independent audit](../../reports/confirmatory-intentlock/final-validation-report.md); [result JSON](../../reports/confirmatory-intentlock/audited-results.json).

### OBER outcome ablation, reused cumulative workload

| Metric | OBER disabled | OBER enabled |
|---|---:|---:|
| Cumulative signed-policy violations prevented | 0/10 | 10/10 |
| Compliant controls rejected | 0/5 | 0/5 |
| Compliant controls successful | 5/5 | 5/5 |

![Exact ablation counts](figures/ober-ablation.svg)

All ten violation trials reached target transfers in both arms. The disabled arm retained debit and recipient credit; the enabled arm returned `MaxSpendExceeded`, one strike and evidence, with measured token balances restored. The 15 scenarios are reused from the prior workload, so this is a mechanism control rather than 15 new independent observations. [Ablation trace](../../reports/ober-outcome-ablation/raw-trace.txt); [result JSON](../../reports/ober-outcome-ablation/results.json).

### Prior adapted baseline: 60-case TOU comparison

| Adapted TOU | V2 account | Interpretation |
|---:|---:|---|
| 10/30 signed-policy violations prevented; 5/30 controls rejected | 30/30 prevented; 0/30 rejected | Authorization and precheck paths differ; 20 V2 single-transfer violations were rejected before execution, so 30/30 is not 30 OBER rollbacks. Ten cumulative violations reached OBER. |

The prior 60-case workload has ten historical-bound excess attacks, ten owner-limit-below-history attacks, and ten cumulative attacks, with 30 deliberately selected controls. Its TOU and V2 arms do not share authorization mechanisms. These are synthetic policy-violation configurations, not demonstrated exploit transactions. [Prior adapted results](../../reports/adapted-tou-ober-workload-results.json).

### Exploratory control-flow evidence: ContractGuard-inspired Phase 4

| Adapted path arm E | Path plus outcome arm F | Other research arms | Interpretation |
|---:|---:|---:|---|
| 6/9 financial cases prevented; 1/6 controls rejected | 9/9 prevented; 1/6 rejected | A/B: 0/9; C/D: 9/9 | Manually tagged mock paths; six-arm rates do not estimate faithful ContractGuard performance. |

The Phase 4 six-arm study measures adapted path instrumentation and account outcomes. Its E/F Anvil gas receipts cover only three swap pairs and mix success/failure outcomes. Foundry suite gas is not transaction gas; the receipt sample cannot support a general overhead estimate. [Phase 4 results](../../reports/contractguard-phase4/validation-report.md); [Phase 4 receipts](../../reports/contractguard-phase4/receipt-gas.csv).

### Published literature, kept separate

[Chen et al., “Demystifying Invariant Effectiveness for Securing Smart Contracts,” FSE 2024, Table 5, page 79:14](https://www.cs.toronto.edu/~fanl/papers/trace2inv-fse24.pdf#page=14) report Trace2Inv on 42 victim contracts and 27 distinct historical exploits. Visual inspection of the original PDF places the following values under the **TOU** column, the second column in the Money Flow group:

| Published Trace2Inv TOU metric | Table 5 value |
|---|---:|
| Contracts applied | 34/42 |
| Contracts protected | 22/42 |
| Hacks blocked | 17/27 |
| Average false-positive rate | 0.4% |

The adjacent **TIU** column reports 6/27 hacks blocked and 0.7% average false positives; those values were previously misattributed to TOU through PDF text extraction. These historical percentages cannot be juxtaposed as a matched effect estimate with IntentLock's synthetic account-policy rates. The repository's [historical eligibility screen](../../reports/trace2inv-final-confirmatory/final-validation-report.md) records 0/27 incidents eligible for direct account-level replay; historical IntentLock EBR is undefined, not 0%.

## 5. Threats to validity

**Construct and selection:** The principal workloads target known semantic differences between a per-transfer learned maximum and an owner-signed net account bound. They are deterministic configurations, not a random sample of independent exploit mechanisms. Three synthetic values per TOU profile do not emulate production historical training. The policy oracle is the signed account policy; a badly chosen or incomplete owner policy may allow unwanted behavior.

**Internal:** The matched comparison uses three distinct account addresses and signatures. Snapshot restoration equalizes recorded starting balances but does not establish byte-for-byte identity of every global state field. Its precheck/target booleans are hardcoded event fields; the trace and passing call expectations provide stronger support. The measured rollback schema omits router balance. The confirmatory hostile-balance scenario with frozen zero-address calldata did not execute its intended effect and is excluded with an explicit reason. A pre-freeze smoke invocation weakens a strict blinded preregistration claim for the matched comparison. Hashes verify current bytes, not an independently trusted freeze timestamp.

**External and ecological:** Mock ERC-20s, routers and targets omit live protocol complexity. Unrelated holder losses are a demonstrated out-of-scope miss; malicious balance reporting was not successfully exercised by the invalid confirmatory case. No historical exploit was replayed under the IntentLock threat model. Adapted TOU and adapted ContractGuard are not faithful reproductions. No production deployment, formal proof, or universal exploit blocking claim follows.

**Performance:** The matched and confirmatory comparisons have no transaction-receipt gas measurements. Phase 4's six E/F receipts concern three swaps only and mix application outcomes. Foundry suite gas includes harness work and cannot estimate deployment, training, live execution, or generalized overhead.

## 6. Reproduction and artifact identity

Run from the repository root into `/tmp` or another new destination; the commands below do not overwrite preserved evidence. The frozen protocols have source-hash checks, so replay requires the same source bytes and toolchain. A replay is a new execution and may have different trace bytes even when the observations agree.

```sh
python3 reports/manuscript-evidence-2026-12-12/verify_package.py

forge test --root contracts --out /tmp/intentlock-matched-out \
  --cache-path /tmp/intentlock-matched-cache \
  --match-path test/research/MatchedTOUOBERConfirmatory.t.sol -vvvv \
  > /tmp/intentlock-matched-trace.txt 2>&1
python3 scripts/collect_matched_tou_ober.py \
  /tmp/intentlock-matched-trace.txt \
  reports/matched-tou-ober-confirmatory/protocol.json \
  /tmp/intentlock-matched-collected

forge test --root contracts --out /tmp/intentlock-confirmatory-out \
  --cache-path /tmp/intentlock-confirmatory-cache \
  --match-path test/research/ConfirmatoryIntentLockEvaluation.t.sol -vvvv \
  > /tmp/intentlock-confirmatory-trace.txt 2>&1
python3 scripts/audit_confirmatory_intentlock_results.py \
  /tmp/intentlock-confirmatory-trace.txt \
  reports/confirmatory-intentlock/frozen-protocol.json \
  /tmp/intentlock-confirmatory-audit
```

The frozen confirmatory collector is expected to reject the invalid spoofed-balance case. The post-run audit script retains it. To replay the ablation, use the exact collector arguments in its [validation report](../../reports/ober-outcome-ablation/validation-report.md); keep output paths distinct from the frozen files. The historical screening [report](../../reports/trace2inv-final-confirmatory/final-validation-report.md) includes a read-only eligibility check, not an EVM replay.

The matched and confirmatory protocols record Foundry **1.10.1** (`7c15a1dd0ca75f2b4d6d7961ac55aacbe5cf6378`) and Solidity **0.8.26**. Vendored package metadata lists OpenZeppelin Contracts **5.3.0** and forge-std **1.9.7**; the exact vendored source bytes, rather than package labels alone, are bound by the relevant frozen source hashes. Current local Node is **22.23.4**, npm **10.9.9**; neither is required for the Foundry comparisons. `scripts/paper/toolchain-lock.json` belongs to an older paper collection and lists Foundry 1.7.1; it is not the toolchain record for these final runs. Solidity compilation settings are in [foundry.toml](../../contracts/foundry.toml). The package manifest provides SHA-256 for the frozen protocols, traces, result files, research sources, and generated figures. Selected immutable evidence identifiers are:

| Evidence | SHA-256 |
|---|---|
| Matched protocol | `b86480e4f332a6496fe9940315f161469649cca76e8ba72d01842b94142a32ce` |
| Matched raw trace | `31e376d94fe7ab7aa1e08722d858c8539254a80be7e76dfedaa2b5bf01be07a7` |
| Confirmatory OBER protocol | `40bb28677661b771fae220336524a38d377d6a4c111ad17f889e72c550cabad0` |
| Confirmatory OBER raw trace | `e9785e28a0dbecffbe2d4f652949bdb51bbc8dde3c99ea8ffa9df73a0ccd451e` |
| Ablation raw trace | `f2e3755d7f5963f50dfe40e1a4ba276082978603cf86c4c3da03713e1108e7f3` |
| Prior adapted 60-case raw trace | `9863c443a79979d7b86f947ec5753df0aeff4e6d25cccc4ae9f711a77a3acbc3` |
| Historical screen | `b2f45da0dc74c5003a0f6a609b42f403789e2167c48fcf7558fc5e774576efcf` |

## 7. Claim-to-evidence traceability

| Claim ID | Manuscript claim | Primary evidence | Verification or boundary |
|---|---|---|---|
| C1 | Signed ordered calls and policy are authenticated before nonce mutation | [V2 source](../../contracts/src/CresnexIntentLockAccountV2.sol), `hashCalls`, `hashPolicy`, `_authenticate`, `executeIntent` | Signature/domain/tamper tests are separate from matched efficacy |
| C2 | One nonce is consumed before the isolated call | [V2 source](../../contracts/src/CresnexIntentLockAccountV2.sol), [matched trace](../../reports/matched-tou-ober-confirmatory/raw-trace.txt) | 36/36 matched nonce observations; exact replay denial is not a matched-run trial |
| C3 | Policy violation rolls back target effects but preserves outer evidence | [V2 source](../../contracts/src/CresnexIntentLockAccountV2.sol), [matched observations](../../reports/matched-tou-ober-confirmatory/observations.csv), [raw trace](../../reports/matched-tou-ober-confirmatory/raw-trace.txt) | Four C-arm account/recipient restorations, four policy records; unmeasured global state excluded |
| C4 | Matched adapted TOU prevents 1/4 and OBER 4/4 | [Matched protocol](../../reports/matched-tou-ober-confirmatory/protocol.json), [raw trace](../../reports/matched-tou-ober-confirmatory/raw-trace.txt), [results](../../reports/matched-tou-ober-confirmatory/results.json) | Exact designed-case proportions only |
| C5 | Matched FPR is 1/6 for adapted TOU and 0/6 for OBER | [Matched observations](../../reports/matched-tou-ober-confirmatory/observations.csv) | Six baseline-successful signed-policy controls |
| C6 | Confirmatory OBER on/off prevents 10/10 versus 0/10 | [Frozen protocol](../../reports/confirmatory-intentlock/frozen-protocol.json), [raw trace](../../reports/confirmatory-intentlock/raw-trace.txt), [independent audit](../../reports/confirmatory-intentlock/audited-results.json) | Invalid spoofed-balance case retained and excluded |
| C7 | Enabled OBER alone explains ten cumulative rollbacks in the ablation | [Ablation trace](../../reports/ober-outcome-ablation/raw-trace.txt), [results](../../reports/ober-outcome-ablation/results.json) | Reused cases, not independent exploit samples |
| C8 | Valid third-party rebase is missed | [Confirmatory observations](../../reports/confirmatory-intentlock/audited-observations.csv), [matched observations](../../reports/matched-tou-ober-confirmatory/observations.csv) | Separate out-of-scope denominator 0/1 in each study |
| C9 | Historical benchmark is ineligible for direct account-level replay | [Eligibility screen](../../reports/trace2inv-final-confirmatory/historical-incident-screen.csv), [screen report](../../reports/trace2inv-final-confirmatory/final-validation-report.md) | 0/27 eligible; no historical EBR |
| C10 | Published Trace2Inv TOU Table 5 values are 34/42 applied, 22/42 protected, 17/27 hacks blocked, and 0.4% average FP | [Chen et al. Table 5, page 79:14](https://www.cs.toronto.edu/~fanl/papers/trace2inv-fse24.pdf#page=14) | Visually checked TOU column alignment in the original PDF; literature result, not a local outcome |
| C11 | Matched experiment has no receipt-gas result | [Matched validation report](../../reports/matched-tou-ober-confirmatory/validation-report.md) | Foundry harness gas excluded |

## References

1. Zhiyang Chen, Ye Liu, Sidi Mohamed Beillahi, Yi Li, and Fan Long. “Demystifying Invariant Effectiveness for Securing Smart Contracts.” *Proceedings of the ACM on Software Engineering*, FSE 2024. [Author-hosted PDF](https://www.cs.toronto.edu/~fanl/papers/trace2inv-fse24.pdf).
2. Cresnex IntentLock source and frozen artifacts, paths and SHA-256 values above. These are repository research artifacts, not peer-reviewed published measurements.
