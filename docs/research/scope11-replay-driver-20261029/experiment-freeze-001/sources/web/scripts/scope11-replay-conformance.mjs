// Replay-only local conformance driver. Imported modules never launch a process.
// CLI execution requires a separately supplied, exact-freeze human approval.
import {readFileSync,writeFileSync,mkdirSync,appendFileSync,existsSync,lstatSync} from 'node:fs';
import {execFileSync} from 'node:child_process';
import {resolve,dirname} from 'node:path';
import {fileURLToPath} from 'node:url';
import {isDeepStrictEqual as eq} from 'node:util';
import {keccak256,recoverTransactionAddress,formatTransactionReceipt,formatBlock,toHex} from 'viem';
import {ROOT,check,verifyFreeze,validateApproval,selectedActions} from './scope11-replay-freeze.mjs';
import {securityPlan,verifyPacket,verifySnapshot,verifyEnvironment,initialProjection,nextProjection,diagnoseExecution,classifyExecution,verifySecurityEvents,normalize,accountABI,tokenABI} from './scope11-security-sequence.mjs';
import {readSecuritySnapshot} from './scope11-security-readbacks.mjs';
import {SELECTED_FEES,validateSignedFees,validateFeeObservation,prepareFrozenEIP1559} from './scope-phase3-fixed-fees.mjs';
import {LATENCY_PROFILE,Timeline,BufferedJournal,observeReceipt,summarizeTimeline,validateTiming,persistFailureAfterStop,abortableSleep} from './scope-phase3-latency.mjs';
import {SetupSubmissionLedger,submitAndConfirmSetup,verifySetupReceipt} from './scope11-setup-receipts.mjs';
import {startScope11Anvil} from './scope11-owned-anvil.mjs';
import {roles} from './paper-fixture-preflight.mjs';
export const OFFLINE_ORIGIN='SYNTHETIC_REPLAY_DRIVER_NOT_MEASURED';
export const LIVE_ORIGIN='OWNED_LOOPBACK_REPLAY_CONFORMANCE_DIAGNOSTIC';
const P=securityPlan();
const ownedLiveFactories=new WeakSet();
const dispositions=(f,rows,partial=null)=>f.actions.map(a=>({id:a.id,status:rows.some(r=>r.id===a.id)?'OBSERVED_VALIDATED':partial?.id===a.id?'FAILED_INCOMPLETE':'NOT_EXECUTED',transaction_hash:a.row.transaction_hash}));
const json=x=>JSON.stringify(normalize(x),null,2)+'\n';
const frozenProposal=f=>({...f.roles,chain:f.chain,arms:Object.fromEntries(f.arm_order.map(arm=>[arm,{setup:P.setup[arm],expected_runtime_hashes:f.runtime_hashes[arm]}]))});
const limited=async(fn,ms,label)=>{const c=new AbortController();let timer;try{return await Promise.race([fn(c.signal),new Promise((_,reject)=>{timer=setTimeout(()=>{const e=Error(label);c.abort(e);reject(e);},ms);})]);}finally{clearTimeout(timer);}};
export class ReplaySubmissionGate {
 #f;#arm=0;#next=0;#active=false;#authorizing=false;#failed=false;#seen=new Set();
 constructor(f,g){validateApproval(f,g);check(eq(f.actions,selectedActions())&&f.max_setup===14&&f.max_selected===4,'unsupported driver scope');this.#f=f;}
 get counts(){return {arm:this.#arm,next:this.#next,failed:this.#failed};}
 begin(arm){check(!this.#active&&!this.#failed&&this.#f.arm_order[this.#arm]===arm,'unsupported/out-of-order arm');this.#active=true;this.#next=0;}
 async authorize(raw){if(this.#authorizing){this.#failed=true;throw Error('concurrent submission forbidden');}this.#authorizing=true;try{
  check(this.#active&&!this.#failed&&this.#next<9,'extra/failed/unapproved submission');const arm=this.#f.arm_order[this.#arm];
  const expected=this.#next<7?this.#f.setup[arm][this.#next].raw:this.#f.actions.filter(x=>x.arm===arm)[this.#next-7].row.signed_transaction;
  check(raw===expected,'unapproved/out-of-order signed transaction');const key=arm+':'+keccak256(raw);check(!this.#seen.has(key),'duplicate submission forbidden');
  const signer=(await recoverTransactionAddress({serializedTransaction:raw})).toLowerCase();check(!this.#failed&&signer===(this.#next<7?P.roles.owner:P.roles.agent),'wrong actor or concurrent failed authorization');
  this.#seen.add(key);this.#next++;return true;
 }catch(error){this.#failed=true;throw error;}finally{this.#authorizing=false;}}
 finish(){check(!this.#failed&&this.#active&&this.#next===9,'incomplete replay arm');this.#active=false;this.#arm++;}
 fail(){this.#failed=true;}
}
// Narrow successor facade. Reuse pure accepted guards without relabelling live
// evidence as offline input or changing the accepted full-cohort adapter.
export function validateReplayObservation(o,row,pre,arm,{origin}){
 check([OFFLINE_ORIGIN,LIVE_ORIGIN].includes(origin)&&o.origin===origin,'replay provenance mismatch');
 check(selectedActions().some(x=>x.arm===arm&&eq(x.row,row)),'unsupported diagnostic action');
 check(eq(o.pre,pre),'stale replay pre-state');verifySnapshot(o.pre,pre.protected);verifyEnvironment(o.environment,arm);
 check(eq(o.pre.runtime_hashes,P.runtime_hashes[arm])&&eq(o.post.runtime_hashes,P.runtime_hashes[arm])&&o.environment.block_hash===o.post.block.hash&&o.environment.instance_id===o.instance_id,'runtime/instance mismatch');
 check(o.receipt?.status===(row.expected.receipt_status===1?'success':'reverted')&&o.receipt.from===P.roles.agent&&o.receipt.to===P.roles.account&&o.receipt.contractAddress===null&&o.receipt.transactionIndex===0,'receipt disposition/actor mismatch');
 check(o.block.hash===o.post.block.hash&&o.block.parentHash===pre.block.hash&&o.block.number===BigInt(row.expected_block_number)&&o.block.timestamp===BigInt(row.expected_timestamp)&&o.block.gasLimit===30000000n&&o.canonical_block_hash===o.block.hash&&eq(o.block.transactions,[row.transaction_hash]),'block/receipt/reset ordering mismatch');
 check(pre.block.number===String(row.expected_block_number-1)&&o.post.block.number===String(row.expected_block_number)&&o.post.block.timestamp===String(row.expected_timestamp),'snapshot block progression mismatch');
 const signed=validateSignedFees(row.signed_transaction,SELECTED_FEES,{nonce:row.outer_nonce,to:P.roles.account,data:row.transaction_fields.data});
 validateFeeObservation({config:SELECTED_FEES,signed,transaction:o.transaction,receipt:o.receipt,block:o.block,expected:{nonce:row.outer_nonce,to:P.roles.account,data:row.transaction_fields.data,from:P.roles.agent,baseFeePerGas:'0'}});
 check(o.receipt.gasUsed>0n&&o.receipt.gasUsed<8000000n,'missing/invalid receipt gas');
 check(o.trace.transactionHash===row.transaction_hash&&o.trace.blockHash===o.block.hash&&o.trace.opcodes.returnValue===o.trace.callTree.output&&o.trace.opcodes.failed===(row.expected.receipt_status===0),'incomplete/contradictory trace identity');
 check(diagnoseExecution(o.trace.callTree,row).kind===row.expected.classification,'unexpected security outcome');
 classifyExecution(o.trace.callTree,row);verifySecurityEvents(o.receipt,row);
 verifySnapshot(o.post,nextProjection(pre.protected,row));
 for(const a of Object.values(P.roles))check(BigInt(o.post.native[a])===BigInt(pre.native[a])-(a===P.roles.agent?o.receipt.gasUsed*o.receipt.effectiveGasPrice:0n),'unauthorized native effect/fee mismatch');
 validateTiming(o.timing,row.transaction_hash,LATENCY_PROFILE);check(BigInt(o.trace.collected_after_ns)>=BigInt(o.timing.timeline.phases.post_state_validation_end),'trace captured in timed interval');
 return {classification:row.expected.classification,protected_state:'PASS',intent_nonce_used:true,strikes:0,quarantined:false,evidence_records:0,origin,complete_PEC:null,whole_program_NE:null,precise_mining_latency:null};
}
function environmentFor(session,snapshot,f){return {endpoint:session.endpoint,owned_process:true,instance_id:session.instanceId,chainId:31337,nodeInfo:session.nodeInfo,runtime_hashes:snapshot.runtime_hashes,code_hashes_checked_at:snapshot.block.hash,block_hash:snapshot.block.hash,observer:f.observer,setup_observer:f.setup_observer,fees:f.fees};}
// Bound new readback phases as a whole as well as each underlying request.
function boundedSession(session,overallSignal){
 const request=(m,p=[],o={})=>limited(signal=>session.request(m,p,{...o,signal:AbortSignal.any([overallSignal,signal,...(o.signal?[o.signal]:[])])}),1000,'readback RPC timeout: '+m);
 const client={getBlock:async args=>formatBlock(await request(args.blockHash?'eth_getBlockByHash':'eth_getBlockByNumber',[args.blockHash??(args.blockNumber!==undefined?toHex(args.blockNumber):args.blockTag??'latest'),false]))};
 return {request,client};
}
async function snapshot(session){
 return limited(async signal=>{const s=boundedSession(session,signal),b=await s.client.getBlock({blockTag:'latest'});return readSecuritySnapshot(s,{blockHash:b.hash});},10000,'protected readback deadline');
}
async function verifyChainBindings(session,row){
 const read=(fn,args)=>session.client.readContract({address:P.roles.account,abi:accountABI,functionName:fn,args});
 check(await session.client.getChainId()===31337,'incorrect chain ID');
 check(await read('hashCalls',[row.calls])===row.manifest.callsHash&&await read('hashPolicy',[row.policy])===row.manifest.policyHash&&await read('hashIntent',[row.manifest])===row.intent_digest,'on-chain ordered/EIP712 commitment mismatch');
 check(await session.client.getTransactionCount({address:P.roles.agent,blockTag:'pending'})===row.outer_nonce,'stale/incorrect pending nonce');
}
async function setup(session,arm,f,record,clock,sleep){
 const c=session.client,owner=P.roles.owner,ledger=new SetupSubmissionLedger(),receipts=[],proposal=frozenProposal(f);
 const genesis=await c.getBlock({blockNumber:0n});check(await c.getChainId()===31337&&genesis.number===0n&&genesis.timestamp===1700000000n&&genesis.baseFeePerGas===0n&&genesis.gasLimit===30000000n,'genesis/chain mismatch');
 for(let i=0;i<7;i++){
  check(await c.getTransactionCount({address:owner,blockTag:'pending'})===i,'stale setup nonce');
  await session.request('evm_setNextBlockTimestamp',[1700000001+i]);const packet=f.setup[arm][i],step=P.setup[arm][i];
  validateSignedFees(packet.raw,SELECTED_FEES,{nonce:i,to:step.to,data:step.data});check(keccak256(packet.raw)===packet.transaction_hash,'setup frozen hash mismatch');
  const confirmation=await submitAndConfirmSetup({raw:packet.raw,slot:`replay/${arm}/setup/${i}`,ledger,clock,sleep,
   submit:(raw,signal)=>session.request('eth_sendRawTransaction',[raw],{signal}),query:(hash,signal)=>session.request('eth_getTransactionReceipt',[hash],{signal}),
   verify:(receipt,control)=>verifySetupReceipt({rawReceipt:receipt,raw:packet.raw,p:proposal,arm,index:i,request:session.request,accountABI,tokenABI,control}),record:e=>record({kind:'SETUP_DIAGNOSTIC_ONLY',arm,index:i,...e})});
  receipts.push(confirmation.evidence);
 }
 for(const address of [owner,P.roles.agent])await session.request('anvil_setBalance',[address,toHex(10000000000000000000000n)]);
 return receipts;
}
async function genesisProjection(session){
 const block=await session.client.getBlock({blockNumber:0n}),nonces={},pending_nonces={},native={},code={};
 for(const a of Object.values(P.roles)){nonces[a]=await session.client.getTransactionCount({address:a});native[a]=String(await session.client.getBalance({address:a}));code[a]=await session.client.getCode({address:a})??'0x';}
 for(const a of [P.roles.owner,P.roles.agent])pending_nonces[a]=await session.client.getTransactionCount({address:a,blockTag:'pending'});
 return {block:normalize(block),nonces,pending_nonces,native,code};
}
// Same body runs against an in-memory protocol fixture or the private owned
// launcher. The test factory never starts a process and cannot be the live factory.
export async function runReplayDriver({freeze:f,grant,factory,origin,record=()=>{},log=()=>{},clock=()=>process.hrtime.bigint(),sleep=abortableSleep}){
 validateApproval(f,grant);check(origin===OFFLINE_ORIGIN||origin===LIVE_ORIGIN,'unsupported execution origin');
 check(factory.origin===origin&&(origin!==LIVE_ORIGIN||ownedLiveFactories.has(factory)),'factory provenance/capability mismatch');verifyFreeze(f);
 const gate=new ReplaySubmissionGate(f,grant),rows=[],arms=[],controller={current:null};let failed=false;
 const sink=row=>{check(controller.current===null,'journal write inside measured interval');record(normalize(row));};
 const logSink=(path,bytes)=>{check(controller.current===null,'child log write inside measured interval');log(path,bytes);};
 const outer=new BufferedJournal({record:sink,log:logSink});let activeJournal=outer;
 const proxy={record:r=>activeJournal.record(r),log:(p,b)=>activeJournal.log(p,b)};
 for(const arm of f.arm_order){
  let session,genesis,before,fixtureId,genesisId,timeline,recording,partial=null,closed=false;
  try{
   gate.begin(arm);sink({kind:'ARM_ENROLLED',arm,freeze_id:f.freeze_id,diagnostic:true});
   session=await factory.start({arm,recording:proxy,controller,authorize:raw=>gate.authorize(raw)});
   check(typeof session.instanceId==='string'&&session.endpoint.startsWith('http://127.0.0.1:')&&session.pid>0,'unowned/missing process identity');
   check(await session.client.getChainId()===31337,'incorrect initial chain ID');check(eq(await session.request('anvil_nodeInfo'),session.nodeInfo),'changed node environment');
   genesis=await genesisProjection(session);genesisId=await session.request('evm_snapshot');
   const setups=await setup(session,arm,f,sink,clock,sleep);before=await snapshot(session);verifySnapshot(before,initialProjection());
   check(eq(before.runtime_hashes,f.runtime_hashes[arm])&&before.block.number==='7'&&before.block.timestamp==='1700000007'&&setups[6].receipt.blockHash===before.block.hash,'initial deployment/state binding mismatch');
   for(const a of Object.values(P.roles))check(before.native[a]===f.initial_native_balances[a],'initial test funding mismatch');
   verifyEnvironment(environmentFor(session,before,f),arm);fixtureId=await session.request('evm_snapshot');
   const previous=arms[0]?.initial;check(!previous||eq(previous.protected,before.protected),'paired initial state mismatch');
   let pre=before;const observations=[];
   for(const action of f.actions.filter(x=>x.arm===arm)){
    const row=action.row;partial={id:action.id,expected_transaction_hash:row.transaction_hash,signed_transaction:row.signed_transaction,state:'ENROLLED_UNSENT',pre};
    sink({kind:'SELECTED_ENROLLED',...partial});await verifyPacket(row);await verifyChainBindings(session,row);
    const fresh=await snapshot(session);check(eq(fresh,pre),'stale/changed pre-submission protected state');
    recording=new BufferedJournal({record:sink,log:logSink});activeJournal=recording;recording.begin();timeline=new Timeline(clock);controller.current=timeline;
    timeline.mark('preparation_start');
    const prepared=await prepareFrozenEIP1559({account:roles().agent,publicClient:session.client,transaction:{to:P.roles.account,calldata:row.transaction_fields.data},config:SELECTED_FEES,expectedBaseFee:'0',mark:n=>timeline.mark(n)});
    check(prepared.serialized===row.signed_transaction&&prepared.outerNonce===row.outer_nonce,'prepared transaction differs from exact frozen packet');
    await session.request('evm_setNextBlockTimestamp',[row.expected_timestamp]);const pending=await session.client.getBlock({blockTag:'pending'});
    check(pending.number===BigInt(row.expected_block_number)&&pending.timestamp===BigInt(row.expected_timestamp)&&pending.parentHash===pre.block.hash&&pending.baseFeePerGas===0n,'pending block mismatch');
    timeline.mark('preparation_end');timeline.mark('broadcast_start');timeline.beginSubmission(row.transaction_hash);partial.state='BROADCAST_ATTEMPTED_OUTCOME_UNKNOWN';
    const hash=await session.request('eth_sendRawTransaction',[prepared.serialized]);timeline.acknowledge(hash);timeline.mark('broadcast_response');partial.transaction_hash=hash;partial.state='SUBMITTED_BUT_INCOMPLETELY_OBSERVED';check(hash===row.transaction_hash,'selected acknowledgement mismatch');
    const rawReceipt=await observeReceipt({hash,timeline,sleep,query:signal=>session.request('eth_getTransactionReceipt',[hash],{signal})});partial.raw_receipt=normalize(rawReceipt);
    const receipt=formatTransactionReceipt(rawReceipt);timeline.mark('fee_validation_start');const transaction=await session.client.getTransaction({hash}),block=await session.client.getBlock({blockHash:receipt.blockHash});
    const fees=validateFeeObservation({config:SELECTED_FEES,signed:prepared.fee_preflight.signed,transaction,receipt,block,expected:{nonce:row.outer_nonce,to:P.roles.account,data:row.transaction_fields.data,from:P.roles.agent,baseFeePerGas:'0'}});timeline.mark('fee_validation_end');timeline.mark('post_state_validation_start');
    const post=await snapshot(session);partial.post=post;verifySnapshot(post,nextProjection(pre.protected,row));
    check(eq(post.runtime_hashes,f.runtime_hashes[arm]),'post-state runtime hash mismatch');for(const a of Object.values(P.roles))check(BigInt(post.native[a])===BigInt(pre.native[a])-(a===P.roles.agent?receipt.gasUsed*receipt.effectiveGasPrice:0n),'native fee/protected effect mismatch');timeline.mark('post_state_validation_end');
    const data=timeline.data(),summary=summarizeTimeline(data);controller.current=null;const persistence=recording.finish();activeJournal=outer;
    const timing={transaction_hash:hash,trace:null,boundary:'candidate_broadcast_to_receipt',polling_ms:25,elapsed_ns:summary.broadcast_to_receipt_ns,elapsed_ms:Number(BigInt(summary.broadcast_to_receipt_ns))/1e6,timeline:data,summary,persistence};validateTiming(timing,hash,LATENCY_PROFILE);
    // No additional transaction. Read-only traces are outside every timed interval.
    const traceAt=String(clock()),callTree=await limited(signal=>session.request('debug_traceTransaction',[hash,{tracer:'callTracer',timeout:'5s'}],{signal}),5000,'call trace timeout');
    const opcodes=await limited(signal=>session.request('debug_traceTransaction',[hash,{disableStorage:true,disableMemory:true,disableStack:true,timeout:'5s'}],{signal}),5000,'replay return trace timeout');
    check(Buffer.byteLength(json({callTree,opcodes}))<=16000000,'replay trace size limit');
    const observation={origin,instance_id:session.instanceId,pre,post,receipt,raw_receipt:rawReceipt,transaction,block,canonical_block_hash:(await session.client.getBlock({blockNumber:block.number})).hash,environment:environmentFor(session,post,f),timing,fees,trace:{transactionHash:hash,blockHash:block.hash,callTree,opcodes,collected_after_ns:traceAt}};
    const result=validateReplayObservation(observation,row,pre,arm,{origin});const out={id:action.id,arm,freeze_id:f.freeze_id,diagnostic_only:true,raw_signed_transaction:prepared.serialized,observation,result};observations.push(out);rows.push(out);sink({kind:'SELECTED_DIAGNOSTIC_COMPLETE',...out});pre=post;partial=null;timeline=null;recording=null;
   }
   check(await session.request('evm_revert',[fixtureId])===true,'fixture reset acknowledgement failed');const restored=await snapshot(session);check(eq(restored,before),'fixture reset state mismatch');
   check(await session.request('evm_revert',[genesisId])===true,'genesis reset acknowledgement failed');const clean=await genesisProjection(session);check(eq(clean,genesis),'genesis reset mismatch');
   await session.close();closed=true;check(session.closedVerified===true,'shutdown not verified');gate.finish();
   if(arms.length)check(eq(arms[0].observations.map(x=>({id:x.id.split('/').slice(1).join('/'),post:x.observation.post.protected,result:{...x.result,origin:null}})),observations.map(x=>({id:x.id.split('/').slice(1).join('/'),post:x.observation.post.protected,result:{...x.result,origin:null}}))),'paired replay semantic outcomes differ');
   const outcome={arm,initial:before,setups,observations,reset:{fixture:true,genesis:true,shutdown:true}};arms.push(outcome);sink({kind:'ARM_COMPLETE',...outcome});
  }catch(error){
   failed=true;gate.fail();
   if(controller.current&&recording){try{persistFailureAfterStop({timeline,recording,error,trialId:partial?.id,stop:()=>{controller.current=null;}});}catch(persistence){error.persistence_failure=persistence.message;error.pendingEntries=persistence.pendingEntries;}activeJournal=outer;}
   activeJournal=outer;
   const failure={kind:'REPLAY_DIAGNOSTIC_FAILURE',arm,error:error.message,partial,setup_evidence:error.setupEvidence??null,timing_failure:error.failureEvidence??null,pending_entries:error.pendingEntries??null};
   // Cleanup never resubmits or proceeds to a later arm. Preserve failed reset evidence.
   if(session&&!closed){try{if(genesisId!==undefined){failure.cleanup_reset_ack=await session.request('evm_revert',[genesisId]);failure.cleanup_projection=await genesisProjection(session);failure.cleanup_verified=eq(failure.cleanup_projection,genesis);}}catch(cleanup){failure.cleanup_error=cleanup.message;}try{await session.close();closed=true;failure.shutdown_verified=session.closedVerified===true;}catch(close){failure.shutdown_error=close.message;}}
   try{sink(failure);}catch(persist){error.final_persistence_error=persist.message;}error.replayEvidence=normalize({status:'FAILED_NOT_RETRIED',origin,freeze_id:f.freeze_id,dispositions:dispositions(f,rows,partial),rows,arms,failure});throw error;
  }
 }
 check(!failed&&rows.length===4&&arms.length===2,'incomplete replay diagnostics');return {status:'PASS',origin,freeze_id:f.freeze_id,diagnostic_only:true,research_measurements:0,dispositions:dispositions(f,rows),rows,arms,complete_PEC:null,whole_program_NE:null,precise_mining_latency:null};
}
// This is the only actual launcher. No tests call it. Approval is checked before
// creating an output directory, process, listener or transaction transport.
export function validateShutdown({pidAbsent,listeners,endpoint}){
 const port=new URL(endpoint).port;check(pidAbsent===true&&Array.isArray(listeners)&&!listeners.some(l=>l.includes(`:${port} `)),'owned process/listener shutdown unverified');return true;
}
export function replayOutputPath(output){const root=resolve(ROOT,'docs/research/scope11-replay-conformance-runs'),dir=resolve(output);check(dirname(dir)===root&&dir!==root,'diagnostic output outside dedicated fresh-run root');return {root,dir};}
export async function executeReplay({manifestPath,approvalPath,output}){
 const f=JSON.parse(readFileSync(manifestPath,'utf8')),grant=JSON.parse(readFileSync(approvalPath,'utf8'));verifyFreeze(f);validateApproval(f,grant);
 const {root,dir}=replayOutputPath(output);check(!existsSync(dir),'output exists; never overwrite or retry');if(existsSync(root))check(lstatSync(root).isDirectory()&&!lstatSync(root).isSymbolicLink(),'unsafe diagnostic output root');mkdirSync(root,{recursive:true});mkdirSync(dir);const append=row=>appendFileSync(resolve(dir,'raw-journal.jsonl'),JSON.stringify(normalize(row))+'\n');
 const factory={origin:LIVE_ORIGIN,async start(options){const s=await startScope11Anvil({...options,logPath:resolve(dir,`${options.arm.replace('.','_')}-anvil.log`)});s.instanceId=`${f.freeze_id}/${options.arm}/${s.pid}`;s.closedVerified=false;const close=s.close;s.close=async()=>{await close();let pidAbsent=false;try{process.kill(s.pid,0);}catch(error){check(error.code==='ESRCH','cannot verify owned PID exit');pidAbsent=true;}const listeners=execFileSync('ss',['-ltnp'],{encoding:'utf8'}).split('\n');validateShutdown({pidAbsent,listeners,endpoint:s.endpoint});s.closedVerified=true;append({kind:'OWNED_SHUTDOWN_VERIFIED',pid:s.pid,endpoint:s.endpoint,pid_absent:true,listener_absent:true});};return s;}};
 ownedLiveFactories.add(factory);
 try{const result=await runReplayDriver({freeze:f,grant,factory,origin:LIVE_ORIGIN,record:append,log:(p,b)=>appendFileSync(p,b)});writeFileSync(resolve(dir,'RESULTS.json'),json(result),{flag:'wx'});return result;}
 catch(error){writeFileSync(resolve(dir,'FAILED.json'),json(error.replayEvidence??{status:'FAILED',error:error.message}),{flag:'wx'});throw error;}
}
if(process.argv[1]===fileURLToPath(import.meta.url)){
 check(process.argv.length===6&&process.argv[2]==='execute','usage: execute MANIFEST APPROVAL FRESH_OUTPUT; separate execution approval required');
 console.log(json(await executeReplay({manifestPath:process.argv[3],approvalPath:process.argv[4],output:process.argv[5]})));
}
