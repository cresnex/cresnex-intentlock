// Offline-only preparation. A future real run requires a separate exact grant.
import {readFileSync} from 'node:fs';
import {isDeepStrictEqual as eq} from 'node:util';
import {execFileSync} from 'node:child_process';
import {ROOT,check,securityDiagnosticPlan,selections,initialNative,PRIMARY,TARGET} from './scope11-security-plan.mjs';
import {verifyFreeze as verifyReplay,environment,hashFile} from './scope11-replay-freeze.mjs';
import {fingerprint} from './scope11-security-sequence.mjs';
import {LATENCY_PROFILE} from './scope-phase3-latency.mjs';
import {SETUP_PROFILE} from './scope11-setup-receipts.mjs';
import {SELECTED_FEES} from './scope-phase3-fixed-fees.mjs';
export const SOURCE_FILES=['contracts/test/research/ScopeSecurityDriverConformance.t.sol','web/scripts/scope11-security-plan.mjs','web/scripts/scope11-security-outcomes.mjs','web/scripts/scope11-security-freeze.mjs','web/scripts/scope11-security-driver.mjs','web/scripts/scope11-security-driver-fixtures.mjs','web/scripts/scope11-security-driver.test.mjs','scripts/paper/scope3_security_diagnostics.py','scripts/paper/test_scope3_security_diagnostics.py'];
const load=p=>JSON.parse(readFileSync(ROOT+p));
export const MODE='SCOPE11_SECURITY_CONFORMANCE_ONLY';
const replay=()=>load('docs/research/scope11-replay-driver-20261029/experiment-freeze-001/MANIFEST.json');
function verifyLiveParent(){
 const base='docs/research/scope11-replay-live-20261030/',s=load(base+'EVIDENCE-SEAL.json'),{seal_id,...body}=s;
 check(seal_id==='a2b1de4963511ab766bd80d159a64ace77ea8651e4f18d056f637aa5d7e22829'&&fingerprint(body)===seal_id,'accepted replay evidence seal mismatch');
 for(const [n,r]of Object.entries(s.files))check(hashFile(base+n)===r.sha256,'accepted replay report changed');
 for(const [n,r]of Object.entries(s.run_files))check(hashFile('docs/research/scope11-replay-conformance-runs/run-001/'+n)===r.sha256,'accepted live evidence changed');
 return seal_id;
}
export async function buildSecurityFreeze(profile=PRIMARY){
 const r=replay();verifyReplay(r);const parent=verifyLiveParent(),plan=await securityDiagnosticPlan(),seq=selections(plan,profile),actions=seq.flatMap(s=>s.actions);
 const sources=[...new Set([...Object.keys(r.files),...SOURCE_FILES])];
 const body={schema:'scope11-security-diagnostics-v1',mode:MODE,profile,parent_replay_freeze:r.freeze_id,parent_live_seal:parent,candidate:r.candidate,plan,plan_hash:fingerprint(plan),sequences:seq,actions,max_selected:actions.length,max_setup:seq.length*7,max_chains:seq.length,setup:r.setup,initial_native_balances:initialNative(),chain:r.chain,runtime_hashes:r.runtime_hashes,roles:r.roles,observer:LATENCY_PROFILE,setup_observer:SETUP_PROFILE,fees:SELECTED_FEES,compiler:r.compiler,environment:environment(),files:Object.fromEntries(sources.map(n=>[n,hashFile(n)])),trace_profile:{disableStorage:true,disableMemory:true,disableStack:false,timeout:'5s',max_entries:100000,max_bytes:16000000},research_collection_enabled:false,approval_status:'NOT_GRANTED',complete_PEC:null,whole_program_NE:null,precise_mining_latency:null,output_policy:{root:'docs/research/scope11-security-conformance-runs',fresh:true,no_overwrite:true},no_retries:true};
 return {...body,freeze_id:fingerprint(body)};
}
export async function verifySecurityFreeze(f){
 const {freeze_id,...body}=f;check(fingerprint(body)===freeze_id,'security freeze hash mismatch');
 check([PRIMARY,TARGET].includes(f.profile)&&f.mode===MODE&&f.research_collection_enabled===false&&f.no_retries===true&&f.approval_status==='NOT_GRANTED','unsupported mode/profile');
 const expected=await buildSecurityFreeze(f.profile);check(eq(f,expected),'source/environment/plan/configuration freeze mismatch');
 check(execFileSync('git',['branch','--show-current'],{cwd:ROOT,encoding:'utf8'}).trim()==='research/scope','wrong branch');return true;
}
export function securityApprovalTemplate(f){return {mode:MODE,profile:f.profile,freeze_id:f.freeze_id,candidate:f.candidate,approved:false,separate_human_execution_authorization:null,actions:f.actions.map(a=>a.id),sequences:f.sequences.map(s=>s.id),max_selected:f.max_selected,max_setup:f.max_setup,max_chains:f.max_chains,no_retries:true,research:false};}
export function validateSecurityApproval(f,g){const expected={...securityApprovalTemplate(f),approved:true,separate_human_execution_authorization:'EXPLICIT_SECURITY_CONFORMANCE_ONLY'};check(eq(g,expected),'incorrect/missing exact security conformance approval');return true;}
