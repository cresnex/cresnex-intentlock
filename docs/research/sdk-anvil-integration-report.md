# IntentLock SDK — real Anvil integration report

The real local EVM integration passed **32 scenario groups**, with **36 transaction receipts**: 34 successful outer transactions (deployment/setup included) and 2 expected mined reverts. Both V2 and SCOPE v1.2 were tested. This is integration evidence, not a formal proof or production release approval.

## 1. Exact tested state and isolation

Working copy: `[LOCAL_PATH]`. Branch `research/sdk-phase1`; HEAD `60fcd0a715fe4dd05bcf0771d69b5e99c775857f`. The working tree intentionally contains pre-existing untracked research and SDK files. Git status before the work is saved in `sdk/test/anvil-evidence/git-status-before.txt`; the final status is saved alongside it. There are no new commits.

Original checkout: `[LOCAL_PATH]`. Hash preservation results are in `sdk/test/anvil-evidence/preservation.json`. Original files, prior isolated package and production Solidity sources remain unchanged. Frozen gas datasets were not modified or remeasured. Only local deployment to ephemeral Anvil occurred.

## 2. Files added or changed

- Added `sdk/test/anvil.integration.mjs`: real viem clients, local-account signatures, deployment/setup, SDK API scenarios and independent state verification.
- Added `sdk/tools/test-anvil.sh`: one-command artifact build, SDK typecheck/assertions and integration run.
- Changed `sdk/package.json`: added `test:anvil` script only.
- Added this report and `sdk/test/ANVIL.md` instructions.
- Added `sdk/test/anvil-evidence/`: full JSON receipts, per-case state snapshots, command logs, baseline/status and preservation evidence. Frontend compatibility fixtures are copied into this directory for correct local dependency resolution; their assertions are unchanged.
- Generated build/cache outputs, including `web/tsconfig.tsbuildinfo`, were refreshed locally. No SDK implementation or production contract source changes were necessary. Earlier reports and package archives remain historical evidence.

## 3. Network and runtime

Anvil 1.9.0; Node v24.22.1; viem 2.55.8. Final run listened on **127.0.0.1:37477**, chain ID **31337**, with a temporary OS-selected port, default deterministic public Anvil development accounts, and a fresh chain per run. Anvil stdout/stderr are suppressed so startup private keys are never saved. A scan of saved evidence found no derived Anvil private keys (`secret-scan.json`). No user wallet, production RPC, funded account or external service is read by the runner. All viem HTTP transports point to the local chain. No dependency installation/download is part of the runner.

The runner terminated its child Anvil process in `finally`; final `anvilStopped` is `True`. A process check found no remaining Anvil process. The port-selection socket closes before startup; a competing process could claim the port during that small interval, which would fail the run.

## 4. Reproduction and actual commands

From the working-copy root, run the single command:

```bash
bash sdk/tools/test-anvil.sh
```

Requires installed dependencies, Foundry and Node >=22. Optional executable overrides: `INTENTLOCK_NODE_BIN`, `INTENTLOCK_FORGE_BIN`, `INTENTLOCK_ANVIL_BIN`. No external RPC option exists. `npm run test:anvil` invokes the same script when npm is installed; npm itself was not used here.

Actual execution used the bundled Node binary `/usr/lib/chatgpt/resources/cua_node/bin/node` and `[LOCAL_PATH]`. From `sdk/`: `bash tools/test-anvil.sh > test/anvil-evidence/single-command.log 2>&1`. The script executes `forge build` in contracts, `node tools/verify.mjs`, then `node test/anvil.integration.mjs` in sdk. Direct integration runs were also executed during development.

Additional actual commands:

```bash
# contracts/
$HOME/.foundry/bin/forge test
$HOME/.foundry/bin/forge build
$HOME/.foundry/bin/forge fmt --check test/phase1/Phase1Demo.t.sol
# sdk/ (NODE denotes /usr/lib/chatgpt/resources/cua_node/bin/node)
NODE tools/verify.mjs
NODE --test test/sdk.test.mjs
NODE test/anvil-evidence/frontend-compat/run.mjs
# web/
NODE node_modules/typescript/bin/tsc --noEmit
NODE node_modules/eslint/bin/eslint.js .
NEXT_TELEMETRY_DISABLED=1 NODE node_modules/next/dist/bin/next build
# sdk/, after the frontend build completed
NODE ../web/node_modules/typescript/bin/tsc -p ../web/tsconfig.json --noEmit
```

