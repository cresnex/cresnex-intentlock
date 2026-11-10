#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
npm run check:lock
npm run typecheck
npm test
npm run test:exports
npm run check:secrets
npm pack --dry-run --offline --ignore-scripts --json > pack-dryrun.json
node tools/validate-pack.mjs pack-dryrun.json
bash tools/test-consumer.sh
INTENTLOCK_EVIDENCE_DIR=release-evidence/anvil npm run test:anvil
