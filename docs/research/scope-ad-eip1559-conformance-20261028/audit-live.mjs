// Read-only audit: all inputs are saved diagnostics; no transport is constructed.
import { readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import assert from 'node:assert/strict';
import { parseTransaction, recoverTransactionAddress, keccak256, decodeFunctionData, decodeFunctionResult } from '../../../web/node_modules/viem/_esm/index.js';
import { validateRequest, validateResult, requireApproval, ACTUAL } from '../../../web/scripts/scope-phase3-comparative-bridge.mjs';
const root=fileURLToPath(new URL('../../../',import.meta.url)),dir=fileURLToPath(new URL('./',import.meta.url));
const load=p=>JSON.parse(readFileSync(p,'utf8'));
const request=load(dir+'freeze-001/request.json'),result=load(dir+'live-001/result.json'),environment=load(dir+'live-001/environment.json');
const rows=readFileSync(dir+'live-001/raw-journal.jsonl','utf8').trim().split('\n').map(JSON.parse);
await validateRequest(request,environment);requireApproval(request,result.approval,'selected-input-conformance');assert.equal(result.mode,'selected-input-conformance');validateResult(request,result,ACTUAL);
const checks=[{name:'Frozen request, conformance approval scope and complete four-record validation',status:'PASS'}],setup=[],selected=[];
const check=(name,fn)=>{fn();checks.push({name,status:'PASS'});};
const lower=x=>x?.toLowerCase();
for(const trial of request.trials){
 const record=result.records.find(r=>r.trial_id===trial.trial_id),f=request.fixtures[trial.arm];
 const rpc=rows.filter(r=>r.trial_id===trial.trial_id && r.transport).map(r=>r.transport);
 const start=rpc.filter(r=>r.lifecycle==='OWNED_LOCAL_ANVIL_STARTED'),stop=rpc.filter(r=>r.lifecycle==='OWNED_LOCAL_ANVIL_STOPPED');
 check(`${trial.trial_id}: owned loopback process, no fork and verified exit`,()=>{
  assert.equal(start.length,1);assert.equal(stop.length,1);const s=start[0];assert.equal(s.pid,stop[0].pid);assert.equal(stop[0].exitCode,0);
  const u=new URL(s.endpoint);assert.equal(u.hostname,'127.0.0.1');assert.equal(u.protocol,'http:');assert.equal(s.listeners.length,1);
  assert.ok(s.listeners[0].includes(`127.0.0.1:${u.port}`) && s.listeners[0].includes(`pid=${s.pid},`));
  assert.ok(!s.args.some(a=>a.startsWith('--fork')));assert.equal(s.nodeInfo.forkConfig.forkUrl,null);assert.equal(s.nodeInfo.environment.chainId,31337);assert.equal(s.nodeInfo.hardFork,'Cancun');
  assert.ok(rpc.filter(r=>r.method).every(r=>!r.error));
  const reset=rpc.filter(r=>r.method==='anvil_reset');assert.equal(reset.length,1);assert.deepEqual(reset[0].params,[]);
  for(const r of rpc.filter(r=>r.method==='eth_chainId'))assert.equal(r.result,'0x7a69');
 });
 check(`${trial.trial_id}: deployed runtime code and no trace RPC`,()=>{
  const seen=new Set();for(const r of rpc.filter(r=>r.method==='eth_getCode')){const a=lower(r.params[0]);assert.equal(keccak256(r.result),f.runtimeHashes[a]);seen.add(a);}
  assert.equal(seen.size,Object.keys(f.runtimeHashes).length);assert.equal(rpc.filter(r=>r.method?.startsWith('debug_')).length,0);
 });
 const sends=rpc.filter(r=>r.method==='eth_sendRawTransaction'),receipts=new Map(rpc.filter(r=>r.method==='eth_getTransactionReceipt' && r.result).map(r=>[r.result.transactionHash,r.result]));
 check(`${trial.trial_id}: exactly 18 setup transactions plus one selected action`,()=>{assert.equal(sends.length,19);assert.equal(receipts.size,19);});
 for(let i=0;i<sends.length;i++){
  const send=sends[i],serialized=send.params[0],tx=parseTransaction(serialized),signer=lower(await recoverTransactionAddress({serializedTransaction:serialized})),receipt=receipts.get(send.result);
  assert.equal(keccak256(serialized),send.result);assert.equal(tx.chainId,31337);assert.equal(receipt.status,'0x1');
  if(i<18){const expected=f.transactions[i];assert.equal(tx.type,'legacy');assert.equal(tx.nonce,i);assert.equal(signer,f.owner);assert.equal(tx.data??'0x',expected.data);assert.equal(lower(tx.to),expected.to??undefined);if(expected.expectedAddress)assert.equal(lower(receipt.contractAddress),expected.expectedAddress);
   setup.push({category:'EXCLUDED_SETUP_NOT_RESEARCH',trial_id:trial.trial_id,transaction_hash:send.result,owner_nonce:i,receipt_gas:String(BigInt(receipt.gasUsed)),effective_gas_price_wei:String(BigInt(receipt.effectiveGasPrice)),transaction_type:tx.type});
  }else{
   assert.equal(signer,f.agent);assert.equal(tx.type,'eip1559');assert.equal(tx.maxFeePerGas,2000000000n);assert.equal(tx.maxPriorityFeePerGas,2000000000n);assert.equal(tx.gas,8000000n);assert.equal(tx.nonce,0);assert.deepEqual(tx.accessList??[],[]);
   assert.equal(serialized,record.fee_evidence.signed.serialized);assert.equal(send.result,record.raw.transaction_hash);assert.equal(tx.data,record.raw.transaction.data);assert.equal(lower(tx.to),f.account);
   assert.equal(receipt.type,'0x2');assert.equal(String(BigInt(receipt.effectiveGasPrice)),'2000000000');assert.equal(String(BigInt(receipt.gasUsed)),String(record.raw.receipt.gasUsed));assert.equal(receipt.blockHash,record.post.block.hash);
  }
 }
 checks.push({name:`${trial.trial_id}: recover all 19 signers, exact deployment inputs and selected signed/RPC receipt binding`,status:'PASS'});
 check(`${trial.trial_id}: actual mined RPC caps, transaction type and no action fee recommendations`,()=>{
  const txs=rpc.filter(r=>r.method==='eth_getTransactionByHash' && r.result?.hash===record.raw.transaction_hash);
  assert.ok(txs.length);for(const {result:t} of txs){assert.equal(t.type,'0x2');assert.equal(BigInt(t.maxFeePerGas),2000000000n);assert.equal(BigInt(t.maxPriorityFeePerGas),2000000000n);assert.equal(BigInt(t.gas),8000000n);assert.equal(lower(t.from),f.agent);assert.equal(t.input,record.raw.transaction.data);}
  assert.equal(rpc.filter(r=>r.method==='eth_gasPrice').length,18);
  const afterSetup=rpc.indexOf(sends[17]);assert.equal(rpc.slice(afterSetup+1).filter(r=>r.method==='eth_gasPrice').length,0);
 });
 check(`${trial.trial_id}: one consumed snapshot, nonce false/true/false and protected reset`,()=>{
  const snapshots=rpc.filter(r=>r.method==='evm_snapshot'),reverts=rpc.filter(r=>r.method==='evm_revert');assert.equal(snapshots.length,1);assert.equal(reverts.length,1);assert.deepEqual(reverts[0].params,[snapshots[0].result]);assert.equal(reverts[0].result,true);
  assert.deepEqual(record.reset,record.pre);assert.equal(record.reset_verified,true);
  const nonce=request.exact_d_inputs.find(d=>d.context_id===trial.context_id).caseData.nonce;
  assert.equal(record.pre.used_nonces[nonce],false);assert.equal(record.post.used_nonces[nonce],true);assert.equal(record.reset.used_nonces[nonce],false);
  const name=trial.arm==='A'?'SignatureOnlyAccount':'CresnexIntentLockAccountV2',abi=load(root+`contracts/out/${name}.sol/${name}.json`).abi;
  const values=[];
  for(const r of rpc.filter(r=>r.method==='eth_call' && lower(r.params[0].to)===f.account)){
   const d=decodeFunctionData({abi,data:r.params[0].data??r.params[0].input});if(d.functionName==='usedNonces' && String(d.args[0])===nonce)values.push(decodeFunctionResult({abi,functionName:d.functionName,data:r.result}));
  }
  assert.ok(values.includes(true));assert.equal(values[0],false);assert.equal(values.at(-1),false);
  if(trial.arm==='A'){assert.equal(Object.keys(record.pre.raw_storage).length,16);assert.deepEqual(record.post.raw_storage,record.pre.raw_storage);}else{
   for(const k of ['owner','pendingOwner','validator','paused','containment','evidence'])assert.deepEqual(record.post[k],record.pre[k]);
  }
 });
 const effect=record.raw.target_events[0];
 selected.push({category:'LOCAL_EXACT_INPUT_CONFORMANCE_DIAGNOSTIC_NOT_RESEARCH',trial_id:trial.trial_id,transaction_hash:record.raw.transaction_hash,
  token:effect.token,recipient:effect.to,amount:effect.amount,receipt_gas:String(record.raw.receipt.gasUsed),latency_ms:record.timing.elapsed_ms,
  elapsed_ns:record.timing.elapsed_ns,type:'eip1559',maxFeePerGas:'2000000000',maxPriorityFeePerGas:'2000000000',
  base_fee_wei:record.post_environment.baseFeePerGas,realized_priority_fee_wei:record.fee_evidence.observed.realized_priority_fee_wei,effective_gas_price_wei:'2000000000',
  transaction_fee_wei:String(BigInt(record.raw.receipt.gasUsed)*2000000000n),reset_verified:true,complete_PEC:null,whole_program_NE:null});
}
check('exact total enrollment, no scope expansion and research disabled',()=>{
 assert.equal(setup.length,72);assert.equal(selected.length,4);assert.equal(result.excluded.length,0);assert.equal(result.scientific_endpoint_accepted,false);
 for(const p of ['docs/research/scope-phase3/offline-config.json','docs/research/scope-baseline-preparation/config.json']){const c=load(root+p);assert.equal(c.measurement_authorized,false);assert.equal(c.live_collection_supported,false);assert.equal(c.candidate_commit,null);}
});
const report={purpose:'READ_ONLY_AUDIT_OF_LOCAL_CONFORMANCE_NOT_RESEARCH',status:'PASS',request_hash:request.request_hash,checks,
 selected_action_count:4,excluded_setup_transaction_count:72,owned_chains_closed:4,selected,setup,complete_PEC:null,whole_program_NE:null,research_pilot_authorized:false,security_equivalence:false};
writeFileSync(dir+'live-audit.json',JSON.stringify(report,null,2)+'\n',{flag:'wx'});
const fields=Object.keys(selected[0]);writeFileSync(dir+'selected-diagnostic-observations.csv',fields.join(',')+'\n'+selected.map(r=>fields.map(k=>r[k]??'N/A').join(',')).join('\n')+'\n',{flag:'wx'});
console.log(`${checks.length} saved-RPC integrity checks PASS; 4 selected diagnostics and 72 excluded setup transactions; no research collection.`);