The default sandbox initially denied loopback socket binding (`listen EPERM`). The authorized elevated runner succeeded. Early attempts also encountered an incorrect artifact path, fixed only in the new runner. A frontend compatibility invocation outside the dependency tree failed to resolve viem; the copied fixtures and explicit assertion runner passed. A frontend typecheck initially raced generated `.next/types` during build; the sequential rerun passed. These setup failures are recorded and are not concealed as successful tests.

## 5. Integration cases

| Case | Result |
|---|---|
| CresnexIntentLockAccountV2 ALLOW/hash/JSON/replay | PASS |
| CresnexIntentLockAccountV2 mined expiry race transaction revert | PASS |
| CresnexIntentLockAccountV2 BLOCK invalid signature | PASS |
| CresnexIntentLockAccountV2 wrong chain | PASS |
| CresnexIntentLockAccountV2 wrong account | PASS |
| CresnexIntentLockAccountV2 expired | PASS |
| CresnexIntentLockAccountV2 modified calls | PASS |
| CresnexIntentLockAccountV2 reordered calls | PASS |
| CresnexIntentLockAccountV2 invalid address/unsafe number | PASS |
| CresnexIntentLockAccountV2 wrong recipient | PASS |
| CresnexIntentLockAccountV2 excessive spending | PASS |
| CresnexIntentLockAccountV2 ordinary target failure no strike | PASS |
| CresnexIntentLockAccountV2 ROLLBACK strike 1 | PASS |
| CresnexIntentLockAccountV2 ROLLBACK strike 2 | PASS |
| CresnexIntentLockAccountV2 ROLLBACK strike 3 | PASS |
| CresnexIntentLockAccountV2 QUARANTINE rejection | PASS |
| CresnexIntentLockAccountScopeV12 ALLOW/hash/JSON/replay | PASS |
| CresnexIntentLockAccountScopeV12 mined expiry race transaction revert | PASS |
| CresnexIntentLockAccountScopeV12 BLOCK invalid signature | PASS |
| CresnexIntentLockAccountScopeV12 wrong chain | PASS |
| CresnexIntentLockAccountScopeV12 wrong account | PASS |
| CresnexIntentLockAccountScopeV12 expired | PASS |
| CresnexIntentLockAccountScopeV12 modified calls | PASS |
| CresnexIntentLockAccountScopeV12 reordered calls | PASS |
| CresnexIntentLockAccountScopeV12 invalid address/unsafe number | PASS |
| CresnexIntentLockAccountScopeV12 wrong recipient | PASS |
| CresnexIntentLockAccountScopeV12 excessive spending | PASS |
| CresnexIntentLockAccountScopeV12 ordinary target failure no strike | PASS |
| CresnexIntentLockAccountScopeV12 ROLLBACK strike 1 | PASS |
| CresnexIntentLockAccountScopeV12 ROLLBACK strike 2 | PASS |
| CresnexIntentLockAccountScopeV12 ROLLBACK strike 3 | PASS |
| CresnexIntentLockAccountScopeV12 QUARANTINE rejection | PASS |

All six requested APIs were exercised: createIntent, signIntent, simulateIntent, executeIntent, getEvidence and getAgentStatus, plus receipt interpretation via decodeExecutionReceipt. Hashing and JSON exports were also exercised. Account owner/agent provisioning, token minting and local contract deployment use direct viem calls only as setup; tested intent operations go through SDK executeIntent.

## 6. Transaction and receipt ledger

