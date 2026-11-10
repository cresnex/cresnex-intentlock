#!/usr/bin/env bash
# Offline in-process EVM only: no RPC, broadcast, wallet, installer or registry access.
set -euo pipefail
# Dependencies are already present as preserved safe-copy directories, not Git submodules.
# Prevent Git from trying to initialize them; no repository configuration is changed.
export GIT_CONFIG_COUNT=2
export GIT_CONFIG_KEY_0=submodule.contracts/lib/forge-std.update
export GIT_CONFIG_VALUE_0=none
export GIT_CONFIG_KEY_1=submodule.contracts/lib/openzeppelin-contracts.update
export GIT_CONFIG_VALUE_1=none
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
evidence="$root/docs/research/phase1-final-evidence"
forge_bin="${INTENTLOCK_FORGE_BIN:-$HOME/.foundry/bin/forge}"
node_bin="${INTENTLOCK_NODE_BIN:-$(command -v node || true)}"
if [[ -z "$node_bin" && -x /usr/lib/chatgpt/resources/cua_node/bin/node ]]; then node_bin=/usr/lib/chatgpt/resources/cua_node/bin/node; fi
[[ -x "$forge_bin" && -n "$node_bin" ]] || { echo 'BLOCKED: installed Foundry and Node >=22 are required'; exit 1; }
python3 "$root/scripts/phase1/verify.py"
(cd "$root/contracts" && "$forge_bin" test --root "$root/contracts" --offline --match-contract Phase1DemoTest --match-test 'testPhase1Demo' -vv) > "$evidence/security-demo.log" 2>&1
cat "$evidence/security-demo.log"
for variant in V2 SCOPE-v1.2; do
  for stage in ALLOW BLOCK ROLLBACK QUARANTINE; do
    rg -F "DEMO|$variant|$stage|" "$evidence/security-demo.log" > /dev/null || { echo "BLOCKED: missing $variant $stage"; exit 1; }
  done
done
(cd "$root/contracts" && "$forge_bin" test --root "$root/contracts" --offline --match-contract ScopeV12PerformanceTest -vv) > "$evidence/scope-validator-check.log" 2>&1
cat "$evidence/scope-validator-check.log"
"$node_bin" "$root/sdk/tools/verify.mjs" > "$evidence/sdk-check.log" 2>&1
cat "$evidence/sdk-check.log"
python3 "$root/scripts/phase1/verify.py"
echo 'DEMO READY: SIVA authorization, SCOPE validator check, OBER rollback, EBAQ evidence/quarantine passed within the tested scope.'
