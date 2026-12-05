# IntentLock EIP-712 golden vectors

`eip712-vectors.json` is the shared fixed-output fixture consumed by the Solidity, SDK, and frontend regression tests. The expected values are constants in the JSON; test execution does not generate expected results from the implementation being checked.

## Independent reference generator

- Script: [`generate_eip712_vectors.py`](generate_eip712_vectors.py)
- Command: `python3 shared/test-vectors/generate_eip712_vectors.py` from the repository root
- Reference runtime used to create the checked-in fixture: CPython 3.14.10, standard library only
- Cryptography: standalone Keccak-f[1600] / Keccak-256 and manual ABI/EIP-712 encoding in the generator. It imports no Solidity, SDK, frontend, or third-party crypto implementation.

The generator checks in canonical inputs and fixed expected call struct hashes, ordered calls hashes, intent struct hashes, domain separators, and final EIP-712 digests. `callStructHashes` are per-call values in call order. V2 cases additionally include the policy hash.

## Covered schemas and cases

- **V1:** `IntentManifest` in `contracts/src/IntentTypes.sol`, domain name `Cresnex IntentLock`, version `1`, matching `web/lib/intent.ts` and the V1 signing setup in `web/components/IntentBuilder.tsx`.
- **V2:** `IntentManifest`, `ExecutionCall`, and policy hashes in `contracts/src/IntentTypesV2.sol` / `CresnexIntentLockAccountV2.sol`, EIP-712 version `2`, matching `sdk/src/hashes.ts`.
- **V3:** no separate typed-data schema. `CresnexIntentLockAccountV3` inherits V2 and is checked against the same V2 vector from V3 bytecode.
- Vector IDs: `single`, `multi`, `boundary` for each active schema; negative cases cover empty-array encoding, reordered calls, changed chain ID, changed verifying contract, and changed domain version.
- Boundary values include a `uint256` maximum call value and nonce, plus `uint48` timestamps at `2^48 - 2` and `2^48 - 1`. These vectors validate hashing/encoding only; they do not claim the time window is executable at the current block time.
- Empty call arrays have a defined hash but execution rejects zero calls. The Solidity suite checks both facts.

These deterministic vectors cover the listed inputs and mutation cases. They are regression evidence for these exact V1/V2 schemas, not proof of correctness for every possible EIP-712 input or arbitrary protocol policy.

## Run the checks

From the repository root, `make check` includes Foundry tests, SDK typecheck/tests/export checks, and frontend tests/lint/typecheck/build. Individual vector tests can be run with:

```sh
cd contracts && forge test --match-contract Eip712HashVectorsTest
cd ../sdk && npm test
cd ../web && npm run test:sdk
```
