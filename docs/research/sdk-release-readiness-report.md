# Cresnex IntentLock SDK — internal release readiness

**Recommendation: GO for a controlled internal, tarball-only release candidate, `@cresnex/intentlock@0.0.1-rc.0`, using the tested artifact.** Keep `private: true`; this is not approval to publish to any registry, use production custody, promote experimental SCOPE, or claim formal verification. No package was published, no GitHub write/commit/push/PR occurred, and no public blockchain deployment occurred.

## 1. Exact Git state and preservation

Isolated development copy: `[LOCAL_PATH]`.
Branch: `research/sdk-phase1`. HEAD: `60fcd0a715fe4dd05bcf0771d69b5e99c775857f`. The working tree contains substantial pre-existing untracked research; it was not reset, cleaned or committed. Full initial/final status are saved in `sdk/release-evidence/git-status-before.txt` and `git-status-after.txt`.

The pre-existing tracked `README.md` modification was preserved unchanged during this task. The original checkout `[LOCAL_PATH]` has **4723 checked files unchanged**. The earlier frozen algorithm package has **4940 checked files unchanged**. Production/research Solidity, SDK implementation under `sdk/src`, prior research reports, and the previous Anvil evidence are unchanged. See `preservation.json` for exact changed-file hashes. Generated build/cache files were refreshed, including frontend `tsconfig.tsbuildinfo`. Original Git HEAD and status also match prior evidence using the identical `--untracked-files=all` comparison (`original-git-preservation.json`).

## 2. Package audit and resulting changes

The initial package was `0.0.1-phase1.0`, ESM-only, private, with declarations, broad copied frontend dependencies, no SDK lockfile, no verified npm CLI installation/packing/consumer checks, and source maps referring to unpublished sources. Its SDK implementation and exported APIs required no change.

Current package:

- Version **0.0.1-rc.0**, `private: true`, ESM-only explicit `import`/`types` exports. CommonJS `require` is intentionally rejected and tested. Node **>=22** is declared; actual local checks used Node **24.22.1**, npm **10.9.2**, TypeScript **5.7.3**, viem **2.55.8**. No new runtime dependency was introduced.
- Existing viem peer range remains `>=2.55.8 <3`; only 2.55.8 has been validated here. Exact dev versions and their **19-package** closure are in `sdk/package-lock.json`.
- Source/declaration maps are disabled and excluded from the package. Published files are precisely JS, declarations, README, LICENSE and package.json. Old generated map files may remain locally but are not packed.
- No install/prepare/pack/publish lifecycle hooks exist. `npm pack` uses `--ignore-scripts`, and dependency installations use `--ignore-scripts --no-audit --no-fund` with audit performed separately.
- Original copied SDK dependencies were preserved in `sdk/release-evidence/dependencies-before-rc`; SDK now uses a clean offline install from its own lockfile. These backups/toolchains/cache/evidence are excluded from the tarball.

Changed existing authored files:

- `sdk/package.json`: RC metadata, precise file allowlist, actual CLI unit-test invocation, local release/check scripts; publication remains disabled.
- `sdk/tsconfig.json`: disable dangling source/declaration maps.
- `sdk/README.md`: current install/API scope, ESM-only behavior, evidence and reproducible commands.
- `sdk/test/anvil.integration.mjs`: configurable **local evidence output directory only**, so new runs preserve baseline history; no change to tested security expectations.
- `web/lib/intentV2.ts`: strict JSON parsing and bounded unsigned integers.
- `web/components/V2IntentLab.tsx`: reject invalid drafts before signing, display field errors, invalidate the previous signed package on failed import.
- `web/package.json`: run real existing/new test assertions without subprocess isolation obscuring test counts in this environment.

Added authored files:

