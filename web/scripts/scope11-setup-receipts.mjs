// Setup-only receipt observation. Does not launch a chain or authorize execution.
import {isDeepStrictEqual as eq} from 'node:util';
import {keccak256,formatTransactionReceipt,formatTransaction,formatBlock,encodeFunctionData} from 'viem';
import {Timeline,observeReceipt,LATENCY_PROFILE,abortableSleep} from './scope-phase3-latency.mjs';
import {SELECTED_FEES,validateSignedFees,validateFeeObservation} from './scope-phase3-fixed-fees.mjs';
export const SETUP_PROFILE=Object.freeze({schema:'scope11-setup-receipts-v2',observer:LATENCY_PROFILE,submission_timeout_ms:1000,validation_timeout_ms:10000,rpc_timeout_ms:1000,resubmit:false,measurement:'setup diagnostic only; excludes selected-action research latency'});
const check=(ok,msg)=>{if(!ok)throw Error(msg);};
const normalize=x=>JSON.parse(JSON.stringify(x,(_,v)=>typeof v==='bigint'?String(v):v));
export class SetupSubmissionLedger {
 constructor(){this.slots=new Set();this.hashes=new Set();}
 consume(slot,hash){check(typeof slot==='string'&&slot.length>0,'setup slot missing');check(!this.slots.has(slot)&&!this.hashes.has(hash),'duplicate setup submission forbidden');this.slots.add(slot);this.hashes.add(hash);}
}
async function bounded(operation,ms,label){let timer;const control=new AbortController();try{return await Promise.race([operation(control.signal),new Promise((_,reject)=>{timer=setTimeout(()=>{const e=Error(label);control.abort(e);reject(e);},ms);})]);}finally{clearTimeout(timer);}}
export function validateSetupEvidence(e){
 check(e?.status==='CONFIRMED'&&e.transaction_hash===e.expected_transaction_hash&&/^0x[0-9a-f]{64}$/.test(e.transaction_hash),'incomplete setup hash/status');
 check(e.raw&&keccak256(e.raw)===e.transaction_hash&&e.receipt?.transactionHash===e.transaction_hash&&e.validation?.status==='PASS','incomplete setup evidence');
 check(e.setup_timing?.polls?.length>0&&e.setup_timing.submission?.state==='RECEIPT_OBSERVED'&&e.setup_timing.failures.length===0&&e.validation_end_ns!==null,'incomplete setup observation');
 check(e.setup_timing.phases.receipt_observed&&BigInt(e.validation_end_ns)>=BigInt(e.setup_timing.phases.receipt_observed),'invalid setup timing');return true;
}
// submit is invoked exactly once. Subsequent queries only observe this original hash.
export async function submitAndConfirmSetup({raw,slot,ledger,submit,query,verify,record=()=>{},clock=()=>process.hrtime.bigint(),sleep=abortableSleep}){
 const expected=keccak256(raw);ledger.consume(slot,expected);
 const timeline=new Timeline(clock),e={schema:SETUP_PROFILE.schema,slot,raw,expected_transaction_hash:expected,transaction_hash:null,status:'UNSENT',observations:[],receipt:null,validation:null,validation_end_ns:null,setup_timing:null,profile:SETUP_PROFILE,error:null};
 let result;
 try{
  timeline.mark('broadcast_start');timeline.beginSubmission(expected);e.status='BROADCAST_ATTEMPTED_OUTCOME_UNKNOWN';
  const hash=await bounded(submitSignal=>submit(raw,submitSignal),SETUP_PROFILE.submission_timeout_ms,'setup submission RPC timeout');
  e.transaction_hash=hash;timeline.acknowledge(hash);timeline.mark('broadcast_response');check(hash===expected,'setup acknowledgement hash mismatch');e.status='PENDING_RECEIPT_OBSERVATION';
  const receipt=await observeReceipt({hash,timeline,sleep,query:async signal=>{
   const value=await query(hash,signal);e.observations.push({transaction_hash:hash,response_ns:String(timeline.now()),state:value===null?'PENDING_RECEIPT_OBSERVATION':'RECEIPT_RETURNED'});if(value!==null&&value!==undefined)e.receipt=normalize(value);return value;
  }});
  e.receipt=normalize(receipt);e.status='RECEIPT_OBSERVED_UNVERIFIED';
  const start=timeline.now(),deadline=start+BigInt(SETUP_PROFILE.validation_timeout_ms)*1000000n;
  e.validation_start_ns=String(start);e.validation_deadline_ns=String(deadline);
  result=await bounded(signal=>verify(receipt,{signal,clock:()=>timeline.now(),deadline}),SETUP_PROFILE.validation_timeout_ms,'setup validation timeout');
  e.validation_end_ns=String(timeline.now());check(BigInt(e.validation_end_ns)<=deadline,'setup validation timeout');check(result?.status==='PASS','incomplete setup validation');
  e.validation=normalize(result);e.status='CONFIRMED';e.setup_timing=timeline.data();validateSetupEvidence(e);
 }catch(error){
  timeline.failure(error,{stage:'setup_confirmation',hash:expected});
  e.status=error.setupReceiptFailed?'FAILED_RECEIPT':/timeout|deadline|budget/i.test(error.message)?'TIMED_OUT':e.status==='BROADCAST_ATTEMPTED_OUTCOME_UNKNOWN'?'BROADCAST_ATTEMPTED_OUTCOME_UNKNOWN':e.receipt?'INVALID_SETUP_EVIDENCE':'SUBMITTED_BUT_INCOMPLETELY_OBSERVED';
  e.error=error.message;e.setup_timing=timeline.data();error.setupEvidence=normalize(e);
  try{record(normalize(e));}catch(persistence){persistence.setupEvidence=normalize(e);persistence.originalError=error.message;throw persistence;}throw error;
 }
 // Setup observer and validation have stopped; this is not selected research timing.
 try{record(normalize(e));}catch(error){e.status='PERSISTENCE_FAILED';e.error=error.message;error.setupEvidence=normalize(e);throw error;}
 return {evidence:normalize(e),receipt:formatTransactionReceipt(e.receipt),block:result.block,transaction:result.transaction};
}
export async function verifySetupReceipt({rawReceipt,raw,p,arm,index,request,accountABI,tokenABI,control}){
 const step=p.arms[arm].setup[index],expectedHash=keccak256(raw),blockTag=rawReceipt.blockNumber;
 const call=async(method,params=[])=>{
  check(!control.signal.aborted&&control.clock()<control.deadline,'setup validation timeout');
  const remaining=Number((control.deadline-control.clock())/1000000n);check(remaining>=1,'setup validation deadline exhausted');
  const value=await bounded(signal=>request(method,params,{signal}),Math.min(SETUP_PROFILE.rpc_timeout_ms,remaining),'setup validation RPC timeout');
  check(!control.signal.aborted&&control.clock()<=control.deadline,'setup validation timeout');return value;
 };
 check(rawReceipt.transactionHash===expectedHash&&/^0x[0-9a-f]{64}$/.test(rawReceipt.blockHash??'')&&/^0x[0-9a-f]+$/.test(blockTag??''),'setup receipt identity missing/mismatched');
 check(await call('eth_chainId')==='0x7a69','setup chain ID mismatch');
 const rawBlock=await call('eth_getBlockByHash',[rawReceipt.blockHash,false]);check(rawBlock?.hash===rawReceipt.blockHash&&rawBlock.number===blockTag,'setup receipt/block mismatch');
 const canonical=await call('eth_getBlockByNumber',[blockTag,false]);check(canonical?.hash===rawBlock.hash&&canonical.number===blockTag&&Array.isArray(rawBlock.transactions)&&rawBlock.transactions.includes(expectedHash),'setup noncanonical block or missing inclusion');
 const rawTx=await call('eth_getTransactionByHash',[expectedHash]);check(rawTx?.hash===expectedHash&&rawTx.blockHash===rawBlock.hash,'setup transaction/block mismatch');
 const receipt=formatTransactionReceipt(rawReceipt),block=formatBlock(rawBlock),transaction=formatTransaction(rawTx);
 const signed=validateSignedFees(raw,SELECTED_FEES,{nonce:index,to:step.to,data:step.data});
 const fees=validateFeeObservation({config:SELECTED_FEES,signed,transaction,receipt,block,expected:{nonce:index,to:step.to,data:step.data,from:p.owner,baseFeePerGas:'0'}});
 check(receipt.from.toLowerCase()===p.owner&&receipt.to?.toLowerCase()===(step.to??undefined),'setup receipt actor/target mismatch');
 check(block.number===BigInt(index+1)&&block.timestamp===BigInt(1700000001+index)&&block.gasLimit===30000000n&&receipt.gasUsed>0n&&receipt.gasUsed<15000000n,'setup block/gas mismatch');
 if(receipt.status==='reverted'){const error=Error('setup transaction receipt confirms failure');error.setupReceiptFailed=true;throw error;}
 check(receipt.status==='success','invalid setup receipt status');
 check(await call('eth_getTransactionCount',[p.owner,blockTag])===`0x${(index+1).toString(16)}`,'subsequent setup nonce mismatch');
 const hashes={};
 if(step.predicted_address){
  check(receipt.contractAddress?.toLowerCase()===step.predicted_address,'deployment identity mismatch');
  const addresses=index===0?[p.account,p.validator]:[step.predicted_address];
  for(const address of addresses){const code=await call('eth_getCode',[address,blockTag]);check(typeof code==='string'&&code!=='0x','deployment runtime missing');hashes[address]=keccak256(code);check(hashes[address]===p.arms[arm].expected_runtime_hashes[address],'deployment runtime hash mismatch');}
 }else check(receipt.contractAddress===null,'unexpected setup deployment address');
 const read=async(address,abi,functionName,args=[])=>call('eth_call',[{to:address,data:encodeFunctionData({abi,functionName,args})},blockTag]);
 const {decodeFunctionResult}=await import('viem');
 const decoded=async(address,abi,functionName,args=[])=>decodeFunctionResult({abi,functionName,data:await read(address,abi,functionName,args)});
 const invariants={};
 if(index===0){
  for(const [name,value]of [['owner',p.owner],['phase4Validator',p.validator],['pendingOwner','0x'+'0'.repeat(40)],['paused',false],['quarantineThreshold',3n]]){const found=await decoded(p.account,accountABI,name);check(typeof found==='string'?found.toLowerCase()===value:found===value,'deployed authorization invariant mismatch: '+name);invariants[name]=normalize(found);}
  check(await call('eth_getTransactionCount',[p.account,blockTag])==='0x2','constructor CREATE nonce mismatch');
 }
 if(index===5){const amount=await decoded(p.input,tokenABI,'balanceOf',[p.account]);check(amount===1000000000000n,'setup mint balance mismatch');invariants.minted_input=String(amount);}
 if(index===6){const agent=await decoded(p.account,accountABI,'agents',[p.agent]);check(eq(agent,[true,false,0n]),'setup agent configuration mismatch');invariants.agent=normalize(agent);}
 return {status:'PASS',chainId:31337,hashes,invariants,fees,block:normalize(block),transaction:normalize(transaction)};
}
