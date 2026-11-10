// Hand-calculated synthetic bytecode/trace oracle, never a research measurement.
import {keccak256} from 'viem';
import {sha} from './scope-pec-ne-offline.mjs';
export function sealFixture(b){b.review.mappingSha256=sha(b.codes);b.review.compilerInputSha256=sha(b.compiler.input);b.review.compilerOutputSha256=sha(b.compiler.output);return b;}
export function calibrationFixture(){
 const root='0xf100',child='0x5b5f5f1400',address='0x0000000000000000000000000000000000000001',target='0x0000000000000000000000000000000000000002';
 const source='function policy() { return 1 == 1; }',path='fixture.sol',id='SYNTHETIC-REVIEW-ONLY';
 const atom={id:11,nodeType:'BinaryOperation',operator:'==',src:'4:4:0',typeDescriptions:{typeString:'bool'}};
 const fn={id:10,nodeType:'FunctionDefinition',src:`0:${source.length}:0`,body:{nodes:[atom]}};
 const site=(pc,start,length,boundary)=>({pc,sourceFile:path,sourceId:0,sourceRange:[start,length],boundary,reviewId:id});
 const code=(bytecode,name,sourceMap,sites)=>({bytecode,codeHash:keccak256(bytecode),sourcePath:path,contractName:name,sourceMap,sites});
 const codes=[code(root,'Root',`0:${source.length}:0;0:${source.length}:0`,[site(0,0,source.length,'policy_support'),site(1,0,source.length,'authorization')]),
  code(child,'Policy',`0:${source.length}:0;4:4:0;4:4:0;4:4:0;0:${source.length}:0`,[site(0,0,source.length,'policy_predicate'),site(1,4,4,'policy_predicate'),site(2,4,4,'policy_predicate'),site(3,4,4,'policy_predicate'),site(4,0,source.length,'policy_predicate')])];
 const compiler={version:'0.8.26',input:{language:'Solidity',sources:{[path]:{content:source}},settings:{optimizer:{enabled:true,runs:200},viaIR:true,evmVersion:'cancun'}},output:{sources:{[path]:{id:0,ast:{nodes:[fn]}}},contracts:{[path]:Object.fromEntries(codes.map(c=>[c.contractName,{evm:{deployedBytecode:{object:c.bytecode.slice(2),sourceMap:c.sourceMap,immutableReferences:{},functionDebugData:c.contractName==='Policy'?{policy:{id:10,entryPoint:0}}:{}}}}]))}}};
 const hash='0x'+'a'.repeat(64),stack=[];
 const logs=[{depth:1,pc:0,op:'CALL',gas:1000,gasCost:510,stack:['0x02','0x1f4']},
  {depth:2,pc:0,op:'JUMPDEST',gas:500,gasCost:1,stack},
  {depth:2,pc:1,op:'PUSH0',gas:499,gasCost:2,stack},
  {depth:2,pc:2,op:'PUSH0',gas:497,gasCost:2,stack},
  {depth:2,pc:3,op:'EQ',gas:495,gasCost:3,stack},
  {depth:2,pc:4,op:'STOP',gas:492,gasCost:0,stack},
  {depth:1,pc:1,op:'STOP',gas:982,gasCost:0,stack}];
 const marker=(kind,name)=>({id:name,kind,codeHash:codes[1].codeHash,pc:0,astId:10,reviewId:id,entry:{kind:'external-dispatch',selector:'0x12345678'}});
 return sealFixture({schema:'pec-ne-fixture-bundle-v1',baseline:'D',origin:'SYNTHETIC_FIXTURE',compiler,codes,review:{id},
  trace:{structLogs:logs,frames:[{start:0,end:6,bytecode:root,codeHash:codes[0].codeHash,address,storageAddress:address},
   {start:1,end:5,bytecode:child,codeHash:codes[1].codeHash,address:target,storageAddress:target,input:'0x12345678',selector:'0x12345678',dispatchVerified:true,dispatchEntryPc:0}],
   complete:true,truncated:false,disableStack:false,failed:false,chainId:31337,hardfork:'cancun',callData:'0x',accessList:[],transactionType:'eip1559',transactionHash:hash,
   receipt:{transactionHash:hash,status:1,gasUsed:'21018',effectiveGasPrice:'2000000000'},intrinsicGas:21000,refundApplied:0},
  markers:[marker('evaluation_start','validateShape'),marker('external_entry','validate-shape'),{kind:'predicate_check',id:'atom-11',astId:11,ast:atom,codeHash:codes[1].codeHash,pc:3,reviewId:id}],
  workload:{policyId:'SYNTHETIC-POLICY',unit:'semantic-policy-stage-start',stageInventory:['validateShape'],transactionCount:1,expectedEvaluationStarts:[{index:1,frameStart:1,id:'validateShape'}]}});
}