| Operation | Transaction hash | Receipt status | Block |
|---|---|---|---|
| deploy CresnexIntentLockAccountV2 | `0x2f197552836f4213b3801b9b4463960152e30d20699d0e39665394df6126c1f7` | success | 1 |
| deploy MockERC20 | `0x5bbc1dde68b153f7e30e57d65f0d789669a29ad514b75dfca6ddcf5c8d3fb093` | success | 2 |
| deploy MockERC20 | `0x6e23a7b23f45f8ed74af4ead3e2c89841dc34d1c32c0fc847cc13f364c99bdec` | success | 3 |
| deploy MockDexRouter | `0x90c8cfe78ab8603c01e04ac5a89df7bcd011b9cf9bca4b3c651efe59006ebaa0` | success | 4 |
| setup registerAgent | `0x9118af5e8edfd57b75bc76bf991af4fba1b2e8d76afa4c1d45ce5a54c052fca3` | success | 5 |
| setup mint | `0x566b2ee9084a0b0f78339fce39e84afb4da6ceb43cc75bc4f58ff964d4f2e51d` | success | 6 |
| CresnexIntentLockAccountV2 executed | `0x66ab996632c8db27a8a16df8ecc2af3490179a6213493c85a3b1da86f379ea1a` | success | 7 |
| CresnexIntentLockAccountV2 mined expiry race | `0x39e39394f628e3d4eed03022c7e1857f7a9d36a1fbea80f25db38fcf372a800a` | reverted | 8 |
| CresnexIntentLockAccountV2 policy-violation | `0x13f06a8c3168be37df7c8e534288549e397f41847f591c35e0dff779e2be85a2` | success | 9 |
| setup unquarantineAgent | `0xb8ba345b753ff8ff5b97d4b5b078c1bcc94f51dedb7d8bacc9ac8dc231402fb0` | success | 10 |
| setup resetAgentStrikes | `0x837e82b65250ba353c674f92a7fa44c3482a97cb307d43d373d654194711fa18` | success | 11 |
| CresnexIntentLockAccountV2 policy-violation | `0x2d5c0225c753e8cb976f52f000dcf22839d66045ee4804fff8069bfed993ba56` | success | 12 |
| setup unquarantineAgent | `0x6e844833f4dae3704fcea3abf05b8d0848e8dd34a7f823739ebe8fb273a12b0a` | success | 13 |
| setup resetAgentStrikes | `0x804d0ab41b0ea0e3515a88247349a0fbd6fd74d2bff5574b5300582df8771e2a` | success | 14 |
| CresnexIntentLockAccountV2 execution-failed | `0x7c5520a100d90cbe13820dc3bfc72dde56f91d935b518c2ff3a6232f8535d178` | success | 15 |
| CresnexIntentLockAccountV2 policy-violation | `0x358cd0be920118a61034d68cad18d09d8af449531a3ca8227e10298c57f5e3f2` | success | 16 |
| CresnexIntentLockAccountV2 policy-violation | `0x75366293b4ba927050dd459d527ade9c8a4015b2444d483e4759e7e76359ae06` | success | 17 |
| CresnexIntentLockAccountV2 policy-violation | `0xefc8307ee80c36043102c420caa6a4ad4bdc0da40dbd3b794c2683aa347fd541` | success | 18 |
| deploy CresnexIntentLockAccountScopeV12 | `0x4423d61b5e0d09ac7a9be09fcfdf5de4f7231af7b4e0b47251580ce1e694633a` | success | 19 |
| deploy MockERC20 | `0xa091b742683cf503fcf45f8ac97c397532ca52f9b2aca5485e178b9023d0419f` | success | 20 |
| deploy MockERC20 | `0x30a3dc55c27b97f13ee68b8f4c94e4ce1c0202614b41b01acf3faec069ed6d4c` | success | 21 |
| deploy MockDexRouter | `0xf6bcfd51cc20891cae642c6acc4f178b8631de8eaba7adcd38b1c4b3a261a81c` | success | 22 |
| setup registerAgent | `0x192a8a8eecfe1f87a4b570da00749678014fd72fc73a932bab148d7c4b6086b5` | success | 23 |
| setup mint | `0x593a89af77bb3c18b8bee11557305f1f710c03bf3fc6e330e3930e331b3f5b53` | success | 24 |
| CresnexIntentLockAccountScopeV12 executed | `0x25e86e76471389e5348038ee2415e4643a9dcf5772acf4a26f7992a5cd4961a7` | success | 25 |
| CresnexIntentLockAccountScopeV12 mined expiry race | `0x08ac6269e83191a6468eaab2c125647ceb1973dd4c3eee6a3c8d50d672da7966` | reverted | 26 |
| CresnexIntentLockAccountScopeV12 policy-violation | `0x3c6db047c40bd028e8e54c001573b13ce3dbf23b5b6381a8e3d659957be58d58` | success | 27 |
| setup unquarantineAgent | `0x974d165e375eb0db8ef2fa09ec32c25b62ae35a4f024c231041f8e624343d1d4` | success | 28 |
| setup resetAgentStrikes | `0xc0ff1810f37ffb7672f10047e95713a6dcc49fbafef1854fc3ba9369c113ec1f` | success | 29 |
| CresnexIntentLockAccountScopeV12 policy-violation | `0x77ec1b120de2618201c299432b277206f433158775f7a965d1bb02670d6757f5` | success | 30 |
| setup unquarantineAgent | `0x1b161e105108df244996984ae4156d8bcf5592e19a348d97d167e623fce2418c` | success | 31 |
| setup resetAgentStrikes | `0xde6e34756cf5af50164bce80b5616e1f6d25823481b9b0667133843a718857bf` | success | 32 |
| CresnexIntentLockAccountScopeV12 execution-failed | `0x52c268886bf344df80c9b035d13309eb507fd42d50c8aa470b53608d05a34c40` | success | 33 |
| CresnexIntentLockAccountScopeV12 policy-violation | `0x145ed8351d1fb4f6a82149c968fbc53f0b0e7fa44bbf451aeb39c85f7cee9338` | success | 34 |
| CresnexIntentLockAccountScopeV12 policy-violation | `0x8bfe58066d496e4c6d44f47a7e20f28f8576d36c9feb1e336a247d116473dcdf` | success | 35 |
| CresnexIntentLockAccountScopeV12 policy-violation | `0xac1ae4fbe790354f860b318ab6610d3b6603387ffcaa8a55a863c144bef16356` | success | 36 |

