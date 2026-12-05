# IntentLock Phase 1 + SDK foundation

This is an isolated local working copy on branch `research/sdk-phase1`, based on source commit `60fcd0a715fe4dd05bcf0771d69b5e99c775857f`. It includes preserved untracked research material; the commit alone does not reproduce that material. No new commit, push, network deployment or npm publication occurred.

- [Current report](PHASE1-REPORT.md): repository audit, architecture, tests, gas, findings, exact changes and remaining work.
- [Working local demonstration](PHASE1-DEMO.md): deterministic ALLOW/BLOCK/ROLLBACK/QUARANTINE.
- [SDK API and integration guide](sdk/README.md): actual supported interface and limitations.
- [Phase A implementation matrix](phase1-evidence/phase-a-audit.md).
- [Current gas observations](phase1-evidence/current-gas-comparison.csv).

The earlier algorithm-research reports and audit-evidence directory remain preserved as historical inputs. Current Phase 1 evidence is under `phase1-evidence/`.

SDK structure:

```text
sdk/
  package.json                 private ESM research package
  tsconfig.json                strict TypeScript
  src/
    abi.ts                     generated literal V2 ABI
    types.ts                   typed manifests, policies and outcomes
    hashes.ts                  existing canonical hashing + EIP712
    validation.ts              immutable snapshots and strict JSON/ranges
    client.ts                  signing, simulation, submission and reads
    receipt.ts                 bound execution outcome decoding
    errors.ts                  stable client error codes
    index.ts                   public exports
  dist/                        emitted JavaScript and declarations
  test/                        43 executable assertion cases + Solidity vector
  examples/integration.ts      typechecked viem client example; never auto-run
  tools/                       compiler/test runner and ABI regeneration
  README.md / LICENSE
```

The nearby `.tgz` is a local unpublished archive assembled from a strict package-file allowlist. It contains no research corpus, environment files, tests, dummy keys or node_modules. `npm pack`, registry ownership checks and npm publish were not run.
