// Approved blocks 1/11 validation only; 12 selected actions maximum; no main-study credit.
// Narrow, approval-scoped six-action runner; unrelated Phase 3 collectors remain disabled.
import {readFileSync,writeFileSync,mkdirSync,appendFileSync,chmodSync} from 'node:fs';
import {resolve,dirname} from 'node:path';
import {fileURLToPath} from 'node:url';
import {createHash} from 'node:crypto';
import {execFileSync} from 'node:child_process';
import {isDeepStrictEqual as eq} from 'node:util';
import {keccak256,encodeFunctionData,recoverAddress,formatTransactionReceipt,toHex,encodeAbiParameters,padHex,stringToHex} from 'viem';
import {roles} from './paper-fixture-preflight.mjs';
import {SELECTED_FEES,validateSignedFees,prepareFrozenEIP1559,validateFeeObservation} from './scope-phase3-fixed-fees.mjs';
import {LATENCY_PROFILE,Timeline,BufferedJournal,observeReceipt,summarizeTimeline,validateTiming,persistFailureAfterStop} from './scope-phase3-latency.mjs';
import {expectedRuntime} from './scope-phase3-v2-adapter.mjs';
import {submitAndConfirmSetup,verifySetupReceipt,SetupSubmissionLedger,SETUP_PROFILE} from './scope11-setup-receipts.mjs';
import {verifyAccepted} from './scope11-setup-conformance.mjs';
import {startScope11Anvil} from './scope11-owned-anvil.mjs';
export const ROOT=resolve(dirname(fileURLToPath(import.meta.url)),'../..');
export const CANDIDATE='9cf8cdbfe0389bcd26dd596f4acd1393c444a81f0eb30a93afe3503a8b5b1bc8';
export const BASE='docs/research/scope-v1_1-evaluation-freeze-20261029';
export const DEST='docs/research/scope11-anvil-evaluation-20261029';
export const EXPERIMENT='docs/research/scope11-small-validation-20261029';
export const REVIEW='docs/research/scope11-evaluation-review-20261029';
export function reviewedPlan(){return load(`${REVIEW}/validation-batch-plan.json`);}
export const ORDER=['scope11/swap-k2-early/V2','scope11/swap-k2-early/V1.1','scope11/swap-k8-late/V1.1','scope11/swap-k8-late/V2','scope11/reject-missing-input-k8/V2','scope11/reject-missing-input-k8/V1.1'];
export const check=(b,m)=>{if(!b)throw Error(m);};
export const json=x=>JSON.stringify(x,(_,v)=>typeof v==='bigint'?String(v):v,2)+'\n';
const canonical=x=>JSON.stringify(x,(_,v)=>typeof v==='bigint'?String(v):v); // file integrity uses exact bytes; manifest ID uses deterministic insertion order.
export const sha=x=>createHash('sha256').update(x).digest('hex');
const load=p=>JSON.parse(readFileSync(resolve(ROOT,p),'utf8'));
const write=(p,x)=>writeFileSync(resolve(ROOT,p),json(x),{flag:'wx'});
const lower=x=>x.toLowerCase();
export function proposal(){return load(`${BASE}/freeze-001/proposal/measurement-proposal-v1.json`);}
export function selection(p,order=ORDER){check(eq(order,ORDER),'unapproved action order');check(eq(p.pairs.flatMap(x=>x.selected_action_ids),ORDER),'proposal selection mismatch');check(p.proposal_hash==='ec46e7c9ec7b4c200c24004e1098075a4cc432a2c8544398516a3032104a16fa','proposal hash mismatch');check(p.selected_transaction_budget===6&&p.retries===0&&p.chain.host==='127.0.0.1'&&p.chain.fork===null&&p.chain.chainId===31337,'network/budget mismatch');return order;}
function candidate(){const report=JSON.parse(execFileSync('python3',[`${BASE}/verify-freeze.py`],{cwd:ROOT,encoding:'utf8'}));check(report.freeze_id===CANDIDATE&&report.status==='PASS','candidate invalid');return report;}
export function approval(f,grant){check(grant?.mode==='SCOPE11_EXPLORATORY_RESEARCH_SIX_ONLY'&&grant.freeze_id===f.freeze_id&&grant.candidate===CANDIDATE&&eq(grant.order,ORDER)&&grant.max_selected===6&&grant.no_retry===true,'missing/mismatched explicit approval');check(f.mode==='SCOPE11_EXPLORATORY_RESEARCH_SIX_ONLY'&&eq(f.order,ORDER)&&f.candidate===CANDIDATE,'wrong frozen scope');}
export async function packetGate(raw,step,p,arm,pair){
 const expected=step<7?p.arms[arm].setup[step]:null;check(Number.isInteger(step)&&step>=0&&step<=7,'selected/setup budget exhausted');
 const target=expected?.to??(expected?undefined:p.account),data=expected?.data??pair.transaction.data,nonce=expected?expected.owner_nonce:0;
 const signed=validateSignedFees(raw,SELECTED_FEES,{nonce,to:target,data});
 const {recoverTransactionAddress}=await import('viem');
 check(lower(await recoverTransactionAddress({serializedTransaction:raw}))===(expected?p.owner:p.agent),'transaction signer mismatch');
 return signed;
}
export function verifyRuntime(actual,expected){check(eq(actual,expected),'runtime bytecode/hash mismatch');}
export function verifyReset(before,after,ok){check(ok===true&&eq(before,after),'reset state mismatch');}
export function verifyOutcome(s,p,pair,receipt,before){
 const e=pair.expected,legit=e.receipt_status===1;check(receipt.status===(legit?'success':'reverted'),'unexpected receipt status');
 const want=structuredClone(before);want.nonces[p.agent]=1;want.used[String(pair.manifest.nonce)]=legit;
 want.tokens[p.input].balances[p.account]=e.input_account_balance;want.tokens[p.input].balances[p.router]=e.router_input;
 want.tokens[p.output].supply=e.recipient_output;want.tokens[p.output].balances[p.recipient]=e.recipient_output;
 // Receipt block/native payer fee and declared intent nonce are the only excluded projection fields.
 want.block=s.block;want.native[p.agent]=String(BigInt(before.native[p.agent])-receipt.gasUsed*receipt.effectiveGasPrice);
 for(const [key,value]of Object.entries(want.storage)){check(s.storage[key]===value,'unexpected account storage change: '+key);}
 want.nonce_storage[String(pair.manifest.nonce)]=legit?'0x'+('1'.padStart(64,'0')):'0x'+('0'.repeat(64));
 check(eq(s,want),'protected economic/configuration/nonce state mismatch');
 check(s.agent[0]===true&&s.agent[1]===false&&s.agent[2]==='0','agent containment state changed');
 check(receipt.logs.filter(l=>lower(l.address)===p.account).length===(legit?1:0),'unexpected account evidence/event count');
 return {classification:e.classification,economic_equivalence:true,rollback:legit?'N/A:no violation':'N/A:structural rejection before isolated calls',evidence_records_added:0};
}
export function offlineBindings(p,context=load(`${BASE}/freeze-001/review/runtime-review-output-002.json`)){
 const names={};const visit=x=>{if(!x||typeof x!=='object')return;if(x.nodeType==='VariableDeclaration'&&x.mutability==='immutable')names[x.id]=x.name;for(const v of Object.values(x))if(v&&typeof v==='object')visit(v);};for(const x of Object.values(context.sources))visit(x.ast);
 const word=x=>padHex(typeof x==='bigint'?toHex(x):x,{size:32});const short=x=>'0x'+Buffer.from(x).toString('hex').padEnd(62,'0')+Buffer.byteLength(x).toString(16).padStart(2,'0');
 const domain=keccak256(encodeAbiParameters([{type:'bytes32'},{type:'bytes32'},{type:'bytes32'},{type:'uint256'},{type:'address'}],[keccak256(stringToHex('EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)')),keccak256(stringToHex('Cresnex IntentLock')),keccak256(stringToHex('2')),31337n,p.account]));
 const values={_cachedDomainSeparator:domain,_cachedChainId:word(31337n),_cachedThis:word(p.account),_hashedName:keccak256(stringToHex('Cresnex IntentLock')),_hashedVersion:keccak256(stringToHex('2')),_name:short('Cresnex IntentLock'),_version:short('2'),phase4Validator:word(p.validator)};
 const contextual=(name,path)=>{const a=artifact(name),evm=context.contracts[path][name].evm;check(evm.bytecode.object===a.bytecode.object.slice(2)&&evm.deployedBytecode.object===a.deployedBytecode.object.slice(2),'compiler template context mismatch');return {...a,deployedBytecode:{...a.deployedBytecode,immutableReferences:evm.deployedBytecode.immutableReferences}};};
 const token=contextual('MockERC20','src/mocks/MockERC20.sol');
 for(const [arm,v]of Object.entries(p.arms)){
  const a=contextual(v.contract,arm==='V2'?'src/CresnexIntentLockAccountV2.sol':'research/scope-v1_1/CresnexIntentLockAccountScopeV11.sol');
  const actual={[p.account]:keccak256(expectedRuntime(a,names,values)),[p.validator]:keccak256(expectedRuntime(artifact(v.validator_contract),{},{})),[p.router]:keccak256(expectedRuntime(artifact('MockDexRouter'),{},{}))};
  for(const [addr,dec]of [[p.input,6],[p.output,18],[p.filler,18]])actual[addr]=keccak256(expectedRuntime(token,names,{_mockDecimals:word(BigInt(dec))}));verifyRuntime(actual,v.expected_runtime_hashes);
 }
 const layouts=load(`${DEST}/storage-layout-output.json`);const original=layouts.contracts['src/CresnexIntentLockAccountV2.sol'].CresnexIntentLockAccountV2.storageLayout.storage,candidate=layouts.contracts['research/scope-v1_1/CresnexIntentLockAccountScopeV11.sol'].CresnexIntentLockAccountScopeV11.storageLayout.storage;
 check(eq(original.map(({label,slot,offset})=>({label,slot,offset})),candidate.map(({label,slot,offset})=>({label,slot,offset})))&&original.find(x=>x.label==='usedNonces').slot==='6','compiler-backed storage layout mismatch');
 return {runtime_predictions:'PASS',storage_layout:'PASS'};
}
export function validateResearchGrant(f,g){check(f.mode==='SCOPE11_BLOCKS_1_11_VALIDATION_ONLY'&&g?.mode===f.mode&&g.approved===true&&g.freeze_id===f.freeze_id&&f.candidate===CANDIDATE&&g.candidate===CANDIDATE&&f.max_selected_transactions===12&&f.max_setup_transactions===84&&g.max_selected===12&&g.no_retry===true&&f.main_experiment_credit===0&&f.execution_enabled===true&&eq(f.validation_plan,reviewedPlan())&&eq(g.order,f.order)&&eq(f.order,f.validation_plan.rows.map(x=>x.trial_id)),'limited-validation approval mismatch');}
export class ResearchSequence {
 constructor(p,packets,plan=reviewedPlan()){selection(p);check(eq(plan,reviewedPlan())&&plan.source_blocks.join(',')==='1,11'&&plan.rows.length===12&&plan.main_experiment_credit===0&&eq(packets.map(x=>x.id),plan.rows.map(x=>x.trial_id)),'validation selection mismatch');this.p=p;this.packets=packets;this.plan=plan;this.next=0;this.active=null;}
 begin(id,arm){const slot=this.plan.rows[this.next];check(this.active===null&&this.next<12&&slot.trial_id===id&&slot.implementation===arm,'unapproved/out-of-order validation action');const pair=this.p.pairs.find(x=>x.id===slot.scenario);check(pair,'unsupported context');const scope={id,arm,step:0,submitted:false};this.active=scope;return {authorize:async raw=>{check(this.active===scope&&scope.step<8,'extra/stale transaction');await packetGate(raw,scope.step,this.p,arm,pair);if(scope.step===7){check(raw===this.packets[this.next].serialized,'frozen selected packet mismatch');scope.submitted=true;}scope.step++;}};}
 finish(id,reset,shutdown){check(this.active?.id===id&&this.active.step===8&&this.active.submitted&&reset===true&&shutdown===true,'incomplete validation/reset/shutdown');this.active=null;this.next++;}
}
function reviewProof(){const base=REVIEW,seal=load(`${base}/REVIEW-SEAL.json`),{review_id,...body}=seal;const sorted=x=>Array.isArray(x)?x.map(sorted):x&&typeof x==='object'?Object.fromEntries(Object.keys(x).sort().map(k=>[k,sorted(x[k])])):x;check(JSON.parse(execFileSync('python3',['docs/research/scope11-journal-package-20261029/verify-package.py'],{cwd:ROOT,encoding:'utf8'})).status==='PASS','journal evidence verification failed');check(review_id==='0627ad44b254d18bda0da9c32e2e01f99635beb7dddb836ad13389cad1a787ff'&&sha(JSON.stringify(sorted(body)))===review_id,'review seal mismatch');for(const[n,r]of Object.entries(seal.files))check(sha(readFileSync(resolve(ROOT,base,n)))===r.sha256,'review artifact changed: '+n);return review_id;}
function proof(){const checked=verifyAccepted(),base='docs/research/scope11-setup-conformance-20261029',seal=load(`${base}/EVIDENCE-SEAL-003.json`),{seal_id,...body}=seal;
 const sorted=x=>Array.isArray(x)?x.map(sorted):x&&typeof x==='object'?Object.fromEntries(Object.keys(x).sort().map(k=>[k,sorted(x[k])])):x;
 check(sha(JSON.stringify(sorted(body)))===seal_id,'conformance seal mismatch');for(const [n,r]of Object.entries(seal.files))check(sha(readFileSync(resolve(ROOT,base,n)))===r.sha256,'conformance evidence changed: '+n);
 for(const [n,h]of Object.entries(seal.source_hashes))check(sha(readFileSync(resolve(ROOT,n)))===h,'conformance source changed: '+n);
 const results=load(`${base}/run-001/RESULTS.json`);check(results.status==='PASS'&&results.selected_transactions===0&&eq(results.results.map(x=>x.arm),['V2','V1.1'])&&results.results.every(x=>x.receipt_count===7&&x.fixture_reset.verified&&x.genesis_reset.verified),'conformance incomplete');return {...checked,conformance_seal:seal_id,conformance_results_sha256:sha(readFileSync(resolve(ROOT,base,'run-001/RESULTS.json')))};
}
export async function prepare(){candidate();const checked=proof(),reviewID=reviewProof(),p=proposal();selection(p);offlineBindings(p);const validation=load(`${EXPERIMENT}/validation-summary.json`);check(validation.status==='PASS','preflight tests incomplete');
 const source=load('docs/research/scope11-swap-research-20261029/experiment-freeze-003/MANIFEST.json'),plan=reviewedPlan();
 const packets=[];for(const slot of plan.rows){const previous=source.packets[slot.source_packet_index],pair=p.pairs.find(x=>x.id===slot.scenario);check(previous.id===slot.source_action_id&&previous.hash===slot.source_transaction_hash,'review packet binding mismatch');await packetGate(previous.serialized,7,p,slot.implementation,pair);packets.push({...previous,id:slot.trial_id,source_action_id:previous.id});}
 const names=['web/scripts/scope11-small-validation.mjs','web/scripts/scope11-small-validation.test.mjs',`${EXPERIMENT}/activation-reviewed.patch`,`${EXPERIMENT}/activation-review.json`,`${EXPERIMENT}/validation-summary.json`];
 const optional=p=>{try{return readFileSync(p,'utf8').trim();}catch{return 'UNAVAILABLE';}};const host={os_release:optional('/etc/os-release'),kernel:execFileSync('uname',['-a'],{encoding:'utf8'}).trim(),cpuinfo:optional('/proc/cpuinfo'),meminfo:optional('/proc/meminfo'),loadavg:optional('/proc/loadavg'),cpu0_governor:optional('/sys/devices/system/cpu/cpu0/cpufreq/scaling_governor'),limits:{MemoryMax:'4G',MemorySwapMax:0,sequential:true},timing_api:'process.hrtime.bigint',timing_accuracy:'UNRESOLVED: nanosecond format is not accuracy certification'};
 const body={schema:'scope11-small-validation-freeze-v1',mode:'SCOPE11_BLOCKS_1_11_VALIDATION_ONLY',candidate:CANDIDATE,setup_correction:checked.accepted_freeze,review_seal:reviewID,conformance_seal:checked.conformance_seal,validation_plan:plan,order:plan.rows.map(x=>x.trial_id),packets,max_selected_transactions:12,max_setup_transactions:84,main_experiment_credit:0,execution_enabled:true,proposal:p,environment:checked.environment,host_environment:host,files:{...source.files,...Object.fromEntries(names.map(n=>[n,sha(readFileSync(resolve(ROOT,n)))]))},setup_observer:SETUP_PROFILE,selected_observer:LATENCY_PROFILE,selected_fees:SELECTED_FEES,no_retry:true,complete_PEC:null,whole_program_NE:null,precise_mining_latency:null,approval_basis:'Current human approval: only six validation pairs from blocks 1 and 11; no remaining 84 pairs or security cohorts.'};
 const f={...body,freeze_id:sha(canonical(body))},dir=`${EXPERIMENT}/execution-freeze-001`;mkdirSync(resolve(ROOT,dir));write(`${dir}/MANIFEST.json`,f);write(`${dir}/APPROVAL.json`,{mode:f.mode,approved:true,freeze_id:f.freeze_id,candidate:CANDIDATE,order:f.order,max_selected:12,no_retry:true});for(const n of names.filter(n=>n.startsWith('web/'))){const target=resolve(ROOT,dir,'snapshots',n);mkdirSync(dirname(target),{recursive:true});writeFileSync(target,readFileSync(resolve(ROOT,n)),{flag:'wx'});chmodSync(target,0o444);}for(const n of ['MANIFEST.json','APPROVAL.json'])chmodSync(resolve(ROOT,dir,n),0o444);chmodSync(resolve(ROOT,dir),0o555);return f;
}
function frozen(){const f=load(`${EXPERIMENT}/execution-freeze-001/MANIFEST.json`),{freeze_id,...body}=f;check(sha(canonical(body))===freeze_id,'validation freeze mismatch');validateResearchGrant(f,load(`${EXPERIMENT}/execution-freeze-001/APPROVAL.json`));const checked=proof();check(reviewProof()===f.review_seal&&eq(checked.environment,f.environment)&&checked.conformance_seal===f.conformance_seal,'review/environment/conformance mismatch');check(eq(f.proposal,proposal())&&eq(f.setup_observer,SETUP_PROFILE)&&eq(f.selected_observer,LATENCY_PROFILE)&&eq(f.selected_fees,SELECTED_FEES),'measurement/input change');for(const[n,h]of Object.entries(f.files))check(sha(readFileSync(resolve(ROOT,n)))===h,'source identity changed: '+n);return f;}
const artifact=n=>load(`${BASE}/freeze-001/artifacts/${n}.json`);
const accountABI=artifact('CresnexIntentLockAccountV2').abi,tokenABI=artifact('MockERC20').abi;
const norm=x=>JSON.parse(json(x));
async function state(session,p) {
 const {client:c,request}=session;const read=(address,abi,functionName,args=[])=>c.readContract({address,abi,functionName,args});
 const addresses=[p.account,p.owner,p.agent,p.recipient,p.router],s={tokens:{},nonces:{},native:{},used:{},storage:{},nonce_storage:{}};
 const block=await c.getBlock({blockTag:'latest'});s.block=norm(block);
 for(const a of addresses){s.nonces[a]=await c.getTransactionCount({address:a});s.native[a]=String(await c.getBalance({address:a}));}
 for(const t of [p.input,p.output,p.filler]){
  const tok={supply:String(await read(t,tokenABI,'totalSupply')),balances:{},allowances:{}};
  for(const a of addresses){tok.balances[a]=String(await read(t,tokenABI,'balanceOf',[a]));for(const spender of addresses)tok.allowances[`${a}/${spender}`]=String(await read(t,tokenABI,'allowance',[a,spender]));}
  s.tokens[t]=tok;
 }
 for(let i=0;i<32;i++)s.storage[i]=await request('eth_getStorageAt',[p.account,toHex(i),'latest']);
 for(const pair of p.pairs){const n=pair.manifest.nonce;s.used[n]=await read(p.account,accountABI,'usedNonces',[BigInt(n)]);const slot=keccak256(encodeAbiParameters([{type:'uint256'},{type:'uint256'}],[BigInt(n),6n]));s.nonce_storage[n]=await request('eth_getStorageAt',[p.account,slot,'latest']);}
 for(const [key,name,args]of [['owner','owner'],['pendingOwner','pendingOwner'],['validator','phase4Validator'],['paused','paused'],['threshold','quarantineThreshold'],['agent','agents',[p.agent]],['emptyEvidence','violations',['0x'+'0'.repeat(64)]]])s[key]=norm(await read(p.account,accountABI,name,args??[]));
 s.owner=lower(s.owner);s.pendingOwner=lower(s.pendingOwner);s.validator=lower(s.validator);
 return s;
}
function initial(s,p){
 check(s.owner===p.owner&&s.pendingOwner==='0x'+'0'.repeat(40)&&s.validator===p.validator&&s.paused===false&&s.threshold==='3','authorization configuration mismatch');
 check(eq(s.agent,[true,false,'0']),'initial agent mismatch');
 check(s.nonces[p.owner]===7&&s.nonces[p.agent]===0&&s.nonces[p.account]===2,'initial nonce mismatch');
 for(const n of Object.values(s.used))check(n===false,'stale intent nonce');for(const n of Object.values(s.nonce_storage))check(BigInt(n)===0n,'stale nonce storage');
 for(const t of [p.input,p.output,p.filler]){check(s.tokens[t].supply===(t===p.input?'1000000000000':'0'),'initial supply mismatch');for(const[a,b]of Object.entries(s.tokens[t].balances))check(b===(t===p.input&&a===p.account?'1000000000000':'0'),'initial protected balance mismatch');for(const a of Object.values(s.tokens[t].allowances))check(a==='0','initial allowance mismatch');}
 check(s.native[p.owner]==='10000000000000000000000'&&s.native[p.agent]==='10000000000000000000000'&&s.native[p.account]==='0','initial native balance mismatch');
 check(s.block.number==='7'&&s.block.timestamp==='1700000007'&&s.block.baseFeePerGas==='0'&&s.block.gasLimit==='30000000','initial chain configuration mismatch');
}
async function runtimes(session,p,arm){const actual={};for(const a of Object.keys(p.arms[arm].expected_runtime_hashes))actual[a]=keccak256(await session.client.getCode({address:a}));verifyRuntime(actual,p.arms[arm].expected_runtime_hashes);return actual;}
async function setup(session,p,arm,recording){
 const {client:c,request}=session,owner=roles().owner,receipts=[],ledger=new SetupSubmissionLedger();
 check(await c.getChainId()===31337,'chain ID mismatch');const genesis=await c.getBlock({blockNumber:0n});check(genesis.timestamp===1700000000n&&genesis.baseFeePerGas===0n&&genesis.gasLimit===30000000n,'genesis mismatch');
 for(const [i,step]of p.arms[arm].setup.entries()){
  check(await c.getTransactionCount({address:owner.address,blockTag:'pending'})===i,'setup nonce mismatch');await request('evm_setNextBlockTimestamp',[1700000001+i]);
  const raw=await owner.signTransaction({type:'eip1559',chainId:31337,nonce:i,gas:8000000n,maxFeePerGas:2000000000n,maxPriorityFeePerGas:2000000000n,accessList:[],to:step.to,data:step.data,value:0n});
  const confirmed=await submitAndConfirmSetup({raw,slot:`${arm}/owner/${i}`,ledger,
   submit:(bytes,signal)=>request('eth_sendRawTransaction',[bytes],{signal}),query:(hash,signal)=>request('eth_getTransactionReceipt',[hash],{signal}),
   verify:(rawReceipt,control)=>verifySetupReceipt({rawReceipt,raw,p,arm,index:i,request,accountABI,tokenABI,control}),record:e=>recording.record({kind:'SETUP_OBSERVATION_SEPARATE_FROM_SELECTED',...e})});
  const row={kind:'SETUP_EXCLUDED_FROM_SELECTED',index:i,raw,hash:confirmed.evidence.transaction_hash,receipt:confirmed.receipt,block:confirmed.block,setup_observation:confirmed.evidence};recording.record(row);receipts.push(norm(row));
 }
 for(const a of [p.owner,p.agent])await request('anvil_setBalance',[a,toHex(10000000000000000000000n)]);
 return receipts;
}
async function simulate(session,p,pair){
 const c=session.client,read=(fn,args)=>c.readContract({address:p.account,abi:accountABI,functionName:fn,args});
 check(await read('hashCalls',[pair.calls])===pair.manifest.callsHash,'calls binding mismatch');check(await read('hashPolicy',[pair.policy])===pair.manifest.policyHash,'policy binding mismatch');check(await read('hashIntent',[pair.manifest])===pair.intent_digest,'EIP712 binding mismatch');
 check(lower(await recoverAddress({hash:pair.intent_digest,signature:pair.owner_signature}))===p.owner,'owner signature mismatch');
 check(keccak256(pair.transaction.data)===pair.calldata_keccak256,'calldata hash mismatch');
 for(const arm of ['V2','V1.1'])check(encodeFunctionData({abi:artifact(p.arms[arm].contract).abi,functionName:'executeIntent',args:[pair.manifest,pair.calls,pair.policy,pair.owner_signature]})===pair.transaction.data,'ABI/input mismatch');
 let response,error;try{response=await session.request('eth_call',[{from:p.agent,to:p.account,data:pair.transaction.data,gas:'0x7a1200'},'latest']);}catch(e){error=e.message;}
 if(pair.expected.receipt_status===1)check(response==='0x'+'1'.padStart(64,'0')+'0'.repeat(64),'legitimate simulation mismatch');
 else check(error?.includes('d06b96b1'),'structural rejection simulation mismatch');
 return {kind:'READ_ONLY_SIMULATION_NOT_MEASUREMENT',response,error:error??null};
}
export async function execute(){
 const f=frozen(),p=proposal();selection(p);const sequence=new ResearchSequence(p,f.packets,f.validation_plan);const run=`${EXPERIMENT}/run-001`;mkdirSync(resolve(ROOT,run));
 const rows=[];let failure=null;const pairPreStates=new Map();
 for(const [index,slot]of f.validation_plan.rows.entries()){
  const id=slot.trial_id,pair=p.pairs.find(x=>x.id===slot.scenario),arm=slot.implementation;const stem=`${run}/${index+1}-${arm.replace('.','_')}`;
  const controller={current:null},authorization=sequence.begin(id,arm);let recording,session,timeline,step=0,resetVerified=false;
  const sink=row=>{check(controller.current===null,'journal write inside timed interval');appendFileSync(resolve(ROOT,`${stem}-rpc.jsonl`),JSON.stringify(norm(row))+'\n');};
  recording=new BufferedJournal({record:sink,log:(path,bytes)=>{check(controller.current===null,'child log write inside measured interval');appendFileSync(path,bytes);}});
  try {
   if(slot.within_pair===1)write(`${run}/pair-${Math.floor(index/2)+1}-ENROLLED.json`,{pair_id:slot.pair_id,freeze:f.freeze_id,status:'ENROLLED_BEFORE_SETUP',main_experiment_credit:0});
   write(`${stem}-ENROLLED.json`,{id,slot,freeze:f.freeze_id,expected_transaction_hash:f.packets[index].hash,status:'ENROLLED_BEFORE_SETUP'});
   session=await startScope11Anvil({recording,logPath:resolve(ROOT,`${stem}-anvil.log`),controller,authorize:async raw=>{await authorization.authorize(raw);step++;}});
   const setups=await setup(session,p,arm,recording),hashes=await runtimes(session,p,arm),before=await state(session,p);initial(before,p);const projection=structuredClone(before);delete projection.block;if(pairPreStates.has(slot.pair_id))check(eq(pairPreStates.get(slot.pair_id),projection),'paired protected pre-state not equivalent');else pairPreStates.set(slot.pair_id,projection);
   const simulation=await simulate(session,p,pair);const snapshot=await session.request('evm_snapshot');
   write(`${stem}-preflight.json`,{id,index,freeze:f.freeze_id,endpoint:session.endpoint,args:session.args,pid:session.pid,nodeInfo:session.nodeInfo,setups,hashes,before,simulation,snapshot});
   write(`${stem}-SELECTED-ENROLLED.json`,{id,expected_hash:f.packets[index].hash,state:'ENROLLED_BEFORE_PREPARATION_NOT_YET_SUBMITTED'});
   timeline=new Timeline(()=>process.hrtime.bigint());recording.begin();controller.current=timeline;timeline.mark('preparation_start');
   const prepared=await prepareFrozenEIP1559({account:roles().agent,publicClient:session.client,transaction:{to:p.account,calldata:pair.transaction.data},config:SELECTED_FEES,expectedBaseFee:'0',mark:n=>timeline.mark(n)});
   check(prepared.outerNonce===0,'stale selected nonce');await session.request('evm_setNextBlockTimestamp',[1700000100]);
   const pending=await session.client.getBlock({blockTag:'pending'});check(pending.timestamp===1700000100n&&pending.number===8n&&pending.baseFeePerGas===0n,'selected pending block mismatch');
   await packetGate(prepared.serialized,7,p,arm,pair);timeline.mark('preparation_end');timeline.mark('broadcast_start');timeline.beginSubmission(prepared.fee_preflight.signed.transaction_hash);
   const hash=await session.request('eth_sendRawTransaction',[prepared.serialized]);timeline.acknowledge(hash);timeline.mark('broadcast_response');
   const rawReceipt=await observeReceipt({hash,timeline,query:signal=>session.request('eth_getTransactionReceipt',[hash],{signal})});const receipt=formatTransactionReceipt(rawReceipt);
   timeline.mark('fee_validation_start');const tx=await session.client.getTransaction({hash}),block=await session.client.getBlock({blockHash:receipt.blockHash});
   const fees=validateFeeObservation({config:SELECTED_FEES,signed:prepared.fee_preflight.signed,transaction:tx,receipt,block,expected:{nonce:0,to:p.account,data:pair.transaction.data,from:p.agent,baseFeePerGas:'0'}});
   check(block.number===8n&&block.timestamp===1700000100n,'selected block mismatch');timeline.mark('fee_validation_end');timeline.mark('post_state_validation_start');
   const after=await state(session,p),outcome=verifyOutcome(after,p,pair,receipt,before);verifyRuntime(await runtimes(session,p,arm),hashes);timeline.mark('post_state_validation_end');
   const data=timeline.data(),summary=summarizeTimeline(data);controller.current=null;const persistence=recording.finish();
   const timing={transaction_hash:hash,trace:null,boundary:'candidate_broadcast_to_receipt',polling_ms:25,elapsed_ns:summary.broadcast_to_receipt_ns,elapsed_ms:Number(BigInt(summary.broadcast_to_receipt_ns))/1e6,timeline:data,summary,persistence};validateTiming(timing,hash,LATENCY_PROFILE);
   const row={id,index,arm,freeze:f.freeze_id,hash,raw_selected:prepared.serialized,transaction:tx,receipt,raw_receipt:rawReceipt,block,fee_preflight:prepared.fee_preflight,fees,before,after,outcome,hashes,timing,complete_PEC:null,whole_program_NE:null,precise_mining_latency:null};
   // Transaction-bound bounded call tracer, outside all timing. No arbitrary full opcode trace.
   if(pair.expected.receipt_status===0){const trace=await session.request('debug_traceTransaction',[hash,{tracer:'callTracer',timeout:'5s'}]);check(Buffer.byteLength(json(trace))<2000000,'trace response exceeds bound');check(trace.output?.slice(0,10)==='0xd06b96b1','actual transaction revert classification mismatch');row.post_timing_revert_trace=trace;}
   row.validation_slot=slot;row.main_experiment_credit=0;
   write(`${stem}-observation.json`,row);rows.push(norm(row));
   const resetOK=await session.request('evm_revert',[snapshot]),reset=await state(session,p);verifyReset(before,reset,resetOK);verifyRuntime(await runtimes(session,p,arm),hashes);check(step===8,'transaction budget mismatch');write(`${stem}-reset.json`,{id,snapshot,resetOK,reset,verified:true});resetVerified=true;
  }catch(error){failure={id,index,reason:error.message,stack:error.stack,step,selected_may_have_been_submitted:step>7,setup_evidence:error.setupEvidence??null};try{if(timeline)failure.telemetry=persistFailureAfterStop({timeline,recording,error,trialId:id,stop:()=>{controller.current=null;}});}catch(e){failure.persistence_error=e.message;failure.pending=e.failureEvidence;}controller.current=null;write(`${stem}-FAILURE.json`,failure);}
  finally{controller.current=null;if(session)try{await session.close();if(!failure)sequence.finish(id,resetVerified,true);}catch(error){failure??={id,index,reason:'shutdown/completion guard failed: '+error.message,step};write(`${stem}-SHUTDOWN-FAILURE.json`,failure);}}
  if(failure)break;
 }
 write(`${run}/RESULTS.json`,{status:failure?'STOPPED':'COMPLETE',freeze:f.freeze_id,selected_observations:rows.length,approved_maximum:12,main_experiment_credit:0,rows,failure,complete_PEC:null,whole_program_NE:null,precise_mining_latency:null});
 check(!failure,'execution stopped: '+failure?.reason);return {status:'COMPLETE',observations:rows.length,freeze:f.freeze_id};
}
if(process.argv[1]===fileURLToPath(import.meta.url)){
 const mode=process.argv[2];check(process.argv.length===3&&['prepare','execute'].includes(mode),'explicit restricted research prepare/execute only');
 console.log(json(mode==='prepare'?await prepare():await execute()));
}
