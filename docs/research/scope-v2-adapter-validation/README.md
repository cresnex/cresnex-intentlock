# V2-only Phase 3 adapter: offline fixture validation

Implemented on `research/scope`. This phase implements and tests adapter logic,
not Phase 3 live collection. No Anvil process or network socket was opened and no
network transaction was broadcast. All chain/receipt/timing observations in
these adapter tests are explicitly **synthetic in-memory fixtures**. Existing
measured Phase 2 evidence remains separate and unchanged. The existing Foundry
correctness tests separately exercise contracts in their in-process test EVM.

## Files delivered

| File | Purpose |
| --- | --- |
| `web/scripts/scope-phase3-v2-adapter.mjs` | Deterministic fixture plan; exact code verification; V2-only setup, read_state, snapshot, measure, restore and single-fixture orchestration |
| `web/scripts/scope-phase3-v2-driver.mjs` | Reference Anvil RPC/signing sequence through injected in-memory IO; no HTTP transport or launcher |
| `web/scripts/scope-phase3-v2-adapter.test.mjs` | Deterministic RPC/state fixture model and adapter negative tests |
| `scripts/paper/scope3_v2_fixture.py` | Data-only bridge reusing the existing Python coordinator receipt and legitimate-state validators |
| `scripts/paper/test_scope3_v2_fixture.py` | Independent success-record validation, corrupt-record rejection and unchanged live guards |

The JS interface uses the existing Phase 3 cases, predicted fixture identity,
offline binding and signing, and state fields. Its async methods provide a
library seam for a future driver; they are not wired into the live coordinator.
The Python bridge validates a saved **success fixture**, not all security
classifications. Security classes are checked separately by the JS adapter.

## Deterministic fixture and integrity checks

The unexecuted plan contains 18 owner transactions: deploy V2 at nonce 0, deploy
eight MockERC20 tokens at nonces 1–8, mint 10^12 base units into the account in
eight transactions, and register the local test agent at nonce 17. The V2
constructor creates its immutable Phase4PolicyValidator at the account's CREATE
nonce 1. Expected owner/agent outer nonces after setup are 18/0. All native
balance setup is explicit and excluded from trial accounting. The existing
public test mnemonic/roles are reused; no private credentials are written.

`fixture-plan.json` contains creation calldata, addresses and exact runtime
Keccak-256 expectations for all ten contracts. Values in compiler-declared
immutable slots are derived from constructor inputs, EIP-712 domain/chain/account,
ShortString encoding, validator CREATE address and mock decimals. No immutable
range is masked or silently ignored. Unknown/overlapping slots and unresolved
library links fail. Artifact compiler versions are pinned; the plan is rechecked
before setup and environmental verification. Runtime hashes bind both ordinary
instructions and all immutable bytes.

The driver accepts only an explicitly labelled in-memory fixture IO. Loopback
HTTP-form endpoint metadata is restricted to `127.0.0.1` with no credentials,
query or alternate path; no connection is made. Its RPC allowlist rejects
fork-reset parameters. The adapter requires chain 31337, Anvil identity, an
explicit no-fork response, Cancun, expected owner/pending owner, validator,
registered/unquarantined agent, zero strikes and threshold 3. The reference
fixture sequence checks genesis, deployment addresses and every setup receipt.

## Trial checks and outcome distinctions

Readbacks cover all eight token balances for the account, owner, agent and every
declared call/constraint recipient; account allowances to those holders; native
account/owner/agent balances; ownership and containment; the signed nonce;
latest and pending outer nonces; runtime hashes; known violation records; and
block identity/timestamp. Reads are block-pinned and block consistency checked.
The exact prescribed ABI message/policy/calls are verified independently of
the test signature. Mined transaction identity, sender, target, input, value,
chain, outer nonce, receipt/block association, gas fee and timestamp must match.

| Classification | Required evidence |
| --- | --- |
| Legitimate success | Authenticated owner; one IntentExecuted; exact ordered Transfer events and protected balance deltas; consumed signed nonce; unchanged allowances/configuration/containment/evidence |
| Authentication failure | Wrong but recoverable owner signature; reverted receipt; raw decoded InvalidOwnerSignature; no logs; unchanged signed nonce, protected state and evidence; outer nonce/fee accounted |
| Authenticated policy violation | Valid owner signature; one matching IntentViolation with preregistered code/module; consumed signed nonce; unchanged protected balances/allowances; exact strike/quarantine transition; stored record identity, block/time and prior evidence retained |
| Ordinary target failure | Valid owner signature; one matching ExecutionFailed; consumed signed nonce; protected inner effects absent; no policy strike, quarantine or violation-record change |

The policy fixture requests more than its signed cap. The ordinary-failure
fixture permits the requested transfer under policy but exceeds the mock token
balance. Both are modeled fixtures, not observations that actual bytecode took
those paths. Unknown classifications, ambiguous outcome events and inconsistent
state fail validation; an expected label alone never passes.

