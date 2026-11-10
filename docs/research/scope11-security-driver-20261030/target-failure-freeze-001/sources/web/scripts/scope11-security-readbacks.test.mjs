import test from 'node:test';
import assert from 'node:assert/strict';
import {decodeFunctionData,encodeFunctionResult} from 'viem';
import {readSecuritySnapshot} from './scope11-security-readbacks.mjs';
import {securityPlan,accountABI,tokenABI} from './scope11-security-sequence.mjs';
import {syntheticSecurityBatch} from './scope11-security-sequence-fixtures.mjs';
const p=securityPlan(),batch=await syntheticSecurityBatch();
function fakeSession(snapshot,{badCanonical=false,partialEmpty=false}={}){
 const s=snapshot.protected,calls=[],block={...snapshot.block,number:BigInt(snapshot.block.number),timestamp:BigInt(snapshot.block.timestamp)};
 const request=async(method,args)=>{calls.push({method,args});const tag=args.at(-1);assert.deepEqual(tag,{blockHash:block.hash,requireCanonical:true});
  if(method==='eth_getBalance')return '0x'+BigInt(snapshot.native[args[0]]).toString(16);
  if(method==='eth_getTransactionCount')return '0x'+s.nonces[args[0]].toString(16);
  if(method==='eth_getStorageAt')return snapshot.storage[args[0]][args[1]];
  if(method==='eth_getCode')return '0x6000'; // deliberately synthetic code; live hash gate must reject it
  assert.equal(method,'eth_call');const a=args[0].to,abi=a===p.roles.account?accountABI:tokenABI,{functionName:n,args:fnargs=[]}=decodeFunctionData({abi,data:args[0].data});let value;
  if(a===p.roles.account){
   if(n==='owner'||n==='pendingOwner'||n==='paused')value=s[n];
   else if(n==='phase4Validator')value=s.validator;
   else if(n==='quarantineThreshold')value=BigInt(s.threshold);
   else if(n==='agents')value=[s.registered,s.quarantined,BigInt(s.strikes)];
   else if(n==='usedNonces')value=s.used[String(fnargs[0])];
   else if(n==='violations'){const v=s.evidence[fnargs[0]];value=v?[v.intentDigest,v.agent,v.code,v.module,v.callsHash,v.evidenceHash,BigInt(v.strikeCount),v.quarantined,BigInt(v.blockNumber),BigInt(v.timestamp)]:['0x'+'0'.repeat(64),'0x'+'0'.repeat(40),partialEmpty?1:0,0,'0x'+'0'.repeat(64),'0x'+'0'.repeat(64),0n,false,0n,0n];}
   else throw Error('unexpected account getter');
  }else {if(n==='totalSupply')value=BigInt(s.tokens[a].supply);else if(n==='balanceOf')value=BigInt(s.tokens[a].balances[fnargs[0].toLowerCase()]);else if(n==='allowance')value=BigInt(s.tokens[a].allowances[fnargs[0].toLowerCase()+'/'+fnargs[1].toLowerCase()]);else throw Error('unexpected token getter');}
  return encodeFunctionResult({abi,functionName:n,result:value});
 };
 return {calls,request,client:{getBlock:async q=>q.blockHash?block:{...block,hash:badCanonical?'0x'+'f'.repeat(64):block.hash}}};
}
test('canonical block-pinned readbacks decode token/getter/nonce/record/raw-storage projection',async()=>{for(const snapshot of [batch[0].initial,batch[4].observations[2].observation.post,batch[4].observations[3].observation.post]){const session=fakeSession(snapshot);const got=await readSecuritySnapshot(session,{blockHash:snapshot.block.hash});assert.deepEqual(got.protected,snapshot.protected);assert.deepEqual(got.storage,snapshot.storage);assert.deepEqual(got.native,snapshot.native);assert.ok(session.calls.every(c=>c.args.at(-1).requireCanonical===true));}});
test('missing block, canonical change, partial empty record and read failure reject snapshot',async()=>{const s=batch[0].initial;await assert.rejects(readSecuritySnapshot(fakeSession(s),{}));await assert.rejects(readSecuritySnapshot(fakeSession(s,{badCanonical:true}),{blockHash:s.block.hash}),/canonical/);await assert.rejects(readSecuritySnapshot(fakeSession(s,{partialEmpty:true}),{blockHash:s.block.hash}),/partially/);const session=fakeSession(s);session.request=async()=>{throw Error('RPC failure');};await assert.rejects(readSecuritySnapshot(session,{blockHash:s.block.hash}),/RPC failure/);});
