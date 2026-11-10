// SYNTHETIC OFFLINE TEST DATA, not EVM execution or research evidence.
import {readFileSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import {parseTransaction,encodeFunctionData,encodeFunctionResult,encodeErrorResult,encodeEventTopics,encodeAbiParameters} from 'viem';
import {securityPlan,initialProjection,nextProjection,storageProjection,accountABI,ZERO,OFFLINE_ORIGIN,balanceSlot} from './scope11-security-sequence.mjs';
import {syntheticTiming} from './scope-phase3-latency-fixtures.mjs';
import {LATENCY_PROFILE} from './scope-phase3-latency.mjs';
import {SETUP_PROFILE} from './scope11-setup-receipts.mjs';
import {SELECTED_FEES} from './scope-phase3-fixed-fees.mjs';
const ROOT=fileURLToPath(new URL('../../',import.meta.url));
const hash=n=>'0x'+n.toString(16).padStart(64,'0');
const word=n=>BigInt(n).toString(16).padStart(64,'0');
export function fixtureEnvironment(arm,blockHash,instance,p=securityPlan()){
 return {endpoint:'http://127.0.0.1:12345/',owned_process:true,instance_id:instance,chainId:31337,nodeInfo:{forkConfig:{forkUrl:null,forkBlockNumber:null},hardFork:'Cancun',environment:{chainId:31337,baseFee:'0',gasLimit:'30000000'}},runtime_hashes:structuredClone(p.runtime_hashes[arm]),observer:structuredClone(LATENCY_PROFILE),setup_observer:structuredClone(SETUP_PROFILE),fees:structuredClone(SELECTED_FEES),code_hashes_checked_at:blockHash,block_hash:blockHash};
}
export function fixtureInitial(arm,index,p=securityPlan()){
 const protectedState=initialProjection(p),native=Object.fromEntries(Object.values(p.roles).map(a=>[a,[p.roles.owner,p.roles.agent].includes(a)?'10000000000000000000000':'0']));
 return {protected:protectedState,native,storage:storageProjection(protectedState,p),block:{number:'7',timestamp:'1700000007',hash:hash(1000+index)},runtime_hashes:structuredClone(p.runtime_hashes[arm])};
}
function opcodeTrace(row,p,output){
 const logs=[];const add=(depth,op,stack=[])=>logs.push({pc:logs.length,depth,op,stack});
 const call=(depth,to)=>add(depth,'CALL',Array(5).fill('0').concat([to.slice(2),'ffff']));
 const write=(depth,slot,value)=>add(depth,'SSTORE',[word(value),slot.replace(/^0x/,'')]);
 call(1,p.roles.account);add(2,'PUSH0');
 if(row.expected.RC_applicable){
  const e=row.expected.provisional_effects_to_establish;
  call(2,p.roles.input);write(3,balanceSlot(p.roles.account),1000000000000n-BigInt(e.input_debit));write(3,balanceSlot(p.roles.router),e.input_debit);add(3,'RETURN');
  call(2,p.roles.output);write(3,'2',BigInt(e.output_to_intended)+BigInt(e.output_to_router));
  if(BigInt(e.output_to_intended)>0n)write(3,balanceSlot(p.roles.recipient),e.output_to_intended);
  if(BigInt(e.output_to_router)>0n)write(3,balanceSlot(p.roles.router),e.output_to_router);add(3,'RETURN');add(2,'REVERT');
 }else add(2,'RETURN');
 add(1,'RETURN');return {failed:false,returnValue:output,structLogs:logs};
}
function fixtureLogs(row,p){
 const e=row.expected,r=p.roles,out=[];
 const log=(eventName,args,types,values)=>({address:r.account,topics:encodeEventTopics({abi:accountABI,eventName,args}),data:encodeAbiParameters(types.map(type=>({type})),values)});
 if(e.receipt_status===0)return out;
 if(e.new_violation_records===1){
  if(e.quarantined)out.push(log('AgentQuarantined',{agent:r.agent},['uint256'],[BigInt(e.strikes)]));
  out.push(log('IntentViolation',{intentDigest:row.intent_digest,agent:r.agent},['uint8','uint8','bytes32','uint256','bool'],[e.violation_code,row.policy.module,e.outer_evidence_key,BigInt(e.strikes),e.quarantined]));
 }else out.push(log('IntentExecuted',{intentDigest:row.intent_digest,agent:r.agent,callsHash:row.manifest.callsHash},[],[]));
 return out;
}
export async function fixtureObservation(row,pre,arm,instance,p=securityPlan()){
 const e=row.expected,r=p.roles,blockHash=hash(2000+Number(row.manifest.nonce)+row.outer_nonce),block={hash:blockHash,parentHash:pre.block.hash,number:BigInt(row.expected_block_number),timestamp:BigInt(row.expected_timestamp),gasLimit:30000000n,baseFeePerGas:0n,transactions:[row.transaction_hash]};
 const projection=nextProjection(pre.protected,row,p),post={protected:projection,native:structuredClone(pre.native),storage:storageProjection(projection,p),block:{number:String(block.number),timestamp:String(block.timestamp),hash:blockHash},runtime_hashes:structuredClone(p.runtime_hashes[arm])};
 // Arbitrary synthetic fixture gas, never use as a reported measurement.
 const receipt={transactionHash:row.transaction_hash,blockHash,blockNumber:block.number,transactionIndex:0,from:r.agent,to:r.account,contractAddress:null,status:e.receipt_status===1?'success':'reverted',type:'eip1559',gasUsed:123456n,effectiveGasPrice:2000000000n,logs:[]};
 post.native[r.agent]=String(BigInt(pre.native[r.agent])-receipt.gasUsed*receipt.effectiveGasPrice);
 receipt.logs=fixtureLogs(row,p);
 const transaction={...parseTransaction(row.signed_transaction),hash:row.transaction_hash,from:r.agent,blockHash,blockNumber:block.number};
 const failure=e.new_violation_records===1,output=e.receipt_status===0?e.revert_data:encodeFunctionResult({abi:accountABI,functionName:'executeIntent',result:[!failure,failure?e.outer_evidence_key:ZERO]});
 const callTree={type:'CALL',from:r.agent,to:r.account,input:row.transaction_fields.data,output,calls:[]};
 if(e.receipt_status===0)callTree.error='execution reverted';
 else{const inner={type:'CALL',from:r.account,to:r.account,input:encodeFunctionData({abi:accountABI,functionName:'executeIsolated',args:[row.calls,row.policy]}),output:failure?encodeErrorResult({abi:accountABI,errorName:'PolicyViolation',args:[e.violation_code,e.inner_evidence_hash]}):'0x',calls:row.calls.map(x=>({type:'CALL',from:r.account,to:x.target,input:x.data,output:'0x'}))};if(failure)inner.error='execution reverted';callTree.calls.push(inner);}
 const opcodes=e.receipt_status===0?{failed:true,returnValue:output,structLogs:[{pc:0,depth:1,op:'REVERT',stack:[]}]}:opcodeTrace(row,p,output);
 const timing=await syntheticTiming(row.transaction_hash);
 return {origin:OFFLINE_ORIGIN,instance_id:instance,pre:structuredClone(pre),post,receipt,transaction,block,canonical_block_hash:blockHash,environment:fixtureEnvironment(arm,blockHash,instance,p),timing,trace:{transactionHash:row.transaction_hash,blockHash,callTree,opcodes,collected_after_ns:timing.timeline.phases.post_state_validation_end}};
}
export async function syntheticSecurityBatch(){
 const p=securityPlan(),sequences=[];let index=0;
 for(const cohort of p.cohorts)for(const arm of cohort.order){
  const instance='SYNTHETIC_CHAIN_'+index,initial=fixtureInitial(arm,index++,p),setup=JSON.parse(readFileSync(ROOT+`docs/research/scope11-setup-conformance-20261029/run-001/${arm==='V2'?'V2':'V1_1'}-RESULT.json`)).receipts.map(x=>x.setup_observation);
  initial.block.hash=setup[6].receipt.blockHash;
  // Replay historical setup observations only for parser validation. They are not
  // new setup executions and are not evidence for the synthetic chain instance.
  const seq={cohort:cohort.id,arm,initial,environment:fixtureEnvironment(arm,initial.block.hash,instance,p),setup,observations:[],reset:{resetBefore:structuredClone(initial),resetAfter:structuredClone(initial),reverted:true,shutdown:true}};
  let pre=initial;for(const row of cohort.steps){const observation=await fixtureObservation(row,pre,arm,instance,p);seq.observations.push({id:row.id,raw:row.signed_transaction,observation});pre=observation.post;}sequences.push(seq);
 }
 return sequences;
}
