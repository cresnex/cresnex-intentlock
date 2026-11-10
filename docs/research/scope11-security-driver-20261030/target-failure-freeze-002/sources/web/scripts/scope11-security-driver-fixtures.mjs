// In-memory security RPC protocol fixture. Never binds a socket, forks or starts Anvil.
import {readFileSync} from 'node:fs';
import {createPublicClient,custom,defineChain,decodeFunctionData,encodeFunctionResult,toHex,keccak256} from 'viem';
import {ROOT,securityDiagnosticPlan,initialNative} from './scope11-security-plan.mjs';
import {hashCallsV2,hashPolicyV2,intentTypesV2} from '../lib/intentV2.ts';
import {hashTypedData,encodeEventTopics,encodeAbiParameters} from 'viem';
import {OFFLINE_ORIGIN} from './scope11-security-driver.mjs';
import {expectedNonpolicyEvidence} from './scope11-security-outcomes.mjs';
import {createOwnedRPCRecorder} from './scope-phase3-owned-anvil.mjs';
import {accountABI,tokenABI,normalize,storageProjection,allowanceSlot,balanceSlot} from './scope11-security-sequence.mjs';
import {fixtureInitial,fixtureObservation,fixtureEnvironment} from './scope11-security-sequence-fixtures.mjs';
const P=await securityDiagnosticPlan();
const load=p=>JSON.parse(readFileSync(ROOT+p,'utf8'));
const rawBlock=b=>({hash:b.hash,parentHash:b.parentHash??'0x'+'0'.repeat(64),number:toHex(b.number),timestamp:toHex(b.timestamp),gasLimit:toHex(b.gasLimit??30000000n),baseFeePerGas:toHex(b.baseFeePerGas??0n),gasUsed:'0x0',transactions:b.transactions??[],difficulty:'0x0',totalDifficulty:'0x0',nonce:'0x0000000000000000',size:'0x1',extraData:'0x',miner:'0x'+'0'.repeat(40),logsBloom:'0x'+'0'.repeat(512),receiptsRoot:'0x'+'0'.repeat(64),stateRoot:'0x'+'0'.repeat(64),transactionsRoot:'0x'+'0'.repeat(64),sha3Uncles:'0x'+'0'.repeat(64),uncles:[],mixHash:'0x'+'0'.repeat(64)});
const rawReceipt=(r)=>({...normalize(r),type:'0x2',status:r.status==='success'?'0x1':'0x0',blockNumber:toHex(r.blockNumber),transactionIndex:'0x0',gasUsed:toHex(r.gasUsed),cumulativeGasUsed:toHex(r.gasUsed),effectiveGasPrice:toHex(r.effectiveGasPrice),logsBloom:'0x'+'0'.repeat(512),logs:r.logs.map((l,i)=>({...l,blockHash:r.blockHash,blockNumber:toHex(r.blockNumber),transactionHash:r.transactionHash,transactionIndex:'0x0',logIndex:toHex(i),removed:false}))});
const rawTx=t=>({...normalize(t),type:'0x2',chainId:toHex(t.chainId),nonce:toHex(t.nonce),gas:toHex(t.gas),value:'0x0',maxFeePerGas:toHex(t.maxFeePerGas),maxPriorityFeePerGas:toHex(t.maxPriorityFeePerGas),gasPrice:'0x77359400',input:t.data,blockNumber:toHex(t.blockNumber),transactionIndex:'0x0',v:'0x1'});
function getter(snapshot,to,name,args){
 const s=snapshot.protected;
 if(to===P.roles.account){
  if(['owner','pendingOwner','paused'].includes(name))return s[name];
  if(name==='phase4Validator')return s.validator;
  if(name==='quarantineThreshold')return BigInt(s.threshold);
  if(name==='agents')return [s.registered,s.quarantined,BigInt(s.strikes)];
  if(name==='usedNonces')return s.used[String(args[0])];
  if(name==='violations'){const v=s.evidence[args[0]];return v?[v.intentDigest,v.agent,v.code,v.module,v.callsHash,v.evidenceHash,BigInt(v.strikeCount),v.quarantined,BigInt(v.blockNumber),BigInt(v.timestamp)]:['0x'+'0'.repeat(64),'0x'+'0'.repeat(40),0,0,'0x'+'0'.repeat(64),'0x'+'0'.repeat(64),0n,false,0n,0n];}
  if(name==='hashCalls')return hashCallsV2(args[0]);if(name==='hashPolicy')return hashPolicyV2(args[0]);if(name==='hashIntent')return hashTypedData({domain:{name:'Cresnex IntentLock',version:'2',chainId:31337,verifyingContract:P.roles.account},types:intentTypesV2,primaryType:'IntentManifest',message:args[0]});
 }else {const t=s.tokens[to];if(name==='totalSupply')return BigInt(t.supply);if(name==='balanceOf')return BigInt(t.balances[args[0].toLowerCase()]);if(name==='allowance')return BigInt(t.allowances[args[0].toLowerCase()+'/'+args[1].toLowerCase()]);}
 throw Error('unsupported fixture getter '+name);
}
export async function securityFixtureFactory(options={}){
 const records=[],transactions=[],lifecycle=[],clockState={ns:0n};
 const clock=()=>clockState.ns,advance=ms=>{clockState.ns+=BigInt(ms)*1000000n;};
 const factory={origin:OFFLINE_ORIGIN,async start({arm,cohort,sequenceId,recording,controller,authorize}){
  const sequence=await fixtureSequence(cohort,arm,sequenceId),historical=arm==='V2'?'V2':'V1_1';
  const saved=load(`docs/research/scope11-setup-conformance-20261029/run-001/${historical}-RESULT.json`),rpc=readFileSync(ROOT+`docs/research/scope11-setup-conformance-20261029/run-001/${historical}-rpc.jsonl`,'utf8').trim().split('\n').map(x=>JSON.parse(x));
  const index=new Map(rpc.filter(x=>x.method&&!x.error).map(x=>[JSON.stringify([x.method,x.params]),x.result]));
  const codes=Object.fromEntries(Object.keys(P.runtime_hashes[arm]).map(a=>{const entry=rpc.find(x=>x.method==='eth_getCode'&&x.params[0]===a&&x.result&&keccak256(x.result)===P.runtime_hashes[arm][a]);if(!entry)throw Error('saved fixture runtime missing '+a);return [a,entry.result];}));
  const genesis=saved.genesis_reset.restored,genesisRaw=genesis.block;
  for(const s of [sequence.initial,...sequence.observations.flatMap(o=>[o.observation.pre,o.observation.post])])s.native[P.roles.recipient]=genesis.balances[P.roles.recipient];
  let submitted=0,selected=0,current=null,pendingTimestamp=null,closed=false;const receiptPolls=new Map(),snapshots=new Map();
  const child={exitCode:null};const endpoint='http://127.0.0.1:12345/';
  const state=()=>current??sequence.initial;
  const block=()=>selected?rawBlock(sequence.observations[selected-1].observation.block):submitted===7?index.get(JSON.stringify(['eth_getBlockByHash',[saved.receipts[6].receipt.blockHash,false]])):submitted?index.get(JSON.stringify(['eth_getBlockByHash',[saved.receipts[submitted-1].receipt.blockHash,false]])):genesisRaw;
  const dispatch=async(method,params)=>{
   advance(1);if(options.failRpc===method)throw Error('controlled fixture RPC failure');
   if(method==='eth_chainId')return options.wrongChain?'0x1':'0x7a69';
   if(method==='anvil_nodeInfo')return sequence.environment.nodeInfo;
   if(method==='web3_clientVersion')return 'anvil/v1.7.1';
   if(method==='evm_setNextBlockTimestamp'){pendingTimestamp=params[0];return null;}
   if(method==='evm_snapshot'){const id=toHex(snapshots.size);snapshots.set(id,{submitted,selected,current:structuredClone(current)});return id;}
   if(method==='evm_revert'){if(options.failedReset)return false;const v=snapshots.get(params[0]);if(!v)return false;({submitted,selected,current}=structuredClone(v));if(options.dirtyReset&&submitted===7)current.protected.strikes=1;return true;}
   if(method==='anvil_setBalance')return null;
   if(method==='eth_sendRawTransaction'){
    transactions.push({arm,raw:params[0]});
    if(submitted<7){const n=submitted++;if(params[0]!==saved.receipts[n].raw)throw Error('wrong setup fixture bytes');if(submitted===7)current=structuredClone(sequence.initial);return saved.receipts[n].hash;}
    const planned=sequence.observations[selected];if(!planned||params[0]!==planned.raw)throw Error('unexpected selected fixture packet');
    current=structuredClone(planned.observation.post);selected++;if(options.unexpectedNonce)current.protected.nonces[P.roles.agent]++;
    if(options.badStrike)current.protected.strikes++;
    if(options.badEvidence)current.protected.evidence={};
    if(options.badNative)current.native[P.roles.recipient]='0';
    if(options.badBalance)current.protected.tokens[P.roles.input].balances[P.roles.account]='1';
    return planned.observation.receipt.transactionHash;
   }
   if(method==='eth_getTransactionReceipt'){
    const hash=params[0],n=receiptPolls.get(hash)??0;receiptPolls.set(hash,n+1);
    if(options.missingReceipt&&selected>0)return null;
    const setup=saved.receipts.find(x=>x.hash===hash);if(setup){if(n<(options.setupNulls??0))return null;return setup.setup_observation.receipt;}
    const o=sequence.observations.find(x=>x.observation.receipt.transactionHash===hash)?.observation;
    if(o)return rawReceipt(o.receipt);return null;
   }
   if(method==='eth_getTransactionByHash'){
    const o=sequence.observations.find(x=>x.observation.receipt.transactionHash===params[0])?.observation;if(o)return rawTx(o.transaction);
   }
   if(method==='debug_traceTransaction'){
    const o=sequence.observations.find(x=>x.observation.receipt.transactionHash===params[0])?.observation;
    if(!o)throw Error('unknown fixture trace');if(options.badTrace)return {};
    return params[1].tracer?o.trace.callTree:o.trace.opcodes;
   }
   if(method==='eth_getBlockByNumber'||method==='eth_getBlockByHash'){
    const tag=params[0];if(tag==='pending'){const b=block();return {...b,number:toHex(BigInt(b.number)+1n),parentHash:b.hash,hash:null,timestamp:toHex(pendingTimestamp??Number(BigInt(b.timestamp)+1n)),transactions:[]};}
    if(tag==='latest'||tag===block()?.hash||tag===block()?.number)return block();
    if(tag==='0x0'||tag===genesisRaw.hash)return genesisRaw;
    for(const o of sequence.observations)if(tag===o.observation.block.hash||tag===toHex(o.observation.block.number))return rawBlock(o.observation.block);
   }
   const tag=params.at(-1),isSnapshot=tag&&typeof tag==='object'&&tag.blockHash;
   if(isSnapshot){const s=state();if(tag.blockHash!==s.block.hash)throw Error('stale snapshot fixture');
    if(method==='eth_getBalance')return toHex(BigInt(s.native[params[0]]));
    if(method==='eth_getTransactionCount')return toHex(s.protected.nonces[params[0]]);
    if(method==='eth_getStorageAt')return s.storage[params[0]][params[1]]??'0x'+'0'.repeat(64);
    if(method==='eth_getCode')return codes[params[0]]??'0x';
    if(method==='eth_call'){const to=params[0].to.toLowerCase(),abi=to===P.roles.account?accountABI:tokenABI,d=decodeFunctionData({abi,data:params[0].data});return encodeFunctionResult({abi,functionName:d.functionName,result:getter(s,to,d.functionName,d.args??[])});}
   }
   if(method==='eth_getTransactionCount'&&params[1]==='pending'){if(params[0]===P.roles.owner)return toHex(submitted);return toHex(options.staleNonce?9:selected);}
   if(method==='eth_getTransactionCount'&&params[1]==='latest')return submitted===0?'0x0':toHex(state().protected.nonces[params[0]]);
   if(method==='eth_getBalance'&&params[1]==='latest')return submitted===0?(genesis.balances?.[params[0]]?toHex(BigInt(genesis.balances[params[0]])):toHex([P.roles.owner,P.roles.agent,P.roles.recipient].includes(params[0])?10000000000000000000000n:0n)):toHex(BigInt(state().native[params[0]]));
   if(method==='eth_getCode'&&params[1]==='latest')return submitted===0?'0x':codes[params[0]]??'0x';
   if(method==='eth_call'&&params[1]==='latest'){const d=decodeFunctionData({abi:accountABI,data:params[0].data});return encodeFunctionResult({abi:accountABI,functionName:d.functionName,result:getter(state(),P.roles.account,d.functionName,d.args??[])});}
   const hit=index.get(JSON.stringify([method,params]));if(hit!==undefined)return hit;
   throw Error('unsupported fixture RPC '+method+' '+JSON.stringify(params).slice(0,130));
  };
  const requestRaw=createOwnedRPCRecorder({endpoint,child,append:r=>recording.record(r),timingController:controller,allowedSigners:[P.roles.owner,P.roles.agent],fetchImpl:async(_url,init)=>{const q=JSON.parse(init.body);try{return {json:async()=>({jsonrpc:'2.0',id:q.id,result:await dispatch(q.method,q.params)})};}catch(error){return {json:async()=>({error:{message:error.message}})};}}});
  const request=async(method,params=[],o={})=>{if(method==='eth_sendRawTransaction')await authorize(params[0]);return requestRaw(method,params,o);};
  const client=createPublicClient({chain:defineChain({id:31337,name:'Offline RPC fixture',nativeCurrency:{name:'Test',symbol:'T',decimals:18},rpcUrls:{default:{http:[endpoint]}}}),cacheTime:0,transport:custom({request:({method,params})=>request(method,params??[])},{retryCount:0})});
  const session={endpoint,client,request,nodeInfo:sequence.environment.nodeInfo,instanceId:'OFFLINE/'+sequenceId,pid:12345,closedVerified:false,async close(){closed=true;child.exitCode=0;this.closedVerified=true;lifecycle.push({arm,cohort,sequenceId,closed});}};
  lifecycle.push({arm,cohort,sequenceId,started:true});return session;
 }};
 return {factory,origin:OFFLINE_ORIGIN,records,transactions,lifecycle,clock,sleep:async ms=>advance(ms),record:r=>records.push(r),log:()=>{}};
}

