# Cresnex IntentLock — Phase 1 and SDK foundation report

## Outcome
**READY FOR LOCAL ACADEMIC DEMONSTRATION. SDK FOUNDATION READY FOR FURTHER LOCAL INTEGRATION. NOT A PRODUCTION OR NPM RELEASE.**

The actual implementation was inspected first, current contracts and gas behavior were reproduced, a deterministic contract-level demonstration was added, and a private strict-TypeScript SDK was built/tested. No production Solidity algorithm was changed. No new security or universal optimization claim is inferred from JavaScript validation.

## 1. Actual repository and preservation
Original: `[LOCAL_PATH]`, branch `research/scope`, HEAD `60fcd0a715fe4dd05bcf0771d69b5e99c775857f`.

Isolated working copy: `[LOCAL_PATH]`, its own local branch **research/sdk-phase1**, based on the same commit. A new local Git repository fetched that commit from the local original repository and initialized its index without changing working files. This is not a branch change or worktree registration in the original repository. No new commit exists; the untracked research tree is present but not reproduced by the commit hash alone.

Integrity checks: **4,723 original files unchanged**, **4,940 files in the prior completed research package unchanged**, original status/HEAD unchanged, and no inherited authored source changed in this new copy. The original's untracked research was preserved in the earlier validated snapshot and carried forward, including the corrected test and research variants. Original benchmark/frozen evidence was not overwritten. Generated build caches/artifacts changed only in the new copy.

No GitHub push, network contract deployment, npm registry check/publication, credentials change or backend was performed. Local Foundry CREATE fixtures are ordinary test-EVM setup, not network deployments.

## 2. Architecture and tradeoffs
The existing frontend already builds V2 packages, hashes calls/policies, requests owner typed-data signatures, cross-checks contract hashes, simulates as the agent, and submits through viem/wagmi. It remains intact; the new SDK is standalone and is not silently wired into the UI.

On chain:
1. `executeIntent` enters nonReentrant/whenNotPaused and SIVA `_authenticate`, including pure policy shape validation through the immutable SCOPE validator.
2. The outer frame consumes the authenticated nonce.
3. The onlySelf external `executeIsolated` frame validates calls/stateful policies, snapshots balances, executes the signed ordered calls and checks OBER outcomes.
4. Success commits effects and emits IntentExecuted. Authenticated PolicyViolation rolls back the inner subtree while EBAQ retains evidence, a strike and possible quarantine. Other inner failures return false and emit ExecutionFailed without a policy strike or stored violation record.

Off chain:
- `sdk/src/hashes.ts` retains the existing canonical hash implementation and adds the exact v2 EIP-712 digest helper.
- `validation.ts` builds defensive immutable snapshots and rejects unsafe integers, coercions, bounds, signature form and signed hash mismatches.
- `client.ts` separates owner signing from agent execution. It checks chains, verifies owner recovery, performs fresh simulation before submission and rechecks wallet network. False simulation requires explicit opt-in before submission.
- `receipt.ts` interprets the actual bound event. A successful outer receipt may be executed, policy-violation or ordinary execution-failed.
- A generated literal ABI and strict declarations retain viem inference. No server, key storage, nonce allocator, protocol upgrade or invented security method was added.

These checks improve integration behavior; callers can bypass JavaScript, and the deployed contracts remain the security authority. Simulation is advisory and does not reserve a nonce or guarantee mining-time outcomes. Trust the intended RPC/deployment; this package does not prove receipt inclusion or automatically verify bytecode.

## 3. Implementation matrix
| Component | Actual files | Implemented | Missing / risk | Current evidence |
|---|---|---|---|---|
| SIVA | V2._authenticate; IntentTypesV2; OpenZeppelin EIP712/ECDSA; sdk hashes/validation/client | Owner/domain/account/chain/agent binding, nonce/window, ordered calls/policy; strict SDK snapshots/signature recovery | EOA-owner model; no formal proof or ERC-1271 support | Full unit/fuzz/invariants, domain and tampering tests, Solidity-to-SDK digest vector |
| SCOPE | Phase4PolicyValidator; research/scope-v1, scope-v1_1, scope-v1_2 | Runtime shape/call checks; tested pure Swap optimization | Workload-specific saving, non-Swap and creation regressions; not universal equivalence proof | Current complete test suite and exact repeated gas rows |
| OBER | V2.executeIsolated/_validateOutcomes | OnlySelf isolation, ordered calls, asset/native/allowance postconditions and rollback | Nonstandard/unlisted assets and arbitrary callees outside tested model; adequate outer gas | Demo executes a real insufficient-output swap then verifies rollback; callback/stateful tests |
| EBAQ | V2.executeIntent; agents/violations; SDK receipt/read helpers | Evidence, strikes, threshold quarantine, rejection and retained records | Ordinary failure key not stored; outer OOG can revert containment; no global enumeration | Demo three strikes and rejection; exact receipt/evidence SDK tests |
| CRE/V3 | CresnexIntentLockAccountV3.sol; src/cre/CREIntentRiskConsumer.sol | Extra consumed ALLOW risk verdict before V2 execution; manifest/domain stays v2 | SDK CRE workflows/V3-specific errors/events not validated | Existing V3/CRE tests included in full suite; no SDK support invented |
| Frontend | V2IntentLab.tsx; web/lib/intentV2.ts and v2SignedPackageState.ts | Existing wallet signing, hash checking, simulation and submission | SDK adoption not yet done; legacy parser coercions remain | Typecheck, lint, production build pass; six compatibility assertions pass |

