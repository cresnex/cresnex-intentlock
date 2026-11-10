// Offline preparation only. Version inspection does not start an Anvil chain.
import {writeFileSync,mkdirSync,chmodSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import {buildSecurityFreeze,securityApprovalTemplate} from '../../../web/scripts/scope11-security-freeze.mjs';
import {PRIMARY,TARGET} from '../../../web/scripts/scope11-security-plan.mjs';
import {runSecurityDriver} from '../../../web/scripts/scope11-security-driver.mjs';
import {securityFixtureFactory} from '../../../web/scripts/scope11-security-driver-fixtures.mjs';
import {normalize} from '../../../web/scripts/scope11-security-sequence.mjs';
const here=fileURLToPath(new URL('./',import.meta.url));
const write=(name,data)=>writeFileSync(here+name,JSON.stringify(normalize(data),null,2)+'\n',{flag:'wx'});
const ids=[];
for(const [profile,dir,out]of [[PRIMARY,'auth-containment-freeze-002','OFFLINE-PRIMARY-002.json'],[TARGET,'target-failure-freeze-002','OFFLINE-TARGET-002.json']]){
 const f=await buildSecurityFreeze(profile);mkdirSync(here+dir);write(dir+'/MANIFEST.json',f);write(dir+'/APPROVAL-TEMPLATE.json',securityApprovalTemplate(f));
 // Test-only grant stays in memory; no execution approval document is created.
 const g={...securityApprovalTemplate(f),approved:true,separate_human_execution_authorization:'EXPLICIT_SECURITY_CONFORMANCE_ONLY'};
 const fx=await securityFixtureFactory(),d=await runSecurityDriver({freeze:f,grant:g,...fx});
 write(out,{...d,actual_chain_launches:0,actual_transactions:0,in_memory_protocol_submissions:fx.transactions.length});
 ids.push({profile,freeze_id:f.freeze_id,fixture_selected:f.max_selected,fixture_setup:f.max_setup});
 for(const n of ['MANIFEST.json','APPROVAL-TEMPLATE.json'])chmodSync(here+dir+'/'+n,0o444);
}
console.log(JSON.stringify({status:'PASS',actual_chain_launches:0,actual_transactions:0,freezes:ids}));
