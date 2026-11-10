// Synthetic logical-clock observations only; never a mining/performance claim.
import { Timeline, BufferedJournal, observeReceipt, summarizeTimeline } from './scope-phase3-latency.mjs';
export async function syntheticTiming(hash,{mining_ms=0,visibility_ms=20,rpc_ms=1,submission_ms=2,wake_pattern_ns=[]}={}){
 let ns=0n;const clock=()=>ns,advance=ms=>{ns+=BigInt(ms)*1000000n;}, timeline=new Timeline(clock),persisted=[];
 const buffer=new BufferedJournal({record:r=>persisted.push(r)});buffer.begin();
 timeline.mark('preparation_start');advance(1);timeline.mark('signing_start');advance(1);timeline.mark('signing_end');advance(1);timeline.mark('preparation_end');
 advance(1);timeline.mark('broadcast_start');timeline.beginSubmission(hash);advance(submission_ms);timeline.acknowledge(hash);timeline.mark('broadcast_response');const ack=ns;
 timeline.rpc.push({method:'eth_sendRawTransaction',start_ns:timeline.phases.broadcast_start,validation_end_ns:timeline.phases.broadcast_start,request_start_ns:timeline.phases.broadcast_start,end_ns:timeline.phases.broadcast_response});
 await observeReceipt({hash,timeline,sleep:async ms=>{if(wake_pattern_ns.length)ns+=BigInt(wake_pattern_ns.shift());else advance(ms);},query:async()=>{
  const start=ns;advance(rpc_ms);const available=ns-ack>=BigInt(Math.max(mining_ms,visibility_ms))*1000000n;
  timeline.rpc.push({method:'eth_getTransactionReceipt',start_ns:String(start),validation_end_ns:String(start),request_start_ns:String(start),end_ns:String(ns)});
  buffer.record({origin:'SYNTHETIC_TEST_NOT_MEASURED',method:'eth_getTransactionReceipt',available});return available?{transactionHash:hash}:null;
 }});
 advance(1);timeline.mark('fee_validation_start');advance(1);timeline.mark('fee_validation_end');advance(1);timeline.mark('post_state_validation_start');advance(2);timeline.mark('post_state_validation_end');
 const data=timeline.data(),summary=summarizeTimeline(data),persistence=buffer.finish();
 return {transaction_hash:hash,elapsed_ns:summary.broadcast_to_receipt_ns,elapsed_ms:Number(BigInt(summary.broadcast_to_receipt_ns))/1e6,
  polling_ms:25,boundary:'candidate_broadcast_to_receipt',trace:null,timeline:data,summary,persistence};
}
