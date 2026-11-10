// Explicitly synthetic failure/early-wake evidence; no clients, chain or transaction.
import {writeFileSync} from 'node:fs';
import {Timeline,BufferedJournal,waitForPollDeadline,observeReceipt,persistFailureAfterStop} from '../../../web/scripts/scope-phase3-latency.mjs';
const hash='0x'+'33'.repeat(32),results=[];
function fixture(){let ns=0n;const timeline=new Timeline(()=>ns);timeline.beginSubmission(hash);timeline.acknowledge(hash);timeline.mark('broadcast_response');return {timeline,advance:n=>{ns+=BigInt(n);},set:n=>{ns=BigInt(n);}};}
{
 const f=fixture(),parts=[24900000n,1000000n];
 await waitForPollDeadline({timeline:f.timeline,responseEnd:0n,overallDeadline:10000000000n,hash,sleep:async()=>f.advance(parts.shift())});
 results.push({origin:'SYNTHETIC_TEST_NOT_MEASURED',scenario:'early wake followed by bounded remaining wait',data:f.timeline.data()});
}
for(const kind of ['scheduler_error','clock_regression','rpc_failure','no_progress']){
 const f=fixture(),saved=[];let active=true,error;
 const recording=new BufferedJournal({record:r=>{if(active)throw Error('forbidden in-window sink');saved.push(r);}});recording.begin();
 try{
  if(kind==='rpc_failure')await observeReceipt({hash,timeline:f.timeline,query:async()=>{throw Error('controlled post-submission RPC failure');}});
  else await waitForPollDeadline({timeline:f.timeline,responseEnd:0n,overallDeadline:10000000000n,hash,sleep:async()=>{
   if(kind==='clock_regression')f.set(-1n);
   if(kind==='scheduler_error'){f.advance(10000000n);throw Error('controlled scheduler failure');}
  }});
 }catch(e){error=e;}
 if(!error)throw Error('expected fixture failure');
 persistFailureAfterStop({timeline:f.timeline,recording,error,trialId:kind,stop:()=>{active=false;}});
 results.push({origin:'SYNTHETIC_TEST_NOT_MEASURED',scenario:kind,persistence_state:recording.state,sink_invoked_only_after_stop:true,records:saved});
}
writeFileSync(new URL('./offline-failure-telemetry.json',import.meta.url),JSON.stringify(results,null,2)+'\n',{flag:'wx'});
console.log('Five synthetic scenarios saved; no measurement or transaction executed.');
