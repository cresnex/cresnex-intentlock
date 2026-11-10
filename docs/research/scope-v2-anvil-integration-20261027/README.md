# Actual V2 loopback Anvil integration validation — 27 October 2026

**Final result: PASS.** The fixed nine-transaction suite passed twice with the
corrected deterministic setup. The final two runs have identical initial state,
including block hash/timestamp, and identical nine observation records. These
are integration diagnostics, not Phase 3 research results or SCOPE estimates.

Work remained on `research/scope`. The original production Solidity sources,
frozen datasets, V3/CRE and prior research evidence were not modified. No full
corpus execution, SCOPE implementation, dependency upgrade, push or merge occurred.

## Isolation and deployed configuration

Each run owns a new Anvil process with explicit `--host 127.0.0.1`, an ephemeral
port, chain 31337, Cancun, genesis timestamp 1700000000, public disposable test
accounts and no fork option. Actual `ss` output confirms the listener address
and owned PID in `attempt-004/rpc.jsonl`. No endpoint/hostname argument can be
supplied to the test CLI. Fork configuration is read back and checked as null.
Every process, including the read-only startup probe, was stopped.

Pinned Foundry 1.7.1 (`4072e48705af9d93e3c0f6e29e93b5e9a40caed8`), solc
0.8.26+commit.8a97fa7a, Node 22.22.2 and npm 10.9.7 were verified. Submodule
commits/package lock and production sources still match their existing pins.
`environment-verified.json` records the full verification output and source hashes.

The fixture uses the existing Phase 3 creation addresses and 18 owner setup
transactions: V2 account, eight MockERC20s, eight mints, and agent registration.
V2 creates its immutable validator in its constructor. Exact runtime Keccak
hashes of all ten contracts match the compiler-backed expectations, including
every patched immutable byte. Owner/pending owner, validator address, registered
agent, zero strikes, threshold 3, unpaused/unquarantined state, token/native
balances, zero allowances, unused intent nonces and outer nonces are read back.
Setup blocks are explicitly timestamped genesis+1 through genesis+18. Owner/agent
outer nonces are 18/0; native balances are normalized after setup fees.

Final initial block: number 18, timestamp 1700000018,
`0x2921a851c4e1291c3c08b27fe25402796b108e4ab93b86f2f9094172222af35a`.

## Actual results per final run

| Step | Outer receipt | Receipt gas, diagnostic | Verified result |
| --- | --- | ---: | --- |
| Authorized transfer | Success | 138,312 | Exact target transfer effects; intent nonce consumed; no strikes |
| Wrong owner signature | Reverted | 67,608 | InvalidOwnerSignature; protected state/evidence and intent nonce unchanged |
| Postcondition failure 1 | Success | 257,451 | Code 2; inner transfer rolled back; evidence retained; strike 1 |
| Postcondition failure 2 | Success | 257,463 | Same monitored rollback checks; prior evidence retained; strike 2 |
| Postcondition failure 3 | Success | 259,058 | Same monitored rollback checks; strike 3 and quarantine true |
| Execution while quarantined | Reverted | 41,649 | AgentQuarantinedError; no target effects, nonce consumption or extra strike |
| Authorized replay setup | Success | 138,312 | One legitimate execution consumes the replay nonce |
| Exact signed-packet replay | Reverted | 46,458 | NonceAlreadyUsed; no repeated transfer, evidence or containment change |
| Ordinary target failure | Success | 110,428 | ExecutionFailed for policy-authorized transfer exceeding mock balance; nonce consumed, no strike or violation record |

These are actual whole-transaction net receipt gas values, not policy-only gas,
Foundry test-function gas or estimates. They match between the two final runs.
`final-per-transaction.csv` includes exact local fee values. Local test-chain fees
do not estimate public-network costs. No SCOPE implementation was executed.

The policy-violation calls are correctly authenticated; `minReceive` exceeds the
actual transfer output. All eight monitored token balances, relevant allowances
and protected configuration are checked against actual getter/storage results,
not event labels alone. Actual raw account storage slots 0–15 are also read and
compared before and after every isolated group. Those slots are supplementary;
mapping entries are checked through the actual nonce/agent/violation getters.

Each of the three rollback traces contains two child-frame SSTORE operations
before an isolated-frame REVERT. Account/recipient balances and allowances show
that those inner effects did not survive. The successful outer frame consumes
the signed nonce and retains the matching stored violation record. At the third
strike quarantine is true; the fourth attempt is denied. All three records remain
present through the denied attempt and disappear after restoring the baseline.
This validates one transfer/postcondition path repeated to cross the threshold;
it is not three independent attack templates or a population RC estimate.

## Denominators, resets and reproducibility

Every suite has five isolated groups and nine diagnostic transactions, with no
missing/failed tests or replacement trials. Each group starts at the verified
fixture baseline. Sequential replay and strike tests preserve intentional state
inside their group. All five final group resets verify complete monitored
pre-state and raw-slot equality; intent nonces, balances, allowances and evidence
are checked after reset. Outer nonce and gas-fee changes are accounted per call.

Four suite runs are preserved: `attempt-001` and `attempt-002` are successful
engineering runs before the setup timestamp fix; `attempt-003` and `attempt-004`
are the final corrected pair. Total activity is **36 diagnostic transactions and
72 excluded fixture setup transactions** across four disposable chains. There
was also one zero-transaction startup/schema probe. No corpus or research
benchmark schedule was executed. Do not count the reproducibility repeats as new
independent security samples.

