// Run from a clean installed consumer: node <this file> <consumer directory>.
import assert from 'node:assert/strict';
import {pathToFileURL} from 'node:url';
import {writeFile} from 'node:fs/promises';
import path from 'node:path';
const root=path.resolve(process.argv[2]);
const source=`import assert from 'node:assert/strict';
import {createRequire} from 'node:module';
import * as sdk from '@cresnex/intentlock';
for(const n of ['createIntent','signIntent','simulateIntent','executeIntent','getEvidence','getAgentStatus'])assert.equal(typeof sdk[n],'function');
const a='0x0000000000000000000000000000000000000001';
const input={account:a,owner:a,agent:a,chainId:31337n,nonce:9007199254740993n,validAfter:1,validUntil:2,calls:[{target:'0x0000000000000000000000000000000000000002',value:0n,data:'0x',operation:0}],policy:{module:3,assets:[],allowances:[],nativeConstraint:{maxSpend:0n,minFinalBalance:0n},moduleData:'0x'}};
const intent=sdk.createIntent(input);assert.equal(intent.manifest.nonce,9007199254740993n);
assert.match(sdk.hashIntent(intent.manifest),/^0x[0-9a-f]{64}$/);
assert.throws(()=>createRequire(import.meta.url)('@cresnex/intentlock'),{code:'ERR_PACKAGE_PATH_NOT_EXPORTED'});
console.log('PASS clean consumer ESM imports, execution of createIntent/hashIntent and explicit unsupported CJS require');
`;
await writeFile(path.join(root,'smoke.mjs'),source);await import(pathToFileURL(path.join(root,'smoke.mjs')).href);
