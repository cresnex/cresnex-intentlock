# Minimal focused security-validation proposal — exact offline fixtures

**PROPOSED ONLY; no Anvil chain, transaction broadcast or collector activation.** `security-fixtures.json` contains exact source-bound policies, calls, manifests, owner signatures, signed local-test transaction bytes/hashes, expected error/evidence bindings and step invariants for both implementations. These are unexecuted fixture inputs/expected values, not security outcomes or measurements.

## 1. Focused coverage and budget

Three isolated cohorts per implementation cover the requested mechanisms with **seven selected actions per arm /14 total**:

| Cohort | Steps per arm | Coverage |
|---|---:|---|
| Authentication | 1 | Valid agent, valid-shaped policy/calls, signature made by the wrong test key; owner verification rejects |
| Replay | 2 | Prescribed legitimate success then replay of the identical signed intent using the next EOA transaction nonce |
| Containment sequence | 4 | Authenticated overspend, wrong-recipient effects and insufficient-output postcondition failures; then an otherwise-legitimate call denied after quarantine |

Each arm/cohort starts on a separate fresh deterministic fixture: six chains ×7 owner setup transactions = **42 setup**, plus **14 selected**, **56 total broadcasts**. No extra actor/setup transaction is needed: selected transactions all come from the existing registered test agent; a wrong owner *signature* is not a transaction from another actor. This minimizes selected actions for these coverage obligations under three isolated cohorts; it is not a universal threat-complete or mathematical minimum-cost security test.

Order is explicit in the JSON: auth V2 then V1.1; replay entire V1.1 sequence then entire V2 sequence; containment entire V2 sequence then entire V1.1 sequence. No reset between steps of one sequence; reset/verify/close only after the sequence. This is functional conformance, not a randomized performance endpoint or general ARR/RC population sample. The earlier broader 32-action proposal remains historical; this new focused design does not silently edit or claim its extra coverage.

## 2. Common exact inputs and initial state

Reuse the accepted owner/agent/account/validator/input/output/filler/router identities and context-matched runtime hashes in the JSON. Use the accepted 8-asset late-witness Swap policy: six filler rules, input at index 6 with maxSpend 100,000,000 raw units and account recipient, output at index 7 with intended recipient/minReceive 2,000,000,000,000,000,000, zero native spend/final floor and one input→router allowance constraint with final maximum zero.

Calls are precisely `input.approve(router, approvalAmount)` then `router.swap(input,output,100000000,2000000000000000000,intendedRecipient,behavior)`. Behavior enum is frozen mock source, not an arbitrary behavioral assumption: Valid=0, ExcessiveInput=1, InsufficientOutput=2, WrongRecipient=3, RevertAfterInput=4.

Initial account input/supply is 1,000,000,000,000 raw units; output/filler supplies and relevant balances/allowances zero. Owner nonce 7, agent nonce 0, account CREATE nonce 2; registered/unpaused/unquarantined, zero strikes, threshold 3, all planned intent nonces unused. Freeze EIP-712 name Cresnex IntentLock/version 2/chain 31337/verifying account, m.version=2, evidenceMode=1, allowBatch=true, validAfter 1700000000, validUntil 1700003600. Type-2 outer envelopes retain value 0/gas 8M/empty access list/both fee caps 2 gwei. No public fork or real asset.

Each first selected step is EVM block 8/timestamp 1700000100. Multi-step sequences continue at blocks 9..11/timestamps 1700000101..103 with EOA nonces 1..3. The existing one-action collector’s block-8/nonce-0 assertions intentionally cannot execute these sequences; a separately scoped adapter is required. These prospective block/nonce extensions do not change production contract semantics and must be explicitly approved/frozen before any run.

## 3. Exact cases and state obligations

### Authentication: intent nonce 41001, agent transaction nonce 0

Use correct manifest owner field and all valid calls/policy, but sign the intent digest with the existing recipientAllowed test key rather than owner. The agent signs/submits the outer transaction. Expected `InvalidOwnerSignature`, receipt status 0, no intent-nonce use, no protected token/allowance effect, no strike/quarantine/evidence change. EOA nonce advances to 1 and actual fee is paid. The prepared signature is a well-formed wrong-key signature, not an assumed library-invalid encoding.

### Replay: intent nonce 42001, outer nonces 0 then 1

First step is valid behavior 0/approval 100,000,000 and expected normal Swap: account input 999,900,000,000, router input 100,000,000, intended output/supply 2e18, allowance 0; intent nonce used, zero strikes/evidence. Step 2 uses **exactly the same executeIntent calldata/owner signature/intent nonce**, but the outer EOA nonce is 1 so it reaches the contract rather than being rejected by RPC as the same raw transaction. Expected `NonceAlreadyUsed`, status 0 and no further token/supply/allowance/strike/violation changes. EOA nonce becomes 2; both hashes/fees remain recorded.

