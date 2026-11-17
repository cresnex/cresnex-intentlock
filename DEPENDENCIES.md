# Paper branch dependencies and reproduction

This is a source branch, not a hermetic toolchain image.

## Solidity toolchain

- Solidity compiler: 0.8.26.
- Foundry configuration: optimizer enabled, 200 runs, `via_ir = true`; fuzz 256 runs; invariants 128 runs at depth 32. See `contracts/foundry.toml`.
- Local Foundry evidence used forge 1.9.0. A different Foundry build may produce different logs or gas values; record the exact version used for each reproduction.
- `forge-std` and OpenZeppelin Contracts are vendored in `contracts/lib` at the revisions documented in the parent snapshot's dependency record: `77041d2ce690e692d6e03cc812b57d1ddaa4d505` and `e4f70216d759d8e6a64144a9e1f7bbeed78e7079`, respectively.
- Remappings are in `contracts/remappings.txt`. Tests run offline and need no RPC endpoint.

## Reproduction

From the repository root:

```bash
bash scripts/paper-demo.sh
```

The script prints the forge version, verifies the 13 listed source-bound hashes, reports historical live-index gaps, and runs the selected tests offline. Foundry may create ignored build/cache files. The script does not recreate archived Anvil receipts, alter evidence, run formal verification, or establish production security.

The vendored sources make Solidity dependencies locally available. The operating system, Python 3 runtime, Foundry binary and solc binary are external runtime/build dependencies and are not included or pinned as a container image. Reproducibility is therefore source-bound but not fully hermetic.
