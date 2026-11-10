import {test} from 'node:test';
import assert from 'node:assert/strict';
import {roles} from './paper-fixture-preflight.mjs';
import {proposal} from './scope11-experiment.mjs';
import {setupAuthorizer,validateGrant,ACCEPTED} from './scope11-setup-conformance.mjs';
const p=proposal();
const f={mode:'SETUP_CONFORMANCE_ONLY',accepted_freeze:ACCEPTED,activation_hash:'fixture',arms:['V2','V1.1'],max_setup_transactions:14,max_selected_transactions:0};
const grant={...f,approved:true,no_rebroadcast:true};
async function sign(step,account=roles().owner){return account.signTransaction({type:'eip1559',chainId:31337,nonce:step.owner_nonce,gas:8000000n,maxFeePerGas:2000000000n,maxPriorityFeePerGas:2000000000n,accessList:[],to:step.to,data:step.data,value:0n});}
test('setup-only gate accepts exact seven transactions per implementation and rejects eighth',async()=>{for(const arm of ['V2','V1.1']){const gate=setupAuthorizer(p,arm);for(const step of p.arms[arm].setup)await gate.authorize(await sign(step));assert.equal(gate.count,7);await assert.rejects(gate.authorize(await sign(p.arms[arm].setup[0])),/forbidden/);}});
test('selected action rejected even at setup slot zero, no authorization consumed',async()=>{const gate=setupAuthorizer(p,'V2');const raw=await roles().agent.signTransaction({...p.pairs[0].transaction,gas:8000000n,maxFeePerGas:2000000000n,maxPriorityFeePerGas:2000000000n,value:0n});await assert.rejects(gate.authorize(raw));assert.equal(gate.count,0);});
test('duplicate, wrong order, arm or signed fees fail closed',async()=>{const gate=setupAuthorizer(p,'V2'),raw=await sign(p.arms.V2.setup[0]);await gate.authorize(raw);await assert.rejects(gate.authorize(raw));assert.equal(gate.count,1);assert.throws(()=>setupAuthorizer(p,'B'));const other=setupAuthorizer(p,'V2');await assert.rejects(other.authorize(await sign(p.arms['V1.1'].setup[0])));});
test('missing, expanded or wrong-purpose grants rejected',()=>{validateGrant(f,grant);for(const change of [null,{}, {...grant,mode:'research'}, {...grant,max_selected_transactions:6},{...grant,max_setup_transactions:15},{...grant,activation_hash:'wrong'},{...grant,approved:false},{...grant,arms:['V2']}])assert.throws(()=>validateGrant(f,change));});