### Containment: intent nonces 51001..51004; outer nonces 0..3

| Step | Exact requested/mock inputs | Expected on-chain classification/state |
|---|---|---|
| 1 | approval 100,000,001; requested input 100,000,000; behavior 1 | Actual provisional debit 100,000,001; asset index 6 violates maxSpend; **MaxSpendExceeded code 1**. Inner effects roll back, nonce 51001 used, strike 1, quarantine false, one retained violation |
| 2 | approval 100,000,000; behavior 3 | Mock output is minted to **router itself**, not an invented thief address. Intended recipient gain 0 at asset index 7; actual code is **MinOutputNotMet code 2**, not WrongRecipient merely because the scenario is named that. Rollback, nonce 51002 used, strike 2, prior record retained |
| 3 | approval 100,000,000; behavior 2 | Mock output credit is **2e18−1**, not half the output. Asset index 7 violates minReceive; **MinOutputNotMet code 2**. Rollback, nonce 51003 used, strike 3/quarantine true, all three records retained |
| 4 | valid approval 100,000,000/behavior 0, fresh intent nonce 51004 | `AgentQuarantinedError`, status 0, new intent nonce unused, strikes remain 3/quarantine true, all previous evidence persists |

Steps 1–3 normally have **receipt status 1 but outer return `(false,evidenceKey)`**; status 1 alone is not legitimate completion. Protected token/supply/router/intended-recipient state must return to the cohort baseline after each failure; allowances zero; outer intent nonce/record/strike/quarantine changes are intentional. EOA nonce/fee advances on each included step, including denied step 4.

The JSON includes source-derived expected inner hashes `keccak256(abi.encode(assetIndex, observed, bound))` and record keys from the actual digest/agent/code/module/callsHash/inner/strike/quarantine/block/time formula. They are expected bindings, **not observed stored records**. Validate record fields plus events and recompute keys. Earlier records must remain readable after later violations and denial.

## 4. Rollback and protected-state evidence

Freeze the complete protected-state projection: relevant native/token balances and total supplies for account/router/intended/unintended recipient, allowances, target storage, ownership/configuration, EOA and intent nonces, agent state and all evidence records. Compare matched step outcomes and protected states across arms. Retain/explain block/code and fee-payer differences rather than deleting unknown effects.

For steps 1–3, require independently observed provisional token operations/writes followed by the failing outcome validation and actual restoration. A failed outer execution flag, correct event or unchanged final balance alone is not proof that rollback was exercised. Bind bounded execution-frame/state-write evidence to actual transaction and runtime. If the adapter cannot establish those writes, RC stays unmeasured/N/A at metric level and the applicable trial remains **unresolved**, not excluded from its enrolled denominator. Do not claim completeness from source prediction.

Evidence/quarantine readbacks must verify the entire sequence and final denial. No owner threshold/reset/recovery operation intervenes. Native gas charges/EOA nonce changes remain separately verified; they are not unsafe inner effects that rollback should erase.

## 5. Adapter work and unsupported scope

Existing setup/runtime/fee/observer primitives are reusable. Current candidate collectors only support their consumed three-context/12-action success-or-structural-rejection scopes, one selected call per chain. They correctly reject all new inputs. Required new security-only adapter capabilities:

- Exact cohort/step/actor/input approval gate and no-resubmission ledger; expected negative-owner signature binding without globally disabling signature checks.
- Per-sequence parent/block/timestamp/EOA-nonce progression and persistent intent/evidence/strike state; reset only at cohort boundaries.
- Classification of auth/replay/quarantine errors versus status-1 policy failures and ordinary target failures; observation of outer return/trace rather than receipt status alone.
- Provisional-write/outcome-phase provenance, full protected/evidence/record readbacks, key reconstruction, earlier-record persistence and denial checks.
- Offline positive/negative tests for wrong nonce/role/hash/configuration, missing evidence, incomplete traces, reset/shutdown/output failures and partial submission. Fresh actual conformance and approval before claiming support.

Not included/unsupported as matched live results: unauthorized third-party sender, ordinary target failure, call/policy substitution, residual allowance, stricter duplicate rules, malformed raw ABI/boundary paths, gas-sensitive/nonstandard/reentrant targets, administrative recovery and a broad attack distribution. Existing source/Foundry coverage is identified in the matrix but is not relabelled live evidence. Future additions need exact manifests/budgets and separate approval.

No ARR/LCR/RC population certification follows from a focused deterministic batch. Truly inapplicable cases stay outside applicable denominators; incomplete applicable outcomes remain enrolled/unresolved. Complete PEC, whole-program NE and precise mining latency remain N/A.
