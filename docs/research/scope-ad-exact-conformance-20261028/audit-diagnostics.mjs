// Read-only audit of saved RPC diagnostics. Constructs no client or transport.
import { readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import assert from 'node:assert/strict';
import { parseTransaction, recoverTransactionAddress, keccak256, decodeFunctionData, decodeFunctionResult } from '../../../web/node_modules/viem/_esm/index.js';
const root = fileURLToPath(new URL('../../../', import.meta.url));
const dir = fileURLToPath(new URL('./', import.meta.url));
const load = p => JSON.parse(readFileSync(p, 'utf8'));
const req = load(root+'docs/research/scope-comparative-bridge-20261028/freeze-002/request.json');
const result = load(dir+'attempt-002/result.json');
const journal = readFileSync(dir+'attempt-002/raw-journal.jsonl','utf8').trim().split('\n').map(JSON.parse);
const checks = [], setup = [], evidence = {};
const check = (name, fn) => { fn(); checks.push({ name, status: 'PASS' }); };
const lower = x => typeof x === 'string' && x.startsWith('0x') ? x.toLowerCase() : x;
const plain = x => JSON.parse(JSON.stringify(x,(_,v)=>typeof v==='bigint'?String(v):v));
for (const arm of ['A','D']) {
 const id=`legitimate/c0/AD/${arm}`, f=req.fixtures[arm];
 const rows=journal.filter(r=>r.trial_id===id && r.transport).map(r=>r.transport);
 const started=rows.filter(r=>r.lifecycle==='OWNED_LOCAL_ANVIL_STARTED'), stopped=rows.filter(r=>r.lifecycle==='OWNED_LOCAL_ANVIL_STOPPED');
 check(`${arm}: owned loopback-only lifecycle and shutdown`,()=>{
  assert.equal(started.length,1); assert.equal(stopped.length,1); assert.equal(started[0].pid,stopped[0].pid); assert.equal(stopped[0].exitCode,0);
  const s=started[0], u=new URL(s.endpoint); assert.equal(u.hostname,'127.0.0.1'); assert.equal(u.protocol,'http:');
  assert.ok(s.listeners.length===1 && s.listeners[0].includes(`127.0.0.1:${u.port}`) && s.listeners[0].includes(`pid=${s.pid},`));
  assert.ok(!s.args.some(a=>a.startsWith('--fork'))); assert.equal(s.nodeInfo.forkConfig.forkUrl,null);
  assert.equal(s.nodeInfo.environment.chainId,31337); assert.equal(s.nodeInfo.hardFork,'Cancun');
 });
 check(`${arm}: no fork reset and exact chain ID`,()=>{
  const resets=rows.filter(r=>r.method==='anvil_reset'); assert.equal(resets.length,1); assert.deepEqual(resets[0].params,[]);
  for(const r of rows.filter(r=>r.method==='eth_chainId'))assert.equal(r.result,'0x7a69');
 });
 const heads=rows.filter(r=>r.method==='eth_getBlockByNumber' && r.result?.number==='0x12');
 check(`${arm}: frozen initial block header`,()=>{
  assert.ok(heads.length); const b=heads.at(-1).result;
  assert.deepEqual({number:18,timestamp:Number(BigInt(b.timestamp)),hash:b.hash,gasLimit:String(BigInt(b.gasLimit)),baseFeePerGas:String(BigInt(b.baseFeePerGas)),miner:b.miner.toLowerCase(),mixHash:b.mixHash},req.headers[arm].initial);
 });
 const seenCode=new Set();
 check(`${arm}: all deployed runtime hashes`,()=>{
  for(const r of rows.filter(r=>r.method==='eth_getCode')) { const address=r.params[0].toLowerCase(); assert.equal(keccak256(r.result),f.runtimeHashes[address]); seenCode.add(address); }
  assert.equal(seenCode.size,Object.keys(f.runtimeHashes).length);
 });
 const sends=rows.filter(r=>r.method==='eth_sendRawTransaction');
 const receipts=new Map(rows.filter(r=>r.method==='eth_getTransactionReceipt' && r.result).map(r=>[r.result.transactionHash,r.result]));
 check(`${arm}: exactly 18 successful deterministic owner setup transactions; no agent action`,()=>{
  assert.equal(sends.length,18); assert.equal(receipts.size,18);
  for(let i=0;i<sends.length;i++) {
   const r=sends[i], tx=parseTransaction(r.params[0]), expected=f.transactions[i], receipt=receipts.get(r.result);
   assert.equal(tx.nonce,i); assert.equal(tx.chainId,31337); assert.equal(tx.data ?? '0x',expected.data);
   assert.equal(lower(tx.to),expected.to ?? undefined); assert.equal(tx.value,undefined); // viem represents serialized zero as undefined.
   assert.equal(keccak256(r.params[0]),r.result); assert.equal(receipt.status,'0x1');
   if(expected.expectedAddress)assert.equal(receipt.contractAddress.toLowerCase(),expected.expectedAddress);
   setup.push({purpose:'EXCLUDED_SETUP_NOT_ACTION_NOT_RESEARCH',trial_id:id,owner_nonce:i,transaction_hash:r.result,gas_used:String(BigInt(receipt.gasUsed)),effective_gas_price_wei:String(BigInt(receipt.effectiveGasPrice)),block_number:Number(BigInt(receipt.blockNumber))});
  }
 });
 for(const r of sends) assert.equal((await recoverTransactionAddress({serializedTransaction:r.params[0]})).toLowerCase(),f.owner);
 checks.push({name:`${arm}: all setup signatures recover to disposable owner`,status:'PASS'});
 const accountName=arm==='A'?'SignatureOnlyAccount':'CresnexIntentLockAccountV2';
 const abi=load(root+`contracts/out/${accountName}.sol/${accountName}.json`).abi;
 const tokenAbi=load(root+'contracts/out/MockERC20.sol/MockERC20.json').abi;
 const reads=new Map();
 for(const r of rows.filter(r=>r.method==='eth_call')) {
  const p=r.params[0], address=p.to.toLowerCase(), selectedAbi=address===f.account?abi:tokenAbi;
  const data=p.data??p.input;
  const d=decodeFunctionData({abi:selectedAbi,data});
  const v=decodeFunctionResult({abi:selectedAbi,functionName:d.functionName,data:r.result});
  const key=JSON.stringify([address,d.functionName,...(d.args??[]).map(a=>typeof a==='bigint'?String(a):lower(a))]);
  if(reads.has(key))assert.deepEqual(plain(v),reads.get(key));
  reads.set(key,plain(v));
 }
 const read=(address,name,...args)=>reads.get(JSON.stringify([address,name,...args]));
 check(`${arm}: applicable owner and unused selected intent nonces`,()=>{
  assert.equal(lower(read(f.account,'owner')),f.owner);
  for(const d of req.exact_d_inputs)assert.equal(read(f.account,'usedNonces',d.caseData.nonce),false);
 });
 check(`${arm}: complete declared token balances and allowances`,()=>{
  const holders=[...new Set([f.owner,f.agent,f.account,...req.exact_d_inputs.flatMap(d=>d.caseData.calls.map(c=>c.recipient))])];
  for(const token of f.tokens)for(const h of holders) {
   assert.equal(read(token,'balanceOf',h),h===f.account?f.initial_token_balance:'0');
   if(h!==f.account)assert.equal(read(token,'allowance',f.account,h),'0');
  }
 });
 check(`${arm}: initial outer nonces, balances and no pending transactions`,()=>{
  for(const name of ['owner','agent','account']) {
   const rs=rows.filter(r=>r.method==='eth_getBalance' && r.params[0].toLowerCase()===f[name]);
   assert.ok(rs.length); for(const r of rs)assert.equal(String(BigInt(r.result)),f.native[name]);
  }
  for(const name of ['owner','agent']) {
   const rs=rows.filter(r=>r.method==='eth_getTransactionCount' && r.params[0].toLowerCase()===f[name]);
   assert.ok(rs.length); const latest=rs.at(-1);assert.equal(Number(BigInt(latest.result)),name==='owner'?18:0);
  }
 });
 if(arm==='A')check('A: 16 raw account storage slots unchanged through verified snapshot/revert',()=>{
  const storage=new Map(); for(const r of rows.filter(r=>r.method==='eth_getStorageAt')) {
   const k=r.params[1];if(storage.has(k))assert.equal(r.result,storage.get(k));storage.set(k,r.result);
  }assert.equal(storage.size,16);
  assert.equal(rows.filter(r=>r.method==='evm_snapshot').length,1);
  assert.deepEqual(rows.filter(r=>r.method==='evm_revert').map(r=>r.result),[true]);
 });
 else check('D: named authorization/containment storage and no action snapshot',()=>{
  assert.deepEqual(read(f.account,'agents',f.agent),[true,false,'0']);
  assert.equal(read(f.account,'paused'),false);assert.equal(read(f.account,'quarantineThreshold'),'3');
  assert.equal(lower(read(f.account,'pendingOwner')),req.d_authorization_configuration.pendingOwner);
  assert.equal(lower(read(f.account,'phase4Validator')),req.d_authorization_configuration.validator);
  assert.equal(rows.filter(r=>r.method==='evm_snapshot').length,0);
 });
 evidence[arm]={prepared_context:'legitimate/c0',chain_started:true,chain_stopped:true,code_hashes_verified:seenCode.size,setup_receipts:18,selected_action_receipts:0,
  observed_rpc_gas_prices_wei:rows.filter(r=>r.method==='eth_gasPrice').map(r=>String(BigInt(r.result))),
  initial_header:req.headers[arm].initial,storage_scope:arm==='A'?'16 raw slots plus named/nonces/token storage':'named authorization/agent/nonces/token storage; no raw slot sweep'};
}
check('fixed enrollment, truthful exclusions and research collector disabled',()=>{
 assert.equal(result.mode,'selected-input-conformance');assert.equal(result.status,'FAILED_OR_EXCLUDED');assert.equal(result.error,'frozen gas price mismatch');
 assert.equal(result.records.length,0);assert.equal(result.excluded.length,4);assert.equal(result.enrolled_trials,4);assert.equal(result.PEC_complete,null);assert.equal(result.NE_whole_program_predicates,null);assert.equal(result.scientific_endpoint_accepted,false);
 for(const p of ['docs/research/scope-phase3/offline-config.json','docs/research/scope-baseline-preparation/config.json']) {const c=load(root+p);assert.equal(c.measurement_authorized,false);assert.equal(c.live_collection_supported,false);assert.equal(c.candidate_commit,null);}
});
const report={purpose:'INDEPENDENT_AUDIT_OF_FAILED_DIAGNOSTIC_SETUP_NOT_RESEARCH',audit_status:'PASS',live_conformance_status:'BLOCKED_BEFORE_SELECTED_ACTION',checks,evidence,
 selected_actions_sent:0,excluded_selected_trials:4,successful_setup_receipts:setup.length,complete_PEC:null,whole_program_NE:null,
 discrepancy:{frozen_transaction_gas_price_wei:req.chain.gas_price_wei,actual_A_rpc_gas_price_wei:evidence.A.observed_rpc_gas_prices_wei.at(-1),reason:'The runtime checks dynamic RPC recommendation against a fixed frozen transaction fee; setup changes base fees.'}};
writeFileSync(dir+'diagnostic-audit.json',JSON.stringify(report,null,2)+'\n',{flag:'wx'});
writeFileSync(dir+'excluded-setup-receipts.json',JSON.stringify(setup,null,2)+'\n',{flag:'wx'});
console.log(`${checks.length} diagnostic integrity checks passed; live action conformance remains blocked.`);