- `sdk/package-lock.json`
- `web/lib/intentV2.security.test.ts` (40 tests), `web/lib/v2DraftValidation.ts`, `web/lib/v2DraftValidation.test.ts` (15 tests)
- `sdk/tools/check-lock.mjs`, `package-check.mjs`, `scan-secrets.mjs`, `validate-pack.mjs`, `consumer-smoke.mjs`, `test-consumer.sh`, `release-check.sh`
- `.github/workflows/sdk-release-candidate.yml`
- This report, `sdk/release-evidence/` logs, provenance and local RC tarball.

## 3. Security findings, fixes and impact

### Frontend import coercion

Previously `Boolean("false")` became true, `Number` coerced module/operation/timestamps, and `BigInt(number)` accepted already-rounded JSON numbers. The new parser requires an actual boolean; numeric enums/operations/timestamps must have the expected number type and integer bounds. Every bigint JSON field requires a canonical unsigned decimal **string** of at most 78 digits and at most uint256. Chain ID must be positive and safely representable by the wallet. Invalid addresses, zero owner/account/agent/target, malformed hex, unsafe values, invalid windows and incorrect hashes fail closed with field-specific errors.

**Compatibility:** this preserves the application's own `stringifyPackageV2` format, false booleans, zero amounts, large exact decimal bigint values and canonical hash outputs. Third-party imports that used JSON numeric tokens for bigint fields, string booleans, coerced enum values or hexadecimal/whitespace bigint strings are now rejected intentionally. Zero addresses used as explicit policy/native sentinels are not globally forbidden; core authorization addresses and call targets cannot be zero.

### Draft UI coercion

The draft previously replaced malformed addresses/calldata/amounts with zero/empty values. A shared validator now checks relevant fields, uint256 amounts, chain IDs, recipients, selectors and optional batch calls before draft construction/signing. Incomplete or invalid drafts cannot be signed and show a clear error. Unused optional fields can remain empty; administrative approved-address absence retains its existing zero sentinel. Failed JSON imports clear prior signed state, preventing an old package from remaining ready after a rejected replacement.

These are client integrity/usability improvements. The Solidity contract remains the authorization boundary. Import parsing checks shape and content hashes; it is not a proof of signature authorization, current nonce availability or semantic policy validity. No contract security check or existing test was removed.

### Dependency audit finding

The first live registry audit reported **high** severity `GHSA-mrhx-c7xc-m3w5`, “Zod can exhaust memory while validating oversized constrained collections,” for zod **4.4.3** (reported affected range `<4.6.6`). It was inherited as abitype's unused **optional peer** from the copied frontend dependency tree, not imported by this SDK. No SDK validator used or removed zod schemas.

The SDK lock was regenerated without this unused optional peer. Previously verified resolution/integrity metadata was retained for the remaining npm-selected packages, then normalized by npm and validated with a real clean `npm ci`. The final tree has 19 packages and no zod. The **full** registry audit, without omitting dependency classes, reports **0 vulnerabilities**. Initial finding and final audit are both preserved. Consumers that independently add vulnerable zod must assess that dependency themselves; this does not repair the separate original frontend dependency tree.

## 4. Actual npm CLI, integrity and install results

The npm CLI was absent initially. With explicit user authorization, npm **10.9.2** metadata and tarball were downloaded **only from registry.npmjs.org**, verified against published SHA-512 and SHA-1, and used from a local toolchain. The verification relies on HTTPS/official metadata, not an independent signature. No installer was downloaded/executed. npm user configuration is an empty local file, preventing use of user registry credentials.

Initial offline lock/install attempts encountered `ENOTCACHED`. With separate authorization, 20 exact original-lock tarballs were fetched from the same registry and each SHA-512 verified; the final tree uses 19 of them. The isolated cache was seeded from these bytes. All clean installs and local consumer installs then ran offline with lifecycle scripts disabled. The earlier optional-peer lock regeneration initially omitted resolution metadata; retaining already verified metadata and rerunning npm corrected it before the final successful clean install.

