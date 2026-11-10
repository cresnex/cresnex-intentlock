// Pure diagnostic guards. No transport, collection or enforcement changes.
import {isDeepStrictEqual as eq} from 'node:util';
import {encodeFunctionData,encodeFunctionResult,decodeFunctionData,decodeEventLog,toHex,padHex} from 'viem';
import {check,verifyNative,expectedNext} from './scope11-security-plan.mjs';
import {verifySnapshot,verifyEnvironment,diagnoseExecution,classifyExecution,verifySecurityEvents,verifyRollbackTrace,normalize,accountABI,tokenABI,allowanceSlot,balanceSlot} from './scope11-security-sequence.mjs';
import {SELECTED_FEES,validateSignedFees,validateFeeObservation} from './scope-phase3-fixed-fees.mjs';
import {LATENCY_PROFILE,validateTiming} from './scope-phase3-latency.mjs';
export const OFFLINE_ORIGIN='SYNTHETIC_SECURITY_DRIVER_NOT_MEASURED';
export const LIVE_ORIGIN='OWNED_LOOPBACK_SECURITY_CONFORMANCE_DIAGNOSTIC';
const word=n=>padHex(toHex(BigInt(n)),{size:32});
// Track real entered frames and pre-op EVM stacks. Labels or source predictions
// alone cannot satisfy the required provisional storage-write checks.
function extractWrites(trace,p){
 check(trace&&Buffer.byteLength(JSON.stringify(trace))<=16000000&&trace.failed===false,'missing/oversized/failed root trace');
 const logs=trace.structLogs;check(Array.isArray(logs)&&logs.length>0&&logs.length<=100000,'incomplete opcode trace');
 const frames=[null,p.roles.account],writes=[];let prev=null,pending=null,isolated=false,selfRevert=false,routerRevert=false;
 for(let i=0;i<logs.length;i++){
  const l=logs[i];check(Number.isInteger(l.pc)&&Number.isInteger(l.depth)&&l.depth>=1&&Array.isArray(l.stack),'missing opcode/stack/depth');
  if(prev===null)check(l.depth===1,'missing root');
  else if(l.depth>prev.depth){check(l.depth===prev.depth+1&&pending,'invalid entered frame');frames[l.depth]=pending;if(l.depth===2&&pending===p.roles.account){check(!isolated,'duplicate isolation');isolated=true;}pending=null;}
  else{if(l.depth<prev.depth){check(['RETURN','STOP','REVERT'].includes(prev.op),'incomplete frame exit');frames.length=l.depth+1;}pending=null;}
  const stack=l.stack.map(v=>{check(/^(0x)?[0-9a-fA-F]{1,64}$/.test(v),'invalid stack word');return BigInt(v.startsWith('0x')?v:'0x'+v);});
  check(!['DELEGATECALL','CALLCODE','CREATE','CREATE2','SELFDESTRUCT'].includes(l.op),'unsupported execution mechanism');
  if(['CALL','STATICCALL'].includes(l.op)){check(stack.length>=(l.op==='CALL'?7:6),'incomplete call stack');pending='0x'+word(stack.at(-2)).slice(-40);check(Object.values(p.roles).includes(pending)||pending==='0x'+'0'.repeat(39)+'1','unknown call destination');}
  if(l.op==='SSTORE'){check(stack.length>=2,'missing storage write stack');if(isolated&&!selfRevert&&l.depth>=3)writes.push({address:frames[l.depth],slot:word(stack.at(-1)),value:String(stack.at(-2)),index:i});}
  if(isolated&&l.op==='REVERT'&&l.depth===3&&frames[3]===p.roles.router)routerRevert=true;
  if(isolated&&l.op==='REVERT'&&l.depth===2&&frames[2]===p.roles.account)selfRevert=true;
  prev=l;
 }
 check(isolated&&selfRevert&&prev.depth===1&&['RETURN','STOP'].includes(prev.op),'missing isolated revert/root completion');return {writes,routerRevert};
}
export function verifyProvisionalEffects(trace,row,p){
 const {writes,routerRevert}=extractWrites(trace,p),r=p.roles,e=row.expected,required=[];
 const approval=decodeFunctionData({abi:tokenABI,data:row.calls[0].data}).args[1];
 required.push({address:r.input,slot:allowanceSlot(r.account,r.router),value:String(approval)});
 required.push({address:r.input,slot:balanceSlot(r.account),value:String(1000000000000n-BigInt(e.provisional_effects_to_establish.input_debit))});
 required.push({address:r.input,slot:balanceSlot(r.router),value:e.provisional_effects_to_establish.input_debit});
 if(e.classification==='ORDINARY_TARGET_FAILURE')check(routerRevert,'target failure did not revert its frame');
 else verifyRollbackTrace(trace,row,p);
 for(const x of required)check(writes.some(w=>w.address===x.address&&w.slot===x.slot&&w.value===x.value),'missing provisional allowance/balance write');
 return {status:'STRUCTURAL_TRACE_VALIDATED_NOT_LIVE_CERTIFIED',required_storage_writes:required.length,unsafe_inner_effects_restored:true};
}
function ordinaryTarget(tree,row,p,receipt){
 const r=p.roles,e=row.expected;
 check(tree.type==='CALL'&&tree.from===r.agent&&tree.to===r.account&&tree.input===row.transaction_fields.data&&!tree.error,'wrong outer target-failure trace');
 check(tree.output===encodeFunctionResult({abi:accountABI,functionName:'executeIntent',result:[false,e.execution_failure_hash]}),'incorrect outer failure binding');
 const self=(tree.calls??[]).filter(x=>x.type==='CALL'&&x.to===r.account);check(self.length===1,'missing target-failure isolated frame');const inner=self[0];
 check(inner.from===r.account&&inner.input===encodeFunctionData({abi:accountABI,functionName:'executeIsolated',args:[row.calls,row.policy]})&&inner.error&&inner.output===e.isolated_revert_data,'incorrect isolated target error');
 const targets=(inner.calls??[]).filter(x=>x.type==='CALL');check(targets.length===2,'wrong target call count');
 for(let i=0;i<2;i++)check(targets[i].from===r.account&&targets[i].to===row.calls[i].target&&targets[i].input===row.calls[i].data,'incorrect target order/input');
 check(!targets[0].error&&targets[1].error&&targets[1].output===e.target_revert_data,'wrong ordinary target failure');
 check(receipt.logs.length===1&&receipt.logs[0].address===r.account,'inner logs survived target rollback');
 const event=decodeEventLog({abi:accountABI,data:receipt.logs[0].data,topics:receipt.logs[0].topics,strict:true});
 check(event.eventName==='ExecutionFailed','ordinary failure misclassified as policy violation');
 const args=normalize(event.args);args.agent=args.agent.toLowerCase();
 check(eq(args,{intentDigest:row.intent_digest,agent:r.agent,callsHash:row.manifest.callsHash,failureHash:e.execution_failure_hash}),'execution-failure event binding mismatch');
}
export function validateSecurityObservation(o,row,pre,arm,{origin,plan:p,allowed}){
 check([OFFLINE_ORIGIN,LIVE_ORIGIN].includes(origin)&&o.origin===origin,'invalid security evidence provenance');
 check(allowed.some(a=>a.arm===arm&&eq(a.row,row)),'unsupported/unapproved scenario');
 check(eq(o.pre,pre),'sequence pre-state mismatch');verifyNonpolicyEvidence(o.pre,p);verifyNonpolicyEvidence(o.post,p);verifySnapshot(o.pre,pre.protected,p);verifyEnvironment(o.environment,arm,p);
 check(eq(o.pre.runtime_hashes,p.runtime_hashes[arm])&&eq(o.post.runtime_hashes,p.runtime_hashes[arm])&&o.environment.block_hash===o.post.block.hash&&o.environment.instance_id===o.instance_id,'runtime/chain instance mismatch');
 const e=row.expected,r=p.roles;
 check(o.receipt?.status===(e.receipt_status===1?'success':'reverted')&&o.receipt.from===r.agent&&o.receipt.to===r.account&&o.receipt.contractAddress===null&&o.receipt.transactionIndex===0,'receipt outcome/actor mismatch');
 check(o.block.hash===o.post.block.hash&&o.block.parentHash===pre.block.hash&&o.block.number===BigInt(row.expected_block_number)&&o.block.timestamp===BigInt(row.expected_timestamp)&&o.block.gasLimit===30000000n&&o.canonical_block_hash===o.block.hash&&eq(o.block.transactions,[row.transaction_hash]),'canonical block/sequence mismatch');
 check(pre.block.number===String(row.expected_block_number-1)&&o.post.block.number===String(row.expected_block_number)&&o.post.block.timestamp===String(row.expected_timestamp),'snapshot progression mismatch');
 const signed=validateSignedFees(row.signed_transaction,SELECTED_FEES,{nonce:row.outer_nonce,to:r.account,data:row.transaction_fields.data});
 validateFeeObservation({config:SELECTED_FEES,signed,transaction:o.transaction,receipt:o.receipt,block:o.block,expected:{nonce:row.outer_nonce,to:r.account,data:row.transaction_fields.data,from:r.agent,baseFeePerGas:'0'}});
 check(o.receipt.gasUsed>0n&&o.receipt.gasUsed<8000000n,'invalid receipt gas');
 check(o.trace.transactionHash===row.transaction_hash&&o.trace.blockHash===o.block.hash&&o.trace.opcodes.returnValue===o.trace.callTree.output&&o.trace.opcodes.failed===(e.receipt_status===0),'missing/contradictory trace');
 const target=e.classification==='ORDINARY_TARGET_FAILURE',diagnostic=diagnoseExecution(o.trace.callTree,row,p);
 check(diagnostic.kind===(target?'ORDINARY_TARGET_FAILURE':e.RC_applicable?'POSTCONDITION_ROLLBACK':e.classification),'incorrect security classification');
 if(target)ordinaryTarget(o.trace.callTree,row,p,o.receipt);else{classifyExecution(o.trace.callTree,row,p);verifySecurityEvents(o.receipt,row,p);}
 let rollback='N/A';if(e.RC_applicable)rollback=verifyProvisionalEffects(o.trace.opcodes,row,p);
 const expected=expectedNext(pre.protected,row,p);verifySnapshot(o.post,expected,p);
 // Authenticate-before-consume; ordinary failures consume nonce without strikes.
 if(e.new_violation_records===1)check(o.post.protected.strikes===pre.protected.strikes+1&&o.post.protected.quarantined===(o.post.protected.strikes>=pre.protected.threshold),'invalid strike/quarantine progression');
 else check(o.post.protected.strikes===pre.protected.strikes&&o.post.protected.quarantined===pre.protected.quarantined,'non-policy failure changed strikes/quarantine');
 for(const [key,value]of Object.entries(pre.protected.evidence))check(eq(o.post.protected.evidence[key],value),'prior evidence disappeared/changed');
 const fees=verifyNative(pre.native,o.post.native,row,o.receipt,p);
 validateTiming(o.timing,row.transaction_hash,LATENCY_PROFILE);check(BigInt(o.trace.collected_after_ns)>=BigInt(o.timing.timeline.phases.post_state_validation_end),'trace inside selected timing');
 return {classification:e.classification,protected_state:'PASS',intent_nonce_used:o.post.protected.used[row.manifest.nonce],strikes:o.post.protected.strikes,quarantined:o.post.protected.quarantined,evidence_records:Object.keys(o.post.protected.evidence).length,rollback,fees,origin,complete_PEC:null,whole_program_NE:null,precise_mining_latency:null};
}

export function expectedNonpolicyEvidence(p){
 const empty=['0x'+'0'.repeat(64),'0x'+'0'.repeat(40),0,0,'0x'+'0'.repeat(64),'0x'+'0'.repeat(64),'0',false,'0','0'];
 return Object.fromEntries(p.cohorts.flatMap(c=>c.steps).filter(s=>s.expected.classification==='ORDINARY_TARGET_FAILURE').map(s=>[s.expected.execution_failure_hash,{getter:empty,raw_words:Array(5).fill('0x'+'0'.repeat(64))}]));
}
export function verifyNonpolicyEvidence(snapshot,p){check(eq(snapshot.nonpolicy_evidence,expectedNonpolicyEvidence(p)),'missing/nonempty ordinary-failure policy record readback');return true;}
