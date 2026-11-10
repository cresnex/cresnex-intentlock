# Dependency and reproduction notes

This is a source snapshot, not a hermetic toolchain image. It includes source locks and two vendored Solidity libraries, but no `.git` metadata, `node_modules`, Foundry cache/output, npm CLI binary, RPC credentials, or endpoint-specific CRE configuration.

## Solidity

- Compiler settings: Solidity 0.8.26, optimizer enabled with 200 runs, `via_ir = true`, as recorded in `contracts/foundry.toml`.
- Recorded local Foundry version: 1.9.0. The checked-in general CI workflow currently requests Foundry 1.7.1; this differs from the locally recorded validation toolchain and should be reconciled before relying on remote CI results.
- `contracts/lib/forge-std` is vendored from gitlink revision `77041d2ce690e692d6e03cc812b57d1ddaa4d505`; both upstream MIT and Apache license files are retained.
- `contracts/lib/openzeppelin-contracts` is vendored from gitlink revision `e4f70216d759d8e6a64144a9e1f7bbeed78e7079`; its license file is retained.
- `contracts/remappings.txt` points Foundry imports to these vendored source directories. No submodule clone is needed for the snapshot.

With Foundry and solc already installed:

```bash
cd contracts
forge build --offline
forge test --offline
```

## TypeScript and frontend

- SDK: Node.js 22 or newer; `sdk/package-lock.json` pins npm dependencies. Node.js 24.22.1 and npm 10.9.2 were used for the most recent recorded local checks.
- Frontend: Node.js and `web/package-lock.json`.
- x402 demo: Node.js and `x402-demo/package-lock.json`.
- The package dependency trees are not included. A clean host needs the approved npm registry or a populated local cache before `npm ci`; offline installs work only when the lockfile tarballs are already cached.

```bash
cd sdk && npm ci --ignore-scripts
npm run typecheck && npm test && npm run test:exports
cd ../web && npm ci --ignore-scripts
npm run typecheck && npm run lint && npm run test:sdk && npm run test:risk && npm run test:x402 && npm run build
```

## CRE risk workflow

The project uses `cre/intentlock-risk/bun.lock` and Chainlink CRE SDK imports. The CRE toolchain version was not established by this snapshot preparation. Deployment-specific `config.production.json` and `config.staging.json` files are excluded and ignored. `cre/intentlock-risk/config.example.json` contains placeholders only; obtain approved endpoint, threshold, validity, receiver, and gas settings from the owner before local execution.

## Reproduction evidence

The Phase 1 evidence and research artifacts are copied with their existing manifests. The recorded historical baseline is 706 Solidity tests passing, 2 skipped; this is not a fresh result from the clean snapshot. The SDK and frontend check results from snapshot preparation are recorded in the separate `PRIVATE_SNAPSHOT_READINESS.md` report. Formal verification is **NOT RUN** and production security is **NOT READY**.