| Check | Actual final result |
|---|---|
| `npm --version` | 10.9.2 |
| `npm run check:lock` | PASS; v3 lock, exact roots, 19 integrity-pinned packages |
| `npm ci --offline --ignore-scripts --no-audit --no-fund` | PASS; added 19 packages |
| `npm run typecheck` | PASS |
| `npm run build` | PASS |
| `npm test` | **43 tests passed**, 0 failed |
| `npm run test:exports` | PASS; exports/declarations/private flag/no lifecycle hooks |
| `npm run check:secrets` | PASS focused source/dist credential-pattern check |
| `npm pack --dry-run --offline --ignore-scripts --json` | PASS, exact 19-file allowlist |
| `npm pack --offline --ignore-scripts --json` | PASS; local tarball only |
| Clean temporary tarball consumer | PASS; offline install, ESM execution, CJS rejection, strict declaration typecheck |
| `npm ls --all --offline --json` | PASS; optional unavailable peers remain optional |
| `npm audit --offline=false --audit=true --json --registry=https://registry.npmjs.org` | PASS; final **0 known vulnerabilities** |
| `npm run check:release` | PASS complete combined local gate |

The offline audit also returned zero, but it is not used as current advisory evidence. The approved live audit is the authoritative observation for this run. No automatic audit fix, dependency audit suppression, registry publication or package-name ownership check was performed.

## 5. Package contents and artifact

Artifact: `sdk/release-evidence/cresnex-intentlock-0.0.1-rc.0.tgz` (**16267 bytes**).
SHA-256: `af4137fa842b3cbe6aa86e4e735417b6f0f76331b9817f2348dd7f36f79fcab1`.
Integrity: `sha512-q6MxGl66Sd3qSXgnOwoVSCRItIprwaH26CfqKu3ZXimGZX072i68FD/3FtgwLaHiCaO7qZqU8Q1cK4G2Vo+egw==`.
The saved tarball's bytes were independently compared with npm's reported SHA-512 integrity. Exact file names/sizes:

| File | Bytes |
|---|---:|
| `LICENSE` | 1088 |
| `README.md` | 8248 |
| `dist/abi.d.ts` | 29266 |
| `dist/abi.js` | 34199 |
| `dist/client.d.ts` | 1093 |
| `dist/client.js` | 7142 |
| `dist/errors.d.ts` | 448 |
| `dist/errors.js` | 203 |
| `dist/hashes.d.ts` | 3088 |
| `dist/hashes.js` | 3101 |
| `dist/index.d.ts` | 869 |
| `dist/index.js` | 474 |
| `dist/receipt.d.ts` | 326 |
| `dist/receipt.js` | 3048 |
| `dist/types.d.ts` | 3394 |
| `dist/types.js` | 230 |
| `dist/validation.d.ts` | 775 |
| `dist/validation.js` | 8345 |
| `package.json` | 1088 |

No node_modules, .env, credentials, lockfile, tests, dummy keys, Anvil mnemonic, RPC endpoints, logs, research data, toolchain or source maps are packed. A fixed allowlist is checked before acceptance. Focused secret scanning is not a claim of exhaustive organization-wide secret detection; no user secret was read or supplied.

## 6. Regression and integration results

| Suite | Observed result |
|---|---|
| Foundry full suite | **691 passed, 0 failed, 2 skipped** |
| SDK actual CLI unit tests | **43 passed, 0 failed** |
| Existing frontend compatibility | **6 passed** |
| New strict import tests | **40 passed** |
| New draft validation tests | **15 passed** |
| Frontend combined SDK checks | **61 passed, 0 failed** |
| Actual npm Anvil integration | **32 scenario groups passed**, 0 failed, **36 receipts** |
| Frontend CLI typecheck | PASS |
| Frontend CLI ESLint | PASS |
| Frontend CLI production build | PASS |
| Solidity build/demo formatting | PASS |

