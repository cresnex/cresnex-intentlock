# Cresnex IntentLock

Cresnex IntentLock is a security research prototype for owner-authorized, policy-constrained smart-account execution. It combines signed intent authorization, bounded calls, outcome checks, and evidence-based agent controls. It is not audited, production-ready, or intended to custody real assets.

Repository: [github.com/cresnex/cresnex-intentlock](https://github.com/cresnex/cresnex-intentlock) · License: MIT.

## Repository structure

| Path | Purpose |
| --- | --- |
| `contracts/` | Solidity accounts, immutable policy validator, mocks, deployment scripts, and Foundry suites |
| `sdk/` | Internal TypeScript SDK for V2 typed data, package validation, submission, and receipt decoding |
| `web/` | Next.js V1/V2 dashboard and research demonstrations |
| `x402-demo/` | Separate Express x402 payment demonstration |
| `subgraph/` | V2 event indexer for violation evidence and agent history |
| `cre/` | Chainlink CRE risk workflow and V3 research integration |
| `shared/` | ABI snapshots, deployment records, and cross-language test vectors |
| `specs/` | Feature specifications, including the Agentic Markets Uniswap work |
| `docs/archive/` | Prior reports, evaluation evidence, and research artifacts retained from the baseline |
| `docs/` | Architecture, security boundaries, schemas, and runbooks |

## Current architecture

`CresnexIntentLockAccount` (V1) and `CresnexIntentLockAccountV2` are separate, non-upgradeable accounts with distinct EIP-712 domains and ABIs. V2 adds bounded asset and allowance arrays, twelve policy modules, ERC-4626-shaped deposit/withdrawal checks, controlled yield-rebalance outcomes, and successful treasury, payroll, and subscription registries. Its immutable `Phase4PolicyValidator` checks policy shape and postconditions; the account authenticates, consumes nonces, executes through an external self-call, and retains policy-violation evidence. V3 is a research subclass that adds a CRE verdict gate while preserving the V2 intent schema.

The SDK and browser V2 flow use V2 typed data. The subgraph indexes V2 violations. The x402 demo and CRE workflow are separate integration demonstrations; their live external integrations are not equivalent to a production deployment. See [the architecture](docs/architecture.md), [the EIP-712 schema](docs/eip712-schema.md), and [security limitations](SECURITY.md).

## Quickstart

Use Node.js 22 or newer, Foundry, and dependencies already available in each package. From the repository root:

```bash
forge test --root contracts
cd sdk && npm ci && npm test && npm run typecheck
cd ../web && npm ci && npm run test:sdk && npm run lint && npm run typecheck && npm run build
```

The SDK and web packages currently track `package-lock.json`, so use `npm ci` for reproducible installs. `make check` runs formatting, contract build/tests, SDK checks, and frontend checks. Some project scripts write artifacts or logs; inspect the target before running them when preserving a clean tree matters. Local contract tests use mocks and do not require funded wallets or a live RPC endpoint.

## Continuity Track

This repository contains substantial work predating ETHGlobal Agentic Markets. The existing account, SDK, dashboard, x402 demonstration, CRE integration, subgraph, and research records are the baseline. The new Uniswap V3 integration validates classic `SwapRouter` calldata (`0x414bf389`) and Base Sepolia `SwapRouter02` calldata (`0x04e45aaf`) against the V2 swap policy, then checks measured token balance deltas inside the isolated execution frame.

- [Selector and tuple validation in `Phase4PolicyValidator`](contracts/src/policies/Phase4PolicyValidator.sol#L378-L442)
- [Pre-call snapshots and post-call balance-delta enforcement in V2](contracts/src/CresnexIntentLockAccountV2.sol#L305-L324) and [the outcome checks](contracts/src/CresnexIntentLockAccountV2.sol#L819-L842)
- [Continuity boundary and commit history](CONTINUITY.md)
- [Uniswap V3 calldata and policy specification](specs/agentic-markets-uniswap.md)
- [Uniswap integration feedback](FEEDBACK.md)

The pre-existing V2 baseline is recorded at `10eb488` and baseline cleanup at `45756ab`. Agentic Markets additions follow those commits; see [`45756ab..1957155`](https://github.com/cresnex/cresnex-intentlock/compare/45756ab...1957155). The local Uniswap router is a test mock, not a Uniswap deployment. No live Base Sepolia swap is claimed.

## Research status

The contracts are security-critical research code. Formal verification has not been run and the independent security audit is incomplete. Historical test and gas results in archived reports are not fresh verification results. No deployment or package publication is authorized by this repository. Do not place private keys, seed phrases, API credentials, or funded wallet material in the worktree.
