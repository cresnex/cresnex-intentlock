// Read-only preflight. No executeReplay, process listener or chain launch.
import {readFileSync,writeFileSync,existsSync} from 'node:fs';
import {execFileSync} from 'node:child_process';
import {fileURLToPath} from 'node:url';
import {verifyFreeze,validateApproval,ROOT} from '../../../web/scripts/scope11-replay-freeze.mjs';
const here=fileURLToPath(new URL('./',import.meta.url));
const f=JSON.parse(readFileSync(ROOT+'docs/research/scope11-replay-driver-20261029/experiment-freeze-001/MANIFEST.json'));
const g=JSON.parse(readFileSync(here+'APPROVAL.json'));
verifyFreeze(f);validateApproval(f,g);
if(existsSync(ROOT+'docs/research/scope11-replay-conformance-runs/run-001'))throw Error('output is not fresh');
for(const [n,commit]of Object.entries({'forge-std':'77041d2ce690e692d6e03cc812b57d1ddaa4d505','openzeppelin-contracts':'e4f70216d759d8e6a64144a9e1f7bbeed78e7079'})){
 const cwd=ROOT+'contracts/lib/'+n;
 if(execFileSync('git',['rev-parse','HEAD'],{cwd,encoding:'utf8'}).trim()!==commit)throw Error('dependency commit mismatch '+n);
 if(execFileSync('git',['status','--porcelain'],{cwd,encoding:'utf8'}).trim())throw Error('dirty dependency '+n);
}
const report={status:'PASS',freeze_id:f.freeze_id,source_environment_compiler_dependencies:'VERIFIED',separate_execution_grant:'VALIDATED',frozen_files_modified:false,successor_required:false,mode:g.mode,order:g.actions,expected_setup_transactions:14,expected_selected_transactions:4,initial_native_balances:f.initial_native_balances,chain:f.chain,runtime_hashes:f.runtime_hashes,fees:f.fees,observer:f.observer,complete_PEC:null,whole_program_NE:null,precise_mining_latency:null};
writeFileSync(here+'PREFLIGHT.json',JSON.stringify(report,null,2)+'\n',{flag:'wx'});
console.log(JSON.stringify({status:'PASS',freeze_id:f.freeze_id,actions:g.actions,selected:4,setup:14}));
