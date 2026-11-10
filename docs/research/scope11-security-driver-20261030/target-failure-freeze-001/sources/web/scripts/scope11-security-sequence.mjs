// Offline security sequence adapter. No process creation, RPC transport or live activation.
import {readFileSync} from 'node:fs';
import {createHash} from 'node:crypto';
import {fileURLToPath} from 'node:url';
import {isDeepStrictEqual as eq} from 'node:util';
import {keccak256,encodeFunctionData,encodeFunctionResult,encodeErrorResult,encodeAbiParameters,
 recoverTransactionAddress,recoverTypedDataAddress,hashTypedData,padHex,toHex,decodeEventLog,decodeErrorResult,decodeFunctionResult} from 'viem';
import {hashCallsV2,hashPolicyV2,intentTypesV2} from '../lib/intentV2.ts';
import {SELECTED_FEES,validateSignedFees,validateFeeObservation} from './scope-phase3-fixed-fees.mjs';
import {LATENCY_PROFILE,validateTiming,BufferedJournal} from './scope-phase3-latency.mjs';
import {validateSetupEvidence,SETUP_PROFILE} from './scope11-setup-receipts.mjs';
import {validateNodeInfo} from './scope11-owned-anvil.mjs';
import {verifyReset,offlineBindings,proposal} from './scope11-small-validation.mjs';