Detailed initial inventory: phase1-evidence/phase-a-audit.md.

## 4. Tests actually run
| Check | Observed result / method |
|---|---|
| Pre-change complete contract suite | **676 passed, 0 failed, 2 optional skips** |
| Final complete contract suite including demo/vector and inherited tests | **691 passed, 0 failed, 2 optional skips** |
| Optional opcode tests, tracing enabled | **2 passed, 0 failed, 0 skipped** separately |
| Deterministic V2 demo, candidate demo and Solidity SDK vector | **3 selected tests passed** |
| Foundry fuzz / stateful invariants | Included in complete suite; copied settings remain fuzz 256 runs, invariants 128 runs × depth 32 |
| SDK | **43 passed, 0 failed**, sequential in-process assertion cases through available JavaScript runtime |
| SDK strict TypeScript / declarations | **PASS**, compiler 5.7.3 API, zero diagnostics, emitted JS/declarations |
| Real viem-client integration example | **PASS**, zero strict type diagnostics; example not executed against a node |
| Existing frontend SDK helpers | **6 assertions passed**, original test assertions transpiled in isolation; original sources unchanged |
| Frontend typecheck / lint | **PASS**, TypeScript/ESLint APIs; zero errors/warnings |
| Frontend production build | **PASS**, installed Next.js 15.5.21 build API; BUILD_ID/build manifest observed; telemetry disabled locally |
| Solidity build / new test formatting | **PASS**; compiler/lint warnings retained in log |
| Extracted local archive entry | Public functions and Solidity calls/policy/digest hashes checked |

The shell PATH lacks Node/npm commands. Compiler, lint, Next build and assertion checks above ran through the available JavaScript tool using installed dependencies; they are not fabricated npm CLI results. An initial embedded node:test stream timed out, so no result was counted from it. The same assertions were then executed in-process; a standard node:test wrapper remains for normal Node CLI use.

**NOT RUN:** npm CLI test/pack/install, npm publication, browser-wallet/live-RPC SDK end-to-end execution, new transaction-receipt gas or mining latency, and formal proofs. Full-suite pass counts include inherited tests, not unique attack classes.

Evidence: phase1-evidence/final-full-tests.log, optional-opcodes.log, phase1-demo.log, sdk-tests-verified.json, sdk-typecheck-final.log, sdk-consumer-typecheck.log, frontend-sdk-compat-tests.json, frontend-typecheck.log, frontend-lint.log, frontend-build-status.json and final-contract-build.log.

## 5. Current verified gas comparison
The matched harness was rerun. **All 90 rows match the earlier research package exactly: 79 measured calls and 11 explicit N/A rows.** This is verification of the existing candidate, not a new SDK optimization.

Cold late-eight-asset successful swap, account-call frame, exactly 5,000,000 gas forwarded:

| Variant | Gas |
|---|---:|
| V2 | 274,132 |
| SCOPE v1 | 271,841 |
| SCOPE v1.1 | 266,739 |
| SCOPE v1.2 candidate | 264,272 |

Candidate saving versus V2: **9,860 gas / 3.5968%**. The candidate still costs **95 more gas** on several non-Swap paths; v1 is slower than V2 on the two-asset swap. All outcomes, selected protected state, recorded events, evidence and refunds are compared by the harness. See phase1-evidence/current-gas-comparison.csv for all scenarios and regressions.

These are account-call measurements, not full receipts. The inherited creation-cost result is historical in this task and was not relabeled as a fresh measurement. The old 4.17% observation belongs to a separate warm ordinary-failure workload and is not substituted for this cold swap.

## 6. Findings and changes in security behavior
1. **Legacy frontend parser coercion confirmed:** string `"false"` becomes boolean true, and numeric literal `9007199254740993` becomes bigint `9007199254740992`. These are import/normalization and availability/display risks, not a demonstrated on-chain authorization bypass: contract EIP-712 verification still binds the actual fields. No original frontend source was changed. The new SDK rejects those representations and verifies signature/hash integrity. Exact observations: legacy-parser-observations.json.
2. **Receipt semantics handled explicitly:** neither a transaction hash nor successful outer receipt is treated as proof of successful execution. A false simulation is not guessed to be a policy violation; actual bound receipt events distinguish policy and ordinary failure.
3. **Mutation and network boundaries hardened in the SDK:** defensive snapshots precede asynchronous prompts; every manifest/domain/call/policy mutation is rejected; owner and agent roles are separate; a changed wallet network during simulation prevents submission. Tests run without real RPCs or funded wallets.
4. **Existing candidate ABI-priority fix preserved:** the previous zero-token/dirty-recipient correction and its strict tests remain; no algorithm was rewritten for appearance or additional gas claims.

