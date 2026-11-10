import {validateNodeInfo} from './scope11-owned-anvil.mjs';
import {test} from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {roles} from './paper-fixture-preflight.mjs';
import {proposal,selection,ORDER,CANDIDATE,approval,packetGate,verifyRuntime,verifyReset,verifyOutcome,offlineBindings,ROOT,BASE} from './scope11-experiment.mjs';
const p=proposal(),copy=x=>structuredClone(x);
const f={mode:'SCOPE11_EXPLORATORY_RESEARCH_SIX_ONLY',candidate:CANDIDATE,freeze_id:'fixture-only',order:ORDER};
const grant={...f,max_selected:6,no_retry:true};
test('exact six-action order and explicit approval only',()=>{selection(p);approval(f,grant);for(const change of [undefined,{}, {...grant,mode:'conformance'}, {...grant,freeze_id:'bad'}, {...grant,max_selected:7},{...grant,order:[...ORDER].reverse()}])assert.throws(()=>approval(f,change));for(const order of [ORDER.slice(1),[...ORDER,ORDER[0]],[...ORDER].reverse(),[ORDER[0],...ORDER.slice(0,5)]])assert.throws(()=>selection(p,order));});
test('network, fork, budget and proposal identity fail closed',()=>{for(const edit of [x=>x.chain.host='0.0.0.0',x=>x.chain.fork='https://public.invalid',x=>x.chain.chainId=1,x=>x.retries=1,x=>x.selected_transaction_budget=7,x=>x.proposal_hash='bad']){const x=copy(p);edit(x);assert.throws(()=>selection(x));}});
test('context-matched runtime immutable bindings; wrong owner/hash/template fail',()=>{assert.equal(offlineBindings(p).runtime_predictions,'PASS');const x=copy(p);x.owner=roles().agent.address.toLowerCase(); // Owner is storage, not immutable: constructor setup must separately bind it.
 const wrong=copy(p);wrong.arms.V2.expected_runtime_hashes[p.account]='0x'+'0'.repeat(64);assert.throws(()=>offlineBindings(wrong));
 const context=JSON.parse(readFileSync(`${ROOT}/${BASE}/freeze-001/review/runtime-review-output-002.json`));context.contracts['src/CresnexIntentLockAccountV2.sol'].CresnexIntentLockAccountV2.evm.deployedBytecode.immutableReferences={'999999':[{start:0,length:32}]};assert.throws(()=>offlineBindings(p,context));
 assert.throws(()=>verifyRuntime({a:'bad'},{a:'good'}));});
async function signed(overrides={},who=roles().agent){return who.signTransaction({type:'eip1559',chainId:31337,nonce:0,gas:8000000n,maxFeePerGas:2000000000n,maxPriorityFeePerGas:2000000000n,accessList:[],to:p.account,data:p.pairs[0].transaction.data,value:0n,...overrides});}
test('actual signed selected fields, stale nonces, altered calldata, cap, chain, signer and budget',async()=>{
 await packetGate(await signed(),7,p,'V2',p.pairs[0]);
 for(const change of [{nonce:1},{maxFeePerGas:2000000001n},{maxPriorityFeePerGas:1n},{chainId:1},{data:'0x'},{to:p.recipient},{value:1n},{gas:7000000n},{accessList:[{address:p.account,storageKeys:[]}]}])await assert.rejects(packetGate(await signed(change),7,p,'V2',p.pairs[0]));
 await assert.rejects(packetGate(await signed({},roles().owner),7,p,'V2',p.pairs[0]));await assert.rejects(packetGate(await signed(),8,p,'V2',p.pairs[0]));
});
test('setup creation binding rejects altered owner and stale creation nonce',async()=>{const setup=p.arms.V2.setup[0];const raw=await signed({to:undefined,data:setup.data},roles().owner);await packetGate(raw,0,p,'V2',p.pairs[0]);await assert.rejects(packetGate(await signed({to:undefined,data:setup.data.slice(0,-40)+p.agent.slice(2)},roles().owner),0,p,'V2',p.pairs[0]));});
test('reset requires true acknowledgement and complete protected state equality',()=>{verifyReset({nonces:[0],balance:'1'},{nonces:[0],balance:'1'},true);assert.throws(()=>verifyReset({nonce:0},{nonce:1},true));assert.throws(()=>verifyReset({nonce:0},{nonce:0},false));});
function stateFixture(){const s={nonces:{[p.agent]:0},used:Object.fromEntries(p.pairs.map(x=>[x.manifest.nonce,false])),nonce_storage:Object.fromEntries(p.pairs.map(x=>[x.manifest.nonce,'0x'+'0'.repeat(64)])),native:{[p.agent]:'10000000000000000000000'},block:{number:'7'},agent:[true,false,'0'],storage:{2:p.owner},tokens:{}};for(const t of [p.input,p.output,p.filler])s.tokens[t]={supply:t===p.input?'1000000000000':'0',balances:{[p.account]:t===p.input?'1000000000000':'0',[p.router]:'0',[p.recipient]:'0'},allowances:{router:'0'}};return s;}
test('state oracle catches unsafe economic effects, missing nonce and incorrect rejection labels',()=>{
 const pair=p.pairs[0],before=stateFixture(),after=copy(before);after.nonces[p.agent]=1;after.used[pair.manifest.nonce]=true;after.nonce_storage[pair.manifest.nonce]='0x'+'1'.padStart(64,'0');after.tokens[p.input].balances[p.account]=pair.expected.input_account_balance;after.tokens[p.input].balances[p.router]=pair.expected.router_input;after.tokens[p.output].supply=pair.expected.recipient_output;after.tokens[p.output].balances[p.recipient]=pair.expected.recipient_output;after.native[p.agent]=String(BigInt(before.native[p.agent])-400000n);after.block={number:'8'};
 const receipt={status:'success',gasUsed:200000n,effectiveGasPrice:2n,logs:[{address:p.account}]};verifyOutcome(after,p,pair,receipt,before);
 for(const edit of [x=>x.used[pair.manifest.nonce]=false,x=>x.tokens[p.input].balances[p.account]='1',x=>x.tokens[p.output].balances[p.recipient]='0',x=>x.tokens[p.input].allowances.router='1',x=>x.agent[2]='1',x=>x.storage[2]=p.agent]){const x=copy(after);edit(x);assert.throws(()=>verifyOutcome(x,p,pair,receipt,before));}assert.throws(()=>verifyOutcome(after,p,pair,{...receipt,status:'reverted'},before));
});

test('owned chain configuration rejects forks, missing provenance and wrong hardfork, chain or fees',()=>{const info={forkConfig:{forkUrl:null,forkBlockNumber:null},hardFork:'Cancun',environment:{chainId:31337,baseFee:'0x0',gasLimit:'0x1c9c380'}};assert.equal(validateNodeInfo(info),true);for(const edit of [x=>delete x.forkConfig,x=>x.forkConfig.forkUrl='https://example.invalid',x=>x.forkConfig.forkBlockNumber=1,x=>x.hardFork='Prague',x=>x.environment.chainId=1,x=>x.environment.baseFee='0x1',x=>x.environment.gasLimit='0x1']){const x=copy(info);edit(x);assert.throws(()=>validateNodeInfo(x));}});
