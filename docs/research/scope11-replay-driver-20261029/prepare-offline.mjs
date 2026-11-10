// Offline only. --version inspection is not an Anvil chain launch.
import {mkdirSync,writeFileSync,chmodSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import {buildFreeze,approvalTemplate} from '../../../web/scripts/scope11-replay-freeze.mjs';
import {runReplayDriver} from '../../../web/scripts/scope11-replay-conformance.mjs';
import {replayFixtureFactory} from '../../../web/scripts/scope11-replay-conformance-fixtures.mjs';
import {normalize} from '../../../web/scripts/scope11-security-sequence.mjs';
const root=fileURLToPath(new URL('./',import.meta.url)),freeze=buildFreeze(),dir=root+'experiment-freeze-001/';
mkdirSync(dir);const write=(path,value)=>writeFileSync(path,JSON.stringify(normalize(value),null,2)+'\n',{flag:'wx'});
write(dir+'MANIFEST.json',freeze);write(dir+'APPROVAL-TEMPLATE.json',approvalTemplate(freeze));
// This test-only grant exists only in memory and is never persisted as permission.
const grant={...approvalTemplate(freeze),approved:true,separate_human_execution_authorization:'EXPLICIT_REPLAY_CONFORMANCE_ONLY'};
const fx=await replayFixtureFactory(),result=await runReplayDriver({freeze,grant,...fx});
write(root+'OFFLINE-RESULTS.json',{...result,actual_anvil_launches:0,actual_broadcasts:0,in_memory_protocol_submissions:fx.transactions.length});
const broken=await replayFixtureFactory({missingReceipt:true});try{await runReplayDriver({freeze,grant,...broken});throw Error('expected fixture receipt timeout');}catch(error){if(!error.replayEvidence)throw error;write(root+'OFFLINE-MISSING-RECEIPT.json',{...error.replayEvidence,actual_anvil_launches:0,actual_broadcasts:0});}
const delayed=await replayFixtureFactory({setupNulls:3}),observed=await runReplayDriver({freeze,grant,...delayed});
write(root+'OFFLINE-DELAYED-SETUP.json',{origin:observed.origin,actual_broadcasts:0,rows:observed.arms.flatMap(a=>a.setups.map(s=>({arm:a.arm,transaction_hash:s.transaction_hash,polls:s.setup_timing.polls,observations:s.observations}))),in_memory_protocol_submissions:delayed.transactions.length});
for(const name of ['MANIFEST.json','APPROVAL-TEMPLATE.json'])chmodSync(dir+name,0o444);
console.log(JSON.stringify({status:'PASS',freeze_id:freeze.freeze_id,actual_anvil_launches:0,actual_broadcasts:0,offline_actions:result.rows.length}));