`runFixtureTrial` takes one isolation snapshot, performs one attempt, and verifies
restoration. Newly retained violation evidence must be absent after reset, and
the complete monitored pre-state must match. Snapshots are single-use. A failed
reset poisons the session and prevents silent continuation. Failed trial and
reset errors are separately journaled, including available receipts/readbacks;
simultaneous failures are returned together without retrying.

The reference sender reuses Phase 2 outer-transaction preparation. Nonce/fee
lookup and signing precede the timer, which spans already-signed raw submission
through receipt availability. Fixture clocks are deterministic. Authentication
revert diagnostics occur after timing. Timing metadata requires 4000 ms polling;
profile mode is disabled. Fixture gas/time values are not research measurements.

## Validation results

- 32 adapter tests pass, including mismatched runtime, compiler immutable-range
  errors, incorrect chain, forked environment, wrong owner/agent, stale signed
  and pending outer nonces, altered signed policy, inconsistent state/events,
  bad evidence, timer/polling errors, failed resets and evidence surviving reset.
- 62 Python tests pass, including three new bridge/live-guard tests.
- Existing Node binding tests: 5 pass; Phase 2 instrumentation tests: 23 pass;
  SDK tests: 6 pass.
- Solidity formatting/build and all 391 existing contract tests pass. Frontend
  lint, typecheck and production build pass. Production tests are correctness
  regressions, not research benchmark collections.
- All 262 pre-existing protected source/research-evidence files and all 333
  original tracked files are unchanged. V3/CRE, historical branches, dependency
  versions, frozen datasets and earlier evidence were not edited.

`adapter-final-32-tests.log` is the final adapter result. Earlier test logs are
retained, including a failed development run that compared decoded checksum
addresses with lowercase fixture strings. Canonical ABI-byte comparison fixed
that representation bug; no production logic or prior measurements changed.
Existing Node module-type and Foundry lint/cache warnings remain documented in
the logs; optional signature-cache writes failed under the read-only home
directory without failing the build or tests.

Reproduce from the repository root with existing pinned dependencies:

```bash
. ../toolchain/env.sh
node --experimental-strip-types web/scripts/scope-phase3-v2-adapter.test.mjs
python3 -B -m unittest discover -s scripts/paper -p 'test*scope*.py' -v
```

These commands use in-memory fixture records and existing saved inputs. They do
not start Anvil or enable collection. `transfer-fixture.json` is the saved
synthetic success record independently checked by the Python bridge.

## Limitations and exact prerequisites for future measurements

1. **Approve and implement a real owned-process loopback transport separately.**
   The current driver is a reference sequence through in-memory IO, not a tested
   network connection. Verify actual Anvil nodeInfo schema, deterministic reset
   genesis, deployment runtime bytes, transaction/revert diagnostics and every
   state read against the pinned EVM. Restrict the launcher to explicit
   `--host 127.0.0.1`, no fork, disposable test keys and mock assets. Passing an
   HTTP client off as an in-memory fixture is not valid measurement integration.
2. **Approve a V2-only EVM-backed correctness check before any benchmark.**
   Independently exercise the four outcome classes and failed-reset paths using
   actual receipts/state/trace evidence. This work has not run that check.
3. **Review and implement the coordinator transport/data bridge.** Keep origins
   and raw evidence distinct, preserve pairing/reset/ordering rules, and reject
   missing classifications. The existing coordinator accepts synthetic adapters
   only and its CLI/config remain unchanged and disabled for live collection.
4. **Expand security coverage before comparative measurement.** This adapter is
   limited to the declared ERC20 Transfer/Batch fixture, one signed nonce and
   zero initial strikes. Authentication fixtures cover recoverable wrong-owner
   signatures only. They do not cover all auth errors, arbitrary module storage,
   unenumerated balances/allowances, full recovery sequences, the complete
   security corpus or optimizer-independent rollback certification. Execute the
   approved security cohorts and quarantine/recovery gates separately.
5. **Retain full PEC and whole-program NE as N/A.** The adapter does not certify
   attribution, predicate completeness or write-then-revert rollback execution.
   It records no profile traces. Independent reviewed mappings and relevant trace
   evidence remain prerequisites for those claims.
6. **Pin a separately approved SCOPE candidate and measurement protocol** before
   a paired V2/SCOPE comparison. No SCOPE implementation exists here. Freeze
   environment/source/code hashes, sample sizes, statistical procedure and output
   directories, then obtain explicit controlled-measurement approval.

Status: offline adapter implementation and fixture validation complete; **Phase 3
live collection remains disabled**. No new benchmark, corpus execution, dependency
upgrade, push or merge occurred. Stopped for review.
