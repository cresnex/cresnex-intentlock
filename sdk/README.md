# @cresnex/intentlock — internal release candidate 0.0.1-rc.0

An ESM, strict-TypeScript integration package for the existing Cresnex IntentLock V2 ABI, shared by the tested SCOPE variants. It has no backend, key store, deployment service or new on-chain security algorithm. The contract remains the authorization and policy authority; JavaScript validation can always be bypassed and is not the security boundary.

This is an unaudited research prototype, not a production custody package. The name is proposed; registry ownership/availability was not checked. `private: true` intentionally prevents accidental publication. No npm publish command has been run.

## Build and test

With Node.js 22+ and npm available, from this sdk directory:

```bash
npm ci --ignore-scripts --no-audit --no-fund
npm run check:lock
npm run typecheck
npm test
npm run test:exports
npm run check:secrets
npm run test:anvil
npm pack --dry-run --ignore-scripts --json > pack-dryrun.json
node tools/validate-pack.mjs pack-dryrun.json
bash tools/test-consumer.sh
```

The SDK has an npm-generated v3 lockfile with exact direct development versions. Do not run install/pack lifecycle hooks; there are none in this package. CI is manually triggered, checks dependencies and never publishes. The package remains `private: true` and can be installed from a reviewed local tarball. Registry scope ownership is unverified.

This package exports **ESM only**. Use `import`; CommonJS `require` is intentionally unsupported by the exports map. JavaScript and declarations are shipped, with no source maps referencing missing source files. Node >=22 is declared; the local CLI run uses Node 24.22.1 and npm 10.9.2. Older supported Node versions still need CI coverage. viem 2.55.8 is the tested version; other versions allowed by the peer range require compatibility testing.

Actual command outcomes, clean-install status and remaining release gates are recorded in `../docs/research/sdk-release-readiness-report.md`; historical Phase 1 reports describe earlier states.

## API

| Function | Purpose / result |
|---|---|
| `createIntent(input)` | Defensive, deeply frozen v2 intent snapshot; computes canonical ordered calls/policy hashes. Does not reserve a nonce or guarantee semantic policy validity. |
| `signIntent(ownerWallet, intent, account?)` | Requires the expected owner account and current network; signs the exact EIP-712 manifest and verifies canonical EOA recovery. Returns a signed immutable snapshot. |
| `simulateIntent(publicClient, signed)` | Verifies integrity/signature and RPC chain, then simulates executeIntent as the signed agent. Returns `{ outcome, success, evidenceHash, advisory: true }`. |
| `executeIntent(publicClient, agentWallet, signed, options?)` | Requires a matching chain-configured agent wallet, performs fresh simulation and rechecks wallet network before submission. Returns only a transaction hash. |
| `getAgentStatus(publicClient, contract, agent)` | Returns `{ registered, quarantined, strikes }`; strikes is bigint. Use the intended network's client. |
| `getEvidence(publicClient, contract, key)` | Returns a stored policy-violation record or `{ kind: "not-stored", key }`. Ordinary ExecutionFailed keys are not stored in violations; no record is invented. |
| `decodeExecutionReceipt(receipt, signed)` | Binds matching event to contract, intent digest, agent and available calls/module fields. Distinguishes executed, policy-violation, execution-failed and transaction-reverted. Rejects absent/ambiguous outcome logs. |
| `serializeIntent` / `parseSignedIntent` | Canonical decimal-string bigint JSON roundtrip; no unsafe-number or string-to-boolean coercion, hash mismatch or schema migration. |
| `hashCallsV2`, `hashPolicyV2`, `hashIntent`, `intentTypedData`, `intentLockAbi` | Protocol-compatible hashing, typed-data and literal ABI helpers. Low-level hash helpers do not replace input validation or simulation. |

`executeIntent` normally refuses a simulation predicting containment. Only an explicit `{ allowPredictedFailure: true }` allows submission of that prediction, while retaining signature/network/agent checks. This can produce a real policy strike/quarantine and costs gas. Actual execution can still differ after a successful simulation.

## Integration

```ts
import {
  createIntent, signIntent, simulateIntent, executeIntent,
  decodeExecutionReceipt, getEvidence, getAgentStatus,
} from '@cresnex/intentlock';

// Build calls/policy for the actual contract-supported module.
// Owner and agent clients may represent different connected wallets.
const intent = createIntent(input);
const signed = await signIntent(ownerWallet, intent);
const prediction = await simulateIntent(publicClient, signed);
if (!prediction.success) throw new Error('Predicted contained failure');

const hash = await executeIntent(publicClient, agentWallet, signed);
const receipt = await publicClient.waitForTransactionReceipt({ hash });
const outcome = decodeExecutionReceipt(receipt, signed);
// receipt.status === 'success' does NOT imply outcome.kind === 'executed'.
```

`examples/integration.ts` is a typechecked full viem-client template. It is not automatically executed, starts no node and deploys nothing. Supply an unused account-wide nonce, verified account/token/recipient addresses and intentionally configured wallet transports. It takes the validity window from the chosen chain's latest block.

## Validation and protocol boundaries

- All monetary quantities, chain ID and nonce use bigint. Timestamps are safe integer uint48 numbers. This SDK limits chain IDs to positive safe RPC numbers; the raw Solidity field is uint256.
- Version is 2, evidenceMode is 1, operation is Call (0), calls are 1–16, assets/allowances at most 8, and module IDs/data lengths match this V2 implementation. Arrays retain their order and duplicates; nothing is silently sorted/deduplicated.
- Calls cannot target zero/the account itself; token/recipient/spender fields must be nonzero valid addresses. Integer bounds and canonical 65-byte low-s ECDSA signatures are checked.
- Actual target/module semantics, balances, validity time, current owner, nonce state, pauses, allowances, strikes and quarantine remain enforced by the contract during simulation/execution. No cached preview authorizes a later transaction.
- Simulation does not change chain state, reserve a nonce or promise future success. A non-reverting eth_call can return false. A successful mined outer transaction can record a policy violation or ordinary target failure.
- `getEvidence().record.innerEvidenceHash` is distinct from the outer storage key/receipt evidence hash. A zero mapping record does not tell you whether a failure happened: inspect the bound receipt outcome.
- ABI support is explicit V2-compatible behavior, not auto-detection or bytecode verification. Use the verified deployment/chain you intend. RPC responses and receipt inclusion/finality are trusted; decoding is not a cryptographic receipt proof.
- No ERC-4337, ERC-1271 contract-owner, session-key, relayer, backend indexer, key management or automatic nonce allocation support is claimed.

## Evidence

See ../docs/research/sdk-anvil-integration-report.md for real local V2/SCOPE v1.2 EVM validation and ../docs/research/sdk-release-readiness-report.md for current release checks. SDK unit transports are mocked; the Anvil integration uses real viem clients, signatures, transaction receipts and state readbacks. Browser wallets and public-network integration remain untested.

The canonical calls/policy hashing implementation was retained from the existing web/lib/intentV2.ts. Public ABI tuple layouts are generated from the compiled V2 artifact and checked against an actual Solidity calldata vector. No production Solidity algorithm was rewritten.

### V1 and CRE/V3 scope

The SDK targets V2 and the tested SCOPE variants. The repository also contains V1 and a CRE-gated V3 execution boundary. V3 retains the V2 manifest/EIP-712 version but consumes a risk verdict before inherited execution. V1 schema migration, CRE verdict provisioning/reads and V3-specific error/event integration are not validated SDK features; do not infer support from a matching executeIntent selector.
