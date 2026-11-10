# Proposed first V2 / V1.1 real-Anvil evaluation — not approved or executed

Status: **PROPOSED_NOT_APPROVED_NOT_EXECUTABLE**. Candidate/source freeze is not an execution authorization. Existing research collectors remain disabled; prior A/D grants cannot authorize these new pairs.

## Scope: three exact pairs, six selected transactions

| Pair ID | Order | Input | Expected outcome |
|---|---|---|---|
| scope11/swap-k2-early | V2, V1.1 | Two constraints, input then output | Legitimate completion |
| scope11/swap-k8-late | V1.1, V2 | Six filler constraints, input at index 6, output at index 7 | Legitimate completion |
| scope11/reject-missing-input-k8 | V2, V1.1 | Same eight-entry layout but the input witness is absent | Structural InvalidPolicy rejection |

No warmups, repetitions, retries, extra pairs or new security cohorts are included. There are six fresh disposable chains, used sequentially: one per selected action. Each has seven required owner setup transactions, 42 setup transactions total, excluded from selected gas. Internal constructor CREATE operations are not additional owner transactions. Read-only/preflight RPCs are not research transactions.

These are explicitly selected engineering contrasts from observed development cases, not representative/random samples. This is an exploratory **Swap** pilot; it is not the frozen Transfer primary endpoint, a 10% demonstration or a statistically powered experiment. No confidence bound or general performance/security claim is possible from these three contexts. Prior Foundry call gas is not pooled with new receipt gas.

## Exact inputs and predicted identities

`measurement-proposal-v1.json` contains the three complete manifest/call/policy objects, verified local-test owner signatures, exact executeIntent calldata and calldata hashes, unsigned type-2 transaction fields, exact setup data and predicted addresses/runtime hashes. No agent transaction has been signed, no RPC client created and no transaction submitted. Runtime hashes are offline predictions, not real-Anvil conformance results.

Both arms deploy at the same owner CREATE nonce, so the account and constructor-created validator addresses coincide across isolated chains. Mocks and router also use the same owner nonces. Owner/agent/recipient are existing deterministic local-test roles. EIP-712 is unchanged: Cresnex IntentLock, version 2, chain ID 31337, the same verifying account. Each pair uses byte-identical applicable selected calldata and owner signature. Offline encoding against both ABIs is equal; recovery matches the declared owner. Agent EOA nonce is 0; intent nonces are 11001, 11002 and 11003.

Inputs spend 100,000,000 raw mock-input units for 2,000,000,000,000,000,000 raw mock-output units. Initial protected input is 1,000,000,000,000 units; output/filler supplies and recipient balances start at zero. Input decimals are 6; output/filler decimals are 18. Asset/allowance fields and duplicate filler positions are explicit in the JSON, not inferred from labels or an overlap score.

The missing-input case is rejected in shape validation before owner signature recovery and intent-nonce consumption. It is not an authenticated postcondition violation or exercised rollback. Expected receipt status is 0, agent EOA nonce still advances to 1, intent nonce remains unused, funds/allowances/evidence/strikes remain unchanged. Verify the actual bound transaction's revert selector 0xd06b96b1 using a bounded post-receipt diagnostic trace; status 0 alone is not sufficient. It provides no ARR/RC population estimate.

## Environment and state controls

