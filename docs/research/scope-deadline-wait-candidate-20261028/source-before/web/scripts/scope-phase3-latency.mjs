// Candidate measurement-only instrumentation. No transport/process is created here.
import { isDeepStrictEqual } from 'node:util';
export const LATENCY_PROFILE = Object.freeze({ schema:'scope-latency-v1', method:'serial-direct-receipt-rpc',
  poll_interval_ms:25, timeout_ms:10000, rpc_timeout_ms:1000, max_attempts:401,
  schedule:'immediate first query; subsequent query after prior completion + interval', retry_rpc_errors:false });
const check=(ok,msg)=>{if(!ok)throw Error(msg);};
export const PHASES=['preparation_start','signing_start','signing_end','preparation_end','broadcast_start','broadcast_response',
  'receipt_observed','fee_validation_start','fee_validation_end','post_state_validation_start','post_state_validation_end'];
export function validateProfile(p){check(isDeepStrictEqual(p,LATENCY_PROFILE),'latency profile mismatch');return p;}
export class Timeline {
 constructor(clock){this.clock=clock;this.last=null;this.phases={};this.rpc=[];this.polls=[];this.waits=[];}
 now(){const n=this.clock();check(typeof n==='bigint' && n>=0n && (this.last===null || n>=this.last),'nonmonotonic/invalid timestamp');this.last=n;return n;}
 mark(name){check(!Object.hasOwn(this.phases,name),'duplicate phase timestamp');const n=this.now();this.phases[name]=String(n);return n;}
 data(){return {profile:structuredClone(LATENCY_PROFILE),phases:structuredClone(this.phases),rpc:structuredClone(this.rpc),polls:structuredClone(this.polls),waits:structuredClone(this.waits)};}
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
async function boundedRPC(query,ms){
 const controller=new AbortController();let timer;
 try{return await Promise.race([query(controller.signal),new Promise((_,reject)=>{timer=setTimeout(()=>{controller.abort();reject(Error('receipt RPC timeout'));},ms);})]);}
 finally{clearTimeout(timer);}
}
export async function observeReceipt({hash,query,timeline,sleep=ms=>new Promise(r=>setTimeout(r,ms)),profile=LATENCY_PROFILE}){
 validateProfile(profile);const start=timeline.now(),deadline=start+BigInt(profile.timeout_ms)*1000000n;
 for(let attempt=0;attempt<profile.max_attempts;attempt++){
  const begin=timeline.now();check(begin<deadline,'receipt observation timeout');
  let receipt;try{receipt=await boundedRPC(query,Math.min(profile.rpc_timeout_ms,Math.max(1,Number((deadline-begin)/1000000n))));}
  catch(error){const end=timeline.now();timeline.polls.push({start_ns:String(begin),end_ns:String(end),available:false,error:error.message});throw error;}
  const end=timeline.now();timeline.polls.push({start_ns:String(begin),end_ns:String(end),available:receipt!==null,error:null});
  check(end-begin<=BigInt(profile.rpc_timeout_ms)*1000000n,'receipt RPC timeout');
  check(end<=deadline,'receipt observation timeout');
  if(receipt!==null){check(receipt?.transactionHash===hash,'receipt identity mismatch');timeline.mark('receipt_observed');return receipt;}
  const duration=Math.min(profile.poll_interval_ms,Number((deadline-end)/1000000n));check(duration>0,'receipt observation timeout');
  const before=timeline.now();await sleep(duration);const after=timeline.now();
  check(after-before>=BigInt(duration)*1000000n,'poll wait shorter than declared');timeline.waits.push({start_ns:String(before),end_ns:String(after),requested_ms:duration});
 }
 throw Error('receipt attempt limit reached');
}
export function summarizeTimeline(data){
 validateProfile(data.profile);const p=data.phases;check(PHASES.every(k=>typeof p[k]==='string' && /^(0|[1-9][0-9]*)$/.test(p[k])),'missing/invalid phase timestamps');
 const ns=v=>{check(typeof v==='string' && /^(0|[1-9][0-9]*)$/.test(v),'noncanonical timestamp');return BigInt(v);};
 const times=PHASES.map(k=>ns(p[k]));check(times.every((v,i)=>!i||v>=times[i-1]),'nonmonotonic phase timestamps');
 const delta=(a,b)=>String(BigInt(p[b])-BigInt(p[a]));
 check(data.polls.length>0 && data.polls.length<=LATENCY_PROFILE.max_attempts,'missing receipt observations');
 let previous=BigInt(p.broadcast_response);
 for(let i=0;i<data.polls.length;i++){const q=data.polls[i],a=ns(q.start_ns),b=ns(q.end_ns);
  check(a>=previous && b>=a && q.error===null,'invalid/incomplete RPC observation');
  check(b-a<=BigInt(LATENCY_PROFILE.rpc_timeout_ms)*1000000n,'RPC exceeds timeout');
  check(q.available===(i===data.polls.length-1),'invalid receipt availability sequence');
  if(i)check(a-previous>=BigInt(LATENCY_PROFILE.poll_interval_ms)*1000000n,'inconsistent polling interval');previous=b;}
 check(previous<=BigInt(p.receipt_observed) && BigInt(p.receipt_observed)-BigInt(p.broadcast_response)<=BigInt(LATENCY_PROFILE.timeout_ms)*1000000n,'inconsistent receipt timing/timeout');
 check(data.waits.length===data.polls.length-1,'missing/extra poll waits');
 for(let i=0;i<data.waits.length;i++){const w=data.waits[i];ns(w.start_ns);ns(w.end_ns);check(w.requested_ms===LATENCY_PROFILE.poll_interval_ms && BigInt(w.start_ns)>=BigInt(data.polls[i].end_ns)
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
export function validateTiming(timing,hash){check(timing?.transaction_hash===hash && timing.trace===null,'timing identity/trace mismatch');
 const summary=summarizeTimeline(timing.timeline);check(isDeepStrictEqual(summary,timing.summary),'latency summary mismatch');
 check(timing.persistence?.status==='PASS' && timing.persistence.after_timing===true && timing.persistence.flushed_entries===timing.persistence.buffered_entries,'incomplete journal persistence');
 check(timing.boundary==='candidate_broadcast_to_receipt' && timing.polling_ms===25 && timing.elapsed_ns===summary.broadcast_to_receipt_ns
  && timing.elapsed_ms===Number(BigInt(summary.broadcast_to_receipt_ns))/1e6,'candidate latency metadata mismatch');return true;}