Complete receipts including logs and gas used are in `sdk/test/anvil-evidence/results.json`, not abbreviated event-only summaries. Receipt gas values are observations for these integration transactions, not matched SCOPE benchmark claims.

## 7. State readback evidence and denial semantics

For each variant, ALLOW transferred exactly 100,000,000 token units to the intended recipient and consumed the nonce. Replaying the same signed intent failed simulation; its nonce remained consumed.

Invalid signatures and tampered account/call packages were rejected by SDK validation. No transaction was submitted; independent balances, intent nonce and agent EOA transaction count were checked. These are SDK-side denials, not mined invalid-signature transactions. Wrong-chain signing was rejected and its contract nonce remained unused. Already-expired intents and quarantined agents were rejected by real contract simulation, with no transaction submission or state change.

The mined-expiry race deliberately advances Anvil's next block timestamp **inside a test wallet wrapper immediately before real submission**, after the SDK's successful simulation. It changes no contract arguments and supplies explicit gas so a failing estimate cannot prevent mining. The real transaction reverts, the decoder reports `transaction-reverted`, the intent nonce is unused and protected token state is unchanged. This demonstrates that simulation is advisory and cannot guarantee mining success.

Wrong recipient and excessive spending each produced a successful outer receipt with `policy-violation`; the signed intent nonce was consumed, assets did not move, and stored evidence was retrieved. Between these independent cases, owner setup calls reset containment; the three-strike test itself does not reset state.

For each rollback strike, the swap attempts approval, input debit and insufficient output minting. All seven tracked values matched their pre-transaction values: account, recipient, thief and router input balances, router allowance, output total supply and output recipient balance. The nonce was consumed; stored violation records and persistent agent strikes advanced 1 → 2 → 3. Quarantine became true only at strike 3. A subsequent valid intent was denied with nonce unused and assets unchanged.

An ordinary target failure (unfunded output-token transfer) produced `execution-failed`, consumed its nonce, preserved balances and left zero strikes/no quarantine. Its failure hash had no stored policy-violation record. This distinguishes ordinary target failure evidence from durable policy-violation evidence.

## 8. Compatibility and regression results

- Full Solidity suite: **691 passed, 0 failed, 2 skipped**, unchanged from baseline. Optional opcode tests retain their earlier separate PASS evidence; they were not rerun in this task.
- SDK strict typecheck/build and **43 actual assertion cases passed** via `tools/verify.mjs`. The separate node:test wrapper exited successfully but reports one file-level test in this environment; it is not counted as another 43 tests.
- Existing frontend compatibility assertions: **6 passed**, using unchanged copied assertions.
- Frontend strict typecheck, ESLint and production Next build: **passed** after sequential typecheck rerun.
- Solidity build and demo formatting: **passed**. A read-only Foundry signature-cache warning does not affect test execution.
- SDK package-name self import resolves configured exports; SDK hashes match live Solidity hashCalls/hashPolicy/hashIntent for deployed account addresses.
- Invalid addresses and unsafe numeric nonce inputs fail closed. Structured errors distinguish WRONG_CHAIN, INVALID_SIGNATURE, HASH_MISMATCH, INVALID_INPUT and SIMULATION_FAILED.

## 9. Remaining risks and boundaries

No public network, browser wallet or hardware wallet integration was tested. Tests use trusted viem local accounts and existing mock ERC20/router fixtures; fee-on-transfer/rebasing tokens, malicious providers, concurrent nonce races, reorgs and finality are outside this run. Only V2 and SCOPE v1.2 were deployed here, not v1/v1.1 or V3 CRE workflows. Invalid authorization was denied before broadcast; there is no claimed mined invalid-signature receipt. The SDK implementation needed no correction based on these results.

Formal verification remains **NOT RUN**. No new optimization or gas-saving claim is made. npm publication/pack/registry ownership and a release lockfile remain outside this task. Evidence filenames are reused on rerun; preserve an evidence directory before a future run if its exact chain history must be retained.

## 10. Recommended next task

Add this local runner to CI with pinned Node/Foundry/dependency versions and archived per-run evidence, then cover adversarial token fixtures and concurrent nonce submissions. Keep package publication gated until dependency locking and release review are complete.
