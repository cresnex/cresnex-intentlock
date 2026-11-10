import test from 'node:test';
import assert from 'node:assert/strict';
import { parseTransaction } from 'viem';
import { fixtureRoles } from './scope-phase3-v2-adapter.mjs';
import { SELECTED_FEES, prepareFrozenEIP1559, validateFeeConfiguration, validateSignedFees, validateFeeObservation, effectivePrice } from './scope-phase3-fixed-fees.mjs';
const actor=fixtureRoles().agent, to=fixtureRoles().owner.address;
const parent='0x'+'11'.repeat(32), hash='0x'+'22'.repeat(32), base=100000000n;
const makeClient=(recommendation=1n,pendingBase=base)=>({getTransactionCount:async()=>0,
 getBlock:async({blockTag})=>blockTag==='latest'?{number:18n,hash:parent}:{number:19n,parentHash:parent,baseFeePerGas:pendingBase},
 getGasPrice:async()=>{throw Error(`dynamic recommendation ${recommendation} must never be consulted`);}});
const prepare=(overrides={})=>prepareFrozenEIP1559({account:actor,publicClient:makeClient(),transaction:{to,calldata:'0x1234'},config:SELECTED_FEES,expectedBaseFee:String(base),...overrides});
const expected={nonce:0,to,data:'0x1234',from:actor.address,baseFeePerGas:String(base)};
test('changing dynamic recommendations cannot change signed type-2 fields or bytes',async()=>{
 const a=await prepare({publicClient:makeClient(1n)}),b=await prepare({publicClient:makeClient(9000000000n)});
 assert.equal(a.serialized,b.serialized);const tx=parseTransaction(a.serialized);
 assert.equal(tx.type,'eip1559');assert.equal(tx.maxFeePerGas,2000000000n);assert.equal(tx.maxPriorityFeePerGas,2000000000n);assert.equal(tx.gasPrice,undefined);
 assert.equal(effectivePrice(SELECTED_FEES,base),2000000000n);
});
for(const [name,change] of Object.entries({cap:c=>c.maxFeePerGas='2100000000',tip:c=>c.maxPriorityFeePerGas='1000000000',type:c=>c.type='legacy',gas:c=>c.gas='9000000',chain:c=>c.chainId=1,accessList:c=>c.accessList=[{address:to,storageKeys:[]}],legacyField:c=>c.gasPrice='2000000000'})) {
 test(`mismatched frozen ${name} rejected before signing`,async()=>{const c=structuredClone(SELECTED_FEES);change(c);assert.throws(()=>validateFeeConfiguration(c),/configuration/);await assert.rejects(prepare({config:c}),/configuration/);});
}
test('incompatible pending base fee rejects before signer invocation',async()=>{
 let signed=false;await assert.rejects(prepare({publicClient:makeClient(1n,2000000001n),expectedBaseFee:'2000000001',account:{...actor,signTransaction(){signed=true;}}}),/base fee/);assert.equal(signed,false);
 await assert.rejects(prepare({publicClient:makeClient(1n,base+1n)}),/frozen next-block/);
});
test('equal cap boundary accepted; cap overflow rejected',()=>{assert.equal(effectivePrice(SELECTED_FEES,2000000000n),2000000000n);assert.throws(()=>effectivePrice(SELECTED_FEES,2000000001n),/base fee/);});
for(const [name,change] of Object.entries({cap:t=>t.maxFeePerGas=2100000000n,tip:t=>t.maxPriorityFeePerGas=1000000000n,chain:t=>t.chainId=1,nonce:t=>t.nonce=1,calldata:t=>t.data='0xab',gas:t=>t.gas=7999999n})) {
 test(`incorrect actually signed ${name} rejected`,async()=>{
  const bad={...actor,async signTransaction(t){change(t);return actor.signTransaction(t);}};
  await assert.rejects(prepare({account:bad}),/mismatch/);
 });
}
test('legacy signed envelope rejected even when gasPrice equals 2 gwei',async()=>{
 const s=await actor.signTransaction({type:'legacy',chainId:31337,gas:8000000n,gasPrice:2000000000n,nonce:0,to,value:0n,data:'0x1234'});
 assert.throws(()=>validateSignedFees(s,SELECTED_FEES,expected),/type 2/);
});
test('actual mined fields, base fee, receipt type and effective price checked independently',async()=>{
 const p=await prepare();
 const transaction={...parseTransaction(p.serialized),from:actor.address,hash:p.fee_preflight.signed.transaction_hash,blockHash:hash,blockNumber:19n,gasPrice:2000000000n};
 const receipt={type:'eip1559',transactionHash:transaction.hash,blockHash:hash,blockNumber:19n,effectiveGasPrice:2000000000n};
 const block={hash,number:19n,parentHash:parent,baseFeePerGas:base};
 const validate=(t=transaction,r=receipt,b=block)=>validateFeeObservation({config:SELECTED_FEES,signed:p.fee_preflight.signed,transaction:t,receipt:r,block:b,expected});
 assert.equal(validate().effective_gas_price_wei,'2000000000');
 for(const change of [t=>t.maxFeePerGas++,t=>t.maxPriorityFeePerGas--,t=>t.type='legacy',t=>t.gasPrice--,t=>t.blockHash=parent]){const t={...transaction};change(t);assert.throws(()=>validate(t),/mismatch/);}
 assert.throws(()=>validate(transaction,{...receipt,effectiveGasPrice:1999999999n}),/mismatch/);
 assert.throws(()=>validate(transaction,{...receipt,type:'legacy'}),/identity/);
 assert.throws(()=>validate(transaction,receipt,{...block,baseFeePerGas:base+1n}),/base fee/);
});
test('normalized evidence is key-order independent and rejects altered or incomplete evidence',async()=>{
 const {validateFeeEvidence}=await import('./scope-phase3-fixed-fees.mjs');
 const p=await prepare(),tx={...parseTransaction(p.serialized),from:actor.address,hash:p.fee_preflight.signed.transaction_hash,blockHash:hash,blockNumber:19n,gasPrice:2000000000n};
 const receipt={type:'eip1559',transactionHash:tx.hash,blockHash:hash,blockNumber:19n,effectiveGasPrice:2000000000n};
 const observed=validateFeeObservation({config:SELECTED_FEES,signed:p.fee_preflight.signed,transaction:tx,receipt,
  block:{hash,number:19n,parentHash:parent,baseFeePerGas:base},expected});
 const sorted=x=>Array.isArray(x)?x.map(sorted):x&&typeof x==='object'?Object.fromEntries(Object.keys(x).sort().map(k=>[k,sorted(x[k])])):x;
 const e=sorted({...p.fee_preflight,observed});
 const input={transaction:{from:actor.address.toLowerCase(),to:to.toLowerCase(),nonce:0,data:'0x1234'},receipt,
  preEnvironment:{hash:parent},postEnvironment:{hash,number:19,baseFeePerGas:String(base)}};
 assert.equal(validateFeeEvidence(e,SELECTED_FEES,input),true);
 for(const change of [a=>delete a.signed,a=>a.observed.mined_fields.maxPriorityFeePerGas='1',a=>a.pending_base_fee_wei='1',a=>a.observed.block.parentHash=hash]){
  const copy=structuredClone(e);change(copy);assert.throws(()=>validateFeeEvidence(copy,SELECTED_FEES,input));
 }
});
async function driverFixture(baseFee=base) {
 const {createV2AdapterDriver}=await import('./scope-phase3-v2-driver.mjs');
 const {FIXTURE_ORIGIN}=await import('./scope-phase3-v2-adapter.mjs');
 let raw, submitted=0, tick=0n; const journal=[];
 const client={pollingInterval:4000,getTransactionCount:async()=>0,
  getGasPrice:()=>{throw Error('selected driver queried a recommendation');},
  getBlock:async args=>args.blockHash?{number:19n,hash,parentHash:parent,baseFeePerGas:baseFee}:
   args.blockTag==='latest'?{number:18n,hash:parent,timestamp:1700000018n}:
   {number:19n,parentHash:parent,baseFeePerGas:baseFee},
  waitForTransactionReceipt:async()=>({status:'success',type:'eip1559',transactionHash:(await import('viem')).keccak256(raw),blockHash:hash,blockNumber:19n,gasUsed:21000n,effectiveGasPrice:2000000000n}),
  getTransaction:async()=>({...parseTransaction(raw),from:actor.address,hash:(await import('viem')).keccak256(raw),blockHash:hash,blockNumber:19n,gasPrice:2000000000n})};
 const io={origin:FIXTURE_ORIGIN,inMemory:true,endpoint:'http://127.0.0.1:9999/',publicClient:client,clock:()=>++tick,
  async request(method,params){if(method==='eth_sendRawTransaction'){submitted++;raw=params[0];return (await import('viem')).keccak256(raw);} if(method==='evm_setNextBlockTimestamp')return true;throw Error('unexpected fixture RPC');}};
 const driver=createV2AdapterDriver(io,{config:SELECTED_FEES,expectedBaseFee:String(baseFee),journal:r=>journal.push(r)});
 return {driver,journal,submissions:()=>submitted};
}
test('selected driver signs explicit type 2 without recommendations and records actual fee checks outside timing',async()=>{
 const f=await driverFixture();const result=await f.driver.sendPreparedFixture({binding:{packet:{to,value:'0',data:'0x1234'}},outerNonce:0,caseData:{timestamp:1700001000}});
 assert.equal(f.submissions(),1);assert.equal(result.feeEvidence.observed.receipt_type,'eip1559');
 assert.deepEqual(f.journal.map(r=>r.status),['SIGNED_SELECTED_EIP1559_BEFORE_SUBMISSION','ORIGINAL_MINED_SELECTED_FEE_EVIDENCE']);
 assert.equal(result.executionTimeNs,1n);
});
test('selected driver never broadcasts if actual next-block base fee exceeds the frozen cap',async()=>{
 const f=await driverFixture(2000000001n);
 await assert.rejects(f.driver.sendPreparedFixture({binding:{packet:{to,value:'0',data:'0x1234'}},outerNonce:0,caseData:{timestamp:1700001000}}),/base fee/);
 assert.equal(f.submissions(),0);
});
