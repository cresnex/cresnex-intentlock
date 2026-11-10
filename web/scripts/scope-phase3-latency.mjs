// Candidate measurement-only instrumentation. No transport/process is created here.
import { isDeepStrictEqual } from 'node:util';
export const LEGACY_LATENCY_PROFILE = Object.freeze({ schema:'scope-latency-v1', method:'serial-direct-receipt-rpc',
  poll_interval_ms:25, timeout_ms:10000, rpc_timeout_ms:1000, max_attempts:401,
  schedule:'immediate first query; subsequent query after prior completion + interval', retry_rpc_errors:false });
export const LATENCY_PROFILE = Object.freeze({...LEGACY_LATENCY_PROFILE,schema:'scope-latency-v2-deadline-wait',max_wakeups_per_wait:32,wait_algorithm:'monotonic-not-before-deadline-with-bounded-resleep'});
const check=(ok,msg)=>{if(!ok)throw Error(msg);};
export const PHASES=['preparation_start','signing_start','signing_end','preparation_end','broadcast_start','broadcast_response',
  'receipt_observed','fee_validation_start','fee_validation_end','post_state_validation_start','post_state_validation_end'];
export function validateProfile(p,{historical=false}={}){check(isDeepStrictEqual(p,LATENCY_PROFILE)||(historical&&isDeepStrictEqual(p,LEGACY_LATENCY_PROFILE)),'latency profile mismatch');return p;}
export class Timeline {
 constructor(clock){this.clock=clock;this.last=null;this.phases={};this.rpc=[];this.polls=[];this.waits=[];this.failures=[];this.submission={state:'UNSENT',expected_transaction_hash:null,transaction_hash:null,acknowledged:false};}
 now(){let n;try{n=this.clock();}catch(error){this.failures.push({stage:'clock',reason:error.message,sampled_ns:null,last_valid_ns:this.last===null?null:String(this.last)});throw error;}
  if(typeof n!=='bigint'||n<0n||(this.last!==null&&n<this.last)){const error=Error('nonmonotonic/invalid timestamp');this.failures.push({stage:'clock',reason:error.message,sampled_ns:String(n),last_valid_ns:this.last===null?null:String(this.last)});throw error;}
  this.last=n;return n;}
 mark(name){check(!Object.hasOwn(this.phases,name),'duplicate phase timestamp');const n=this.now();this.phases[name]=String(n);return n;}
 beginSubmission(expectedHash){this.submission={state:'BROADCAST_ATTEMPTED_OUTCOME_UNKNOWN',expected_transaction_hash:expectedHash??null,transaction_hash:null,acknowledged:false};}
 acknowledge(hash){this.submission.state='SUBMITTED_BUT_INCOMPLETELY_OBSERVED';this.submission.transaction_hash=hash;this.submission.acknowledged=true;}
 failure(error,{stage='measurement',hash=null}={}){
  if(error.recordedTimeline===this)return error.latencyFailure;
  let at=null;try{at=String(this.now());}catch{/* Clock failure already retained. */}
  const classification=this.submission.acknowledged?'SUBMITTED_BUT_INCOMPLETELY_OBSERVED':this.submission.state==='UNSENT'?'UNSENT':'BROADCAST_ATTEMPTED_OUTCOME_UNKNOWN';
  const record={stage,reason:error.message,at_ns:at,last_valid_ns:this.last===null?null:String(this.last),transaction_hash:this.submission.transaction_hash??hash??this.submission.expected_transaction_hash,classification};
  this.failures.push(record);error.latencyFailure=structuredClone(record);error.recordedTimeline=this;return record;
 }
 data(){return {profile:structuredClone(LATENCY_PROFILE),phases:structuredClone(this.phases),rpc:structuredClone(this.rpc),polls:structuredClone(this.polls),waits:structuredClone(this.waits),failures:structuredClone(this.failures),submission:structuredClone(this.submission)};}
}
export class BufferedJournal {
 constructor({record,log=()=>{}}){this.sink=record;this.logSink=log;this.entries=[];this.state='IDLE';this.flushed=0;}
 begin(){check(this.state==='IDLE','journal session already used');this.state='MEASURING';}
 record(row){if(this.state==='MEASURING')this.entries.push({kind:'record',value:structuredClone(row)});else{check(this.state!=='FAILED','journal previously failed');this.sink(row);}}
 log(path,bytes){if(this.state==='MEASURING')this.entries.push({kind:'log',path,value:Buffer.from(bytes)});else{check(this.state!=='FAILED','journal previously failed');this.logSink(path,bytes);}}
 finish(){check(this.state==='MEASURING','journal cannot flush/retry');this.state='PERSISTING';
  try{for(const e of this.entries){if(e.kind==='record')this.sink(e.value);else this.logSink(e.path,e.value);this.flushed++;}this.state='PERSISTED';return {status:'PASS',buffered_entries:this.entries.length,flushed_entries:this.flushed,after_timing:true};}
  catch(cause){this.state='FAILED';const error=Error('journal flush failed; evidence incomplete; do not retry',{cause});error.pendingEntries=this.entries.slice(this.flushed);throw error;}}
}
async function boundedOperation(operation,ms,reason){
 check(Number.isInteger(ms)&&ms>=1,'deadline budget exhausted');const controller=new AbortController();let timer;
 try{return await Promise.race([operation(controller.signal),new Promise((_,reject)=>{timer=setTimeout(()=>{const error=Error(reason);controller.abort(error);reject(error);},ms);})]);}
 finally{clearTimeout(timer);}
}
export function abortableSleep(ms,signal){return new Promise((resolve,reject)=>{
 let timer;const abort=()=>{clearTimeout(timer);reject(signal.reason??Error('poll wait aborted'));};
 if(signal?.aborted)return abort();
 timer=setTimeout(()=>{signal?.removeEventListener('abort',abort);resolve();},ms);signal?.addEventListener('abort',abort,{once:true});
});}
const budgetMillis=(remaining)=>{check(remaining>=1000000n,'receipt observation timeout');return Number(remaining/1000000n);};
function safeSample(timeline){try{return String(timeline.now());}catch{return null;}}
export async function waitForPollDeadline({timeline,responseEnd,overallDeadline,hash,sleep=abortableSleep,profile=LATENCY_PROFILE}){
 validateProfile(profile);const deadline=responseEnd+BigInt(profile.poll_interval_ms)*1000000n;
 const record={start_ns:String(responseEnd),entered_ns:null,end_ns:null,deadline_ns:String(deadline),overall_deadline_ns:String(overallDeadline),
  requested_ms:profile.poll_interval_ms,requested_duration_ns:String(BigInt(profile.poll_interval_ms)*1000000n),elapsed_ns:null,
  wakeups:[],status:'PENDING',error:null,transaction_hash:hash};timeline.waits.push(record);
 try{
  let now=timeline.now();record.entered_ns=String(now);check(now>=responseEnd,'nonmonotonic wait entry');
  while(now<deadline){
   check(now<overallDeadline,'receipt observation timeout');check(record.wakeups.length<profile.max_wakeups_per_wait,'poll wakeup limit exhausted');
   const budget=budgetMillis(overallDeadline-now),remaining=deadline-now;
   const requestMs=Math.min(Math.max(1,Number((remaining+999999n)/1000000n)),budget);
   const wake={start_ns:String(now),end_ns:null,requested_ms:requestMs,elapsed_ns:null,error:null};record.wakeups.push(wake);
   try{await boundedOperation(signal=>sleep(requestMs,signal),budget,'receipt observation timeout');}
   catch(error){wake.end_ns=safeSample(timeline);if(wake.end_ns!==null)wake.elapsed_ns=String(BigInt(wake.end_ns)-BigInt(wake.start_ns));wake.error=error.message;throw error;}
   wake.end_ns=safeSample(timeline);check(wake.end_ns!==null,'nonmonotonic/invalid timestamp');
   now=BigInt(wake.end_ns);wake.elapsed_ns=String(now-BigInt(wake.start_ns));
   check(now<overallDeadline,'receipt observation timeout');
  }
  record.end_ns=String(now);record.elapsed_ns=String(now-responseEnd);check(now<overallDeadline,'receipt observation timeout');
  record.status='SATISFIED';return record;
 }catch(error){record.status='FAILED';record.error=error.message;record.end_ns??=safeSample(timeline);
  if(record.end_ns!==null)record.elapsed_ns=String(BigInt(record.end_ns)-responseEnd);
  timeline.failure(error,{stage:'poll_wait',hash});throw error;
 }
}
export async function observeReceipt({hash,query,timeline,sleep=abortableSleep,profile=LATENCY_PROFILE}){
 let stage='receipt_observer';
 try{
  validateProfile(profile);const entered=timeline.now(),start=timeline.phases.broadcast_response?BigInt(timeline.phases.broadcast_response):entered;
  check(entered>=start,'nonmonotonic observation start');const deadline=start+BigInt(profile.timeout_ms)*1000000n;
  for(let attempt=0;attempt<profile.max_attempts;attempt++){
   stage='receipt_rpc';const begin=timeline.now();check(begin<deadline,'receipt observation timeout');
   const poll={start_ns:String(begin),end_ns:null,available:false,error:null,elapsed_ns:null,rpc_budget_ms:null,transaction_hash:hash,overall_deadline_ns:String(deadline)};timeline.polls.push(poll);
   let receipt;
   try{const budget=Math.min(profile.rpc_timeout_ms,budgetMillis(deadline-begin));poll.rpc_budget_ms=budget;
    receipt=await boundedOperation(query,budget,'receipt RPC timeout');poll.end_ns=String(timeline.now());poll.elapsed_ns=String(BigInt(poll.end_ns)-begin);
    check(BigInt(poll.end_ns)-begin<=BigInt(budget)*1000000n,'receipt RPC timeout');check(BigInt(poll.end_ns)<=deadline,'receipt observation timeout');
    if(receipt!==null)check(receipt?.transactionHash===hash,'receipt identity mismatch');
    poll.available=receipt!==null;
   }catch(error){poll.error=error.message;poll.end_ns??=safeSample(timeline);if(poll.end_ns!==null)poll.elapsed_ns=String(BigInt(poll.end_ns)-begin);throw error;}
   if(receipt!==null){timeline.mark('receipt_observed');check(BigInt(timeline.phases.receipt_observed)<=deadline,'receipt observation timeout');timeline.submission.state='RECEIPT_OBSERVED';return receipt;}
   stage='poll_wait';await waitForPollDeadline({timeline,responseEnd:BigInt(poll.end_ns),overallDeadline:deadline,hash,sleep,profile});
  }
  throw Error('receipt attempt limit reached');
 }catch(error){timeline.failure(error,{stage,hash});throw error;}
}
export function summarizeTimeline(data){
 validateProfile(data.profile,{historical:true});const current=data.profile.schema===LATENCY_PROFILE.schema;
 if(current)check(data.failures?.length===0 && data.submission?.acknowledged===true && data.submission.state==='RECEIPT_OBSERVED','incomplete submission/failure telemetry');
 const p=data.phases;check(PHASES.every(k=>typeof p[k]==='string' && /^(0|[1-9][0-9]*)$/.test(p[k])),'missing/invalid phase timestamps');
 const ns=v=>{check(typeof v==='string' && /^(0|[1-9][0-9]*)$/.test(v),'noncanonical timestamp');return BigInt(v);};
 const times=PHASES.map(k=>ns(p[k]));check(times.every((v,i)=>!i||v>=times[i-1]),'nonmonotonic phase timestamps');
 const delta=(a,b)=>String(BigInt(p[b])-BigInt(p[a]));
 check(data.polls.length>0 && data.polls.length<=LATENCY_PROFILE.max_attempts,'missing receipt observations');
 let previous=BigInt(p.broadcast_response);
 for(let i=0;i<data.polls.length;i++){const q=data.polls[i],a=ns(q.start_ns),b=ns(q.end_ns);
  check(a>=previous && b>=a && q.error===null,'invalid/incomplete RPC observation');
  check(b-a<=BigInt(LATENCY_PROFILE.rpc_timeout_ms)*1000000n,'RPC exceeds timeout');
  if(current)check(Number.isInteger(q.rpc_budget_ms)&&q.rpc_budget_ms>0&&q.rpc_budget_ms<=1000&&BigInt(q.rpc_budget_ms)*1000000n<=ns(p.broadcast_response)+10000000000n-a&&b-a<=BigInt(q.rpc_budget_ms)*1000000n&&q.transaction_hash===data.submission.transaction_hash&&q.elapsed_ns===String(b-a),'extended RPC budget or wrong identity');
  check(q.available===(i===data.polls.length-1),'invalid receipt availability sequence');
  if(i)check(a-previous>=BigInt(LATENCY_PROFILE.poll_interval_ms)*1000000n,'inconsistent polling interval');previous=b;}
 check(previous<=BigInt(p.receipt_observed) && BigInt(p.receipt_observed)-BigInt(p.broadcast_response)<=BigInt(LATENCY_PROFILE.timeout_ms)*1000000n,'inconsistent receipt timing/timeout');
 check(data.waits.length===data.polls.length-1,'missing/extra poll waits');
 for(let i=0;i<data.waits.length;i++){const w=data.waits[i];ns(w.start_ns);ns(w.end_ns);
  if(current){check(ns(w.start_ns)===ns(data.polls[i].end_ns) && ns(w.overall_deadline_ns)===ns(p.broadcast_response)+10000000000n,'wait budget mismatch');check(w.status==='SATISFIED' && w.error===null && w.transaction_hash===data.submission.transaction_hash && ns(w.deadline_ns)===ns(w.start_ns)+25000000n && ns(w.end_ns)>=ns(w.deadline_ns) && w.elapsed_ns===String(ns(w.end_ns)-ns(w.start_ns)) && w.requested_duration_ns==='25000000' && w.wakeups.length<=LATENCY_PROFILE.max_wakeups_per_wait,'invalid deadline wait');
   let last=ns(w.entered_ns);for(const wake of w.wakeups){check(Number.isInteger(wake.requested_ms)&&wake.requested_ms>0&&BigInt(wake.requested_ms)*1000000n<=ns(w.overall_deadline_ns)-ns(wake.start_ns)&&ns(wake.start_ns)<ns(w.deadline_ns)&&ns(wake.start_ns)>=last&&ns(wake.end_ns)>=ns(wake.start_ns)&&wake.elapsed_ns===String(ns(wake.end_ns)-ns(wake.start_ns))&&wake.error===null,'invalid wake telemetry');last=ns(wake.end_ns);}
   check(last===ns(w.end_ns)&&ns(w.end_ns)<ns(w.overall_deadline_ns),'wait exceeded hard deadline');
  }
  check(w.requested_ms===LATENCY_PROFILE.poll_interval_ms && BigInt(w.start_ns)>=BigInt(data.polls[i].end_ns)
   && BigInt(w.end_ns)>=BigInt(w.start_ns)+BigInt(w.requested_ms)*1000000n && BigInt(data.polls[i+1].start_ns)>=BigInt(w.end_ns),'invalid poll wait');}
 for(const r of data.rpc){for(const k of ['start_ns','validation_end_ns','request_start_ns','end_ns'])ns(r[k]);check(BigInt(r.end_ns)<=BigInt(p.post_state_validation_end),'RPC timestamp after timing end');check(BigInt(r.start_ns)<=BigInt(r.validation_end_ns) && BigInt(r.validation_end_ns)<=BigInt(r.request_start_ns)
   && BigInt(r.request_start_ns)<=BigInt(r.end_ns),'invalid transport RPC phases');}
 const broadcasts=data.rpc.filter(r=>r.method==='eth_sendRawTransaction');
 check(broadcasts.length===1 && ns(broadcasts[0].start_ns)>=ns(p.broadcast_start) && ns(broadcasts[0].end_ns)<=ns(p.broadcast_response),'missing/inconsistent broadcast RPC');
 check(data.rpc.filter(r=>r.method==='eth_getTransactionReceipt').length===data.polls.length,'incomplete receipt RPC timing');
 const metrics={submission_ns:delta('broadcast_start','broadcast_response'),receipt_observation_ns:delta('broadcast_response','receipt_observed'),
  broadcast_to_receipt_ns:delta('broadcast_start','receipt_observed'),total_processing_ns:delta('preparation_start','post_state_validation_end'),
  preparation_ns:delta('preparation_start','preparation_end'),signing_ns:delta('signing_start','signing_end'),
  post_state_validation_ns:delta('post_state_validation_start','post_state_validation_end'),mining_latency_ns:null};
 return {schema:'scope-latency-summary-v1',...metrics,submission_ms:Number(BigInt(metrics.submission_ns))/1e6,
  receipt_observation_ms:Number(BigInt(metrics.receipt_observation_ns))/1e6,total_processing_ms:Number(BigInt(metrics.total_processing_ns))/1e6,
  availability_bracket:{last_absent_query_start_ns:data.polls.length>1?data.polls.at(-2).start_ns:null,first_present_response_end_ns:data.polls.at(-1).end_ns,
   interpretation:'RPC receipt availability only; not exact mining/inclusion time'}};
}
export function validateTiming(timing,hash,expectedProfile=null){if(expectedProfile)check(isDeepStrictEqual(timing?.timeline?.profile,expectedProfile),'timing profile differs from frozen request');check(timing?.transaction_hash===hash && timing.trace===null,'timing identity/trace mismatch');
 const summary=summarizeTimeline(timing.timeline);check(isDeepStrictEqual(summary,timing.summary),'latency summary mismatch');
 check(timing.persistence?.status==='PASS' && timing.persistence.after_timing===true && timing.persistence.flushed_entries===timing.persistence.buffered_entries,'incomplete journal persistence');
 check(timing.boundary==='candidate_broadcast_to_receipt' && timing.polling_ms===25 && timing.elapsed_ns===summary.broadcast_to_receipt_ns
  && timing.elapsed_ms===Number(BigInt(summary.broadcast_to_receipt_ns))/1e6,'candidate latency metadata mismatch');return true;}
// The stop callback must detach the active transport timeline before any sink runs.
export function persistFailureAfterStop({timeline,recording,error,trialId,stop}){
 const failure=timeline?.failure(error,{stage:'adapter_runtime'}),incomplete=timeline?.data();
 stop();error.failureEvidence={failure,timeline:incomplete,pendingEntries:error.pendingEntries??null,measurement_stopped_before_persistence:true};
 if(recording.state==='MEASURING'){
  recording.record({status:'INCOMPLETE_LATENCY_NOT_RETRIED',trial_id:trialId,error:error.message,classification:failure?.classification,
   transaction_hash:failure?.transaction_hash,failure,timeline:incomplete,measurement_stopped_before_persistence:true});
  try{recording.finish();}
  catch(flushError){flushError.latencyFailure=failure;flushError.failureEvidence={original_error:error.message,failure,timeline:incomplete,
    pendingEntries:flushError.pendingEntries,measurement_stopped_before_persistence:true,persistence_failure:flushError.message};throw flushError;}
 }
 return error.failureEvidence;
}