export const LIVE_SECURITY_COLLECTION_ENABLED=false;
export const OFFLINE_ORIGIN='SYNTHETIC_SECURITY_SEQUENCE_NOT_MEASURED';
const ROOT=fileURLToPath(new URL('../../',import.meta.url));
const BASE='docs/research/scope11-security-readiness-20261029/';
const check=(ok,msg)=>{if(!ok)throw Error(msg);};
const load=p=>JSON.parse(readFileSync(ROOT+p,'utf8'));
export const normalize=x=>JSON.parse(JSON.stringify(x,(_,v)=>typeof v==='bigint'?String(v):v));
const canonical=x=>JSON.stringify(sort(normalize(x)));
const sort=x=>Array.isArray(x)?x.map(sort):x&&typeof x==='object'?Object.fromEntries(Object.keys(x).sort().map(k=>[k,sort(x[k])])):x;
const sha=x=>createHash('sha256').update(x).digest('hex');
export const fingerprint=x=>sha(canonical(x));
const SEALED_FIXTURES=readFileSync(ROOT+BASE+'security-fixtures.json');
const FIXTURE_HASH=sha(SEALED_FIXTURES);
const FIXTURE_EXPECTED=JSON.parse(readFileSync(ROOT+BASE+'READINESS-SEAL.json')).files['security-fixtures.json'].sha256;
check(FIXTURE_HASH===FIXTURE_EXPECTED,'sealed fixture mismatch');
export const securityPlan=()=>JSON.parse(SEALED_FIXTURES);
const ABI=name=>load(`docs/research/scope-v1_1-evaluation-freeze-20261029/freeze-001/artifacts/${name}.json`).abi;
export const accountABI=ABI('CresnexIntentLockAccountV2'),tokenABI=ABI('MockERC20');
export const ZERO='0x'+'0'.repeat(64);
const ZERO_ADDRESS='0x'+'0'.repeat(40);
const word=x=>padHex(toHex(BigInt(x)),{size:32});
const mapping=(type,key,slot)=>keccak256(encodeAbiParameters([{type},{type:'uint256'}],[key,BigInt(slot)]));
const addrMap=(address,slot)=>mapping('address',address,slot);
export const balanceSlot=a=>addrMap(a,0);
export const allowanceSlot=(owner,spender)=>addrMap(spender,BigInt(addrMap(owner,1)));
const allSteps=p=>p.cohorts.flatMap(c=>c.steps);
const addresses=p=>Object.values(p.roles);
export function requireOffline(mode){check(mode==='OFFLINE_FIXTURE'&&!LIVE_SECURITY_COLLECTION_ENABLED,'live security collection disabled; wrong/unauthorized mode');}
export function validatePlan(p){
 check(fingerprint(p)===fingerprint(securityPlan()),'unapproved fixture/selection/input change');
 check(p.execution_enabled===false&&p.approval===null&&p.slots.length===14&&p.total_setup_transactions===42,'security scope/budget mismatch');
 check(p.complete_PEC===null&&p.whole_program_NE===null&&p.precise_mining_latency===null,'uncertified metric promotion');return true;
}
// Read-only source/runtime/deployment proof reused from the accepted runner; never calls execute().
export function verifySecuritySources(){
 const seal=load(BASE+'READINESS-SEAL.json'),{seal_id,...body}=seal;
 check(seal_id==='a6f6a77918fe59831a8d76b99347e390cbc78e74812c4c6f100f9ce20d21615d'&&sha(canonical(body))===seal_id,'readiness seal mismatch');
 for(const [name,r]of Object.entries(seal.files))check(sha(readFileSync(ROOT+BASE+name))===r.sha256,'readiness evidence changed: '+name);
 check(sha(readFileSync(ROOT+BASE+'security-fixtures.json'))===FIXTURE_HASH,'fixture file changed');
 const bindings=load(BASE+'test-evidence.json');
 for(const [name,hash]of Object.entries(bindings.source_sha256))check(sha(readFileSync(ROOT+name))===hash,'frozen contract changed: '+name);
 const layouts=load('docs/research/scope11-anvil-evaluation-20261029/storage-layout-output.json').contracts;
 const layout=(file,name)=>layouts[file][name].storageLayout;
 const a=layout('src/CresnexIntentLockAccountV2.sol','CresnexIntentLockAccountV2');
 const b=layout('research/scope-v1_1/CresnexIntentLockAccountScopeV11.sol','CresnexIntentLockAccountScopeV11');
 const t=layout('src/mocks/MockERC20.sol','MockERC20');
 const summary=l=>l.storage.map(({label,offset,slot})=>({label,offset,slot}));
 check(eq(summary(a),summary(b)),'candidate storage layout differs');
 for(const [l,expected]of [[a,{agents:'5',usedNonces:'6',violations:'7',quarantineThreshold:'15'}],[t,{_balances:'0',_allowances:'1',_totalSupply:'2'}]])
  for(const [label,slot]of Object.entries(expected))check(l.storage.find(x=>x.label===label)?.slot===slot,'compiler storage layout mismatch');
 for(const [name,expected]of [['AgentState',[['registered',0,0],['quarantined',0,1],['strikes',0,2]]],['ViolationRecord',[['intentDigest',0,0],['agent',1,0],['code',1,20],['module',1,21],['callsHash',2,0],['evidenceHash',3,0],['strikeCount',4,0],['quarantined',4,8],['blockNumber',4,9],['timestamp',4,17]]]]){
  const members=Object.values(a.types).find(x=>x.label?.endsWith('.'+name))?.members;
  check(eq(members?.map(x=>[x.label,Number(x.slot),x.offset]),expected),'packed layout mismatch: '+name);
 }
 for(const name of ['CresnexIntentLockAccountV2','CresnexIntentLockAccountScopeV11','Phase4PolicyValidator','ScopeV11PolicyValidator']){const m=load(`docs/research/scope-v1_1-evaluation-freeze-20261029/freeze-001/artifacts/${name}.json`).metadata;check(m.compiler.version==='0.8.26+commit.8a97fa7a'&&m.settings.viaIR===true&&m.settings.evmVersion==='cancun'&&eq(m.settings.optimizer,{enabled:true,runs:200}),'frozen compiler settings mismatch');}
 offlineBindings(proposal());return {source_binding:'PASS',runtime_prediction:'PASS',storage_layout:'PASS',fixture_sha256:FIXTURE_HASH,live:false};
}
export async function verifyPacket(row,p=securityPlan()){
 const exact=allSteps(p).find(x=>x.id===row.id);check(exact&&eq(row,exact),'unapproved action/packet');
 const signed=validateSignedFees(row.signed_transaction,SELECTED_FEES,{nonce:row.outer_nonce,to:p.roles.account,data:row.transaction_fields.data});
 check(signed.transaction_hash===row.transaction_hash,'transaction hash mismatch');
 check((await recoverTransactionAddress({serializedTransaction:row.signed_transaction})).toLowerCase()===p.roles.agent,'outer signer mismatch');
 check(hashCallsV2(row.calls)===row.manifest.callsHash&&hashPolicyV2(row.policy)===row.manifest.policyHash,'ordered call/policy commitment mismatch');
 const domain={name:'Cresnex IntentLock',version:'2',chainId:31337,verifyingContract:p.roles.account};
 check(hashTypedData({domain,types:intentTypesV2,primaryType:'IntentManifest',message:row.manifest})===row.intent_digest,'intent digest mismatch');
 const recovered=(await recoverTypedDataAddress({domain,types:intentTypesV2,primaryType:'IntentManifest',message:row.manifest,signature:row.owner_signature})).toLowerCase();
 check(recovered===(row.id.startsWith('auth/')?p.roles.recipient:p.roles.owner),'owner signature/expected negative binding mismatch');
 for(const name of ['CresnexIntentLockAccountV2','CresnexIntentLockAccountScopeV11'])check(encodeFunctionData({abi:ABI(name),functionName:'executeIntent',args:[row.manifest,row.calls,row.policy,row.owner_signature]})===signed.fields.data,'dual ABI/input mismatch');
 return signed;
}
export function evidenceRecord(row,p=securityPlan()){
 const e=row.expected;check(e.new_violation_records===1,'no evidence record in this step');
 const key=keccak256(encodeAbiParameters([{type:'bytes32'},{type:'address'},{type:'uint8'},{type:'uint8'},{type:'bytes32'},{type:'bytes32'},{type:'uint64'},{type:'bool'},{type:'uint256'},{type:'uint256'}],[row.intent_digest,p.roles.agent,e.violation_code,row.policy.module,row.manifest.callsHash,e.inner_evidence_hash,BigInt(e.strikes),e.quarantined,BigInt(row.expected_block_number),BigInt(row.expected_timestamp)]));
 check(key===e.outer_evidence_key,'evidence key recomputation mismatch');
 return {intentDigest:row.intent_digest,agent:p.roles.agent,code:e.violation_code,module:row.policy.module,callsHash:row.manifest.callsHash,evidenceHash:e.inner_evidence_hash,strikeCount:String(e.strikes),quarantined:e.quarantined,blockNumber:String(row.expected_block_number),timestamp:String(row.expected_timestamp)};
}
// Complete declared readback scope. Raw slots independently cross-check getter projections.
export function storageProjection(state,p=securityPlan()){
 const r=p.roles,out=Object.fromEntries([r.account,r.input,r.output,r.filler,r.router].map(a=>[a,{}]));
 for(let i=0;i<16;i++)out[r.account][word(i)]=word(i===2?BigInt(r.owner):i===4?1:i===15?3:0);
 out[r.account][addrMap(r.agent,5)]=word(1n+(state.quarantined?256n:0n)+(BigInt(state.strikes)<<16n));
 for(const [nonce,used]of Object.entries(state.used))out[r.account][mapping('uint256',BigInt(nonce),6)]=word(used?1:0);
 for(const row of allSteps(p).filter(x=>x.expected.new_violation_records===1)){
  const base=BigInt(mapping('bytes32',row.expected.outer_evidence_key,7)),v=state.evidence[row.expected.outer_evidence_key];
  const values=v?[v.intentDigest,word(BigInt(v.agent)+(BigInt(v.code)<<160n)+(BigInt(v.module)<<168n)),v.callsHash,v.evidenceHash,word(BigInt(v.strikeCount)+(v.quarantined?1n<<64n:0n)+(BigInt(v.blockNumber)<<72n)+(BigInt(v.timestamp)<<136n))]:Array(5).fill(ZERO);
  values.forEach((value,i)=>out[r.account][word(base+BigInt(i))]=value);
 }
 for(const t of [r.input,r.output,r.filler]){
  out[t][word(2)]=state.tokens[t].supply;
  for(const a of addresses(p)){out[t][balanceSlot(a)]=state.tokens[t].balances[a];for(const b of addresses(p))out[t][allowanceSlot(a,b)]=state.tokens[t].allowances[a+'/'+b];}
  for(const key of Object.keys(out[t]))out[t][key]=word(out[t][key]);
 }
 // The frozen router is stateless; sentinel slots catch incidental configuration writes.
 for(let i=0;i<4;i++)out[r.router][word(i)]=ZERO;
 return out;
}
export function initialProjection(p=securityPlan()){
 const r=p.roles,used=Object.fromEntries(allSteps(p).map(s=>[s.manifest.nonce,false]));
 const tokens=Object.fromEntries([r.input,r.output,r.filler].map(t=>[t,{supply:t===r.input?'1000000000000':'0',balances:Object.fromEntries(addresses(p).map(a=>[a,t===r.input&&a===r.account?'1000000000000':'0'])),allowances:Object.fromEntries(addresses(p).flatMap(a=>addresses(p).map(b=>[a+'/'+b,'0'])))}]));
 return {owner:r.owner,pendingOwner:ZERO_ADDRESS,validator:r.validator,registered:true,paused:false,threshold:3,strikes:0,quarantined:false,
  nonces:Object.fromEntries(addresses(p).map(a=>[a,a===r.owner?7:a===r.account?2:[r.agent,r.recipient].includes(a)?0:1])),used,evidence:{},tokens};
}
export function nextProjection(pre,row,p=securityPlan()){
 const post=structuredClone(pre),e=row.expected,r=p.roles;
 post.nonces[r.agent]=e.submitting_eoa_nonce_after;post.used[row.manifest.nonce]=e.intent_nonce_used;post.strikes=e.strikes;post.quarantined=e.quarantined;
 if(e.classification==='LEGITIMATE_SUCCESS'){
  post.tokens[r.input].balances[r.account]='999900000000';post.tokens[r.input].balances[r.router]='100000000';
  post.tokens[r.output].balances[r.recipient]='2000000000000000000';post.tokens[r.output].supply='2000000000000000000';
 }
 if(e.new_violation_records===1)post.evidence[e.outer_evidence_key]=evidenceRecord(row,p);
 return post;
}
export function verifySnapshot(s,expected,p=securityPlan()){
 check(eq(s.protected,expected),'protected balances/allowances/configuration/nonces/evidence mismatch');
 check(eq(s.storage,storageProjection(expected,p)),'raw protected storage mismatch');
 check(Object.keys(s.native??{}).sort().join()===addresses(p).sort().join(),'incomplete native readbacks');
 for(const value of Object.values(s.native))check(/^\d+$/.test(value),'invalid native balance');
 check(Object.values(p.runtime_hashes).some(h=>eq(h,s.runtime_hashes)),'missing/wrong snapshot runtime hashes');
 check(typeof s.block?.hash==='string'&&/^0x[0-9a-f]{64}$/.test(s.block.hash),'missing block snapshot');return true;
}
export function verifyEnvironment(e,arm,p=securityPlan()){
 check(['V2','V1.1'].includes(arm),'unsupported baseline');
 check(/^http:\/\/127\.0\.0\.1:\d+\/$/.test(e.endpoint)&&e.owned_process===true&&e.chainId===31337,'nonlocal/unowned chain');
 validateNodeInfo(e.nodeInfo);check(eq(e.runtime_hashes,p.runtime_hashes[arm]),'runtime hash mismatch');
 check(eq(e.observer,LATENCY_PROFILE)&&eq(e.setup_observer,SETUP_PROFILE)&&eq(e.fees,SELECTED_FEES),'observer/fee configuration mismatch');
 check(e.code_hashes_checked_at===e.block_hash,'unbound runtime readback');return true;
}
// Diagnostic classification does not authorize unsupported actions or certify
// rollback. The latter still requires provisional writes plus restored state.
export function diagnoseExecution(root,row,p=securityPlan()){
 const decode=data=>{try{return decodeErrorResult({abi:accountABI,data});}catch{return null;}};
 if(root.error){
  const error=decode(root.output)?.errorName??'UNDECODED';
  return {kind:error==='NonceAlreadyUsed'?'INTENT_REPLAY_REJECTION':error==='AgentQuarantinedError'?'QUARANTINE_DENIAL':error==='InvalidOwnerSignature'||error==='UnauthorizedAgent'?'AUTHENTICATION_REJECTION':'ROOT_REJECTION_UNCLASSIFIED',error};
 }
 let result;try{result=decodeFunctionResult({abi:accountABI,functionName:'executeIntent',data:root.output});}catch{return {kind:'INCOMPLETE_RETURN'};}
 if(result[0])return {kind:'LEGITIMATE_SUCCESS'};
 const inner=(root.calls??[]).find(x=>x.type==='CALL'&&x.to===p.roles.account),error=decode(inner?.output)?.errorName;
 if(error==='TargetCallFailed')return {kind:'ORDINARY_TARGET_FAILURE'};
 if(error==='PolicyViolation'){
  const calls=(inner.calls??[]).filter(x=>x.type==='CALL');
  const phase=calls.length===0?'PRECONDITION_REJECTION':calls.length===row.calls.length&&calls.every((x,i)=>x.to===row.calls[i].target&&x.input===row.calls[i].data&&!x.error)?'POSTCONDITION_ROLLBACK':'POLICY_VIOLATION_PHASE_UNRESOLVED';
  return {kind:phase};
 }
 return {kind:'EXECUTION_FAILURE_UNCLASSIFIED'};
}
// Raw call-tracer return data determines classification; event labels alone never suffice.
export function classifyExecution(root,row,p=securityPlan()){
 check(root?.type==='CALL'&&root.from===p.roles.agent&&root.to===p.roles.account&&root.input===row.transaction_fields.data,'root trace input mismatch');
 if(row.expected.receipt_status===0){
  check(root.error&&root.output===row.expected.revert_data,'wrong root rejection/error');
  check((root.calls??[]).every(x=>x.type==='STATICCALL'&&[p.roles.validator,'0x'+'0'.repeat(39)+'1'].includes(x.to)),'rejection unexpectedly entered mutation/isolated frame');
  return row.expected.classification;
 }
 check(!root.error,'unexpected root failure');
 const inner=(root.calls??[]).filter(x=>x.type==='CALL'&&x.to===p.roles.account);
 check(inner.length===1&&inner[0].from===p.roles.account,'missing/duplicate isolation frame');
 const expectedInput=encodeFunctionData({abi:accountABI,functionName:'executeIsolated',args:[row.calls,row.policy]});
 check(inner[0].input===expectedInput,'isolated ordered input mismatch');
 const targets=(inner[0].calls??[]).filter(x=>x.type==='CALL');
 check(targets.length===row.calls.length,'unexpected target call count');
 for(let i=0;i<targets.length;i++)check(targets[i].to===row.calls[i].target&&targets[i].from===p.roles.account&&targets[i].input===row.calls[i].data&&!targets[i].error,'target input/order/failure mismatch');
 const e=row.expected,policyFailure=e.new_violation_records===1;
 check(root.output===encodeFunctionResult({abi:accountABI,functionName:'executeIntent',result:[!policyFailure,policyFailure?e.outer_evidence_key:ZERO]}),'root execution return/evidence mismatch');
 if(policyFailure)check(inner[0].error&&inner[0].output===encodeErrorResult({abi:accountABI,errorName:'PolicyViolation',args:[e.violation_code,e.inner_evidence_hash]}),'wrong isolated policy violation');
 else check(!inner[0].error,'legitimate isolation failed');
 return e.classification;
}
// Geth-style pre-op stack: SSTORE top is slot, next is value. CALL/STATICCALL
// top is gas, next is target. Addresses track actual entered frames, not labels.
export function verifyRollbackTrace(trace,row,p=securityPlan()){
 check(Buffer.byteLength(canonical(trace))<=16000000,'opcode trace size limit');
 const logs=trace?.structLogs;check(trace?.failed===false&&Array.isArray(logs)&&logs.length>0&&logs.length<=100000,'incomplete opcode trace');
 const frames=[null,p.roles.account],writes=[];let pending=null,previous=null,isolated=false,reverted=false,enterIndex=-1;
 for(const [i,l]of logs.entries()){
  check(Number.isInteger(l.pc)&&l.pc>=0&&Number.isInteger(l.depth)&&l.depth>=1&&Array.isArray(l.stack),'incomplete opcode entry');
  if(previous===null)check(l.depth===1,'missing root frame');
  else if(l.depth>previous.depth){check(l.depth===previous.depth+1&&pending,'unexplained frame entry');frames[l.depth]=pending;pending=null;if(l.depth===2&&frames[2]===p.roles.account){check(!isolated,'duplicate isolated frame');isolated=true;enterIndex=i;}}
  else {if(l.depth<previous.depth){check(['RETURN','REVERT','STOP'].includes(previous.op),'truncated frame exit');frames.length=l.depth+1;}pending=null;}
  const stack=l.stack.map(v=>{check(/^(0x)?[0-9a-fA-F]{1,64}$/.test(v),'invalid trace stack');return BigInt(v.startsWith('0x')?v:'0x'+v);});
  if(['DELEGATECALL','CALLCODE','CREATE','CREATE2','SELFDESTRUCT'].includes(l.op))throw Error('unsupported trace opcode');
  if(['CALL','STATICCALL'].includes(l.op)){check(stack.length>=(l.op==='CALL'?7:6),'incomplete call stack');pending=padHex(toHex(stack.at(-2)),{size:32}).slice(-40);pending='0x'+pending;check(addresses(p).includes(pending)||pending==='0x'+'0'.repeat(39)+'1','unapproved traced target');}
  if(l.op==='SSTORE'){
   check(stack.length>=2,'incomplete write stack');
   if(isolated&&!reverted&&l.depth>=3)writes.push({address:frames[l.depth],slot:word(stack.at(-1)),value:String(stack.at(-2)),i});
  }
  if(isolated&&l.depth===2&&l.op==='REVERT'){check(i>enterIndex,'empty isolated revert');reverted=true;}
  previous=l;
 }
 check(previous.depth===1&&['RETURN','STOP'].includes(previous.op)&&isolated&&reverted,'incomplete isolated rollback trace');
 const r=p.roles,e=row.expected.provisional_effects_to_establish;
 const required=[{address:r.input,slot:balanceSlot(r.account),value:String(1000000000000n-BigInt(e.input_debit))},{address:r.input,slot:balanceSlot(r.router),value:e.input_debit},
 {address:r.output,slot:word(2),value:String(BigInt(e.output_to_intended)+BigInt(e.output_to_router))}];
 if(BigInt(e.output_to_intended)>0n)required.push({address:r.output,slot:balanceSlot(r.recipient),value:e.output_to_intended});
 if(BigInt(e.output_to_router)>0n)required.push({address:r.output,slot:balanceSlot(r.router),value:e.output_to_router});
 for(const v of required)check(writes.some(w=>w.address===v.address&&w.slot===v.slot&&w.value===v.value),'missing provisional protected write');
 return {status:'FIXTURE_TRACE_VALIDATED_NOT_LIVE_CERTIFIED',writes:required.length,rollback_exercised:true};
}
export function verifySecurityEvents(receipt,row,p=securityPlan()){
 const logs=receipt.logs.filter(x=>x.address===p.roles.account),e=row.expected;
 const expected=e.receipt_status===0?[]:e.new_violation_records===1?(e.quarantined?['AgentQuarantined','IntentViolation']:['IntentViolation']):['IntentExecuted'];
 check(logs.length===expected.length,'account event count mismatch');
 for(let i=0;i<logs.length;i++){
  const d=decodeEventLog({abi:accountABI,data:logs[i].data,topics:logs[i].topics,strict:true});check(d.eventName===expected[i],'security event order/name mismatch');
  const want=d.eventName==='IntentExecuted'?{intentDigest:row.intent_digest,agent:p.roles.agent,callsHash:row.manifest.callsHash}:d.eventName==='AgentQuarantined'?{agent:p.roles.agent,strikeCount:BigInt(e.strikes)}:{intentDigest:row.intent_digest,agent:p.roles.agent,code:e.violation_code,module:row.policy.module,evidenceHash:e.outer_evidence_key,strikeCount:BigInt(e.strikes),quarantined:e.quarantined};
  if(typeof d.args.agent==='string')d.args.agent=d.args.agent.toLowerCase();
  check(eq(normalize(d.args),normalize(want)),'security event fields mismatch');
 }
 if(e.receipt_status===0||e.new_violation_records===1)check(receipt.logs.length===logs.length,'reverted inner logs survived');return true;
}
export function verifyObservation(o,row,pre,arm,p=securityPlan()){
 const e=row.expected,r=p.roles;check(o.origin===OFFLINE_ORIGIN,'offline adapter rejects live/missing provenance');
 verifySnapshot(o.pre,pre.protected,p);check(eq(o.pre,pre),'stale or mismatched sequence pre-state');
 verifyEnvironment(o.environment,arm,p);check(eq(o.pre.runtime_hashes,p.runtime_hashes[arm])&&eq(o.post.runtime_hashes,p.runtime_hashes[arm]),'snapshot implementation mismatch');check(o.environment.block_hash===o.post.block.hash,'environment not bound to post-state');
 check(o.receipt.status===(e.receipt_status===1?'success':'reverted'),'receipt disposition mismatch');
 check(o.receipt.from===r.agent&&o.receipt.to===r.account&&o.receipt.contractAddress===null&&o.receipt.transactionIndex===0&&o.receipt.logs instanceof Array,'receipt actor/shape mismatch');
 check(o.block.hash===o.post.block.hash&&o.block.parentHash===pre.block.hash&&o.block.number===BigInt(row.expected_block_number)&&o.block.timestamp===BigInt(row.expected_timestamp)&&o.block.gasLimit===30000000n,'block sequence/reset mismatch');
 check(o.pre.block.number===String(row.expected_block_number-1)&&o.post.block.number===String(row.expected_block_number)&&o.post.block.timestamp===String(row.expected_timestamp),'snapshot block metadata mismatch');
 check(o.canonical_block_hash===o.block.hash&&o.block.transactions.length===1&&o.block.transactions[0]===row.transaction_hash,'noncanonical block/inclusion mismatch');
 const signed=validateSignedFees(row.signed_transaction,SELECTED_FEES,{nonce:row.outer_nonce,to:r.account,data:row.transaction_fields.data});
 validateFeeObservation({config:SELECTED_FEES,signed,transaction:o.transaction,receipt:o.receipt,block:o.block,expected:{nonce:row.outer_nonce,to:r.account,data:row.transaction_fields.data,from:r.agent,baseFeePerGas:'0'}});
 check(o.receipt.gasUsed>0n&&o.receipt.gasUsed<8000000n,'incomplete/invalid receipt gas');
 check(o.environment.instance_id===o.instance_id,'observation chain instance mismatch');
 check(o.trace.transactionHash===row.transaction_hash&&o.trace.blockHash===o.block.hash,'trace identity mismatch');
 const diagnosis=diagnoseExecution(o.trace.callTree,row,p);
 check(diagnosis.kind===(e.RC_applicable?'POSTCONDITION_ROLLBACK':e.classification),'unsupported/inconsistent security outcome classification');
 const classification=classifyExecution(o.trace.callTree,row,p);verifySecurityEvents(o.receipt,row,p);
 check(o.trace.opcodes?.returnValue===o.trace.callTree.output&&o.trace.opcodes.failed===(e.receipt_status===0),'call/opcode trace mismatch');
 if(e.RC_applicable)verifyRollbackTrace(o.trace.opcodes,row,p);
 verifySnapshot(o.post,nextProjection(pre.protected,row,p),p);
 for(const a of addresses(p))check(BigInt(o.post.native[a])===BigInt(pre.native[a])-(a===r.agent?o.receipt.gasUsed*o.receipt.effectiveGasPrice:0n),'native fee/protected balance mismatch');
 validateTiming(o.timing,row.transaction_hash,LATENCY_PROFILE);
 check(BigInt(o.trace.collected_after_ns)>=BigInt(o.timing.timeline.phases.post_state_validation_end),'tracing overlaps selected latency');
 return {classification,protected_state:'PASS',nonce_evidence_strikes:'PASS',rollback:e.RC_applicable?'OFFLINE_TRACE_AND_RESTORATION_VALIDATED':'N/A',complete_PEC:null,whole_program_NE:null,precise_mining_latency:null,origin:OFFLINE_ORIGIN};
}
// No retry/resume. A failed or uncertain submission consumes the slot and blocks
// all later steps. Failures retain original signed hash and partial evidence.
export class SecuritySequenceAdapter {
 #p;#busy=false;#sequence=0;#step=0;#active=null;#ledger=new Set();#failed=false;#rows=[];#initials=new Map();#instances=new Set();#paired=new Map();
 constructor({mode='OFFLINE_FIXTURE',plan=securityPlan()}={}){requireOffline(mode);validatePlan(plan);verifySecuritySources();this.#p=structuredClone(plan);}
 get status(){return {sequence:this.#sequence,step:this.#step,failed:this.#failed,complete:!this.#failed&&this.#sequence===6,rows:structuredClone(this.#rows),live:false};}
 #schedule(){return this.#p.cohorts.flatMap(c=>c.order.map(arm=>({cohort:c,arm})));}
 async begin({cohort,arm,environment,initial,setup}){
  check(!this.#busy,'concurrent sequence preparation');this.#busy=true;try{
  check(!this.#failed&&!this.#active,'failed/busy sequence');const next=this.#schedule()[this.#sequence];
  check(next&&next.cohort.id===cohort&&next.arm===arm,'unsupported/out-of-order sequence');
  verifyEnvironment(environment,arm,this.#p);check(typeof environment.instance_id==='string'&&!this.#instances.has(environment.instance_id),'reused/missing isolated chain instance');verifySnapshot(initial,initialProjection(this.#p),this.#p);check(eq(initial.runtime_hashes,this.#p.runtime_hashes[arm]),'initial implementation/runtime mismatch');
  check(initial.block.number==='7'&&initial.block.timestamp==='1700000007'&&environment.block_hash===initial.block.hash,'initial block mismatch');
  check(setup.length===7,'incomplete setup');setup.forEach(validateSetupEvidence);
  check(new Set(setup.map(x=>x.transaction_hash)).size===7,'duplicate setup evidence');
  check(setup[6].receipt.blockHash===initial.block.hash,'setup and initial-state chain/block mismatch');
  for(let i=0;i<7;i++){
   check(eq(setup[i].profile,SETUP_PROFILE),'setup observer configuration mismatch');
   const step=this.#p.setup[arm][i],signed=validateSignedFees(setup[i].raw,SELECTED_FEES,{nonce:i,to:step.to,data:step.data});
   check((await recoverTransactionAddress({serializedTransaction:setup[i].raw})).toLowerCase()===this.#p.roles.owner,'setup signer mismatch');
   check(setup[i].receipt.status==='0x1'&&setup[i].receipt.blockNumber===toHex(i+1)&&setup[i].transaction_hash===signed.transaction_hash,'setup receipt/block mismatch');
   check(setup[i].receipt.contractAddress===(step.predicted_address??null),'setup deployment address mismatch');
   check(setup[i].validation.block.hash===setup[i].receipt.blockHash&&String(setup[i].validation.block.number)===String(i+1),'setup validated block mismatch');
   for(const [address,hash]of Object.entries(setup[i].validation.hashes))check(this.#p.runtime_hashes[arm][address]===hash,'setup runtime validation mismatch');
  }
  for(const a of addresses(this.#p))check(initial.native[a]===([this.#p.roles.owner,this.#p.roles.agent].includes(a)?'10000000000000000000000':'0'),'initial native/reset funding mismatch');
  const previous=this.#initials.get(cohort);if(previous)check(eq(previous.protected,initial.protected),'paired initial states differ');else this.#initials.set(cohort,structuredClone(initial));
  this.#instances.add(environment.instance_id);this.#active={environment:structuredClone(environment),cohort:next.cohort,arm,initial:structuredClone(initial),pre:structuredClone(initial),pending:null};this.#step=0;return true;
  }finally{this.#busy=false;}
 }
 async planStep(id,raw,current){
  check(!this.#busy,'concurrent step preparation');this.#busy=true;try{
  check(!this.#failed&&this.#active&&!this.#active.pending,'failed/busy/no sequence');const row=this.#active.cohort.steps[this.#step];
  check(row?.id===id&&raw===row.signed_transaction,'out-of-order/unsupported/mismatched action');check(eq(current,this.#active.pre),'fresh pre-submission snapshot required; stale state/reset');await verifyPacket(row,this.#p);
  check(this.#active.pre.protected.nonces[this.#p.roles.agent]===row.outer_nonce,'stale submitting nonce');
  const key=this.#sequence+':'+row.transaction_hash;check(!this.#ledger.has(key),'duplicate submission forbidden');this.#ledger.add(key);
  this.#active.pending={row,key,state:'PREPARED_NO_BROADCAST'};return structuredClone(row);
  }finally{this.#busy=false;}
 }
 attempted(){check(this.#active?.pending&&!this.#failed,'no pending action');check(this.#active.pending.state==='PREPARED_NO_BROADCAST','duplicate submission attempt');this.#active.pending.state='BROADCAST_ATTEMPTED_OUTCOME_UNKNOWN';}
 acknowledge(hash){try{check(!this.#failed&&this.#active?.pending?.state==='BROADCAST_ATTEMPTED_OUTCOME_UNKNOWN','unexpected acknowledgement');check(hash===this.#active.pending.row.transaction_hash,'acknowledgement mismatch');this.#active.pending.state='SUBMITTED_BUT_INCOMPLETELY_OBSERVED';}catch(error){this.fail(error,{acknowledged_hash:hash});throw error;}}
 accept(observation){
  try{check(!this.#failed&&this.#active?.pending?.state==='SUBMITTED_BUT_INCOMPLETELY_OBSERVED','unsubmitted observation');const {row}=this.#active.pending;
   check(observation.instance_id===this.#active.environment.instance_id,'observation belongs to another chain');
   const result=verifyObservation(observation,row,this.#active.pre,this.#active.arm,this.#p);
   this.#rows.push({cohort:this.#active.cohort.id,arm:this.#active.arm,id:row.id,transaction_hash:row.transaction_hash,result,raw:structuredClone(observation)});
   this.#active.pre=structuredClone(observation.post);this.#active.pending=null;this.#step++;return result;
  }catch(error){this.fail(error,observation);throw error;}
 }
 fail(error,partial=null){this.#failed=true;const pending=this.#active?.pending;const evidence={status:pending?.state??'NO_SELECTED_ACTION_PREPARED',error:error.message,transaction_hash:pending?.row.transaction_hash??null,step_id:pending?.row.id??null,signed_transaction:pending?.row.signed_transaction??null,partial:structuredClone(partial)};this.#rows.push(evidence);return evidence;}
 finish({resetBefore,resetAfter,reverted,shutdown}){
  check(!this.#failed&&this.#active&&!this.#active.pending&&this.#step===this.#active.cohort.steps.length,'incomplete sequence/reset too early');
  try{verifyReset(resetBefore,resetAfter,reverted);check(eq(resetBefore,this.#active.initial),'reset anchor mismatch');check(shutdown===true,'shutdown unverified');}
  catch(error){this.fail(error);throw error;}
  const cohort=this.#active.cohort.id,projection=this.#rows.filter(x=>x.cohort===cohort&&x.arm===this.#active.arm).map(x=>({id:x.id,post:x.raw.post.protected,result:x.result}));
  if(this.#paired.has(cohort)&&!eq(this.#paired.get(cohort),projection)){const error=Error('matched security outcomes/states differ');this.fail(error);throw error;}else this.#paired.set(cohort,projection);
  this.#active=null;this.#sequence++;this.#step=0;
 }
}
// Reuse the approved journal: never flush until measurement has stopped. This
// offline replay driver accepts only already recorded observations, not a session.
export async function replaySecurityObservations({mode='OFFLINE_FIXTURE',sequences,record=()=>{}}){
 requireOffline(mode);check(Array.isArray(sequences)&&sequences.length===6,'exact six sequences required');
 const adapter=new SecuritySequenceAdapter({mode});const journal=new BufferedJournal({record});journal.begin();
 try{for(const seq of sequences){await adapter.begin(seq);for(const o of seq.observations){const row=await adapter.planStep(o.id,o.raw,o.observation.pre);adapter.attempted();adapter.acknowledge(row.transaction_hash);adapter.accept(o.observation);journal.record({id:o.id,result:adapter.status.rows.at(-1).result});}adapter.finish(seq.reset);}
  check(adapter.status.complete,'incomplete batch');journal.finish();return adapter.status;
 }catch(error){const failure=adapter.fail(error);if(journal.state==='FAILED'){error.adapterEvidence=adapter.status;throw error;}journal.record({failure});try{journal.finish();}catch(flush){flush.adapterEvidence=adapter.status;throw flush;}error.adapterEvidence=adapter.status;throw error;}
}

// Explicit sequence envelope for the existing Python paired coordinator's
// canonical/hash conventions. No live hooks are added to PairedHarness.
export function coordinatorEnvelope(status){
 check(status.complete&&!status.failed&&status.rows.length===14,'incomplete sequence coordinator envelope');
 return normalize({schema:'scope3-security-sequences-offline-v1',origin:OFFLINE_ORIGIN,live_enabled:false,fixture_hash:fingerprint(securityPlan()),actual_broadcasts:0,complete_PEC:null,whole_program_NE:null,precise_mining_latency:null,
  rows:status.rows.map(r=>({cohort:r.cohort,arm:r.arm,id:r.id,expected_transaction_hash:r.transaction_hash,pre:r.raw.pre.protected,post:r.raw.post.protected,pre_hash:fingerprint(r.raw.pre.protected),post_semantics_hash:fingerprint(r.raw.post.protected),result:r.result})),resets_verified:6});
}
