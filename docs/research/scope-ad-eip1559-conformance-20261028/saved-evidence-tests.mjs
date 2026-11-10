// Only corrupt in-memory copies of preserved actual observations; never sends RPC.
import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {validateResult,runBridge,ACTUAL} from '../../../web/scripts/scope-phase3-comparative-bridge.mjs';
const load=p=>JSON.parse(readFileSync(new URL(p,import.meta.url),'utf8'));
const request=load('./freeze-001/request.json'), result=load('./live-001/result.json'),environment=load('./live-001/environment.json');
test('saved actual four-call diagnostics pass after canonical JSON serialization',()=>{assert.equal(validateResult(request,result,ACTUAL),true);});
const changes={maxFee:r=>r.records[0].fee_evidence.observed.mined_fields.maxFeePerGas='2100000000',
 maxPriority:r=>r.records[0].fee_evidence.signed.fields.maxPriorityFeePerGas='1',
 type:r=>r.records[0].raw.receipt.type='legacy',
 effectivePrice:r=>r.records[0].raw.receipt.effectiveGasPrice='1999999999',
 baseFee:r=>r.records[0].fee_evidence.observed.block.baseFeePerGas='3000000000',
 envelope:r=>r.records[0].fee_evidence.signed.serialized='0xf8',
 missing:r=>delete r.records[0].fee_evidence,
 nonce:r=>r.records[0].raw.transaction.nonce=1,
 reset:r=>r.records[0].reset.used_nonces[Object.keys(r.records[0].reset.used_nonces)[0]]=true};
for(const [name,change] of Object.entries(changes))test(`reject actual evidence corruption: ${name}`,()=>{const x=structuredClone(result);change(x);assert.throws(()=>validateResult(request,x,ACTUAL));});
test('successful conformance and its approval cannot authorize research pilot',async()=>{
 let prepared=0;
 await assert.rejects(runBridge({request,environment,mode:'paired-pilot',grant:result.approval,conformance:result,
  factory:{origin:ACTUAL,prepare(){prepared++;throw Error('not authorized');}}}),/approval/);
 assert.equal(prepared,0);
});