No new production-contract security regression was identified or patched by this task. No security assertion was weakened. Broader absence-of-bug/security guarantees remain unproved.

## 7. Working Phase 1 demonstration
Read **PHASE1-DEMO.md**. The primary command runs one deterministic V2 sequence: valid transfer ALLOW, invalid owner BLOCK without nonce use, actual failed swap postcondition inner ROLLBACK with evidence and strike, repeated violations QUARANTINE, and a subsequent valid intent rejected. The same sequence passes on v1.2. This is actual Foundry EVM contract execution and requires no wallet credentials or network deployment.

## 8. SDK package and API
Proposed package **@cresnex/intentlock**, version **0.0.1-phase1.0**, private ESM, TypeScript strict mode, tested viem **2.55.8**. Direct dev versions are pinned; an SDK-only lockfile still needs generation/review before release. Dependencies in this working copy are independent copies, not links that can mutate the original.

Implemented: createIntent, signIntent, simulateIntent, executeIntent, getEvidence and getAgentStatus. Supporting exports include exact hashing/typed-data/literal ABI, strict JSON import/export, error codes and bound receipt decoding. Documentation and typechecked example: **sdk/README.md**, **sdk/examples/integration.ts**. Tools support ABI regeneration and compiler/test checks.

Local unpublished archive: **../cresnex-intentlock-0.0.1-phase1.0-final.tgz**. It is an allowlisted tar/gzip artifact, not an npm-pack result or registry release. Its contents exclude tests/dummy keys, datasets, environment files and node_modules. The initial archive remains preserved. See package-content-audit-final.json for hashes/file list.

No backend dependency, key management, session keys, ERC-4337, ERC-1271 owner support or automatic nonce reservation was invented. V1 migration and CRE/V3-specific SDK integration remain outside validated scope.

## 9. Exact file changes
New authored/interface files (relative to this isolated copy):

- `contracts/test/phase1/Phase1Demo.t.sol`
- `sdk/src/abi.ts`
- `sdk/src/hashes.ts`
- `sdk/src/types.ts`
- `sdk/src/errors.ts`
- `sdk/src/validation.ts`
- `sdk/src/client.ts`
- `sdk/src/receipt.ts`
- `sdk/src/index.ts`
- `sdk/test/solidity-vector.json`
- `sdk/test/sdk.test.mjs`
- `sdk/test/cases.mjs`
- `sdk/examples/integration.ts`
- `sdk/tools/verify.mjs`
- `sdk/tools/generate-abi.py`
- `sdk/package.json`
- `sdk/tsconfig.json`
- `sdk/.gitignore`
- `sdk/.npmignore`
- `sdk/README.md`
- `sdk/LICENSE`
- `PHASE1-DEMO.md`
- `PHASE1-START-HERE.md`
- `PHASE1-REPORT.md`
- New `phase1-evidence/` logs, manifests, vectors, source bindings and current gas CSV

No inherited authored file changed; only generated contracts/out and contracts/cache baseline artifacts were regenerated. New build outputs also include sdk/dist and web/.next. New `web/.env.local` contains **only NEXT_TELEMETRY_DISABLED=1**, not credentials. Independent node_modules copies and a local Git repository/branch were added. Exact content hashes: authored-file-changes.json and final-preservation-check.json.

## 10. Remaining work and approval boundaries
- Generate/review an SDK-only dependency lockfile; run standard Node/npm CLI and npm pack checks in a normal development/CI environment. Review proposed registry scope/name before any approved release.
- Exercise SDK simulation/read/submission against an explicitly approved local or testnet deployment and real wallet provider; test mining-time races/reorg handling. No such deployment is authorized or performed here.
- Incrementally adopt the tested SDK in the existing UI and resolve legacy parser coercions with dedicated regressions; do not silently replace the working frontend.
- Extend malformed-input/ABI interoperability coverage, nonstandard token/callee models, independent SDK/security review and release CI. The current transport tests use in-memory clients; Solidity hash compatibility is actually cross-checked.
- Formal nonce/quarantine/rollback proofs remain **NOT RUN**; earlier toolchain/key prerequisites and modeling gaps persist. Do not relabel Foundry or SDK tests as PROVED.
- Keep workload-specific SCOPE performance regressions and evidence semantics explicit in Phase 1 slides. No unsupported superiority claim is made.

No commit, GitHub push, contract deployment or npm publish may be performed without the user's explicit approval. The current deliverable is a locally verified research demonstration and a reusable SDK foundation, not a production release.
