# Phase 1 dependency inventory — corrected documentation v1

The original 537-file manifest is a **selective source/evaluation freeze**, not a fully hermetic toolchain snapshot. Its role is integrity checking of the listed files, not proof of identical execution on every host.

| Layer | Recorded requirement / evidence |
|---|---|
| Solidity compiler | solc 0.8.26+commit.8a97fa7a; artifact metadata targets Cancun |
| Build settings | Optimizer enabled, 200 runs, viaIR; `contracts/foundry.toml` |
| Foundry | Tested 1.9.0; fuzz 256, invariant 128 runs/depth 32 |
| Solidity libraries | Copied forge-std package 1.9.7; OpenZeppelin package 5.3.0; remappings in `contracts/remappings.txt` |
| Expected library gitlinks | forge-std `77041d2ce690e692d6e03cc812b57d1ddaa4d505`; OpenZeppelin `e4f70216d759d8e6a64144a9e1f7bbeed78e7079` |
| Runtime | Tested Node 24.22.1; package declares >=22, whose lower bound remains untested here; npm 10.9.2 |
| SDK build | TypeScript 5.7.3, viem 2.55.8, @types/node 22.13.4; npm-generated v3 lockfile, 19 packages |
| Local orchestration | Bash, Python 3 and ripgrep; installed compiler and copied libraries; no downloads during offline demo |

The recorded gitlinks are expected source-control identities, not a new certification that copied library trees are pristine checkouts of those commits. Neither installed node_modules nor Solidity library trees nor compiler/runtime binaries are included in the original 537-file manifest. The SDK lockfile records resolution and integrity, but does not freeze host/platform behavior. Helpers such as `sdk/tools/verify.mjs` compile and emit dist; reading them is not equivalent to executing a new build.

The offline demo uses existing deterministic fixtures and requires no network, wallet or credentials. Its dependencies must already be present. The machine-readable inventory is `phase1-corrected-v1-evidence/dependency-inventory.json`. No dependency installation, build, test or benchmark was run for this documentation correction. **Formal verification NOT RUN.**