const hexWord=n=>BigInt(n).toString(16).padStart(64,'0');
export function securityOpcodeFixture(row,output){
 const logs=[],r=P.roles,e=row.expected;
 const add=(d,op,stack=[])=>logs.push({pc:logs.length,depth:d,op,stack});
 const call=(d,to)=>add(d,'CALL',Array(5).fill('0').concat([to.slice(2),'ffff']));
 const write=(d,slot,value)=>add(d,'SSTORE',[hexWord(value),slot.replace(/^0x/,'')]);
 if(e.receipt_status===0)return {failed:true,returnValue:output,structLogs:[{pc:0,depth:1,op:'REVERT',stack:[]}]};
 call(1,r.account);add(2,'PUSH0');call(2,r.input);
 const approval=decodeFunctionData({abi:tokenABI,data:row.calls[0].data}).args[1];
 write(3,allowanceSlot(r.account,r.router),approval);add(3,'RETURN');call(2,r.router);call(3,r.input);
 write(4,allowanceSlot(r.account,r.router),0);write(4,balanceSlot(r.account),1000000000000n-BigInt(e.provisional_effects_to_establish.input_debit));write(4,balanceSlot(r.router),e.provisional_effects_to_establish.input_debit);add(4,'RETURN');
 if(e.classification==='ORDINARY_TARGET_FAILURE')add(3,'REVERT');
 else{const effects=e.provisional_effects_to_establish;call(3,r.output);write(4,'2',BigInt(effects.output_to_intended)+BigInt(effects.output_to_router));if(BigInt(effects.output_to_intended)>0n)write(4,balanceSlot(r.recipient),effects.output_to_intended);if(BigInt(effects.output_to_router)>0n)write(4,balanceSlot(r.router),effects.output_to_router);add(4,'RETURN');add(3,'RETURN');}
 add(2,'REVERT');add(1,'RETURN');return {failed:false,returnValue:output,structLogs:logs};
}
export async function fixtureSequence(cohort,arm,instance){
 const c=P.cohorts.find(c=>c.id===cohort);if(!c)throw Error('unsupported fixture cohort');
 const initial=fixtureInitial(arm,0,P),saved=load(`docs/research/scope11-setup-conformance-20261029/run-001/${arm==='V2'?'V2':'V1_1'}-RESULT.json`);
 initial.native=initialNative();initial.nonpolicy_evidence=expectedNonpolicyEvidence(P);initial.block.hash=saved.receipts[6].receipt.blockHash;let pre=initial;const observations=[];
 for(const row of c.steps){
  const o=await fixtureObservation(row,pre,arm,'OFFLINE/'+instance,P);o.origin=OFFLINE_ORIGIN;
  if(row.expected.classification==='ORDINARY_TARGET_FAILURE'){
   const e=row.expected,r=P.roles,inner=o.trace.callTree.calls[0];inner.error='execution reverted';inner.output=e.isolated_revert_data;inner.calls[1].error='execution reverted';inner.calls[1].output=e.target_revert_data;
   o.trace.callTree.output=encodeFunctionResult({abi:accountABI,functionName:'executeIntent',result:[false,e.execution_failure_hash]});
   o.receipt.logs=[{address:r.account,topics:encodeEventTopics({abi:accountABI,eventName:'ExecutionFailed',args:{intentDigest:row.intent_digest,agent:r.agent,callsHash:row.manifest.callsHash}}),data:encodeAbiParameters([{type:'bytes32'}],[e.execution_failure_hash])}];
  }
  o.trace.opcodes=securityOpcodeFixture(row,o.trace.callTree.output);o.post.storage=storageProjection(o.post.protected,P);o.post.nonpolicy_evidence=expectedNonpolicyEvidence(P);
  observations.push({id:row.id,raw:row.signed_transaction,observation:o});pre=o.post;
 }
 return {cohort,arm,initial,observations,environment:fixtureEnvironment(arm,initial.block.hash,'OFFLINE/'+instance,P)};
}
