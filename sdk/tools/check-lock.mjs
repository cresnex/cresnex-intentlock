import assert from 'node:assert/strict';
import {readFile} from 'node:fs/promises';
import {fileURLToPath} from 'node:url';
import path from 'node:path';
const root=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'..');
const pkg=JSON.parse(await readFile(path.join(root,'package.json'),'utf8'));
const lock=JSON.parse(await readFile(path.join(root,'package-lock.json'),'utf8'));
assert.equal(lock.lockfileVersion,3);assert.equal(lock.name,pkg.name);assert.equal(lock.version,pkg.version);
for(const key of ['devDependencies','dependencies','peerDependencies','engines'])assert.deepEqual(lock.packages[''][key],pkg[key],key);
for(const [name,version]of Object.entries(pkg.devDependencies))assert.equal(lock.packages['node_modules/'+name].version,version);
for(const [name,value]of Object.entries(lock.packages)){if(!name)continue;assert.match(value.resolved,/^https:\/\/registry\.npmjs\.org\//);assert.match(value.integrity,/^sha512-/);}
console.log(JSON.stringify({status:'PASS',lockfileVersion:3,lockedPackages:Object.keys(lock.packages).length-1}));