Both V2 and SCOPE v1.2 retain ALLOW, invalid-signature denial, wrong chain/account, expiry, replay prevention, modified/reordered calls, wrong recipient, excessive spending, postcondition rollback, ordinary target failure without strikes, persistent strikes and quarantine. New receipts/state are in `sdk/release-evidence/anvil/results.json`; the old `sdk/test/anvil-evidence/` directory remains unchanged. The temporary Anvil process stopped (`anvilStopped=true`). No new gas-saving claim is made and frozen benchmark artifacts were not touched. Optional opcode tests retain their previous separate evidence; they were not rerun in this task.

## 7. CI foundation

The new workflow has **manual workflow_dispatch only**, read-only repository permissions, an explicit registry-access input gate, pinned Node/npm/Foundry versions, script-disabled npm ci, lock/typecheck/tests/build/export checks, full dependency audit, focused secret check, package file allowlist, local Anvil and clean consumer checks. It has **no publish/deploy/push step**. Artifacts are limited to logs/JSON, excluding dependency/cache/toolchain backups. YAML was parsed locally; **remote CI was NOT RUN**. Action tags and the hosted runner image remain upstream-controlled; pin action SHAs/runner provenance before enabling it as an organization release authority.

## 8. Remaining blockers and security limitations

There is no remaining failure in the local internal-tarball acceptance gate. Conditions for any broader release:

- Registry publication remains intentionally blocked by `private: true`; registry scope ownership, provenance/signing, publishing access and distribution policy require separate review/approval.
- Remote CI and the declared Node 22 lower bound have not been exercised here. Tested runtime is Node 24.22.1. Other viem versions in the peer range are unverified.
- The secret check is focused; dependency audits are point-in-time and do not establish absence of vulnerabilities.
- The parser changes target V2 package import and draft signing. Legacy V1, administrative-console and x402 input paths were not comprehensively audited in this task.
- No browser/hardware-wallet, public-network, adversarial-token, reorg/finality or concurrent submission evaluation was added. Frontend helper/guard tests, typecheck, lint and build passed; an interactive browser UI test was not run.
- SCOPE v1.2 remains experimental. V1 migration, CRE/V3, ERC-1271 and relayer/account-abstraction workflows are not validated package features.
- Formal verification remains **NOT RUN**. Foundry/SDK/EVM tests are bounded experimental evidence.

**GO** means a reviewed internal pilot using this exact local artifact and tested V2/SCOPE scope, with development-only assets. **NO-GO** for public npm publication, production custody or claims of formal verification.

## 9. Exact reproduction

From the isolated root, activate the verified local CLI (or use your independently approved Node/npm installation):

```bash
source sdk/release-evidence/toolchain/env.sh
cd sdk
npm --version
npm ci --offline --ignore-scripts --no-audit --no-fund
npm run check:release
npm pack --dry-run --offline --ignore-scripts --json > release-evidence/npm-pack-dryrun.json
node tools/validate-pack.mjs release-evidence/npm-pack-dryrun.json
npm pack --offline --ignore-scripts --json --pack-destination release-evidence
# Advisory network access requires authorization; this run had it:
npm audit --offline=false --audit=true --json --registry=https://registry.npmjs.org
cd ../web
npm run test:sdk
npm run lint
npm run build
npm run typecheck
cd ../contracts
"$HOME/.foundry/bin/forge" test
"$HOME/.foundry/bin/forge" fmt --check test/phase1/Phase1Demo.t.sol
```

`check:release` includes the clean temporary consumer and local Anvil. A sandbox may require loopback binding approval. The clean consumer is removed afterward; evidence remains. The isolated cache is required for offline installation; a fresh machine must provision exactly the approved lockfile tarballs first. Registry audit requests send package names/versions only. New evidence overwrites only this task's `release-evidence/anvil`, not baseline history.

## 10. Next engineering task

Review and enable the manually gated CI in an approved repository workflow, pin action SHAs, and add Node 22 plus browser-wallet coverage. Keep the exact local RC artifact private until those release-process checks and registry authorization are complete.
