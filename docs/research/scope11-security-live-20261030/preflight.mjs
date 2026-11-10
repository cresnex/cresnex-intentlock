import {readFileSync,writeFileSync,existsSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import {verifySecurityFreeze,validateSecurityApproval} from '../../../web/scripts/scope11-security-freeze.mjs';
const here=fileURLToPath(new URL('./',import.meta.url));
const f=JSON.parse(readFileSync(new URL('../scope11-security-driver-20261030/auth-containment-freeze-002/MANIFEST.json',import.meta.url))),g=JSON.parse(readFileSync(here+'APPROVAL.json'));
await verifySecurityFreeze(f);validateSecurityApproval(f,g);
if(existsSync(fileURLToPath(new URL('../scope11-security-conformance-runs/run-001',import.meta.url))))throw Error('nonfresh output');
writeFileSync(here+'PREFLIGHT.json',JSON.stringify({status:'PASS',freeze_id:f.freeze_id,sequences:f.sequences.map(s=>s.id),actions:f.actions.map(a=>a.id),selected:f.max_selected,setup:f.max_setup,source_changes:false,successor_required:false},null,2)+'\n',{flag:'wx'});
