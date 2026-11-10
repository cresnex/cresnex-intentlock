# Cresnex IntentLock

Cresnex IntentLock is an experimental research prototype for executing owner-authorized, policy-constrained smart-account intents. It combines signed intent authorization, policy checks, outcome validation, and evidence-based agent controls. It is not approved for production custody.

The intended GitHub destination is the **private** organization repository `cresnex/cresnex-intentlock`. That repository does not yet exist. No remote is configured in this checkout, and no GitHub repository or remote has been created.

## Research mechanisms

- **SIVA** — signed-intent validation and authorization, including signer, nonce, domain, and call binding checks.
- **SCOPE** — policy and spending-constraint evaluation. SCOPE v1.2 is an experimental candidate; its measured gas advantage applies only to the documented matched cold Swap workload with eight asset-constraint entries involving three distinct token contracts, six entries referencing the same filler token. Other workloads may regress.
- **OBER** — execution-outcome binding and rollback when required postconditions fail.
- **EBAQ** — evidence-based agent strike and quarantine behavior following policy violations.

These names describe the project implementation and research organization. They do not imply formal verification or production assurance. See the reports under [`docs/security/`](docs/security/) and the Phase 1 research package under [`docs/research/`](docs/research/).

## Repository map

- `contracts/` — Solidity accounts, validators, libraries, deployment scripts, Foundry tests, and experimental SCOPE candidates.
- `sdk/` — internal TypeScript SDK release candidate `@cresnex/intentlock@0.0.1-rc.0`.
- `web/` — Next.js research and demonstration frontend.
- `scripts/` — local validation and research analysis scripts.
- `shared/`, `subgraph/`, `cre/`, `x402-demo/` — supporting integration and demonstration projects.
- `docs/research/`, `docs/security/`, `audit-evidence/`, `phase1-evidence/`, `paper-artifacts/` — reports, research records, and evaluation evidence. Frozen Phase 1 files carry manifests and must not be rewritten by routine demo runs.

Snapshot inventory and integrity records are [`SNAPSHOT_APPROVED_FILES.txt`](SNAPSHOT_APPROVED_FILES.txt), [`SNAPSHOT_SHA256SUMS.json`](SNAPSHOT_SHA256SUMS.json), [`SNAPSHOT_SOURCE_COMPARISON.json`](SNAPSHOT_SOURCE_COMPARISON.json), and [`SNAPSHOT_REDACTIONS.json`](SNAPSHOT_REDACTIONS.json). The approved file list is explicit; review it before any later staging. The original freeze manifests reference generated SDK outputs and caches intentionally omitted from this source snapshot, so their copied-file verification is partial; see the readiness report.

This sanitized source snapshot intentionally contains no Git metadata or commit history. Solidity library sources are vendored at the recorded revisions in [`DEPENDENCIES.md`](DEPENDENCIES.md); the original `.gitmodules` file is not part of this flattened snapshot.

## Prerequisites

Use the toolchain versions declared in each package and the recorded research toolchain. The main Solidity suite uses Foundry with Solidity 0.8.26, optimizer enabled at 200 runs and IR compilation. The SDK requires Node.js 22 or newer and npm. The frontend is a separate Node.js package. Check each package's lockfile before installing dependencies. Local testing should use offline dependencies where available; no wallet secret or production RPC credential is needed for unit or in-process EVM tests.

## Local setup and validation

From this repository root:

```bash
cd contracts
forge build --offline
forge test --offline
cd ../sdk
npm ci --ignore-scripts --offline
npm run typecheck
npm test
npm run test:exports
cd ../web
npm ci --ignore-scripts --offline
npm run typecheck
npm run lint
npm run test:sdk
npm run build
```

The clean npm install commands require the exact locked packages to be present in the local npm cache. If they are not, do not silently switch to a public registry; follow the project's approved dependency process. The repository also contains tests and research scripts that use Python and Foundry. Inspect a script before running it because some research or demo scripts write evidence logs.

## CRE configuration

