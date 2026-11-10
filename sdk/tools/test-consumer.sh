#!/usr/bin/env bash
set -euo pipefail
sdk_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
consumer_dir="$(mktemp -d "${TMPDIR:-/tmp}/intentlock-consumer.XXXXXXXX")"
trap 'rm -rf -- "$consumer_dir"' EXIT
cd "$sdk_root"
npm pack --ignore-scripts --json --pack-destination "$consumer_dir" > "$consumer_dir/pack.json"
archive="$(node --input-type=module -e 'import fs from "node:fs";console.log(JSON.parse(fs.readFileSync(process.argv[1],"utf8"))[0].filename)' "$consumer_dir/pack.json")"
node tools/validate-pack.mjs "$consumer_dir/pack.json"
# Exact peer/compiler versions; do not inherit a development node_modules tree.
node --input-type=module -e 'import fs from "node:fs";fs.writeFileSync(process.argv[1],JSON.stringify({name:"intentlock-local-consumer",private:true,type:"module",dependencies:{"@cresnex/intentlock":"file:"+process.argv[2],viem:"2.55.8"},devDependencies:{typescript:"5.7.3","@types/node":"22.13.4"}},null,2))' "$consumer_dir/package.json" "$consumer_dir/$archive"
# Seed resolution from the SDK's npm-generated lock; no floating registry metadata is needed.
node --input-type=module -e 'import fs from "node:fs";const [sdk,dir,archive]=process.argv.slice(1);const lock=JSON.parse(fs.readFileSync(sdk+"/package-lock.json","utf8")),pkg=JSON.parse(fs.readFileSync(dir+"/package.json","utf8")),[pack]=JSON.parse(fs.readFileSync(dir+"/pack.json","utf8"));lock.name=pkg.name;delete lock.version;lock.packages[""]={name:pkg.name,dependencies:pkg.dependencies,devDependencies:pkg.devDependencies};lock.packages["node_modules/@cresnex/intentlock"]={version:pack.version,resolved:"file:"+dir+"/"+archive,integrity:pack.integrity,peerDependencies:{viem:">=2.55.8 <3"},engines:{node:">=22"}};fs.writeFileSync(dir+"/package-lock.json",JSON.stringify(lock,null,2))' "$sdk_root" "$consumer_dir" "$archive"
(cd "$consumer_dir" && npm install --package-lock-only --offline --ignore-scripts --no-audit --no-fund && npm ci --offline --ignore-scripts --no-audit --no-fund)
node tools/consumer-smoke.mjs "$consumer_dir"
cat > "$consumer_dir/consumer.ts" <<'TS'
import { createIntent, type CreateIntentInput, type SignedIntent, signIntent, executeIntent, getEvidence, getAgentStatus } from '@cresnex/intentlock';
export const build = (input: CreateIntentInput) => createIntent(input);
export type Package = SignedIntent;
export const api = { signIntent, executeIntent, getEvidence, getAgentStatus };
TS
(cd "$consumer_dir" && node node_modules/typescript/bin/tsc --noEmit --strict --skipLibCheck --target ES2022 --module NodeNext --moduleResolution NodeNext consumer.ts)
echo 'PASS: clean temporary npm tarball consumer runtime and strict TypeScript declarations'
