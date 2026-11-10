import test from 'node:test';
import assert from 'node:assert/strict';
import {createOwnedRPCRecorder} from './scope-phase3-owned-anvil.mjs';
import {BufferedJournal,Timeline} from './scope-phase3-latency.mjs';
import {fixtureRoles} from './scope-phase3-v2-adapter.mjs';
const endpoint='http://127.0.0.1:9999/';
test('actual RPC recorder buffers responses and errors until timing ends',async()=>{
 let ns=0n;const timeline=new Timeline(()=>ns),writes=[],controller={current:timeline};
 const recording=new BufferedJournal({record:row=>{assert.ok(timeline.phases.post_state_validation_end);writes.push(row);}});
 recording.begin();
 const request=createOwnedRPCRecorder({endpoint,child:{exitCode:null},allowedSigners:[],timingController:controller,
  append:r=>recording.record(r),fetchImpl:async(_url,options)=>{
   ns+=1000000n;const rpc=JSON.parse(options.body);return {json:async()=>{ns+=1000000n;return rpc.method==='eth_call'?{error:{code:-1,message:'controlled failure'}}:{result:null};}};
  }});
 assert.equal(await request('eth_getTransactionReceipt',['test']),null);
 await assert.rejects(request('eth_call',[{}]),/controlled failure/);
 assert.equal(writes.length,0);assert.equal(timeline.rpc.length,2);
 assert.ok(timeline.rpc.every(r=>BigInt(r.end_ns)>=BigInt(r.request_start_ns)));
 timeline.mark('post_state_validation_end');controller.current=null;recording.finish();assert.equal(writes.length,2);assert.equal(writes[1].error.code,-1);
});
test('transport validation preserves disposable signer guard and exact signed payload',async()=>{
 const actor=fixtureRoles().agent,hash='0x'+'11'.repeat(32);
 const serialized=await actor.signTransaction({type:'eip1559',chainId:31337,nonce:0,gas:8000000n,maxFeePerGas:2000000000n,maxPriorityFeePerGas:2000000000n,to:actor.address,value:0n,data:'0x1234'});
 let calls=0;const request=createOwnedRPCRecorder({endpoint,child:{exitCode:null},allowedSigners:[actor.address.toLowerCase()],append:()=>{},
  fetchImpl:async(_url,options)=>{calls++;assert.equal(JSON.parse(options.body).params[0],serialized);return {json:async()=>({result:hash})};}});
 assert.equal(await request('eth_sendRawTransaction',[serialized]),hash);assert.equal(calls,1);
 await assert.rejects(request('anvil_reset',[{forking:{jsonRpcUrl:'https://example.invalid'}}]),/fork/);assert.equal(calls,1);
 const wrong=await fixtureRoles().owner.signTransaction({type:'eip1559',chainId:31337,nonce:0,gas:8000000n,maxFeePerGas:2000000000n,maxPriorityFeePerGas:2000000000n,to:actor.address,value:0n,data:'0x1234'});
 await assert.rejects(request('eth_sendRawTransaction',[wrong]),/non-test/);assert.equal(calls,1);
 assert.throws(()=>createOwnedRPCRecorder({endpoint:'http://example.invalid:8545/',child:{},append:()=>{},allowedSigners:[]}),/loopback/);
});