Deployment-specific CRE endpoint configurations are intentionally omitted. Start from [`cre/intentlock-risk/config.example.json`](cre/intentlock-risk/config.example.json), obtain approved endpoint and receiver settings through the project owner, and create local `config.staging.json` or `config.production.json` files. Those concrete filenames are ignored by Git. Do not commit access-bearing endpoint URLs or credentials.

The previously recorded Phase 1 baseline was 706 Solidity tests passing (two skipped), 43 SDK assertions, 61 frontend checks, and 32 local Anvil scenario groups with 36 actual receipts. Those are historical recorded results; reproduce them with the archived commands and evidence before citing them as a fresh run. Formal verification was **NOT RUN**.

## Phase 1 demonstration

The Phase 1 local demo is documented in [`PHASE1-DEMO.md`](PHASE1-DEMO.md) and [`docs/research/phase1-demo-runbook-corrected-v1.md`](docs/research/phase1-demo-runbook-corrected-v1.md). Review its evidence verification instructions before execution. Demo runs rewrite selected logs, so preserve the original sealed snapshot before running it again. Offline demo outcomes and earlier real local Anvil integration receipts are distinct evidence categories.

The measured SCOPE v1.2 comparison is V2: 274,132 gas and SCOPE v1.2: 264,272 gas, a 9,860 gas (3.60%) reduction for the matched workload described above. It is not a general gas guarantee or a matched baseline against another paper.

## Security and limitations

This is an experimental security research prototype, not a production custody system. Production security readiness is **NOT READY**. SCOPE v1.2 is experimental, token semantics and supported-asset assumptions require further validation, and the independent security audit is incomplete. Formal verification is **NOT RUN**. Read [`SECURITY.md`](SECURITY.md), [`docs/security/token-support-policy-v1.md`](docs/security/token-support-policy-v1.md), and [`docs/security/production-security-gap-analysis.md`](docs/security/production-security-gap-analysis.md) before evaluating or extending the system.

No package has been published and no contract deployment is authorized by this repository. Do not put real private keys, seed phrases, API credentials, or funded wallet material in the worktree.

## Preserved research snapshot notes

The pre-handoff README contained this earlier local research summary. It is retained here as historical snapshot information; its counts and archived checks were not rerun as part of repository preparation:

- All work was local; the original repository and earlier research archives were preserved.
- The previous reading order was `algorithm-improvement-report.md`, `algorithm-security-review.md`, `confirmed-findings.md`, `gas-comparison.csv`, `security-equivalence-matrix.md`, `formal-verification-status.md`, `prior-work-comparison.md`, and `phase1-presentation-results.md`.
- The experimental implementation is `contracts/research/scope-v1_2/`; controlled measurements and tests are in `contracts/test/evaluation/` and `contracts/test/research/ScopeV12*`.
- Historical offline EVM run logs remain under `audit-evidence/`. The host-specific runner used at that checkpoint is intentionally omitted from this upload candidate; use the current Foundry commands above for normal local testing.
- The earlier README identified `audit-evidence/algorithm-matrix-final.log`, `algorithm-matrix-repeat.log`, `deployment-gas-final.log`, and `candidate-after-performance-final.log` as authoritative measurements, with earlier intermediate logs retained for auditability.
- It recorded 4,723 original files unchanged, the original Git status and HEAD unchanged at that earlier checkpoint, and 2,719 untracked research files. It pointed to `audit-evidence/preservation-check-final.json`, and recorded that ten final check commands returned zero.
- It also recorded source hashes and compiler template sizes, with account and validator templates within the runtime/initcode size limits checked at that checkpoint.
- The host-specific report-generation helper is intentionally omitted from this upload candidate. Archived measurement logs and datasets remain; reproducing the report calculations requires a separately reviewed portable analysis script.

These statements describe the earlier frozen research checkpoint. The source development checkout used to prepare this snapshot had a shallow history; this fresh snapshot intentionally carries no Git metadata. [`FINAL_UPLOAD_APPROVAL_REPORT.md`](FINAL_UPLOAD_APPROVAL_REPORT.md) records the current candidate and validation status.
