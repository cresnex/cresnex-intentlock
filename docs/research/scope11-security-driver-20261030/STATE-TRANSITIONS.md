# Expected transitions and security invariants

## Core mapping to unchanged contracts

Authentication is `_authenticate` in CresnexIntentLockAccountV2: agent registration/quarantine, manifest/domain/validity/nonce checks, shape/call commitments and EIP-712 owner recovery precede signed-nonce consumption. `executeIntent` marks an authenticated nonce used, then calls `executeIsolated` through the external self-call. Ordered target execution and `_validateOutcomes` are inside that isolated frame. A decoded PolicyViolation causes outer evidence storage/strike/quarantine updates; other target errors cause ExecutionFailed without a policy strike. Scope V1.1 retains these account semantics and changes only its accepted validator optimization.

## Exact proposed matched sequences

| Sequence per implementation | EOA nonces | Signed nonces | Receipt / return | Strike / quarantine / records |
|---|---|---|---|---|
| Wrong owner signature, registered submitting agent | 0→1 | 41001 remains unused | status 0, InvalidOwnerSignature | 0 / false / 0 |
| Overspend: input debit 100000001 against 100000000 | 0→1 | 51001 used | status 1, false + record key; MaxSpendExceeded=1 | 1 / false / 1 |
| Wrong recipient: output minted to router, intended gain zero | 1→2 | 51002 used | status 1, false + record key; MinOutputNotMet=2 | 2 / false / 2 |
| Output credit 2e18−1 instead of 2e18 | 2→3 | 51003 used | status 1, false + record key; MinOutputNotMet=2 | 3 / true / 3 |
| Otherwise legitimate action from now-quarantined agent | 3→4 | 51004 remains unused | status 0, AgentQuarantinedError | 3 / true / 3 retained |
| Separate ordinary router failure after input transfer | 0→1 | 61001 used | status 1, false + execution-failure hash; TargetCallFailed(index=1) | 0 / false / 0 |

Auth and containment use separate fresh fixtures; there is no reset between the four containment steps. Both V2 and V1.1 start from identical applicable economic/configuration/nonce conditions. Runtime account/validator hashes differ as explicitly frozen; addresses and signature domain are deterministic. EOA fees and metadata are verified per arm, never erased to force semantic equality. The previous four-action replay conformance stays separate and is not rerun or pooled.

## Protected state and rollback

Require raw chain/transaction/receipt/block identity, fixed signed type-2 envelope and fees, owner/agent/recipient identities, current pending EOA nonce, exact manifest/calls/policy/owner signature and runtime hashes. Read token balance/supply/allowance projections across all declared roles; inspect account configuration, registered/strike/quarantine state, every planned signed nonce and all expected evidence records. Compiler-derived packed/raw storage must match getter state. Every snapshot is blockHash/requireCanonical pinned and rechecked for canonicality, with bounded reads.

For contained violations, final input account/router, output intended/router/supply and allowance return to the cohort baseline. The signed nonce, strike and evidence changes persist intentionally in the outer frame. A flag or status alone is never rollback proof: require complete transaction-bound call traces and opcode stacks, the isolated frame, actual provisional approve/transfer balance writes, output supply and intended/router write values as applicable, and the isolated REVERT followed by normal outer completion. Verify each resulting record's digest, agent, code, module, calls hash, inner hash, strike count, quarantine flag, block and timestamp and raw storage. Earlier records must remain identical across subsequent violations and denial.

Wrong-recipient behavior is the frozen MockDexRouter's mint to its own address. The real policy outcome is MinOutputNotMet, not a fabricated WrongRecipient enum. In the separate target-failure case MockPartialFailure has four return bytes; `_boundedCall` hashes uint256(4)||selector, isolated failure is TargetCallFailed(1,boundedHash), and the outer failure hash follows the actual source's bounded-bytes-hash formula. Both implementations' offline EVM tests validate this binding. The driver requires ExecutionFailed, no policy strike/quarantine change, vacant policy record at that exact failure key (getter plus five raw slots), and restored inner effects. Output mint is not expected in that target failure.

## Native balance and transfer accounting

Freeze actual verified genesis/fixture native balances: owner/agent/recipient 10^22 test wei, monitored contracts zero. Setup retains the accepted seven owner packets and test-balance initialization; setup receipts/gas are separate from selected-action timing. During each selected included transaction, subtract **receipt.gasUsed × receipt.effectiveGasPrice** from the submitting agent only. Do not subtract gasLimit×cap, charge the recipient, or confuse mock WETH token credit with native ETH. Root reversion still pays fees/consumes the EOA nonce; it does not consume an unauthenticated or post-quarantine signed nonce. All declared calls and outer value are zero-native. Nonzero native transfer workloads need separately defined success/revert transfer ledgers and are rejected as unsupported here.

## Isolation, failure and evidence boundaries

Preserve all state within a cohort. After the full sequence, verify fixture reset, then genesis code/native/latest/pending nonce state and clean process/listener shutdown. The scope gate consumes exact setup/selected packets once, serializes concurrent authorization and stops all later actions after any error. Unknown submission acknowledgement, acknowledged-but-unobserved transaction, incomplete receipt, trace, state or reset remains a failure with original hash/partial evidence, never a replacement success. Journal writes and trace retrieval stay outside the frozen monotonic selected-action interval; the 25-ms deadline observer, RPC/receipt deadlines and 32-wakeup limit are unchanged.

These observations are synthetic fixtures; the new Forge tests use a local in-memory EVM, not Anvil. Frame/write extraction has declared limits (100000 entries/16MB; no arbitrary delegatecall/create/selfdestruct). Real capture compatibility and complete provisional-write evidence still need separately approved conformance. No complete PEC, whole-program NE, precise mining time or population security rates are certified.
