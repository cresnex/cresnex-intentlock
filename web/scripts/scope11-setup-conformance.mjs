// Explicit two-fixture setup conformance only; no selected-action execution path.
import {readFileSync,writeFileSync,mkdirSync,chmodSync,appendFileSync} from 'node:fs';
import {resolve,dirname} from 'node:path';
import {fileURLToPath} from 'node:url';
import {createHash} from 'node:crypto';
import {execFileSync} from 'node:child_process';
import {isDeepStrictEqual as eq} from 'node:util';
import {keccak256,encodeAbiParameters,toHex} from 'viem';
import {roles} from './paper-fixture-preflight.mjs';
import {proposal,selection,packetGate,offlineBindings,verifyReset,verifyRuntime} from './scope11-experiment.mjs';
import {startScope11Anvil} from './scope11-owned-anvil.mjs';
import {submitAndConfirmSetup,verifySetupReceipt,SetupSubmissionLedger,SETUP_PROFILE} from './scope11-setup-receipts.mjs';
import {BufferedJournal} from './scope-phase3-latency.mjs';
export const ROOT=resolve(dirname(fileURLToPath(import.meta.url)),'../..');
export const OUT='docs/research/scope11-setup-conformance-20261029';
export const BASE='docs/research/scope-v1_1-evaluation-freeze-20261029';
export const FREEZE='docs/research/scope11-setup-correction-20261029/experiment-freeze-002';
export const ACCEPTED='7e4e2f220e32b668b9afbf67cb2b443b15b27ea5cbae311720f35fb8241ae3c5';
const check=(ok,msg)=>{if(!ok)throw Error(msg);};
const json=x=>JSON.stringify(x,(_,v)=>typeof v==='bigint'?String(v):v,2)+'\n';
const norm=x=>JSON.parse(json(x)),lower=x=>x.toLowerCase(),sha=x=>createHash('sha256').update(x).digest('hex');
const load=n=>JSON.parse(readFileSync(resolve(ROOT,n),'utf8'));
const write=(n,x)=>writeFileSync(resolve(ROOT,n),json(x),{flag:'wx'});
const artifact=n=>load(`${BASE}/freeze-001/artifacts/${n}.json`),accountABI=artifact('CresnexIntentLockAccountV2').abi,tokenABI=artifact('MockERC20').abi;
const activationSources=['web/scripts/scope11-setup-conformance.mjs','web/scripts/scope11-setup-conformance.test.mjs'];
function environment(){const parent=load(`${FREEZE}/MANIFEST.json`),expected=parent.environment;
 check(process.version===expected.node&&load('web/node_modules/viem/package.json').version===expected.viem,'Node/viem identity mismatch');
 for(const tool of ['forge','anvil','solc','node']){const path=tool==='solc'?process.env.FOUNDRY_SOLC:execFileSync('which',[tool],{encoding:'utf8'}).trim();check(sha(readFileSync(path))===expected.binaries[tool],'tool binary hash mismatch: '+tool);if(tool!=='node')check(execFileSync(path,['--version'],{encoding:'utf8'})===expected[tool],'tool version mismatch: '+tool);}
 for(const [name,commit]of Object.entries(expected.dependencies)){const cwd=resolve(ROOT,'contracts/lib',name);check(execFileSync('git',['rev-parse','HEAD'],{cwd,encoding:'utf8'}).trim()===commit&&execFileSync('git',['status','--porcelain','--untracked-files=no'],{cwd,encoding:'utf8'}).trim()==='','dependency pin/cleanliness mismatch');}
 for(const name of ['CresnexIntentLockAccountV2','CresnexIntentLockAccountScopeV11']){const a=artifact(name);check(a.metadata.compiler.version==='0.8.26+commit.8a97fa7a'&&a.metadata.settings.optimizer.enabled===true&&a.metadata.settings.optimizer.runs===200&&a.metadata.settings.viaIR===true&&a.metadata.settings.evmVersion==='cancun','compiler settings mismatch');}
 return expected;
}
export function verifyAccepted(){const f=load(`${FREEZE}/MANIFEST.json`),{freeze_id,...body}=f;check(freeze_id===ACCEPTED&&sha(JSON.stringify(body))===freeze_id,'accepted freeze hash mismatch');
 for(const [name,hash]of Object.entries(f.files))check(sha(readFileSync(resolve(ROOT,name)))===hash,'frozen source identity mismatch: '+name);
 for(const [name,v]of Object.entries(f.source_snapshots))check(sha(readFileSync(resolve(ROOT,FREEZE,v.path)))===v.sha256,'snapshot mismatch: '+name);
 check(eq(f.setup_observer,SETUP_PROFILE)&&f.execution_enabled===false&&f.research_authorized===false,'frozen profile or disabled-state mismatch');
 const verification=JSON.parse(execFileSync('python3',[`${BASE}/verify-freeze.py`],{cwd:ROOT,encoding:'utf8'}));check(verification.status==='PASS','candidate verifier failed');
 const p=proposal();selection(p);offlineBindings(p);return {accepted_freeze:freeze_id,environment:environment(),candidate:verification};
}
export function validateGrant(f,g){check(f.mode==='SETUP_CONFORMANCE_ONLY'&&g?.mode===f.mode&&g.approved===true&&g.activation_hash===f.activation_hash&&f.accepted_freeze===ACCEPTED&&eq(f.arms,['V2','V1.1'])&&eq(g.arms,f.arms)&&f.max_setup_transactions===14&&g.max_setup_transactions===14&&f.max_selected_transactions===0&&g.max_selected_transactions===0&&g.no_rebroadcast===true,'setup-only approval mismatch');}
export function setupAuthorizer(p,arm){check(['V2','V1.1'].includes(arm),'unapproved baseline');let next=0;
 return {get count(){return next;},async authorize(raw){check(next<7,'selected or extra transaction forbidden');await packetGate(raw,next,p,arm,null);next++;}};
}
export function prepare(){const verified=verifyAccepted(),dir=`${OUT}/activation-001`;const body={schema:'scope11-two-arm-setup-conformance-v1',mode:'SETUP_CONFORMANCE_ONLY',accepted_freeze:ACCEPTED,arms:['V2','V1.1'],max_setup_transactions:14,max_selected_transactions:0,retries:0,chain:proposal().chain,setup_profile:SETUP_PROFILE,environment:verified.environment,sources:Object.fromEntries(activationSources.map(n=>[n,sha(readFileSync(resolve(ROOT,n)))])),approval_basis:'User approved deterministic V2 and V1.1 setup conformance only. No selected research transactions; stop on first failure.'};
 const f={...body,activation_hash:sha(JSON.stringify(body))};mkdirSync(resolve(ROOT,dir));write(`${dir}/MANIFEST.json`,f);write(`${dir}/APPROVAL.json`,{mode:f.mode,approved:true,activation_hash:f.activation_hash,arms:f.arms,max_setup_transactions:14,max_selected_transactions:0,no_rebroadcast:true});for(const n of ['MANIFEST.json','APPROVAL.json'])chmodSync(resolve(ROOT,dir,n),0o444);chmodSync(resolve(ROOT,dir),0o555);return f;
}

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
export async function execute(){
 const f=load(`${OUT}/activation-001/MANIFEST.json`),{activation_hash,...body}=f;check(sha(JSON.stringify(body))===activation_hash,'activation hash mismatch');validateGrant(f,load(`${OUT}/activation-001/APPROVAL.json`));const verified=verifyAccepted();check(eq(f.environment,verified.environment),'activation environment mismatch');for(const [n,h]of Object.entries(f.sources))check(sha(readFileSync(resolve(ROOT,n)))===h,'activation source mismatch');
 const p=proposal(),dir=`${OUT}/run-001`;mkdirSync(resolve(ROOT,dir));const results=[];let failure=null;
 for(const arm of f.arms){
  const label=arm==='V2'?'V2':'V1_1',stem=`${dir}/${label}`,controller={current:null},gate=setupAuthorizer(p,arm);let session;
  const journal=new BufferedJournal({record:r=>appendFileSync(resolve(ROOT,`${stem}-rpc.jsonl`),JSON.stringify(norm(r))+'\n'),log:(path,bytes)=>appendFileSync(path,bytes)});
  try{
   session=await startScope11Anvil({recording:journal,logPath:resolve(ROOT,`${stem}-anvil.log`),controller,authorize:raw=>gate.authorize(raw)});
   const genesis=await stateGenesis(session,p);const genesisSnapshot=await session.request('evm_snapshot');
   write(`${stem}-started.json`,{arm,activation:activation_hash,accepted:ACCEPTED,pid:session.pid,endpoint:session.endpoint,args:session.args,nodeInfo:session.nodeInfo,genesis,genesisSnapshot});
   const receipts=await setup(session,p,arm,journal),hashes=await runtimes(session,p,arm),initialized=await state(session,p);initial(initialized,p);check(gate.count===7,'setup transaction count mismatch');
   // Read-only fixture snapshot/reset: no selected action and no additional setup broadcast.
   const fixtureSnapshot=await session.request('evm_snapshot'),fixtureReset=await session.request('evm_revert',[fixtureSnapshot]);const restored=await state(session,p);verifyReset(initialized,restored,fixtureReset);verifyRuntime(await runtimes(session,p,arm),hashes);
   const genesisReset=await session.request('evm_revert',[genesisSnapshot]),cleared=await stateGenesis(session,p);verifyReset(genesis,cleared,genesisReset);
   const row={arm,status:'PASS',receipt_count:receipts.length,receipts,hashes,initialized,fixture_reset:{snapshot:fixtureSnapshot,acknowledged:fixtureReset,verified:true},genesis_reset:{snapshot:genesisSnapshot,acknowledged:genesisReset,verified:true,restored:cleared},selected_transactions:0,measurement_kind:'SETUP_CONFORMANCE_DIAGNOSTICS_ONLY',complete_PEC:null,whole_program_NE:null};
   write(`${stem}-RESULT.json`,row);results.push(norm(row));
  }catch(error){failure={arm,reason:error.message,stack:error.stack,authorized_submissions:gate.count,setup_evidence:error.setupEvidence??null,selected_transactions:0};write(`${stem}-FAILURE.json`,failure);}
  finally{if(session)try{await session.close();}catch(error){failure??={arm,reason:'clean shutdown failed: '+error.message,selected_transactions:0};write(`${stem}-SHUTDOWN-FAILURE.json`,failure);}}
  if(failure)break;
 }
 write(`${dir}/RESULTS.json`,{status:failure?'STOPPED':'PASS',activation:activation_hash,accepted:ACCEPTED,results,failure,selected_transactions:0,complete_PEC:null,whole_program_NE:null});check(!failure,'setup conformance stopped: '+failure?.reason);return {status:'PASS',arms:results.map(x=>x.arm),setup_receipts:results.reduce((n,x)=>n+x.receipt_count,0),selected_transactions:0};
}
async function stateGenesis(session,p){const {client:c,request}=session;const block=await c.getBlock({blockTag:'latest'}),code={},balances={},nonces={};for(const a of [p.account,p.validator,p.input,p.output,p.filler,p.router,p.owner,p.agent,p.recipient]){code[a]=await c.getCode({address:a})??'0x';balances[a]=String(await c.getBalance({address:a}));nonces[a]=await c.getTransactionCount({address:a,blockTag:'pending'});}const chain=await request('eth_chainId');return norm({block,code,balances,nonces,chain});}
if(process.argv[1]===fileURLToPath(import.meta.url)){check(process.argv.length===3&&['prepare','execute'].includes(process.argv[2]),'explicit setup-conformance prepare/execute only');console.log(json(process.argv[2]==='prepare'?prepare():await execute()));}
