// All transport, clock, mining visibility and state responses below are offline fixtures.
import {test} from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {keccak256,decodeFunctionData,encodeFunctionResult} from 'viem';
import {submitAndConfirmSetup,verifySetupReceipt,validateSetupEvidence,SetupSubmissionLedger} from './scope11-setup-receipts.mjs';
import {proposal,ROOT,BASE,verifyReset} from './scope11-experiment.mjs';
import {execute as disabledExecute} from './scope11-experiment-setup-v2.mjs';
const p=proposal(),copy=x=>structuredClone(x),rows=readFileSync(`${ROOT}/docs/research/scope11-anvil-evaluation-20261029/run-001/1-V2-rpc.jsonl`,'utf8').trim().split('\n').map(JSON.parse);
const accountABI=JSON.parse(readFileSync(`${ROOT}/${BASE}/freeze-001/artifacts/CresnexIntentLockAccountV2.json`)).abi,tokenABI=JSON.parse(readFileSync(`${ROOT}/${BASE}/freeze-001/artifacts/MockERC20.json`)).abi;
function fixture(index=0){
 const submits=rows.filter(x=>x.method==='eth_sendRawTransaction');const raw=submits[index].params[0],hash=keccak256(raw);
 const receipt=copy(rows.find(x=>x.method==='eth_getTransactionReceipt'&&x.params[0]===hash&&x.result).result);
 const block=copy(rows.find(x=>x.method==='eth_getBlockByHash'&&x.params[0]===receipt.blockHash).result);
 const tx=copy(rows.find(x=>x.method==='eth_getTransactionByHash'&&x.params[0]===hash).result);
 const codes=Object.fromEntries(rows.filter(x=>x.method==='eth_getCode').map(x=>[x.params[0].toLowerCase(),x.result]));
 let ns=0n,sends=0,queries=0;const ledger=new SetupSubmissionLedger(),saved=[];
 const f={raw,hash,receipt,block,tx,index,codes,ledger,saved,clock:()=>ns,advance:n=>ns+=BigInt(n),sends:()=>sends,queries:()=>queries};
 f.request=async(method,args)=>{ns+=100000n;
  if(method==='eth_chainId')return '0x7a69';if(method==='eth_getBlockByHash'||method==='eth_getBlockByNumber')return copy(f.block);if(method==='eth_getTransactionByHash')return copy(f.tx);
  if(method==='eth_getTransactionCount')return args[0]===p.account?'0x2':`0x${(index+1).toString(16)}`;
  if(method==='eth_getCode')return f.codes[args[0]];
  if(method==='eth_call'){const abi=args[0].to===p.account?accountABI:tokenABI,call=decodeFunctionData({abi,data:args[0].data});const values={owner:p.owner,phase4Validator:p.validator,pendingOwner:'0x'+'0'.repeat(40),paused:false,quarantineThreshold:3n,balanceOf:1000000000000n,agents:[true,false,0n]};return encodeFunctionResult({abi,functionName:call.functionName,result:values[call.functionName]});}
  throw Error('unexpected offline RPC '+method);
 };
 f.verify=(rawReceipt,control)=>verifySetupReceipt({rawReceipt,raw,p,arm:'V2',index,request:f.request,accountABI,tokenABI,control});
 f.options={raw,slot:`owner/${index}`,ledger,submit:async bytes=>{sends++;assert.equal(bytes,raw);return hash;},query:async q=>{queries++;assert.equal(q,hash);ns+=100000n;return copy(f.receipt);},verify:(...a)=>f.verify(...a),clock:f.clock,sleep:async ms=>{ns+=BigInt(ms)*1000000n;},record:e=>saved.push(e)};return f;
}
for(const [name,nulls]of [['immediate',0],['delayed',1],['multiple nulls',3]])test(`${name} original receipt is confirmed without resubmission`,async()=>{
 const f=fixture();let n=0;const original=f.options.query;f.options.query=async hash=>n++<nulls?null:original(hash);
 const result=await submitAndConfirmSetup(f.options);assert.equal(f.sends(),1);assert.equal(result.evidence.status,'CONFIRMED');assert.equal(result.evidence.transaction_hash,f.hash);assert.equal(result.evidence.setup_timing.polls.length,nulls+1);assert.equal(result.evidence.setup_timing.waits.length,nulls);assert.ok(result.evidence.setup_timing.waits.every(x=>BigInt(x.elapsed_ns)>=25000000n));validateSetupEvidence(result.evidence);
});
test('replays saved null-then-visible selected observation as setup visibility fixture',async()=>{const f=fixture();const states=rows.filter(x=>x.method==='eth_getTransactionReceipt'&&x.params[0]==='0x9b9494a73e5129bb0c534dcc76c6d425b8084d6434047ff94717a11973e839e3').map(x=>x.result!==null);let i=0;f.options.query=async()=>states[i++]?f.receipt:null;const r=await submitAndConfirmSetup(f.options);assert.equal(r.evidence.setup_timing.polls.length,2);assert.equal(f.sends(),1);});
test('RPC failure retains original submitted hash and prevents any second submission',async()=>{
 const f=fixture();f.options.query=async()=>{throw Error('controlled receipt RPC failure');};await assert.rejects(submitAndConfirmSetup(f.options),e=>{assert.equal(e.setupEvidence.status,'SUBMITTED_BUT_INCOMPLETELY_OBSERVED');assert.equal(e.setupEvidence.transaction_hash,f.hash);assert.equal(e.setupEvidence.setup_timing.failures.at(-1).classification,'SUBMITTED_BUT_INCOMPLETELY_OBSERVED');return true;});
 await assert.rejects(submitAndConfirmSetup(f.options),/duplicate/);assert.equal(f.sends(),1);assert.equal(f.saved.length,1);
});
test('persistent null receipts exhaust original acknowledgement deadline, no resend',async()=>{const f=fixture();f.options.query=async()=>null;await assert.rejects(submitAndConfirmSetup(f.options),e=>{assert.equal(e.setupEvidence.status,'TIMED_OUT');assert.equal(e.setupEvidence.transaction_hash,f.hash);assert.ok(e.setupEvidence.observations.every(x=>x.state==='PENDING_RECEIPT_OBSERVATION'));assert.ok(e.setupEvidence.setup_timing.waits.every(x=>x.overall_deadline_ns==='10000000000'));return true;});assert.equal(f.sends(),1);});
test('hung receipt RPC times out and retains incomplete telemetry',async()=>{const f=fixture();f.options.query=async()=>new Promise(()=>{});await assert.rejects(submitAndConfirmSetup(f.options),e=>{assert.equal(e.setupEvidence.status,'TIMED_OUT');assert.match(e.setupEvidence.error,/RPC timeout/);return true;});assert.equal(f.sends(),1);});
test('confirmed failed deployment is distinct from pending or timeout',async()=>{const f=fixture();f.receipt.status='0x0';f.receipt.contractAddress=null;await assert.rejects(submitAndConfirmSetup(f.options),e=>{assert.equal(e.setupEvidence.status,'FAILED_RECEIPT');assert.equal(e.setupEvidence.receipt.status,'0x0');return true;});});
for(const [name,edit]of Object.entries({runtime:f=>f.codes[p.account]='0x00',validator:f=>f.codes[p.validator]='0x00',receiptHash:f=>f.receipt.transactionHash='0x'+'11'.repeat(32),blockHash:f=>f.block.hash='0x'+'22'.repeat(32),blockNumber:f=>f.block.number='0x2',receiptBlock:f=>f.receipt.blockNumber='0x2',address:f=>f.receipt.contractAddress=p.agent,nonce:f=>f.tx.nonce='0x1',fees:f=>f.tx.maxFeePerGas='0x1',chain:f=>{const original=f.request;f.request=(m,a)=>m==='eth_chainId'?Promise.resolve('0x1'):original(m,a);}}))test(`reject ${name} mismatched setup evidence`,async()=>{const f=fixture();edit(f);await assert.rejects(submitAndConfirmSetup(f.options),e=>{assert.notEqual(e.setupEvidence.status,'CONFIRMED');assert.equal(e.setupEvidence.expected_transaction_hash,f.hash);return true;});assert.equal(f.sends(),1);});
test('subsequent mint and agent invariants verify saved setup receipts',async()=>{for(const i of [5,6]){const f=fixture(i);const r=await submitAndConfirmSetup(f.options);assert.equal(r.evidence.status,'CONFIRMED');}});
test('incorrect authorization and mint state fail confirmation',async()=>{for(const i of [0,5,6]){const f=fixture(i),original=f.request;f.request=async(m,a)=>{if(m==='eth_call'){const abi=a[0].to===p.account?accountABI:tokenABI,{functionName}=decodeFunctionData({abi,data:a[0].data});if(functionName==='owner')return encodeFunctionResult({abi,functionName,result:p.agent});if(functionName==='balanceOf')return encodeFunctionResult({abi,functionName,result:0n});if(functionName==='agents')return encodeFunctionResult({abi,functionName,result:[false,false,0n]});}return original(m,a);};await assert.rejects(submitAndConfirmSetup(f.options));}});
test('missing receipts, validation proof or timestamps cannot be promoted to confirmed',async()=>{const f=fixture();const {evidence}=await submitAndConfirmSetup(f.options);for(const edit of [e=>e.receipt=null,e=>e.validation=null,e=>e.setup_timing.polls=[],e=>e.validation_end_ns=null]){const e=copy(evidence);edit(e);assert.throws(()=>validateSetupEvidence(e));}assert.throws(()=>verifyReset({nonce:0},{nonce:1},true));assert.throws(()=>verifyReset({}, {},false));});
test('persistence failure retains full evidence and prevents resubmission',async()=>{const f=fixture();f.options.record=()=>{throw Error('disk failure');};await assert.rejects(submitAndConfirmSetup(f.options),e=>{assert.equal(e.setupEvidence.status,'PERSISTENCE_FAILED');assert.equal(e.setupEvidence.transaction_hash,f.hash);return true;});await assert.rejects(submitAndConfirmSetup(f.options),/duplicate/);assert.equal(f.sends(),1);});
test('wrong acknowledgement or uncertain broadcast never triggers another send',async()=>{for(const fail of [false,true]){const f=fixture();f.options.submit=async()=>{if(fail)throw Error('submission connection lost');return '0x'+'11'.repeat(32);};await assert.rejects(submitAndConfirmSetup(f.options),e=>{assert.equal(e.setupEvidence.expected_transaction_hash,f.hash);assert.notEqual(e.setupEvidence.status,'UNSENT');return true;});await assert.rejects(submitAndConfirmSetup(f.options),/duplicate/);}});
test('nonmonotonic clocks fail closed and preserve hash',async()=>{const f=fixture();f.options.query=async()=>{f.advance(-1n);return null;};await assert.rejects(submitAndConfirmSetup(f.options),e=>{assert.equal(e.setupEvidence.expected_transaction_hash,f.hash);assert.match(e.message,/nonmonotonic/);return true;});});
test('successor execution is independently disabled before any lifecycle call',async()=>{await assert.rejects(disabledExecute(),/execution disabled/);});
test('selected measurement block, setup signed fields and legacy frozen sources are byte-identical',()=>{
 const old=readFileSync(`${ROOT}/web/scripts/scope11-experiment.mjs`,'utf8'),next=readFileSync(`${ROOT}/web/scripts/scope11-experiment-setup-v2.mjs`,'utf8');
 const selected=s=>s.slice(s.indexOf("   timeline=new Timeline"),s.indexOf("   // Transaction-bound bounded call tracer"));assert.ok(selected(old).length>1000);assert.equal(selected(next),selected(old));
 const signer=s=>s.split('\n').find(l=>l.includes('const raw=await owner.signTransaction'));assert.equal(signer(next),signer(old));
 const manifest=JSON.parse(readFileSync(`${ROOT}/docs/research/scope11-anvil-evaluation-20261029/experiment-freeze-001/MANIFEST.json`));
 // Original file hash verification uses SHA-256 in the external preservation check.
 assert.equal(manifest.candidate,'9cf8cdbfe0389bcd26dd596f4acd1393c444a81f0eb30a93afe3503a8b5b1bc8');
});
test('no-progress wakeups, late validation and absent verification fail closed',async()=>{
 for(const mode of ['no-progress','late-validation','missing-verification']){const f=fixture();if(mode==='no-progress'){f.options.query=async()=>null;f.options.sleep=async()=>{};}if(mode==='late-validation')f.options.verify=async()=>{f.advance(10000000001n);return {status:'PASS'};};if(mode==='missing-verification')f.options.verify=async()=>null;
  await assert.rejects(submitAndConfirmSetup(f.options),e=>{assert.notEqual(e.setupEvidence.status,'CONFIRMED');assert.equal(e.setupEvidence.expected_transaction_hash,f.hash);return true;});assert.equal(f.sends(),1);
 }
});

test('all seven deterministic setup steps pass receipt and deployment invariants offline',async()=>{for(let i=0;i<7;i++){const f=fixture(i);const result=await submitAndConfirmSetup(f.options);assert.equal(result.evidence.status,'CONFIRMED');assert.equal(f.sends(),1);}});
test('noncanonical blocks or missing transaction inclusion fail closed',async()=>{for(const canonical of [false,true]){const f=fixture(),original=f.request;f.request=async(m,a)=>{const r=await original(m,a);if(m==='eth_getBlockByNumber'&&canonical)r.hash='0x'+'33'.repeat(32);if(m==='eth_getBlockByHash'&&!canonical)r.transactions=[];return r;};await assert.rejects(submitAndConfirmSetup(f.options),/noncanonical|inclusion/);}});
