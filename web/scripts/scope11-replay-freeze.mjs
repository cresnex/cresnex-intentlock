// Offline immutable manifest preparation. No chain, deployment or transaction.
import {readFileSync,existsSync} from 'node:fs';
import {execFileSync} from 'node:child_process';
import {fileURLToPath} from 'node:url';
import {createHash} from 'node:crypto';
import {isDeepStrictEqual as eq} from 'node:util';
import {securityPlan,verifySecuritySources,fingerprint} from './scope11-security-sequence.mjs';
import {LATENCY_PROFILE} from './scope-phase3-latency.mjs';
import {SETUP_PROFILE} from './scope11-setup-receipts.mjs';
import {SELECTED_FEES} from './scope-phase3-fixed-fees.mjs';
export const ROOT=fileURLToPath(new URL('../../',import.meta.url));
export const MODE='SCOPE11_REPLAY_CONFORMANCE_FOUR_ONLY';
export const PARENT='51564518e6afbd1c36564506ba2234de75a989fe9dda3ced6c9acb6be95ee470';
export const SOURCE_FILES=['web/scripts/scope11-replay-freeze.mjs','web/scripts/scope11-replay-conformance.mjs','web/scripts/scope11-replay-conformance-fixtures.mjs','web/scripts/scope11-replay-conformance.test.mjs','scripts/paper/scope3_replay_conformance.py','scripts/paper/test_scope3_replay_conformance.py'];
const hash=bytes=>createHash('sha256').update(bytes).digest('hex');
const load=name=>JSON.parse(readFileSync(ROOT+name,'utf8'));
export const check=(ok,message)=>{if(!ok)throw Error(message);};
export const hashFile=name=>hash(readFileSync(ROOT+name));
export function selectedActions(){const p=securityPlan(),c=p.cohorts.find(x=>x.id==='replay');return c.order.flatMap(arm=>c.steps.map(step=>({id:`${arm}/${step.id}`,arm,row:step})));}
export function verifyParent(){
 const dir='docs/research/scope11-sequence-adapter-20261029/',s=load(dir+'ADAPTER-SEAL.json'),{seal_id,...body}=s;
 check(seal_id===PARENT&&fingerprint(body)===PARENT,'accepted adapter seal changed');
 for(const [name,r]of Object.entries(s.files))check(hashFile(dir+name)===r.sha256,'accepted adapter evidence changed: '+name);
 for(const [name,h]of Object.entries(s.source_hashes))check(hashFile(name)===h,'accepted adapter implementation changed: '+name);
 verifySecuritySources();return s;
}
function binary(name){const path=process.env.PATH.split(':').map(d=>d+'/'+name).find(existsSync);check(path,'missing toolchain '+name);return path;}
export function environment(){
 const solc=process.env.FOUNDRY_SOLC;check(solc&&existsSync(solc),'source the approved toolchain environment');
 const bins=Object.fromEntries(['node','npm','forge','anvil'].map(n=>{const path=binary(n);return [n,{path,sha256:hash(readFileSync(path)),version:execFileSync(path,['--version'],{encoding:'utf8'}).trim()}];}));
 bins.solc={path:solc,sha256:hash(readFileSync(solc)),version:execFileSync(solc,['--version'],{encoding:'utf8'}).trim()};
 check(bins.node.version==='v22.22.2'&&bins.npm.version==='10.9.7'&&bins.forge.version.includes('1.7.1')&&bins.anvil.version.includes('1.7.1')&&bins.solc.version.includes('0.8.26+commit.8a97fa7a'),'toolchain version mismatch');
 check(load('web/node_modules/viem/package.json').version==='2.55.8','viem version mismatch');
 return {binaries:bins,viem:'2.55.8',submodules:execFileSync('git',['submodule','status'],{cwd:ROOT,encoding:'utf8'}).trim(),kernel:execFileSync('uname',['-srmo'],{encoding:'utf8'}).trim(),os_release:readFileSync('/etc/os-release','utf8'),resource_workflow:{MemoryMax:'4G',MemorySwapMax:0,threads:1},rpc_retry_count:0,readback_rpc_timeout_ms:1000,readback_deadline_ms:10000,trace_rpc_timeout_ms:5000,max_trace_bytes:16000000};
}
function sourceNames(parent){return [...new Set([...SOURCE_FILES,...Object.keys(parent.source_hashes),'contracts/foundry.toml','web/package.json','web/package-lock.json','web/scripts/scope11-owned-anvil.mjs','web/scripts/scope11-setup-receipts.mjs','web/scripts/scope-phase3-owned-anvil.mjs','web/scripts/scope-phase3-latency.mjs','web/scripts/scope-phase3-fixed-fees.mjs','web/scripts/paper-fixture-preflight.mjs','web/lib/intentV2.ts',...['V2','V1_1'].flatMap(n=>[`docs/research/scope11-setup-conformance-20261029/run-001/${n}-RESULT.json`,`docs/research/scope11-setup-conformance-20261029/run-001/${n}-rpc.jsonl`])])];}
function initialNative(){const states=['V2','V1_1'].map(n=>load(`docs/research/scope11-setup-conformance-20261029/run-001/${n}-RESULT.json`).genesis_reset.restored.balances);check(eq(states[0],states[1]),'accepted native genesis states differ');return states[0];}
function setupPackets(){return Object.fromEntries(['V1.1','V2'].map(arm=>[arm,load(`docs/research/scope11-setup-conformance-20261029/run-001/${arm==='V2'?'V2':'V1_1'}-RESULT.json`).receipts.map(r=>({raw:r.raw,transaction_hash:r.hash}))]));}
export function buildFreeze(){
 const parent=verifyParent(),p=securityPlan(),old=load('docs/research/scope11-setup-conformance-20261029/run-001/RESULTS.json');check(old.status==='PASS','accepted setup conformance missing');
 const names=sourceNames(parent),setup=setupPackets();
 const body={schema:'scope11-replay-conformance-freeze-v1',mode:MODE,parent_adapter_seal:PARENT,candidate:p.source_candidate,fixture_hash:fingerprint(p),research_collection_enabled:false,separate_execution_approval_required:true,approval_status_at_freeze:'NOT_GRANTED',output_policy:{root:'docs/research/scope11-replay-conformance-runs',fresh:true,no_overwrite:true},arm_order:['V1.1','V2'],actions:selectedActions(),setup,max_selected:4,max_setup:14,max_chains:2,no_retries:true,chain:p.chain,initial_native_balances:initialNative(),runtime_hashes:p.runtime_hashes,roles:p.roles,observer:LATENCY_PROFILE,setup_observer:SETUP_PROFILE,fees:SELECTED_FEES,compiler:{version:'0.8.26+commit.8a97fa7a',optimizer_runs:200,viaIR:true,evm:'cancun'},environment:environment(),files:Object.fromEntries(names.map(n=>[n,hashFile(n)])),complete_PEC:null,whole_program_NE:null,precise_mining_latency:null};
 return {...body,freeze_id:fingerprint(body)};
}
export function verifyFreeze(f,{verifyEnvironment=true}={}){
 const {freeze_id,...body}=f;check(fingerprint(body)===freeze_id,'replay freeze hash mismatch');
 check(eq(f.output_policy,{root:'docs/research/scope11-replay-conformance-runs',fresh:true,no_overwrite:true}),'unsafe diagnostic output policy');
 check(f.mode===MODE&&f.parent_adapter_seal===PARENT&&f.candidate===securityPlan().source_candidate&&f.fixture_hash===fingerprint(securityPlan()),'candidate/fixture scope mismatch');
 check(f.max_selected===4&&f.max_setup===14&&f.max_chains===2&&f.no_retries===true&&f.research_collection_enabled===false&&f.separate_execution_approval_required===true,'replay budget/activation mismatch');
 check(eq(f.actions,selectedActions())&&eq(f.arm_order,['V1.1','V2'])&&eq(f.chain,securityPlan().chain)&&eq(f.runtime_hashes,securityPlan().runtime_hashes)&&eq(f.roles,securityPlan().roles)&&eq(f.initial_native_balances,initialNative()),'unsupported replay selection/configuration');
 check(eq(f.observer,LATENCY_PROFILE)&&eq(f.setup_observer,SETUP_PROFILE)&&eq(f.fees,SELECTED_FEES),'observer/fee settings mismatch');
 for(const k of ['complete_PEC','whole_program_NE','precise_mining_latency'])check(f[k]===null,'uncertified metric promotion');
 const parent=verifyParent();check(eq(Object.keys(f.files).sort(),sourceNames(parent).sort())&&eq(f.setup,setupPackets()),'incomplete source or setup freeze');for(const [n,h]of Object.entries(f.files))check(hashFile(n)===h,'frozen source changed: '+n);
 if(verifyEnvironment)check(eq(f.environment,environment()),'frozen environment changed');
 check(execFileSync('git',['branch','--show-current'],{cwd:ROOT,encoding:'utf8'}).trim()==='research/scope','wrong branch');return true;
}
export function approvalTemplate(f){return {mode:MODE,freeze_id:f.freeze_id,candidate:f.candidate,approved:false,separate_human_execution_authorization:null,actions:f.actions.map(x=>x.id),max_selected:4,max_setup:14,no_retries:true,research:false};}
export function validateApproval(f,g){
 check(g?.approved===true&&g.separate_human_execution_authorization==='EXPLICIT_REPLAY_CONFORMANCE_ONLY'&&g.mode===MODE&&g.freeze_id===f.freeze_id&&g.candidate===f.candidate&&eq(g.actions,f.actions.map(x=>x.id))&&g.max_selected===4&&g.max_setup===14&&g.no_retries===true&&g.research===false,'missing/incorrect separate replay execution approval');return true;
}
