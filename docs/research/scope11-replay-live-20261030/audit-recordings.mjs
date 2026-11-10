// Independent replay of saved evidence only: no network, listener or transaction.
import {readFileSync,writeFileSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import {isDeepStrictEqual as eq} from 'node:util';
import {formatTransaction,formatBlock,formatTransactionReceipt,keccak256} from '../../../web/node_modules/viem/_esm/index.js';
import {verifyFreeze,validateApproval,ROOT} from '../../../web/scripts/scope11-replay-freeze.mjs';
import {validateReplayObservation,LIVE_ORIGIN} from '../../../web/scripts/scope11-replay-conformance.mjs';
import {validateSetupEvidence} from '../../../web/scripts/scope11-setup-receipts.mjs';
import {normalize} from '../../../web/scripts/scope11-security-sequence.mjs';
const here=fileURLToPath(new URL('./',import.meta.url)),run=ROOT+'docs/research/scope11-replay-conformance-runs/run-001/';
const load=p=>JSON.parse(readFileSync(p,'utf8')),check=(x,m)=>{if(!x)throw Error(m);};
const f=load(ROOT+'docs/research/scope11-replay-driver-20261029/experiment-freeze-001/MANIFEST.json'),g=load(here+'APPROVAL.json'),d=load(run+'RESULTS.json');
verifyFreeze(f);validateApproval(f,g);check(d.status==='PASS'&&d.origin===LIVE_ORIGIN&&d.freeze_id===f.freeze_id&&d.research_measurements===0,'wrong result scope');
check(eq(d.rows.map(x=>x.id),f.actions.map(x=>x.id))&&d.arms.length===2,'incomplete/extra action dispositions');
const journal=readFileSync(run+'raw-journal.jsonl','utf8').trim().split('\n').map(x=>JSON.parse(x));let arm=null;const per=new Map();
for(const x of journal){if(x.kind==='ARM_ENROLLED'){arm=x.arm;per.set(arm,[]);}check(arm!==null,'journal before enrollment');per.get(arm).push(x);check(!x.error,'journal RPC error');}
let selected=0,setups=0;const audited=[];
for(const a of d.arms){
 const j=per.get(a.arm),start=j.filter(x=>x.lifecycle==='START'),stop=j.filter(x=>x.lifecycle==='STOP'),shutdown=j.filter(x=>x.kind==='OWNED_SHUTDOWN_VERIFIED');
 check(start.length===1&&stop.length===1&&shutdown.length===1&&shutdown[0].pid_absent&&shutdown[0].listener_absent,'incomplete lifecycle');
 check(start[0].pid===stop[0].pid&&shutdown[0].pid===start[0].pid&&start[0].endpoint.startsWith('http://127.0.0.1:'),'ownership mismatch');
 check(start[0].args.includes('--host')&&start[0].args[start[0].args.indexOf('--host')+1]==='127.0.0.1'&&!start[0].args.some(x=>x.startsWith('--fork')),'unsafe process args');
 let absent=false;try{process.kill(start[0].pid,0);}catch(e){check(e.code==='ESRCH','cannot inspect owned PID');absent=true;}check(absent,'owned Anvil still running');
 const sends=j.filter(x=>x.method==='eth_sendRawTransaction');check(sends.length===9,'unexpected send budget');
 const packets=[...f.setup[a.arm].map(x=>x.raw),...f.actions.filter(x=>x.arm===a.arm).map(x=>x.row.signed_transaction)];
 check(eq(sends.map(x=>x.params[0]),packets)&&new Set(sends.map(x=>keccak256(x.params[0]))).size===9,'submission mismatch/retry');
 for(let i=0;i<9;i++)check(sends[i].result===keccak256(packets[i]),'submission acknowledgement mismatch');
 check(j.filter(x=>x.method==='evm_snapshot').length===2&&j.filter(x=>x.method==='evm_revert').length===2,'extra/incomplete reset');
 check(j.filter(x=>x.method==='evm_revert').every(x=>x.result===true),'reset RPC failed');
 check(!j.some(x=>['eth_sendTransaction','anvil_reset','evm_mine'].includes(x.method)),'unexpected mutation');
 check(eq(a.reset,{fixture:true,genesis:true,shutdown:true})&&eq(a.initial.native,f.initial_native_balances),'reset/funding mismatch');
 for(const s of a.setups){validateSetupEvidence(s);check(j.some(x=>x.method==='eth_getTransactionReceipt'&&x.params[0]===s.transaction_hash&&eq(x.result,s.receipt)),'setup receipt not in raw journal');setups++;}
 let previous=a.initial;
 for(const r of a.observations){
  const action=f.actions.find(x=>x.id===r.id),o=structuredClone(r.observation),hash=action.row.transaction_hash;
  const rpc=(method,predicate)=>{const hit=j.filter(x=>x.method===method&&predicate(x));check(hit.length>0,'missing raw RPC '+method);return hit.at(-1).result;};
  const receipt=rpc('eth_getTransactionReceipt',x=>x.params[0]===hash&&x.result!==null),transaction=rpc('eth_getTransactionByHash',x=>x.params[0]===hash),block=rpc('eth_getBlockByHash',x=>x.params[0]===receipt.blockHash);
  check(eq(receipt,o.raw_receipt),'raw receipt/result mismatch');
  check(eq(normalize(formatTransactionReceipt(receipt)),o.receipt)&&eq(normalize(formatTransaction(transaction)),o.transaction)&&eq(normalize(formatBlock(block)),o.block),'formatted evidence mismatch');
  o.receipt=formatTransactionReceipt(receipt);o.transaction=formatTransaction(transaction);o.block=formatBlock(block);
  const call=rpc('debug_traceTransaction',x=>x.params[0]===hash&&x.params[1].tracer==='callTracer'),ops=rpc('debug_traceTransaction',x=>x.params[0]===hash&&!x.params[1].tracer);
  check(eq(call,o.trace.callTree)&&eq(ops,o.trace.opcodes),'trace/result mismatch');
  check(eq(o.pre,previous),'sequence continuity lost');
  check(o.instance_id===`${f.freeze_id}/${a.arm}/${start[0].pid}`,'trial process provenance mismatch');
  const result=validateReplayObservation(o,action.row,previous,a.arm,{origin:LIVE_ORIGIN});check(eq(result,r.result),'validation result drift');
  for(const s of [o.pre,o.post]){
   for(const [address,slots]of Object.entries(s.storage))for(const [slot,value]of Object.entries(slots))check(j.some(x=>x.method==='eth_getStorageAt'&&x.params[0]===address&&x.params[1]===slot&&x.params[2]?.blockHash===s.block.hash&&x.result===value),'missing raw storage readback');
  }
  audited.push({id:r.id,status:'PASS',transaction_hash:hash,gas:o.receipt.gasUsed.toString(),classified:result.classification,pid_absent_now:true});previous=o.post;selected++;
 }
}
check(selected===4&&setups===14,'wrong observed totals');
const report={status:'PASS',freeze_id:f.freeze_id,source_hashes_unchanged:true,actual_setup_transactions:setups,actual_selected_transactions:selected,total_submissions:18,retries:0,rpc_errors:0,chains:2,closed_processes_verified:2,trials:audited,raw_readback_and_trace_provenance:'BOUND_TO_PER_ARM_RPC_RECORDS',complete_PEC:null,whole_program_NE:null,precise_mining_latency:null};
writeFileSync(here+'INDEPENDENT-AUDIT.json',JSON.stringify(report,null,2)+'\n',{flag:'wx'});console.log(JSON.stringify(report));
