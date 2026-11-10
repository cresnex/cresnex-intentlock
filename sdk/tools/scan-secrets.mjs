// Focused source/package gate, not a substitute for organization-wide secret scanning.
import {readFile,readdir} from 'node:fs/promises';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
const root=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'..');
const violations=[];let count=0;
async function scan(dir){for(const d of await readdir(dir,{withFileTypes:true})){const p=path.join(dir,d.name);if(d.isDirectory())await scan(p);else{count++;const text=await readFile(p,'utf8');if(/-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----|\b(?:CERTORAKEY|NPM_TOKEN|PRIVATE_KEY)\s*[:=]\s*["']?[A-Za-z0-9_/-]{16,}/.test(text))violations.push(path.relative(root,p));}}}
await scan(path.join(root,'src'));await scan(path.join(root,'dist'));
for(const f of ['package.json','README.md','LICENSE']){const s=await readFile(path.join(root,f),'utf8');if(/-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----/.test(s))violations.push(f);}
if(violations.length)throw Error('Potential secrets: '+violations.join(', '));
console.log(JSON.stringify({status:'PASS',sourceAndDistFilesScanned:count,scope:'private-key blocks and named credential assignments; public test fixtures excluded'}));