- Owned Anvil 1.7.1 only, listener verified at 127.0.0.1 and a newly allocated local port; no fork, external endpoint or real assets. One process at a time, memory-capped at 4 GiB, no swap. Verify PID, listener, client version, chain ID 31337 and Cancun.
- Genesis timestamp 1700000000, block gas limit 30,000,000, genesis base fee 0. Each setup transaction must use less than the 15,000,000 gas target, keeping subsequent base fee zero. Verify actual parent, pending and mined selected base fees; any deviation stops execution rather than using an RPC fee recommendation.
- Seven ordered setup transactions: owner nonce 0 deploys account (which creates its validator); nonces 1–3 deploy input/output/filler mocks; nonce 4 deploys router; nonce 5 mints input to account; nonce 6 registers agent. Setup and selected transactions are type 2, value 0, gas limit 8,000,000, both fee caps exactly 2 gwei, empty access list. Preserve every setup receipt and distinguish it from selected observations.
- Set setup timestamps deterministically to genesis+1..7; after setup normalize owner/agent native balances to 10^22 wei using recorded fixture RPCs. Account balance is zero, owner EOA nonce 7, agent nonce 0. Verify owner, pending owner, validator, unpaused state, registered/unquarantined agent, zero strikes, threshold 3, all declared unused intent nonces, token supplies/balances and zero allowances.
- Selected block is 8 at timestamp 1700000100; snapshot before selected execution. After observed effects, restore and verify the complete declared pre-state, including EOA/replay nonces. Close the owned chain even on failure. Never reuse a dirty reset.
- Expected effective gas price is 2 gwei at base fee 0. Inspect actual signed type, caps, chain ID, sender, nonce, target, value, access list and calldata; hash and recover the actual raw transaction. Never infer submitted fees from eth_gasPrice. Capture actual receipt gas/refunds where available and effective fees.

Base fee zero is a declared private-chain control, not a mainnet-price assumption. Different account/validator code necessarily prevents full state-root equality. Deployment history, parent hashes and native fee balances may differ; record these rather than claiming identical global states. Compare equivalent protected storage/economic projections and applicable authorization. Selected gas-payer balance differences must equal actual paid fees. Neither tested account nor mock reads GASPRICE/BASEFEE/BLOCKHASH/COINBASE/PREVRANDAO in this path; original `_boundedCall` forwards gas(), so arbitrary gas-sensitive target equivalence is not claimed.

## Activation and acceptance gates

Before any selected action, require a new explicit six-action approval/freeze and offline-tested fail-closed selection gate. Reuse owned-Anvil lifecycle, V2 adapter, fixed-fee signer, buffered journal and verified observer where applicable, but do not assume the existing A/D bridge supports V1.1 or Swap. Required small changes are an explicit candidate artifact/runtime fixture binding and this six-action selection profile. No general-purpose new harness or algorithm change is proposed.

Use the three P0 preflight/adapter tests in ADDITIONAL-TESTS.md. Validate all exact runtime hashes against context-matched immutable predictions; wrong build/ID/nonce/actor/hash must stop before selected actions. Compare on-chain hashCalls/hashPolicy/hashIntent with the offline packet; read-only eth_call preflight may corroborate the prescribed decision but is labeled simulation, not a research observation.

For each selected action preserve approval, order, endpoints/PIDs, source/config/tool hashes, code hashes, signed raw transaction/hash, phase stamps, receipt, block/fee fields, protected pre/post state and reset evidence. Record submission/receipt-observation/total-processing timings only under the already validated method; detailed tracing and persistence must remain outside measured intervals. No precise mining time is inferred. This pilot's main comparison is receipt gas/security, not an EL inference.

A successful action requires prescribed transfer effects, allowance zero, correct nonce use, no unintended strikes/evidence/quarantine change and matching semantic outcome. Rejection requires actual error classification and no prohibited surviving effects; preserve its failed receipt instead of replacing it with success. Diagnostic trace capture, if needed, is one transaction at a time, bounded in response bytes/steps/time and outside timing. A failed guard or incomplete observation stops subsequent actions, retains hashes/partial evidence and is never silently retried or dropped.

Report every selected transaction, including expected rejection, exclusions and unexpected failures. Give each pair's receipt-gas delta and exact denominator; do not average all cases across different outcomes. Complete PEC, whole-program NE and precise mining latency remain N/A. Two legitimate contexts and one structural rejection cannot certify ARR/LCR/RC or general security equivalence.

## Readiness and next approval

No execution command is currently enabled for these selections. Existing strict collectors reject them. Required next work, under separate approval: implement only the candidate fixture/selection binding and P0 tests, create an execution freeze that references this candidate freeze and exact proposal hash, verify fresh-chain setup/runtime/fees/state gates, and then execute only the six approved actions if authorized. Broader malformed-input/order/repeat/fallback tests are specified separately and remain prerequisites for broader claims.
