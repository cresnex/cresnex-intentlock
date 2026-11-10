// Offline certification preparation. No provider, deployment or transaction API.
// The historical Phase 2 accountant is reused; primary totals stay uncertified.
import {createHash} from 'node:crypto';
import {readFileSync,writeFileSync} from 'node:fs';
import {resolve} from 'node:path';
import {fileURLToPath} from 'node:url';
import {keccak256} from 'viem';
import {analyzeTrace,sourceIndex} from './scope-phase2-trace.mjs';
import {predicateOpcode} from './scope-phase2-source-attribution.mjs';
const check=(ok,message)=>{if(!ok)throw Error(message);};
export const sha=value=>createHash('sha256').update(typeof value==='string'||ArrayBuffer.isView(value)?value:JSON.stringify(value)).digest('hex');
export const STAGES={A:[],B:['spendBound'],C:['pathShape','spendBound'],D:['validateShape','validateCalls','_validateStatefulPolicy','_validateOutcomes','validateOutcome']};
export const BOUNDARIES=['authorization','policy_predicate','policy_support','execution','rollback','evidence','quarantine','shared'];
const ops={0:'STOP',1:'ADD',2:'MUL',3:'SUB',4:'DIV',5:'SDIV',6:'MOD',7:'SMOD',8:'ADDMOD',9:'MULMOD',10:'EXP',11:'SIGNEXTEND',16:'LT',17:'GT',18:'SLT',19:'SGT',20:'EQ',21:'ISZERO',22:'AND',23:'OR',24:'XOR',25:'NOT',26:'BYTE',27:'SHL',28:'SHR',29:'SAR',32:'KECCAK256',48:'ADDRESS',49:'BALANCE',50:'ORIGIN',51:'CALLER',52:'CALLVALUE',53:'CALLDATALOAD',54:'CALLDATASIZE',55:'CALLDATACOPY',56:'CODESIZE',57:'CODECOPY',58:'GASPRICE',59:'EXTCODESIZE',60:'EXTCODECOPY',61:'RETURNDATASIZE',62:'RETURNDATACOPY',63:'EXTCODEHASH',64:'BLOCKHASH',65:'COINBASE',66:'TIMESTAMP',67:'NUMBER',68:'PREVRANDAO',69:'GASLIMIT',70:'CHAINID',71:'SELFBALANCE',72:'BASEFEE',73:'BLOBHASH',74:'BLOBBASEFEE',80:'POP',81:'MLOAD',82:'MSTORE',83:'MSTORE8',84:'SLOAD',85:'SSTORE',86:'JUMP',87:'JUMPI',88:'PC',89:'MSIZE',90:'GAS',91:'JUMPDEST',92:'TLOAD',93:'TSTORE',94:'MCOPY',95:'PUSH0',240:'CREATE',241:'CALL',242:'CALLCODE',243:'RETURN',244:'DELEGATECALL',245:'CREATE2',250:'STATICCALL',253:'REVERT',254:'INVALID',255:'SELFDESTRUCT'};
export function opcodeTable(hex){
 check(/^0x(?:[0-9a-fA-F]{2})*$/.test(hex),'invalid bytecode');const bytes=Buffer.from(hex.slice(2),'hex'),out=new Map();
 for(let pc=0;pc<bytes.length;pc++){
  const n=bytes[pc],name=n>=96&&n<=127?`PUSH${n-95}`:n>=128&&n<=143?`DUP${n-127}`:n>=144&&n<=159?`SWAP${n-143}`:n>=160&&n<=164?`LOG${n-160}`:ops[n]??'UNSUPPORTED';
  out.set(pc,name);if(n>=96&&n<=127)pc+=n-95;
 }return out;
}
function masked(hex,refs){
 const b=Buffer.from(hex.replace(/^0x/,''),'hex'),immediates=[];for(let pc=0;pc<b.length;pc++)if(b[pc]>=96&&b[pc]<=127){const length=b[pc]-95;immediates.push([pc+1,pc+1+length]);pc+=length;}
 const seen=new Set();for(const spans of Object.values(refs??{}))for(const s of spans){
  check(Number.isInteger(s.start)&&s.start>=0&&Number.isInteger(s.length)&&s.length>0&&s.start+s.length<=b.length,'invalid immutable range');
  check(immediates.some(([a,z])=>a<=s.start&&s.start+s.length<=z),'immutable range overlaps opcode');
  for(let i=s.start;i<s.start+s.length;i++){check(!seen.has(i),'overlapping immutable ranges');seen.add(i);}b.fill(0,s.start,s.start+s.length);
 }return b;
}
export function validateCompilerCode(compiler,code){
 check(compiler.version==='0.8.26'&&compiler.input?.language==='Solidity','unsupported compiler');
 check(compiler.input.settings?.optimizer?.enabled===true&&compiler.input.settings.optimizer.runs===200&&compiler.input.settings.viaIR===true&&compiler.input.settings.evmVersion==='cancun','compiler settings mismatch');
 const c=compiler.output?.contracts?.[code.sourcePath]?.[code.contractName]?.evm?.deployedBytecode;
 check(c&&typeof c.object==='string'&&c.sourceMap===code.sourceMap,'compiler/source-map mismatch');
 check(!Object.values(c.linkReferences??{}).some(x=>Object.keys(x).length),'linked libraries require independent resolution');
 check(masked(c.object,c.immutableReferences).equals(masked(code.bytecode,c.immutableReferences)),'compiler/runtime mismatch');
 check(keccak256(code.bytecode)===code.codeHash,'runtime hash mismatch');
 const sources=new Map(Object.entries(compiler.output.sources??{}).map(([path,s])=>[s.id,{path,...s}]));
 check(sources.size===Object.keys(compiler.output.sources??{}).length,'duplicate compiler source ID');
 const table=new Map(sourceIndex(code.bytecode,code.sourceMap).map(x=>[x.pc,x]));
 for(const entry of table.values())if(entry.fileId>=0){const s=sources.get(entry.fileId),content=compiler.input.sources?.[s?.path]?.content;check(s&&typeof content==='string','missing compiler source');check(entry.start>=0&&entry.length>=0&&entry.start+entry.length<=Buffer.byteLength(content),'source range outside compiler input');}
 const seen=new Set();for(const site of code.sites){
  check(!seen.has(site.pc)&&BOUNDARIES.includes(site.boundary),'duplicate site or unsupported boundary');seen.add(site.pc);
  const e=table.get(site.pc),s=sources.get(e?.fileId);check(e&&s&&s.path===site.sourceFile&&e.fileId===site.sourceId&&site.reviewId,'unreviewed compiler site');
  check(Array.isArray(site.sourceRange)&&site.sourceRange.length===2&&site.sourceRange[0]===e.start&&site.sourceRange[1]===e.length,'site/source-map range mismatch');
 }
 return {table,ops:opcodeTable(code.bytecode),compiled:c};
}
function validMarker(marker,code,model,step,index,logs,frame){
 const entry=model.table.get(step.pc);check(entry&&entry.fileId>=0,'marker lacks compiler source');
 if(marker.kind==='predicate_check'){
  check(['EQ','LT','GT','SLT','SGT'].includes(step.op),'predicate requires comparison opcode');
  const output=marker.ast;
  check(output&&output.nodeType==='BinaryOperation'&&output.typeDescriptions?.typeString==='bool'&&['==','!=','<','>','<=','>='].includes(output.operator),'predicate lacks atomic AST evidence');
  check(predicateOpcode(output.operator,step.op),'predicate opcode/operator mismatch');
  check(output.src===`${entry.start}:${entry.length}:${entry.fileId}`,'predicate AST range mismatch');
  return;
 }
 if(marker.entry.kind==='external-dispatch'){
  const selector=marker.entry.selector;check(/^0x[0-9a-f]{8}$/.test(selector)&&frame.input?.slice(0,10)===selector&&frame.selector===selector,'entry selector mismatch');
  check(frame.dispatchEntryPc===step.pc&&step.op==='JUMPDEST','dispatch entry mismatch');
 }else{
  check(marker.entry.kind==='internal-jump','unsupported entry kind');const prev=logs[index-1];
  check(prev?.depth===step.depth&&prev.op==='JUMP'&&step.op==='JUMPDEST'&&Number(BigInt('0x'+prev.stack?.at(-1)?.replace(/^0x/,'')))===step.pc,'internal entry lacks executed jump target');
 }
 const debug=Object.values(model.compiled.functionDebugData??{}).filter(d=>d.id===marker.astId&&d.entryPoint===step.pc);
 check(debug.length===1,'entry missing compiler function debug identity');
 check(code.sites.some(s=>s.pc===marker.pc&&['policy_predicate','policy_support'].includes(s.boundary))||marker.kind==='internal_helper','entry is outside declared policy boundary');
}
function findAst(root,id){if(!root||typeof root!=='object')return null;if(root.id===id)return root;for(const v of Object.values(root))for(const c of Array.isArray(v)?v:[v]){const n=findAst(c,id);if(n)return n;}return null;}
export function validateCalibration(bundle){
 check(['B','C','D'].includes(bundle.baseline),'unsupported policy baseline: A has no policy evaluator');
 check(['SYNTHETIC_FIXTURE','SAVED_OBSERVATION'].includes(bundle.origin),'unknown evidence origin');
 check(bundle.review?.id&&bundle.review.mappingSha256===sha(bundle.codes),'reviewed mapping integrity mismatch');
 check(bundle.review.compilerInputSha256===sha(bundle.compiler.input)&&bundle.review.compilerOutputSha256===sha(bundle.compiler.output),'compiler evidence integrity mismatch');
 const {trace,codes,compiler}=bundle,models=new Map();
 for(const code of codes){check(!models.has(code.codeHash),'duplicate runtime mapping');models.set(code.codeHash,validateCompilerCode(compiler,code));}
 check(trace.complete===true&&trace.truncated===false&&trace.disableStack===false,'incomplete trace/capture configuration');
 check(/^0x[0-9a-f]{64}$/.test(trace.transactionHash)&&trace.receipt.transactionHash===trace.transactionHash,'trace/receipt identity mismatch');
 check(trace.chainId===31337&&trace.hardfork==='cancun','unsupported trace chain or fork');
 check(trace.structLogs.length>0&&trace.frames.length>0,'missing trace frames');
 const owner=new Map();for(const [fi,f]of trace.frames.entries()){
  check(models.has(f.codeHash)&&codes.find(c=>c.codeHash===f.codeHash)?.bytecode===f.bytecode,'missing runtime mapping');
  check(/^0x[0-9a-f]{40}$/.test(f.address)&&/^0x[0-9a-f]{40}$/.test(f.storageAddress),'missing execution/storage identity');
  for(let i=f.start;i<=f.end;i++){const step=trace.structLogs[i];check(step,'frame beyond trace');if(step.depth===trace.structLogs[f.start]?.depth){check(!owner.has(i),'overlapping frame descriptors');owner.set(i,fi);}}
 }
 check(owner.size===trace.structLogs.length,'incomplete frame ownership');
 for(const [i,step]of trace.structLogs.entries()){
  const f=trace.frames[owner.get(i)],model=models.get(f.codeHash),op=model.ops.get(step.pc);
  check(op&&op!=='UNSUPPORTED'&&(op===step.op||(op==='KECCAK256'&&step.op==='SHA3')||(op==='PREVRANDAO'&&step.op==='DIFFICULTY')),'PC/opcode mismatch');
  check(Array.isArray(step.stack),'missing trace stack');
  const next=trace.structLogs[i+1];
  if(next&&owner.get(i+1)===owner.get(i)){
   check(!['STOP','RETURN','REVERT','SELFDESTRUCT','INVALID'].includes(step.op),'execution after terminal opcode');
   if(['JUMP','JUMPI'].includes(step.op)){
    check(step.stack.length>=(step.op==='JUMPI'?2:1),'missing control-flow stack');
    const taken=step.op==='JUMP'||BigInt('0x'+step.stack.at(-2).replace(/^0x/,''))!==0n;
    const target=taken?Number(BigInt('0x'+step.stack.at(-1).replace(/^0x/,''))):step.pc+1;
    check(next.pc===target&&(!taken||model.ops.get(target)==='JUMPDEST'),'trace control-flow gap');
   }else if(!['CALL','STATICCALL','DELEGATECALL','CALLCODE','CREATE','CREATE2'].includes(step.op)){
    const width=step.op.startsWith('PUSH')?Number(step.op.slice(4))+1:1;check(next.pc===step.pc+width,'trace fallthrough gap');
   }
   if(!['CALL','STATICCALL','DELEGATECALL','CALLCODE','CREATE','CREATE2'].includes(step.op))check(BigInt(step.gas)-BigInt(next.gas)===BigInt(step.gasCost),'opcode gas-delta mismatch');
  }
 }
 const input=trace.callData;check(/^0x(?:[0-9a-f]{2})*$/.test(input)&&Array.isArray(trace.accessList)&&trace.accessList.length===0&&trace.transactionType==='eip1559','unsupported transaction inputs');
 const intrinsic=21000n+[...Buffer.from(input.slice(2),'hex')].reduce((n,b)=>n+(b===0?4n:16n),0n);check(BigInt(trace.intrinsicGas)===intrinsic,'intrinsic gas/calldata mismatch');
 for(let i=0;i<trace.structLogs.length-1;i++){
  const step=trace.structLogs[i],next=trace.structLogs[i+1];if(next.depth>step.depth){
   check(['CALL','STATICCALL'].includes(step.op),'unsupported call-frame semantics');
   const child=trace.frames[owner.get(i+1)];check(step.stack.length>=2,'missing call stack');
   const target='0x'+BigInt('0x'+step.stack.at(-2).replace(/^0x/,'')).toString(16).padStart(40,'0');
   check(child.address===target&&child.storageAddress===target,'call execution/storage identity mismatch');
  }
 }
 const terminal=trace.structLogs.at(-1).op;check(trace.failed===(terminal==='REVERT')&&Number(trace.receipt.status)===(trace.failed?0:1),'trace/receipt outcome mismatch');
 // The existing exclusive accountant handles forwarding, nested calls, refunds
 // and gas conservation. Relabeling sites never changes its accounting rules.
 const envelope=structuredClone(trace);envelope.mapping={id:bundle.review.id,attributionComplete:false,entriesComplete:false,predicatesComplete:false,codes:codes.map(c=>({...c,sites:c.sites.map(s=>({...s,category:s.boundary==='policy_predicate'?'policy':'other'}))}))};
 const accounting=analyzeTrace(envelope),categories={};
 for(const boundary of BOUNDARIES){const input=structuredClone(envelope);for(const c of input.mapping.codes)for(const s of c.sites)s.category=s.boundary===boundary?'policy':'other';categories[boundary]=analyzeTrace(input).categories.policy??'0';}
 categories.unassigned=accounting.categories.unassigned??'0';
 check(Object.values(categories).reduce((n,v)=>n+BigInt(v),0n)===BigInt(accounting.grossExecutionGas),'boundary gas not conserved');
 const markers=bundle.markers??[],seen=new Set();
 for(const m of markers){
  const key=`${m.codeHash}/${m.pc}/${m.kind}`;check(!seen.has(key),'duplicate marker');seen.add(key);
  const code=codes.find(c=>c.codeHash===m.codeHash);check(code&&['evaluation_start','external_entry','internal_helper','predicate_check'].includes(m.kind)&&m.id,'unsupported marker');
  check(m.reviewId===bundle.review.id,'unreviewed marker');
  if(m.kind==='predicate_check'){
   const ast=Object.values(compiler.output.sources).map(s=>findAst(s.ast,m.astId)).find(Boolean);check(ast&&sha(ast)===sha(m.ast),'predicate AST identity mismatch');
  }else {check(m.entry,'missing entry definition');check(m.kind!=='internal_helper'||m.entry.kind==='internal-jump','helper requires internal jump evidence');const ast=Object.values(compiler.output.sources).map(s=>findAst(s.ast,m.astId)).find(Boolean);check(ast?.nodeType==='FunctionDefinition','entry AST function missing');}
 }
 const events=[];for(const [i,step]of trace.structLogs.entries()){
  const f=trace.frames[owner.get(i)],code=codes.find(c=>c.codeHash===f.codeHash),model=models.get(f.codeHash);
  for(const marker of markers.filter(m=>m.codeHash===f.codeHash&&m.pc===step.pc)){
   validMarker(marker,code,model,step,i,trace.structLogs,f);events.push({index:i,frameStart:f.start,id:marker.id,kind:marker.kind,codeHash:f.codeHash,pc:step.pc});
  }
 }
 const starts=events.filter(e=>e.kind==='evaluation_start');
 check(bundle.workload?.policyId&&bundle.workload.unit==='semantic-policy-stage-start'&&bundle.workload.transactionCount===1,'undefined evaluation workload');
 check(Array.isArray(bundle.workload.stageInventory)&&bundle.workload.stageInventory.length>0&&new Set(bundle.workload.stageInventory).size===bundle.workload.stageInventory.length&&bundle.workload.stageInventory.every(s=>STAGES[bundle.baseline].includes(s)),'undefined or unsupported stage inventory');
 check(starts.every(e=>bundle.workload.stageInventory.includes(e.id)),'evaluation outside declared inventory');
 const oracle=bundle.workload.expectedEvaluationStarts;
 check(Array.isArray(oracle)&&sha(starts.map(({index,frameStart,id})=>({index,frameStart,id})))===sha(oracle),'missing, duplicated or unexpected evaluations');
 check(new Set(starts.map(e=>`${e.frameStart}/${e.index}`)).size===starts.length,'duplicated evaluation starts');
 const counts=Object.fromEntries(['evaluation_start','external_entry','internal_helper','predicate_check'].map(k=>[k,events.filter(e=>e.kind===k).length]));
 return {schema:'offline-pec-ne-preparation-v1',status:'VALIDATED_FIXTURE_OR_PARTIAL_EVIDENCE_NOT_CERTIFIED',origin:bundle.origin,baseline:bundle.baseline,
  provenance:{bundleSha256:sha(bundle),compilerInputSha256:sha(compiler.input),compilerOutputSha256:sha(compiler.output),runtimeHashes:codes.map(c=>c.codeHash),traceSha256:accounting.traceSha256},
  gas:{receiptTransactionGas:accounting.receiptTransactionGas,grossExecutionGas:accounting.grossExecutionGas,intrinsicGas:accounting.intrinsicGas,refundApplied:accounting.refundApplied,boundaries:categories,
   partialPolicyOpcodeGas:categories.policy_predicate,completePEC:null,policyAllocatedETH:null,totalTransactionFeeWei:accounting.totalTransactionFeeWei},
  NE:{unit:bundle.workload.unit,policyId:bundle.workload.policyId,observedDeclaredEvaluationStarts:starts.length,completeWorkloadNE:null,counts,events},
  certificationBlockers:['Independent compiler/source/PC ownership and dynamic-entry coverage review required.','Oracle and trace completeness must be independently established, not self-attested.','Synthetic fixtures do not certify real deployed code.','Shared/opaque/refund and storage-context costs remain separate; no net policy fee allocated.']};
}
if(process.argv[1]&&resolve(process.argv[1])===fileURLToPath(import.meta.url)){
 try{const args=process.argv.slice(2),get=k=>args[args.indexOf(k)+1];check(args.includes('--input')&&args.includes('--output'),'--input BUNDLE --output NEW_FILE required');const output=validateCalibration(JSON.parse(readFileSync(get('--input'),'utf8')));writeFileSync(get('--output'),JSON.stringify(output,null,2)+'\n',{flag:'wx'});}catch(e){console.error(e.message);process.exitCode=1;}
}
