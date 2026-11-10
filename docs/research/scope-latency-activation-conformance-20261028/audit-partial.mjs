// Audit saved records only. Never constructs RPC transport or starts a chain.
import {readFileSync,writeFileSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import assert from 'node:assert/strict';
import {parseTransaction,recoverTransactionAddress,keccak256,decodeFunctionData,decodeFunctionResult} from '../../../web/node_modules/viem/_esm/index.js';
import {validateRequest,validateRecord,validateResult,requireApproval,projection,ACTUAL} from '../../../web/scripts/scope-phase3-comparative-bridge.mjs';
const root=fileURLToPath(new URL('../../../',import.meta.url)),dir=fileURLToPath(new URL('./',import.meta.url));
const load=p=>JSON.parse(readFileSync(p,'utf8'));
const request=load(dir+'freeze-001/request.json'),result=load(dir+'live-001/result.json'),env=load(dir+'live-001/environment.json');
const previous=load(root+'docs/research/scope-ad-eip1559-conformance-20261028/live-001/result.json');
const rows=readFileSync(dir+'live-001/raw-journal.jsonl','utf8').trim().split('\n').map(JSON.parse);
await validateRequest(request,env);requireApproval(request,result.approval,'selected-input-conformance');
assert.equal(result.status,'FAILED_OR_EXCLUDED');assert.equal(result.enrolled_trials,4);assert.equal(result.records.length,2);assert.equal(result.excluded.length,2);
assert.throws(()=>validateResult(request,result,ACTUAL),/incomplete/);
for(const r of result.records)validateRecord(request,r,ACTUAL);
assert.deepEqual(projection(result.records[0].pre),projection(result.records[1].pre));
const setup=[],trials=[];let actualSends=0,resets=0;
for(const trial of request.trials){
 const f=request.fixtures[trial.arm],record=result.records.find(r=>r.trial_id===trial.trial_id),old=previous.records.find(r=>r.trial_id===trial.trial_id);
 const rpc=rows.filter(r=>r.trial_id===trial.trial_id && r.transport).map(r=>r.transport);
 const started=rpc.filter(r=>r.lifecycle==='OWNED_LOCAL_ANVIL_STARTED'),stopped=rpc.filter(r=>r.lifecycle==='OWNED_LOCAL_ANVIL_STOPPED');
 assert.equal(started.length,1);assert.equal(stopped.length,1);assert.equal(started[0].pid,stopped[0].pid);assert.equal(stopped[0].exitCode,0);
 const s=started[0],url=new URL(s.endpoint);assert.equal(url.hostname,'127.0.0.1');assert.equal(s.nodeInfo.forkConfig.forkUrl,null);assert.equal(s.nodeInfo.environment.chainId,31337);assert.equal(s.nodeInfo.hardFork,'Cancun');assert.ok(!s.args.some(a=>a.startsWith('--fork')));
 assert.ok(s.listeners[0].includes(`127.0.0.1:${url.port}`) && s.listeners[0].includes(`pid=${s.pid},`));
 const startIndex=rpc.indexOf(started[0]);
 for(const [i,r] of rpc.entries())if(r.method && r.error){assert.ok(i<startIndex && r.method==='eth_chainId' && r.error.message==='fetch failed','unexpected RPC error');}
 assert.equal(rpc.filter(r=>r.method?.startsWith('debug_')).length,0);
 const code=new Set();for(const r of rpc.filter(r=>r.method==='eth_getCode')){const a=r.params[0].toLowerCase();assert.equal(keccak256(r.result),f.runtimeHashes[a]);code.add(a);}assert.equal(code.size,Object.keys(f.runtimeHashes).length);
 const sends=rpc.filter(r=>r.method==='eth_sendRawTransaction'),receipts=new Map(rpc.filter(r=>r.method==='eth_getTransactionReceipt' && r.result).map(r=>[r.result.transactionHash,r.result]));
 const sent=sends.length===19;assert.equal(sends.length,sent?19:18);if(sent)actualSends++;
 for(let i=0;i<sends.length;i++){
  const r=sends[i],raw=r.params[0],t=parseTransaction(raw),signer=(await recoverTransactionAddress({serializedTransaction:raw})).toLowerCase();assert.equal(keccak256(raw),r.result);assert.equal(t.chainId,31337);
  if(i<18){const e=f.transactions[i],receipt=receipts.get(r.result);assert.equal(t.type,'legacy');assert.equal(t.nonce,i);assert.equal(signer,f.owner);assert.equal(t.data??'0x',e.data);assert.equal(t.to?.toLowerCase(),e.to??undefined);assert.equal(receipt.status,'0x1');
   setup.push({category:'EXCLUDED_SETUP_NOT_SELECTED_MEASUREMENT',trial_id:trial.trial_id,owner_nonce:i,transaction_hash:r.result,receipt_gas:String(BigInt(receipt.gasUsed))});
  }else{
   assert.equal(signer,f.agent);assert.equal(t.type,'eip1559');assert.equal(t.maxFeePerGas,2000000000n);assert.equal(t.maxPriorityFeePerGas,2000000000n);assert.equal(t.gas,8000000n);assert.equal(t.nonce,0);assert.deepEqual(t.accessList??[],[]);
   assert.equal(raw,old.fee_evidence.signed.serialized);
   if(record){assert.equal(record.raw.transaction_hash,r.result);const rr=receipts.get(r.result);assert.equal(String(BigInt(rr.gasUsed)),String(record.raw.receipt.gasUsed));assert.equal(BigInt(rr.effectiveGasPrice),2000000000n);assert.equal(rr.type,'0x2');}
  }
 }
 const snapshot=rpc.filter(r=>r.method==='evm_snapshot'),revert=rpc.filter(r=>r.method==='evm_revert');assert.equal(snapshot.length,sent?1:0);assert.equal(revert.length,sent?1:0);
 if(sent){assert.equal(revert[0].result,true);assert.deepEqual(revert[0].params,[snapshot[0].result]);resets++;}
 const accountName=trial.arm==='A'?'SignatureOnlyAccount':'CresnexIntentLockAccountV2',accountAbi=load(root+`contracts/out/${accountName}.sol/${accountName}.json`).abi,tokenAbi=load(root+'contracts/out/MockERC20.sol/MockERC20.json').abi;
 const latest=new Map();
 for(const r of rpc.filter(r=>r.method==='eth_call')){
  const p=r.params[0],a=p.to.toLowerCase();if(a!==f.account && !f.tokens.includes(a))continue;
  const abi=a===f.account?accountAbi:tokenAbi,d=decodeFunctionData({abi,data:p.data??p.input});
  const key=JSON.stringify([a,d.functionName,...(d.args??[])],(_,v)=>typeof v==='bigint'?String(v):typeof v==='string'&&v.startsWith('0x')?v.toLowerCase():v);
  const value=decodeFunctionResult({abi,functionName:d.functionName,data:r.result});latest.set(key,typeof value==='bigint'?String(value):value);
 }
 const read=(address,name,...args)=>latest.get(JSON.stringify([address,name,...args]));
 const holders=[...new Set([f.account,f.owner,f.agent,...request.exact_d_inputs.flatMap(d=>d.caseData.calls.map(c=>c.recipient))])];
 for(const token of f.tokens)for(const h of holders){assert.equal(read(token,'balanceOf',h),h===f.account?f.initial_token_balance:'0');if(h!==f.account)assert.equal(read(token,'allowance',f.account,h),'0');}
 for(const d of request.exact_d_inputs)assert.equal(read(f.account,'usedNonces',d.caseData.nonce),false);
 assert.equal(read(f.account,'owner').toLowerCase(),f.owner);
 for(const name of ['owner','agent','account']){const r=rpc.filter(r=>r.method==='eth_getBalance' && r.params[0].toLowerCase()===f[name]).at(-1);assert.equal(String(BigInt(r.result)),f.native[name]);}
 for(const name of ['owner','agent']){const r=rpc.filter(r=>r.method==='eth_getTransactionCount' && r.params[0].toLowerCase()===f[name]).at(-1);assert.equal(Number(BigInt(r.result)),name==='owner'?18:0);}
 if(trial.arm==='D'){assert.deepEqual(read(f.account,'agents',f.agent),[true,false,0n]);assert.equal(read(f.account,'paused'),false);assert.equal(read(f.account,'quarantineThreshold'),'3');assert.equal(read(f.account,'phase4Validator').toLowerCase(),request.d_authorization_configuration.validator);}
 assert.equal(rpc.filter(r=>r.method==='eth_gasPrice').length,18);
 const summary=record?.timing.summary;
 const row={trial_id:trial.trial_id,status:record?'VALID_DIAGNOSTIC':sent?'FAILED_TIMING_OBSERVATION':'NOT_EXECUTED_AFTER_ABORT',selected_transaction_sent:sent,
  previous_receipt_gas:String(old.raw.receipt.gasUsed),new_receipt_gas:record?String(record.raw.receipt.gasUsed):null,gas_difference:record?String(BigInt(record.raw.receipt.gasUsed)-BigInt(old.raw.receipt.gasUsed)):null,
  old_combined_submit_to_receipt_ms:old.timing.elapsed_ms,new_submission_ms:summary?.submission_ms??null,new_receipt_observation_ms:summary?.receipt_observation_ms??null,new_total_processing_ms:summary?.total_processing_ms??null,new_broadcast_to_receipt_ms:record?.timing.elapsed_ms??null,
  actual_wait_ms:record?record.timing.timeline.waits.map(w=>Number(BigInt(w.end_ns)-BigInt(w.start_ns))/1e6):null,
  receipt_rpc_ms:record?record.timing.timeline.polls.map(w=>Number(BigInt(w.end_ns)-BigInt(w.start_ns))/1e6):null,
  post_action_economic_state_verified:record?true:null,reset_verified:sent?true:null,final_protected_state_initial:true,chain_closed:true,
  persistence:record?.timing.persistence??null,complete_PEC:null,whole_program_NE:null};trials.push(row);
}
assert.equal(actualSends,3);assert.equal(setup.length,72);assert.equal(resets,3);
const failed=rows.find(r=>r.status==='INCOMPLETE_LATENCY_NOT_RETRIED');assert.equal(failed.error,'poll wait shorter than declared');assert.equal(failed.timeline.waits.length,0);
const p=failed.timeline.phases;trials[2].partial_submission_ms=Number(BigInt(p.broadcast_response)-BigInt(p.broadcast_start))/1e6;
const report={audit_status:'PASS_SAVED_EVIDENCE_CONSISTENT',conformance_status:'FAILED_INCOMPLETE',request_hash:request.request_hash,
 planned_selected_trials:4,selected_transactions_sent:3,validated_diagnostics:2,failed_diagnostics:1,not_executed:1,excluded_setup_transactions:72,verified_snapshot_resets:3,owned_chains_closed:4,
 failure:failed.error,failed_wait_duration_ns:null,failed_wait_limit_ns:'25000000',failed_wait_evidence_limitation:'Guard samples before/after sleep but throws before storing the failed wait; precise shortfall unavailable.',
 startup_readiness_probe_errors:rows.filter(r=>r.transport?.method && r.transport?.error).map(r=>({trial_id:r.trial_id,method:r.transport.method,error:r.transport.error})),
 journal_verification:'Successful buffer flush counters and audited source ordering prove deferred persistence after post_state_validation_end; no OS syscall timestamp trace was added.',trials,setup,research_pilot_executed:false};
writeFileSync(dir+'partial-audit.json',JSON.stringify(report,(_,v)=>typeof v==='bigint'?String(v):v,2)+'\n',{flag:'wx'});
console.log('Saved evidence audit passed: 3 submissions, 2 valid diagnostics, 1 timing failure, 1 not executed, 3 resets, 4 chains closed. Overall conformance FAILED.');
