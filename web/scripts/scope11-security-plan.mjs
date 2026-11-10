// Source-derived security diagnostics only. Local test signing; no RPC client.
import {readFileSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import {isDeepStrictEqual as eq} from 'node:util';
import {encodeFunctionData,encodeErrorResult,encodeAbiParameters,keccak256,concat,toHex,hashTypedData,recoverTypedDataAddress} from 'viem';
import {securityPlan,normalize,accountABI,nextProjection,initialProjection,fingerprint} from './scope11-security-sequence.mjs';
import {hashCallsV2,intentTypesV2} from '../lib/intentV2.ts';
import {roles} from './paper-fixture-preflight.mjs';
export const ROOT=fileURLToPath(new URL('../../',import.meta.url));
export const PRIMARY='AUTH_CONTAINMENT_TEN_ONLY';
export const TARGET='ORDINARY_TARGET_FAILURE_TWO_ONLY';
export const check=(ok,m)=>{if(!ok)throw Error(m);};
const old=securityPlan();
const routerABI=JSON.parse(readFileSync(ROOT+'docs/research/scope-v1_1-evaluation-freeze-20261029/freeze-001/artifacts/MockDexRouter.json')).abi;
const domain={name:'Cresnex IntentLock',version:'2',chainId:31337,verifyingContract:old.roles.account};
export async function securityDiagnosticPlan(){
 const row=structuredClone(old.cohorts.find(c=>c.id==='replay').steps[0]),r=old.roles,local=roles();
 row.id='target-failure/revert-after-input';row.manifest.nonce='61001';row.calls[1].data=encodeFunctionData({abi:routerABI,functionName:'swap',args:[r.input,r.output,100000000n,2000000000000000000n,r.recipient,4]});
 row.manifest.callsHash=hashCallsV2(row.calls);row.intent_digest=hashTypedData({domain,types:intentTypesV2,primaryType:'IntentManifest',message:row.manifest});
 row.owner_signature=await local.owner.signTypedData({domain,types:intentTypesV2,primaryType:'IntentManifest',message:row.manifest});
 row.recovered_owner=(await recoverTypedDataAddress({domain,types:intentTypesV2,primaryType:'IntentManifest',message:row.manifest,signature:row.owner_signature})).toLowerCase();
 row.transaction_fields.data=encodeFunctionData({abi:accountABI,functionName:'executeIntent',args:[row.manifest,row.calls,row.policy,row.owner_signature]});
 const tf=row.transaction_fields;
 row.signed_transaction=await local.agent.signTransaction({type:'eip1559',chainId:31337,gas:8000000n,maxFeePerGas:2000000000n,maxPriorityFeePerGas:2000000000n,accessList:[],value:0n,to:r.account,nonce:0,data:tf.data});
 row.transaction_hash=keccak256(row.signed_transaction);
 const targetRevert=encodeErrorResult({abi:routerABI,errorName:'MockPartialFailure'});
 // _boundedCall hashes uint256(returndatasize) || at most 256 raw bytes.
 const targetHash=keccak256(concat([toHex(4,{size:32}),targetRevert]));
 const inner=encodeErrorResult({abi:accountABI,errorName:'TargetCallFailed',args:[1n,targetHash]});
 // Inner error is 68 bytes, so _boundedBytesHash returns keccak256(inner).
 const outer=keccak256(encodeAbiParameters([{type:'bytes32'},{type:'bytes32'},{type:'bytes32'}],[row.intent_digest,row.manifest.callsHash,keccak256(inner)]));
 row.expected={receipt_status:1,classification:'ORDINARY_TARGET_FAILURE',outer_return_success:false,intent_nonce_used:true,strikes:0,quarantined:false,new_violation_records:0,submitting_eoa_nonce_after:1,RC_applicable:true,provisional_effects_to_establish:{input_debit:'100000000',output_to_intended:'0',output_to_router:'0'},target_revert_data:targetRevert,target_revert_hash:targetHash,isolated_revert_data:inner,execution_failure_hash:outer};
 const cohorts=[...old.cohorts,{id:'target-failure',order:['V2','V1.1'],steps:[row]}];
 const slots=cohorts.flatMap(c=>c.order.flatMap(arm=>c.steps.map(s=>({cohort:c.id,arm,id:s.id}))));
 return normalize({...old,status:'OFFLINE_SECURITY_DIAGNOSTIC_PLAN',execution_enabled:false,approval:null,total_selected_transactions:16,total_setup_transactions:56,total_fresh_chains:8,total_broadcasts:72,cohorts,slots});
}
export function selections(plan,profile){
 check([PRIMARY,TARGET].includes(profile),'unsupported security profile');const cohorts=profile===PRIMARY?['auth','containment']:['target-failure'];
 return plan.cohorts.filter(c=>cohorts.includes(c.id)).flatMap(c=>c.order.map(arm=>({id:`${c.id}/${arm}`,cohort:c.id,arm,actions:c.steps.map(row=>({id:`${arm}/${row.id}`,arm,cohort:c.id,row}))})));
}
export function expectedInitial(plan){return initialProjection(plan);}
export function expectedNext(pre,row,plan){return nextProjection(pre,row,plan);}
export function initialNative(){
 const f=JSON.parse(readFileSync(ROOT+'docs/research/scope11-replay-driver-20261029/experiment-freeze-001/MANIFEST.json'));
 return structuredClone(f.initial_native_balances);
}
export function verifyNative(pre,post,row,receipt,plan){
 check(BigInt(row.transaction_fields.value)===0n&&row.calls.every(c=>BigInt(c.value)===0n),'nonzero native transfers are unsupported by this frozen cohort');
 check(receipt.from===plan.roles.agent&&receipt.gasUsed>0n&&receipt.effectiveGasPrice>=0n,'invalid fee payer/receipt');
 check(eq(Object.keys(pre).sort(),Object.values(plan.roles).sort())&&eq(Object.keys(post).sort(),Object.keys(pre).sort()),'incomplete native scope');
 const fee=receipt.gasUsed*receipt.effectiveGasPrice;
 for(const a of Object.keys(pre))check(BigInt(post[a])===BigInt(pre[a])-(a===receipt.from?fee:0n),'native balance/actual receipt fee mismatch');
 return {actual_fee_wei:String(fee),native_transfer_wei:'0',recipient_native_unchanged:post[plan.roles.recipient]===pre[plan.roles.recipient]};
}
export function planHash(plan){return fingerprint(plan);}
