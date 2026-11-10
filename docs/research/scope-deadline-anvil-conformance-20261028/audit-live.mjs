// Saved-evidence audit only. No network transport, Anvil or transaction creation.
import {readFileSync,writeFileSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import assert from 'node:assert/strict';
import {parseTransaction,recoverTransactionAddress,keccak256,decodeFunctionData,decodeFunctionResult} from '../../../web/node_modules/viem/_esm/index.js';
import {validateRequest,validateResult,requireApproval,ACTUAL} from '../../../web/scripts/scope-phase3-comparative-bridge.mjs';
const root=fileURLToPath(new URL('../../../',import.meta.url)),dir=fileURLToPath(new URL('./',import.meta.url));
const load=p=>JSON.parse(readFileSync(p,'utf8'));
const request=load(root+'docs/research/scope-deadline-wait-candidate-20261028/freeze-002/request.json'),result=load(dir+'live-001/result.json'),env=load(dir+'live-001/environment.json');
const previous=load(root+'docs/research/scope-ad-eip1559-conformance-20261028/live-001/result.json');
const priorPartial=load(root+'docs/research/scope-latency-activation-conformance-20261028/live-001/result.json');
const rows=readFileSync(dir+'live-001/raw-journal.jsonl','utf8').trim().split('\n').map(JSON.parse);
await validateRequest(request,env);requireApproval(request,result.approval,'selected-input-conformance');assert.equal(result.mode,'selected-input-conformance');validateResult(request,result,ACTUAL);
assert.equal(request.request_hash,'3cdc5e3399eee08a5094885eba36c9bde0f075d27d308a48a23eb670a849c1b6');
const checks=[{name:'Full freeze, scope, profile, fee/state/timing and four-record suite validation',status:'PASS'}],setup=[],selected=[],startup=[];
const check=(name,fn)=>{fn();checks.push({name,status:'PASS'});};
for(const trial of request.trials){
 const record=result.records.find(r=>r.trial_id===trial.trial_id),old=previous.records.find(r=>r.trial_id===trial.trial_id),prior=priorPartial.records.find(r=>r.trial_id===trial.trial_id),f=request.fixtures[trial.arm];
 const rpc=rows.filter(r=>r.trial_id===trial.trial_id&&r.transport).map(r=>r.transport),start=rpc.filter(r=>r.lifecycle==='OWNED_LOCAL_ANVIL_STARTED'),stop=rpc.filter(r=>r.lifecycle==='OWNED_LOCAL_ANVIL_STOPPED');
 check(`${trial.trial_id}: owned loopback, fresh reset, no fork, no trace and shutdown`,()=>{
  assert.equal(start.length,1);assert.equal(stop.length,1);assert.equal(start[0].pid,stop[0].pid);assert.equal(stop[0].exitCode,0);
  const s=start[0],u=new URL(s.endpoint);assert.equal(u.hostname,'127.0.0.1');assert.equal(s.listeners.length,1);assert.ok(s.listeners[0].includes(`127.0.0.1:${u.port}`)&&s.listeners[0].includes(`pid=${s.pid},`));
  assert.equal(s.nodeInfo.environment.chainId,31337);assert.equal(s.nodeInfo.hardFork,'Cancun');assert.equal(s.nodeInfo.forkConfig.forkUrl,null);assert.ok(!s.args.some(a=>a.startsWith('--fork')));
  const reset=rpc.filter(r=>r.method==='anvil_reset');assert.equal(reset.length,1);assert.deepEqual(reset[0].params,[]);
  for(const [i,r] of rpc.entries())if(r.method&&r.error){assert.ok(i<rpc.indexOf(s)&&r.method==='eth_chainId'&&r.error.message==='fetch failed');startup.push({trial_id:trial.trial_id,method:r.method,error:r.error});}
  assert.equal(rpc.filter(r=>r.method?.startsWith('debug_')).length,0);
 });
 check(`${trial.trial_id}: runtime hashes match every deployed address`,()=>{
  const seen=new Set();for(const r of rpc.filter(r=>r.method==='eth_getCode')){const a=r.params[0].toLowerCase();assert.equal(keccak256(r.result),f.runtimeHashes[a]);seen.add(a);}assert.equal(seen.size,Object.keys(f.runtimeHashes).length);
 });
 const sends=rpc.filter(r=>r.method==='eth_sendRawTransaction'),receipts=new Map(rpc.filter(r=>r.method==='eth_getTransactionReceipt'&&r.result).map(r=>[r.result.transactionHash,r.result]));
 assert.equal(sends.length,19);assert.equal(receipts.size,19);
 for(let i=0;i<sends.length;i++){
  const r=sends[i],serialized=r.params[0],tx=parseTransaction(serialized),signer=(await recoverTransactionAddress({serializedTransaction:serialized})).toLowerCase(),receipt=receipts.get(r.result);
  assert.equal(keccak256(serialized),r.result);assert.equal(tx.chainId,31337);assert.equal(receipt.status,'0x1');
  if(i<18){const e=f.transactions[i];assert.equal(signer,f.owner);assert.equal(tx.type,'legacy');assert.equal(tx.nonce,i);assert.equal(tx.data??'0x',e.data);assert.equal(tx.to?.toLowerCase(),e.to??undefined);if(e.expectedAddress)assert.equal(receipt.contractAddress.toLowerCase(),e.expectedAddress);
   setup.push({category:'EXCLUDED_SETUP_NOT_SELECTED_DIAGNOSTIC',trial_id:trial.trial_id,transaction_hash:r.result,owner_nonce:i,gas:String(BigInt(receipt.gasUsed)),effective_gas_price_wei:String(BigInt(receipt.effectiveGasPrice))});
  }else{
   assert.equal(signer,f.agent);assert.equal(tx.type,'eip1559');assert.equal(tx.maxFeePerGas,2000000000n);assert.equal(tx.maxPriorityFeePerGas,2000000000n);assert.equal(tx.gas,8000000n);assert.equal(tx.nonce,0);assert.deepEqual(tx.accessList??[],[]);
   assert.equal(serialized,old.fee_evidence.signed.serialized);assert.equal(serialized,record.fee_evidence.signed.serialized);assert.equal(r.result,record.raw.transaction_hash);
   assert.equal(receipt.type,'0x2');assert.equal(BigInt(receipt.effectiveGasPrice),2000000000n);assert.equal(String(BigInt(receipt.gasUsed)),String(record.raw.receipt.gasUsed));assert.equal(receipt.blockHash,record.post.block.hash);
  }
 }
 checks.push({name:`${trial.trial_id}: exact 18 owner setups and one selected agent submission; signatures, inputs, receipts and caps`,status:'PASS'});
 check(`${trial.trial_id}: isolated snapshot/reset and nonce observation`,()=>{
  const snap=rpc.filter(r=>r.method==='evm_snapshot'),revert=rpc.filter(r=>r.method==='evm_revert');assert.equal(snap.length,1);assert.equal(revert.length,1);assert.equal(revert[0].result,true);assert.deepEqual(revert[0].params,[snap[0].result]);assert.deepEqual(record.reset,record.pre);
  const nonce=request.exact_d_inputs.find(d=>d.context_id===trial.context_id).caseData.nonce;assert.equal(record.pre.used_nonces[nonce],false);assert.equal(record.post.used_nonces[nonce],true);assert.equal(record.reset.used_nonces[nonce],false);
  const name=trial.arm==='A'?'SignatureOnlyAccount':'CresnexIntentLockAccountV2',abi=load(root+`contracts/out/${name}.sol/${name}.json`).abi;
  const values=[];for(const r of rpc.filter(r=>r.method==='eth_call'&&r.params[0].to.toLowerCase()===f.account)){const d=decodeFunctionData({abi,data:r.params[0].data??r.params[0].input});if(d.functionName==='usedNonces'&&String(d.args[0])===nonce)values.push(decodeFunctionResult({abi,functionName:d.functionName,data:r.result}));}
  assert.ok(values.includes(true));assert.equal(values[0],false);assert.equal(values.at(-1),false);
  if(trial.arm==='A'){assert.equal(Object.keys(record.pre.raw_storage).length,16);assert.deepEqual(record.post.raw_storage,record.pre.raw_storage);}else for(const k of ['owner','pendingOwner','validator','paused','containment','evidence'])assert.deepEqual(record.pre[k],record.post[k]);
 });
 check(`${trial.trial_id}: no dynamic recommendation after setup and no block-watcher receipt path`,()=>{
  const afterSetup=rpc.slice(rpc.indexOf(sends[17])+1);assert.equal(rpc.filter(r=>r.method==='eth_gasPrice').length,18);assert.equal(afterSetup.filter(r=>r.method==='eth_gasPrice').length,0);
  const timeline=record.timing.timeline;assert.equal(timeline.rpc.filter(r=>r.method==='eth_blockNumber').length,0);
  assert.equal(timeline.failures.length,0);assert.equal(timeline.submission.state,'RECEIPT_OBSERVED');assert.equal(timeline.submission.transaction_hash,record.raw.transaction_hash);
 });
 const timeline=record.timing.timeline,summary=record.timing.summary,polling=[];
 for(let i=0;i<timeline.waits.length;i++){
  const w=timeline.waits[i],gap=BigInt(timeline.polls[i+1].start_ns)-BigInt(timeline.polls[i].end_ns);assert.ok(gap>=25000000n);
  assert.equal(w.status,'SATISFIED');assert.equal(w.error,null);assert.ok(w.wakeups.length<=32);assert.equal(w.overall_deadline_ns,String(BigInt(timeline.phases.broadcast_response)+10000000000n));
  polling.push({requested_ms:w.requested_ms,actual_wait_ms:Number(BigInt(w.elapsed_ns))/1e6,response_to_next_query_ms:Number(gap)/1e6,
   deadline_ns:w.deadline_ns,overall_deadline_ns:w.overall_deadline_ns,wakeups:w.wakeups.map(z=>({...z,elapsed_ms:Number(BigInt(z.elapsed_ns))/1e6})),early_wake_count:w.wakeups.filter(z=>BigInt(z.end_ns)<BigInt(w.deadline_ns)).length});
 }
 checks.push({name:`${trial.trial_id}: poll gaps >=25 ms, bounded wakes and unchanged hard deadline`,status:'PASS'});
 selected.push({category:'LOCAL_REAL_ANVIL_CONFORMANCE_NOT_RESEARCH',trial_id:trial.trial_id,transaction_hash:record.raw.transaction_hash,
  old_receipt_gas:String(old.raw.receipt.gasUsed),new_receipt_gas:String(record.raw.receipt.gasUsed),gas_difference:String(BigInt(record.raw.receipt.gasUsed)-BigInt(old.raw.receipt.gasUsed)),
  previous_original_combined_ms:old.timing.elapsed_ms,previous_partial_combined_ms:prior?.timing.elapsed_ms??null,
  submission_ms:summary.submission_ms,receipt_observation_ms:summary.receipt_observation_ms,total_processing_ms:summary.total_processing_ms,
  combined_ms:record.timing.elapsed_ms,preparation_ms:Number(BigInt(summary.preparation_ns))/1e6,signing_ms:Number(BigInt(summary.signing_ns))/1e6,
  post_state_validation_ms:Number(BigInt(summary.post_state_validation_ns))/1e6,receipt_rpc_ms:timeline.polls.map(p=>Number(BigInt(p.elapsed_ns))/1e6),
  polling,buffered_entries:record.timing.persistence.buffered_entries,persistence:record.timing.persistence,
  effective_gas_price_wei:record.fee_evidence.observed.effective_gas_price_wei,base_fee_wei:record.post_environment.baseFeePerGas,
  actual_transaction_fee_wei:String(BigInt(record.raw.receipt.gasUsed)*BigInt(record.raw.receipt.effectiveGasPrice)),protected_state_and_reset_verified:true,
  mining_latency_ms:null,complete_PEC:null,whole_program_NE:null});
}
assert.equal(setup.length,72);assert.equal(selected.length,4);assert.ok(selected.every(r=>r.gas_difference==='0'));
for(const p of ['docs/research/scope-phase3/offline-config.json','docs/research/scope-baseline-preparation/config.json']){const c=load(root+p);assert.equal(c.measurement_authorized,false);assert.equal(c.live_collection_supported,false);assert.equal(c.candidate_commit,null);}
assert.equal(request.candidate_research_enabled,false);
const output={status:'PASS_FOUR_CONFORMANCE_DIAGNOSTICS',request_hash:request.request_hash,checks,selected,setup,startup_readiness_errors:startup,
 selected_actions:4,excluded_setup_transactions:72,owned_chains_closed:4,retries:0,research_pilot_executed:false,
 live_fault_injection:false,limits:'32 wakes, 1-second RPC cap, 10-second ACK-anchored deadline remain active; failure/exhaustion tested offline, not deliberately triggered in live scope.',
 journal_verification:'Hash-bound source ordering, buffered entry counts and after_timing flags verify deferred persistence. No extra OS syscall tracing or measurement-source changes were introduced.'};
writeFileSync(dir+'live-audit.json',JSON.stringify(output,null,2)+'\n',{flag:'wx'});
const columns=['trial_id','transaction_hash','old_receipt_gas','new_receipt_gas','gas_difference','submission_ms','receipt_observation_ms','total_processing_ms','combined_ms','preparation_ms','signing_ms','post_state_validation_ms','actual_transaction_fee_wei'];
writeFileSync(dir+'selected-diagnostic-observations.csv',columns.join(',')+'\n'+selected.map(r=>columns.map(k=>r[k]).join(',')).join('\n')+'\n',{flag:'wx'});
console.log(`${checks.length} saved-evidence checks passed; all four actions, gas differences zero, 72 setups, four resets and four shutdowns verified.`);
