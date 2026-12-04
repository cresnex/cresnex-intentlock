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

The policy-enforced Uniswap V3 `exactInputSingle` implementation is new work, separate from the baseline:

- Contract validator, deterministic mock, and V2 unit tests: `2a7e1e9`.
- Foundry, SDK, and web CI workflow: `3e75f01`.
- TypeScript calldata and V2 policy adapter: `5e989ee`.
- Dashboard market configuration, exact-input preset, and policy-violation scenarios: recorded in the commit updating this section.

`V2IntentLab` uses the SDK adapter to build a compliant call and the matching signed input/output bounds. Its explicit excessive-input and wrong-recipient scenarios modify only the encoded test call, leaving the signed policy intact so `Phase4PolicyValidator` can reject it and the existing evidence timeline can display the durable `PolicyViolation`.

Base Sepolia WETH and Circle USDC addresses are configured for chain `84532`, with fee tier `3000`. Uniswap's [published Base Sepolia deployment](https://developers.uniswap.org/docs/protocols/v3/deployments/v3-base-deployments) is `SwapRouter02` (`0x94cC0AaC535CCDB3C01d6787D6413C739ae12bc4`); its [current V3 router interface](https://github.com/Uniswap/swap-router-contracts/blob/main/contracts/interfaces/IV3SwapRouter.sol) omits `deadline` and uses a different selector from this feature's eight-field `0x414bf389` call. The dashboard displays that published address for reference but does not use it as the feature router. Set `NEXT_PUBLIC_BASE_SEPOLIA_EXACT_INPUT_SINGLE_ROUTER` only to a verified eight-field-compatible deployment before signing. Local Foundry router and token addresses must be supplied with `NEXT_PUBLIC_LOCAL_UNISWAP_V3_ROUTER`, `NEXT_PUBLIC_LOCAL_WETH_ADDRESS`, and `NEXT_PUBLIC_LOCAL_USDC_ADDRESS`.

No live Base Sepolia swap transaction is claimed. A transaction hash, block, account, and compatible router must be recorded only after an actual testnet execution. Keep the baseline and feature commits separate; do not squash the project history into a single submission commit.

## Submission disclosure

The Continuity submission should identify the pre-existing code and repositories in the project description and demo, and clearly show which behavior was added during the event. The new feature code must remain open source. ETHGlobal's [rules on pre-existing work](https://ethglobal.vercel.app/rules) require written disclosure of pre-existing work and repo history as part of the submission.
