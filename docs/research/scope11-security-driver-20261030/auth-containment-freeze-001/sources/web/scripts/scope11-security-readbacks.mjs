// Read-only projection builder for injected sessions. No transport or launch API.
import {keccak256} from 'viem';
import {securityPlan,accountABI,tokenABI,normalize,initialProjection,storageProjection} from './scope11-security-sequence.mjs';
const check=(x,m)=>{if(!x)throw Error(m);};
// Pin every query to one canonical block hash. EIP-1898 requireCanonical avoids
// mixing reads across blocks; unavailable support is a failure, not 'latest'.
export async function readSecuritySnapshot(session,{plan=securityPlan(),blockHash}){
 check(/^0x[0-9a-f]{64}$/.test(blockHash),'explicit snapshot block hash required');
 const r=plan.roles,block=await session.client.getBlock({blockHash});
 check(block.hash===blockHash,'snapshot block identity mismatch');
 const {encodeFunctionData,decodeFunctionResult}=await import('viem');
 const tag={blockHash,requireCanonical:true};
 const read=async(address,abi,name,args=[])=>decodeFunctionResult({abi,functionName:name,data:await session.request('eth_call',[{to:address,data:encodeFunctionData({abi,functionName:name,args})},tag])});
 const s=initialProjection(plan);
 s.owner=(await read(r.account,accountABI,'owner')).toLowerCase();s.pendingOwner=(await read(r.account,accountABI,'pendingOwner')).toLowerCase();
 s.validator=(await read(r.account,accountABI,'phase4Validator')).toLowerCase();s.paused=await read(r.account,accountABI,'paused');s.threshold=Number(await read(r.account,accountABI,'quarantineThreshold'));
 const agent=await read(r.account,accountABI,'agents',[r.agent]);s.registered=agent[0];s.quarantined=agent[1];s.strikes=Number(agent[2]);
 const native={};for(const a of Object.values(r)){native[a]=String(BigInt(await session.request('eth_getBalance',[a,tag])));s.nonces[a]=Number(BigInt(await session.request('eth_getTransactionCount',[a,tag])));}
 for(const t of [r.input,r.output,r.filler]){
  s.tokens[t].supply=String(await read(t,tokenABI,'totalSupply'));
  for(const a of Object.values(r)){s.tokens[t].balances[a]=String(await read(t,tokenABI,'balanceOf',[a]));for(const b of Object.values(r))s.tokens[t].allowances[a+'/'+b]=String(await read(t,tokenABI,'allowance',[a,b]));}
 }
 for(const nonce of Object.keys(s.used))s.used[nonce]=await read(r.account,accountABI,'usedNonces',[BigInt(nonce)]);
 for(const step of plan.cohorts.flatMap(c=>c.steps).filter(x=>x.expected.new_violation_records===1)){
  const key=step.expected.outer_evidence_key,v=await read(r.account,accountABI,'violations',[key]);
  if(v[0]!=='0x'+'0'.repeat(64))s.evidence[key]={intentDigest:v[0],agent:v[1].toLowerCase(),code:Number(v[2]),module:Number(v[3]),callsHash:v[4],evidenceHash:v[5],strikeCount:String(v[6]),quarantined:v[7],blockNumber:String(v[8]),timestamp:String(v[9])};
  else check(v.every((x,i)=>i===1?x==='0x'+'0'.repeat(40):typeof x==='boolean'?!x:typeof x==='string'?x==='0x'+'0'.repeat(64):x===0||x===0n),'partially empty evidence record');
 }
 const storage={};for(const [address,slots]of Object.entries(storageProjection(s,plan))){storage[address]={};for(const slot of Object.keys(slots))storage[address][slot]=await session.request('eth_getStorageAt',[address,slot,tag]);}
 const runtime_hashes={};for(const a of Object.keys(plan.runtime_hashes.V2))runtime_hashes[a]=keccak256(await session.request('eth_getCode',[a,tag]));
 check((await session.client.getBlock({blockNumber:block.number})).hash===blockHash,'snapshot became noncanonical');
 return {protected:normalize(s),native,storage,block:{number:String(block.number),timestamp:String(block.timestamp),hash:blockHash},runtime_hashes};
}
