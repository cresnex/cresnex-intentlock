// Offline evidence recheck only. Never launches a process or constructs RPC transport.
import {readFileSync,writeFileSync} from 'node:fs';
import {resolve} from 'node:path';
import {isDeepStrictEqual as eq} from 'node:util';
import {keccak256} from 'viem';
import {proposal,packetGate} from './scope11-experiment.mjs';
import {validateSetupEvidence,SETUP_PROFILE} from './scope11-setup-receipts.mjs';
const ROOT=resolve(new URL('../..',import.meta.url).pathname),D='docs/research/scope11-setup-conformance-20261029',load=n=>JSON.parse(readFileSync(resolve(ROOT,n),'utf8')),check=(b,m)=>{if(!b)throw Error(m);};
const p=proposal(),result=load(`${D}/run-001/RESULTS.json`);check(result.status==='PASS'&&result.selected_transactions===0&&result.results.length===2,'incomplete conformance');
const rows=[];let priorProjection;
for(const arm of result.results){
 const label=arm.arm==='V2'?'V2':'V1_1';const journal=readFileSync(resolve(ROOT,`${D}/run-001/${label}-rpc.jsonl`),'utf8').trim().split('\n').map(JSON.parse);
 const sends=journal.filter(x=>x.method==='eth_sendRawTransaction');check(sends.length===7,'unexpected submission count');check(!journal.some(x=>['eth_sendTransaction','anvil_reset'].includes(x.method)),'unexpected transaction/fork reset');
 for(let i=0;i<7;i++){
  const t=arm.receipts[i],e=t.setup_observation,ph=e.setup_timing.phases,trace=e.setup_timing;validateSetupEvidence(e);await packetGate(sends[i].params[0],i,p,arm.arm,null);
  check(e.transaction_hash===keccak256(sends[i].params[0])&&sends[i].result===e.transaction_hash&&t.hash===e.transaction_hash,'original hash mismatch');
  check(trace.profile.schema===SETUP_PROFILE.observer.schema&&trace.failures.length===0,'observer/profile failure');
  for(let k=0;k<trace.polls.length;k++){const q=trace.polls[k];check(q.transaction_hash===e.transaction_hash&&q.error===null&&BigInt(q.end_ns)<=BigInt(q.overall_deadline_ns),'invalid poll');if(k)check(BigInt(q.start_ns)-BigInt(trace.polls[k-1].end_ns)>=25000000n,'early query');}
  const gaps=trace.polls.slice(1).map((q,k)=>String(BigInt(q.start_ns)-BigInt(trace.polls[k].end_ns)));
  check(trace.waits.every(w=>w.status==='SATISFIED'&&w.wakeups.length<=32),'invalid waits');
  rows.push({arm:arm.arm,index:i,kind:p.arms[arm.arm].setup[i].kind,hash:e.transaction_hash,status:e.status,receipt_gas:t.receipt.gasUsed,queries:trace.polls.length,null_responses:trace.polls.filter(q=>!q.available).length,submission_ms:Number(BigInt(ph.broadcast_response)-BigInt(ph.broadcast_start))/1e6,receipt_observation_ms:Number(BigInt(ph.receipt_observed)-BigInt(ph.broadcast_response))/1e6,validation_ms:Number(BigInt(e.validation_end_ns)-BigInt(e.validation_start_ns))/1e6,gaps_ns:gaps,waits:trace.waits,measurement_kind:'SETUP_DIAGNOSTIC_ONLY'});
 }
 const started=journal.filter(x=>x.lifecycle==='START'),stopped=journal.filter(x=>x.lifecycle==='STOP');check(started.length===1&&stopped.length===1&&stopped[0].pid===started[0].pid&&stopped[0].exitCode===0,'unclean lifecycle');
 check(arm.fixture_reset.verified&&arm.genesis_reset.verified&&arm.genesis_reset.restored.block.number==='0','reset failure');const genesis=load(`${D}/run-001/${label}-started.json`).genesis;check(eq(genesis,arm.genesis_reset.restored),'genesis state not restored');
 check(eq(arm.hashes,p.arms[arm.arm].expected_runtime_hashes),'runtime hashes mismatch');const projection=structuredClone(arm.initialized);delete projection.block;if(priorProjection)check(eq(priorProjection,projection),'initialized protected state differs across arms');priorProjection=projection;
}
const data={status:'PASS',scope:'SETUP_ONLY',accepted_freeze:result.accepted,activation:result.activation,setup_transactions:14,selected_transactions:0,receipt_queries:rows.reduce((n,r)=>n+r.queries,0),null_responses:rows.reduce((n,r)=>n+r.null_responses,0),rebroadcasts:0,timeouts:0,rpc_errors:0,initialized_projections_equivalent:true,rows,complete_PEC:null,whole_program_NE:null};writeFileSync(resolve(ROOT,`${D}/AUDIT.json`),JSON.stringify(data,null,2)+'\n',{flag:'wx'});console.log(JSON.stringify({...data,rows:undefined},null,2));
