# Local Anvil SDK integration

From `$HOME/Documents/Codex/2026-11-09/referenced-chatgpt-conversation-this-is-an/outputs/intentlock-sdk-phase1/development`, run:

```bash
bash sdk/tools/test-anvil.sh
```

Requires Node >=22, installed local SDK dependencies and Foundry. The runner builds existing contract artifacts, runs SDK assertions, starts a fresh loopback-only Anvil, tests V2/SCOPE v1.2 through package exports, saves receipts/state to `sdk/test/anvil-evidence/results.json`, and stops Anvil. It does not install dependencies or accept a remote RPC. On this desktop it can locate the bundled Node executable; other machines should have Node on PATH or set INTENTLOCK_NODE_BIN.

A sandbox may require permission to bind a local socket. Tests never use user keys. The public standard Anvil mnemonic is solely a development fixture; derived private keys are not saved. Tests include a deliberate timestamp race that mines a reverted transaction. Evidence is overwritten on rerun; copy it first to preserve a particular run.

See `docs/research/sdk-anvil-integration-report.md` for exact tested state, results and limits.
