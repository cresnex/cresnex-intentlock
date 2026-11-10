#!/usr/bin/env bash
set -euo pipefail
sdk_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
node_bin="${INTENTLOCK_NODE_BIN:-$(command -v node || true)}"
if [[ -z "$node_bin" && -x /usr/lib/chatgpt/resources/cua_node/bin/node ]]; then
  node_bin=/usr/lib/chatgpt/resources/cua_node/bin/node
fi
if [[ -z "$node_bin" ]]; then echo 'Node.js >=22 is required; no installer is run.' >&2; exit 1; fi
forge_bin="${INTENTLOCK_FORGE_BIN:-$HOME/.foundry/bin/forge}"
(cd "$sdk_root/../contracts" && "$forge_bin" build)
cd "$sdk_root"
"$node_bin" tools/verify.mjs
"$node_bin" test/anvil.integration.mjs
