# Local reproduction

Use fresh output/cache paths to preserve the archived evidence. From `source-audit/contracts`:

```bash
. ../../toolchain/env.sh
systemd-run --user --scope --quiet -p MemoryMax=4G -p MemorySwapMax=0 \
  forge test --offline --threads 1 \
  --out ../docs/research/scope-v11-rerun-NEW/artifacts \
  --cache-path ../docs/research/scope-v11-rerun-NEW/cache --json
```

Default result: 520 passing normal methods and one skipped optional recorder. All 454 accepted V1-era test methods are included. To capture only the bounded opcode diagnostic:

```bash
systemd-run --user --scope --quiet -p MemoryMax=4G -p MemorySwapMax=0 \
  env SCOPE_V11_OPCODE_TRACE=1 forge test --offline --threads 1 \
  --match-contract '^ScopeV11OpcodeTraceTest$' \
  --out ../docs/research/scope-v11-rerun-NEW/artifacts \
  --cache-path ../docs/research/scope-v11-rerun-NEW/cache --json -vvv
```

Do not enable global `--decode-internal` for a whole suite. The opt-in flag controls only a test recorder, never production enforcement or research-collector authorization. These commands create temporary command scopes, with a hard 4 GiB limit covering Forge and compiler children; zero swap; no persistent system configuration change. Compiler memory-limit failures are failures, not test passes. No RPC, Anvil, public network or real assets are used.

Final authoritative results: `final-default-regression.json`, `final-opt-in-opcode-traces.json`. The per-case gas comparison uses `V1_1-bounded-differential.json` and the preserved V1 report; all 22 cases' inputs, original-runtime and protected-state hashes match. The final opt-in trace reproduces all six prior opcode histograms and scalar gas values exactly.
