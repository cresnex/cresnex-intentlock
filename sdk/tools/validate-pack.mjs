import assert from 'node:assert/strict';
import {readFile} from 'node:fs/promises';
const [pack]=JSON.parse(await readFile(process.argv[2],'utf8'));
const files=pack.files.map(f=>f.path).sort();
const expected=['package.json','README.md','LICENSE',...['abi','client','errors','hashes','index','receipt','types','validation'].flatMap(n=>['dist/'+n+'.js','dist/'+n+'.d.ts'])].sort();
assert.deepEqual(files,expected,'Package file allowlist mismatch');
assert.equal(pack.name,'@cresnex/intentlock');assert.equal(pack.version,'0.0.1-rc.0');
console.log(JSON.stringify({status:'PASS',files:files.length,filename:pack.filename,integrity:pack.integrity??null}));
