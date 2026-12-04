# ETHGlobal Agentic Markets continuity record

## Pre-existing work

The original checked-in snapshot is commit `10eb488` (`Initial Cresnex IntentLock private snapshot`, 2026-11-10). Baseline cleanup and EIP-712 vector work are recorded separately in commit `45756ab` (`chore(baseline): fix EIP-712 vector checksum and archive pre-hackathon research artifacts`). Together, these commits define the pre-feature baseline. The baseline contains the following work:

- `CresnexIntentLockAccount` (V1) and `CresnexIntentLockAccountV2`, separate non-upgradeable contracts with separate EIP-712 domains and ABIs.
- V2's twelve `PolicyModule` values, ERC-4626-shaped deposit and withdrawal checks, yield-rebalance postconditions, and Phase 3 treasury, payroll, and subscription success state.
- `Phase4PolicyValidator`, an immutable validation helper used by V2.
- `CresnexIntentLockAccountV3`, a research subclass that gates inherited V2 execution on a CRE risk verdict.
- The internal TypeScript `sdk/`, Next.js `web/` dashboard, V2 `subgraph/`, `cre/` risk workflow, and separate `x402-demo/` payment demonstration.
- Solidity mocks, unit/fuzz/invariant/evaluation suites, and prior research records now organized under `docs/archive/`.

The baseline cleanup commit includes the shared EIP-712 test vectors, related test changes, architecture and build configuration updates, and archival moves. These changes predate the Uniswap feature and must not be presented as hackathon feature work.

`docs/ethonline-2026.md` cites `b5aaed21`, a snapshot hash absent from this checkout's Git object database. It is a historical reference, not a verifiable ancestor in this repository.

## New Agentic Markets work

The planned feature is a policy-enforced Uniswap V3 `exactInputSingle` path on Base Sepolia. The current V2 `Swap` module validates a generic router address and relies on signed calls, asset deltas, and allowance limits; it does not decode Uniswap calldata. The specific selector validation, router mock, SDK adapter, dashboard flow, tests, and live testnet demonstration described in [the specification](specs/agentic-markets-uniswap.md) are new work and are **not implemented or deployed in this record**.

As implementation proceeds, record each feature commit and update this section with the exact commit IDs, files, tests, and deployment transaction/block references. Keep the baseline and feature commits separate. Do not squash the project history into a single submission commit.

## Submission disclosure

The Continuity submission should identify the pre-existing code and repositories in the project description and demo, and clearly show which behavior was added during the event. The new feature code must remain open source. ETHGlobal's [rules on pre-existing work](https://ethglobal.vercel.app/rules) require written disclosure of pre-existing work and repo history as part of the submission.
