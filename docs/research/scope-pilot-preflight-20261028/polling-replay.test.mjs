// Synthetic logical-clock replay of the pinned Viem implementation. No RPC transport,
// process, signing, Anvil chain or research transaction is created.
import test from 'node:test';
import assert from 'node:assert/strict';
import {waitForTransactionReceipt} from '../../../web/node_modules/viem/_esm/actions/public/waitForTransactionReceipt.js';
import {TransactionReceiptNotFoundError} from '../../../web/node_modules/viem/_esm/errors/transaction.js';
const hash='0x'+'11'.repeat(32),sender='0x'+'22'.repeat(20);
const drain=async()=>{for(let i=0;i<20;i++)await new Promise(r=>setImmediate(r));};
async function replay(t,minedAt,uid){
 t.mock.timers.enable({apis:['setTimeout']});
 let now=0,firstReceipt=true,resolvedAt=null;const events=[];
 const receipt={transactionHash:hash,blockNumber:19n,status:'success'};
 const client={uid,chain:undefined,pollingInterval:4000,transport:{type:'custom'},
  async getTransactionReceipt(){events.push({at:now,method:'receipt',available:!firstReceipt&&now>=minedAt});
   if(firstReceipt || now<minedAt){firstReceipt=false;throw new TransactionReceiptNotFoundError({hash});}return receipt;},
  async getBlockNumber(){const n=now>=minedAt?19n:18n;events.push({at:now,method:'blockNumber',number:Number(n)});return n;},
  async getTransaction(){events.push({at:now,method:'transaction',mined:now>=minedAt});return {hash,blockNumber:now>=minedAt?19n:null,from:sender,to:sender,nonce:0,value:0n,input:'0x'};},
  async getBlock(){events.push({at:now,method:'historicalBlock'});return {transactions:[]};}};
 const promise=waitForTransactionReceipt(client,{hash}).then(r=>{resolvedAt=now;return r;});
 await drain();
 const advance=async ms=>{now+=ms;t.mock.timers.tick(ms);await drain();};
 return {events,promise,advance,resolvedAt:()=>resolvedAt};
}
test('A-like initial receipt miss resolves in the initial callback when block 19 is already observed',async t=>{
 const r=await replay(t,0,'offline-replay-A');assert.equal(r.resolvedAt(),0);assert.equal((await r.promise).blockNumber,19n);
 assert.deepEqual(r.events.filter(e=>e.method==='blockNumber').map(e=>e.number),[19]);
 t.mock.timers.reset();
});
for(const minedAt of [20,3990])test(`D-like receipt resolves at 4000 ms even if mining becomes visible at ${minedAt} ms`,async t=>{
 const r=await replay(t,minedAt,`offline-replay-D-${minedAt}`);assert.equal(r.resolvedAt(),null);
 assert.deepEqual(r.events.filter(e=>e.method==='blockNumber').map(e=>e.number),[18]);
 const count=r.events.length;await r.advance(3999);assert.equal(r.events.length,count);assert.equal(r.resolvedAt(),null);
 await r.advance(1);assert.equal(r.resolvedAt(),4000);assert.equal((await r.promise).blockNumber,19n);
 assert.deepEqual(r.events.filter(e=>e.method==='blockNumber').map(e=>[e.at,e.number]),[[0,18],[4000,19]]);
 t.mock.timers.reset();
});
