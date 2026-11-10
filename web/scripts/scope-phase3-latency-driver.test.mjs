import test from 'node:test';
import assert from 'node:assert/strict';
import {parseTransaction,keccak256} from 'viem';
import {createV2AdapterDriver} from './scope-phase3-v2-driver.mjs';
import {fixtureRoles,FIXTURE_ORIGIN} from './scope-phase3-v2-adapter.mjs';
import {SELECTED_FEES} from './scope-phase3-fixed-fees.mjs';
import {Timeline,BufferedJournal,LATENCY_PROFILE,summarizeTimeline,validateTiming} from './scope-phase3-latency.mjs';
const parent='0x'+'11'.repeat(32),blockHash='0x'+'22'.repeat(32),baseFee=100000000n;
async function execute(candidate){
 let ns=0n,raw,hash,ack=0n;const writes=[],timeline=new Timeline(()=>ns),buffer=new BufferedJournal({record:r=>writes.push(r)});
 const step=ms=>{ns+=BigInt(ms)*1000000n;};
 const transaction=()=>({...parseTransaction(raw),hash,from:fixtureRoles().agent.address,blockHash,blockNumber:19n,gasPrice:2000000000n});
 const receipt=()=>({type:'eip1559',status:'success',transactionHash:hash,blockHash,blockNumber:19n,gasUsed:86721n,effectiveGasPrice:2000000000n,logs:[]});
 const client={pollingInterval:4000,getTransactionCount:async()=>{step(1);return 0;},getGasPrice(){throw Error('unexpected recommendation');},
  getBlock:async x=>{step(1);return x.blockHash?{number:19n,hash:blockHash,parentHash:parent,baseFeePerGas:baseFee}:
   x.blockTag==='latest'?{number:18n,hash:parent,timestamp:1700000018n}:{number:19n,parentHash:parent,baseFeePerGas:baseFee};},
  getTransaction:async()=>{step(1);return transaction();},waitForTransactionReceipt:async()=>{step(1);return receipt();}};
 const io={origin:FIXTURE_ORIGIN,inMemory:true,endpoint:'http://127.0.0.1:9999/',publicClient:client,clock:()=>ns,sleep:async ms=>step(ms),
  async request(method,params){
   const start=ns;step(1);const validation=ns;step(1);const requestStart=ns;step(1);let result;
   if(method==='evm_setNextBlockTimestamp')result=true;
   else if(method==='eth_sendRawTransaction'){raw=params[0];hash=keccak256(raw);ack=ns;result=hash;}
   else if(method==='eth_getTransactionReceipt')result=ns-ack<30000000n?null:{...receipt(),type:'0x2',status:'0x1',blockNumber:'0x13',gasUsed:'0x152c1',effectiveGasPrice:'0x77359400'};
   else throw Error('unexpected RPC');
   if(candidate)timeline.rpc.push({method,start_ns:String(start),validation_end_ns:String(validation),request_start_ns:String(requestStart),end_ns:String(ns)});
   buffer.record({method,params,result});return result;
  }};
 const fees={config:SELECTED_FEES,expectedBaseFee:String(baseFee),journal:r=>buffer.record(r),...(candidate?{observation:LATENCY_PROFILE,timeline:()=>timeline}:{})};
 const driver=createV2AdapterDriver(io,fees);buffer.begin();
 const observed=await driver.sendPreparedFixture({binding:{packet:{to:fixtureRoles().owner.address,data:'0x1234',value:'0'}},outerNonce:0,caseData:{timestamp:1700001000}});
 if(candidate){step(5);timeline.mark('post_state_validation_end');}
 assert.equal(writes.length,0);const persistence=buffer.finish();
 const timing=candidate?{transaction_hash:hash,elapsed_ns:String(observed.executionTimeNs),elapsed_ms:observed.executionTimeMs,polling_ms:25,
  boundary:'candidate_broadcast_to_receipt',trace:null,timeline:timeline.data(),summary:summarizeTimeline(timeline.data()),persistence}:null;
 return {raw,observed,timing,writes};
}
test('real signing/driver candidate preserves payload and replayed receipt gas while changing only observation',async()=>{
 const old=await execute(false),next=await execute(true);assert.equal(old.raw,next.raw);assert.equal(old.observed.receipt.gasUsed,next.observed.receipt.gasUsed);
 assert.equal(next.observed.receipt.gasUsed,86721n);assert.equal(validateTiming(next.timing,next.observed.transactionHash),true);
 assert.equal(next.observed.timerBoundary,'candidate_broadcast_to_receipt');assert.equal(next.observed.pollingInterval,25);
 assert.ok(next.timing.summary.receipt_observation_ms>=30);assert.ok(next.writes.length>0);
});