The first two runs matched gas, signed transaction hashes and protected effects,
but their setup block timestamps were 1700000004 and 1700000001. This revealed
wall-clock-dependent automining. Pinning all setup block timestamps corrected
the issue. The final pair matches the complete initial state and all nine
serialized observation records byte-for-byte, including block metadata.
`final-validation.json` records both the retained discrepancy and final results.

## Adapter discrepancies and corrections

No production-contract discrepancy was found in these tests. Adapter/mock
assumptions requiring correction were:

1. Pinned Anvil reports `hardFork: "Cancun"` at the top level of nodeInfo; the
   mock had nested lowercase data. Validation now accepts the actual schema and
   still checks the chain and absence of a fork.
2. Automined setup timestamps drifted with wall time. Every setup transaction
   now has an explicit deterministic next-block timestamp.
3. Fresh-only agent and stale-nonce checks prevented exercising sequential
   strikes and on-chain replay rejection. Explicit owned-integration paths allow
   those preregistered negative tests while preserving normal fixture checks.
4. Replaying identical signed bytes requires a later block timestamp. The
   integration driver advances the block monotonically without changing the
   replayed message or extending its signed validity window.

New runtime code remains isolated behind the owned-process registry and fixed
integration suite. Ordinary metadata flags cannot authorize that path. The
registry prevents accidental use; it is an internal implementation boundary,
not a security sandbox against arbitrary code importing its registration helper.

## Coordinator connection and parameter limits

The adapter performs the actual local calls. A data-only coordinator bridge
preserves their integration origin and independently revalidates the actual
success receipt, exact protected effects and reset with the existing Python
coordinator validators. `coordinator-validation.json` records that result. It
does not relabel real diagnostics as synthetic fixtures or research samples.

The paired research scheduler/CLI is still disabled and rejects integration
origins. The approved integration command is a fixed correctness suite, not a
general live benchmark command. Existing Phase 3 configuration still has
`measurement_authorized=false`, `live_collection_supported=false` and no SCOPE
candidate commit.

Complete policy-only PEC and whole-program NE remain **N/A** in every run. Trace
write counts are rollback diagnostics, not predicate counts or policy gas.
Population ARR/LCR/RC, PO workloads, EL distributions and the 10% paired-gas
endpoint are not estimated by this suite. No research latency collection was
performed; these tests run in gas-diagnostic mode.

## Checks and generated evidence

- 35 adapter tests passed, including wrong code hash/chain/owner, stale nonces,
  failed resets, inconsistent outcomes, actual nodeInfo schema, deterministic
  setup timestamps and rejection of forged integration metadata.
- 65 Python tests passed. The three integration reader tests were rerun against
  the corrected actual records, including negative record-corruption checks.
- Existing Node binding tests: 5 passed; Phase 2 tests: 23 passed; SDK tests:
  6 passed. All 391 existing contract tests, formatting/build, frontend lint,
  typecheck and production build passed.
- All 287 pre-existing protected source/research-evidence files and all 333
  original tracked files remained unchanged. Prior versions of the revised
  adapter, driver and tests are in `prior-sources/`, matching their earlier
  archived SHA-256 values. Final operational sources are copied alongside each
  corrected run and match the run's source hash ledger.

Each attempt contains receipts/outcomes/readbacks in `observations.jsonl`, raw
RPC records and process lifecycle/listener proof in `rpc.jsonl`, raw rollback
traces, reset/storage evidence, the exact fixture plan, signed inputs, source
provenance and completion record. The root has CSV results, independent checks,
coordinator validation, environment and test logs. `manifest.json` seals evidence
and implementation hashes. Existing evidence was not overwritten.

The sandbox initially rejected loopback port binding (`EPERM`) before Anvil or
any transaction started; the approved tests ran with reviewed execution-context
escalation. A later reporting shell initially lacked the toolchain PATH; the
partial metadata file and error are retained, and `environment-verified.json`
records successful verification after activating the existing tools. Neither
issue was a failed/replaced contract trial. Existing module-type and optional
Foundry cache/lint warnings remain in the logs.

The final commands used the existing pinned environment and fresh directories:

```bash
. ../toolchain/env.sh
node --experimental-strip-types web/scripts/scope-phase3-v2-anvil-integration.mjs --approved-local-integration --output docs/research/scope-v2-anvil-integration-20261027/attempt-003
node --experimental-strip-types web/scripts/scope-phase3-v2-anvil-integration.mjs --approved-local-integration --output docs/research/scope-v2-anvil-integration-20261027/attempt-004
```

These directories now exist and cannot be reused.

## Remaining blockers for controlled Phase 3 benchmarking

1. Review and separately approve the actual paired coordinator/transport
   orchestration, sample schedule and failure journals. Only the fixed V2
   integration suite and read-only coordinator success bridge are connected now.
2. Complete executable security cohorts, including broader modules and protected
   state, authorization variants, rollback cases and owner/non-owner recovery.
   This narrow transfer suite does not certify the full threat model.
3. Independently certify complete PEC/NE before reporting them; otherwise retain
   N/A and use explicitly labelled receipt-gas diagnostics. Define and approve a
   separate reproducible latency collection before reporting EL distributions.
4. Obtain separate approval for SCOPE implementation, pin the resulting candidate
   code and verify identical transaction semantics/equivalent starting states
   before a paired V2/SCOPE comparison. There is no candidate in this work.
5. Freeze the controlled measurement protocol, environments, output directories,
   primary endpoint and statistical procedure, then obtain explicit measurement
   approval. The prepared 200-context/full-corpus schedules remain unexecuted.

Stopped after validation for review.
