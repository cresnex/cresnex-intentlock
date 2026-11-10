import test from 'node:test';
import assert from 'node:assert/strict';
import {keccak256} from 'viem';
import {validateCalibration,validateCompilerCode,sha} from './scope-pec-ne-offline.mjs';
import {calibrationFixture,sealFixture} from './scope-pec-ne-fixtures.mjs';
test('exclusive nested gas is conserved; logical evaluation, external entry and predicate are separate',()=>{
 const r=validateCalibration(calibrationFixture());assert.equal(r.gas.grossExecutionGas,'18');assert.equal(r.gas.boundaries.policy_predicate,'8');assert.equal(r.gas.boundaries.policy_support,'10');assert.equal(r.gas.boundaries.unassigned,'0');
 assert.equal(r.NE.observedDeclaredEvaluationStarts,1);assert.deepEqual(r.NE.counts,{evaluation_start:1,external_entry:1,internal_helper:0,predicate_check:1});
 assert.equal(r.gas.completePEC,null);assert.equal(r.NE.completeWorkloadNE,null);assert.equal(r.gas.policyAllocatedETH,null);
});
for(const baseline of ['B','C'])test(`${baseline} supports only explicitly reviewed fixture scope, no inherited D certification`,()=>{const b=calibrationFixture();b.baseline=baseline;b.workload.stageInventory=['spendBound'];b.workload.expectedEvaluationStarts[0].id='spendBound';b.markers[0].id='spendBound';assert.equal(validateCalibration(b).gas.completePEC,null);});
for(const [name,mutate]of Object.entries({
 runtime:b=>b.codes[0].codeHash='0x'+'0'.repeat(64),
 compilerMap:b=>b.compiler.output.contracts['fixture.sol'].Policy.evm.deployedBytecode.sourceMap='0:1:0',
 sourceRange:b=>b.codes[1].sites[1].sourceRange=[4,999],sourceId:b=>b.codes[1].sites[1].sourceId=7,
 sourceContent:b=>b.compiler.input.sources['fixture.sol'].content='x',
 compilerSettings:b=>b.compiler.input.settings.optimizer.runs=1,
 opcode:b=>b.trace.structLogs[4].op='LT',pc:b=>b.trace.structLogs[4].pc=99,
 incomplete:b=>b.trace.complete=false,truncated:b=>b.trace.truncated=true,stack:b=>delete b.trace.structLogs[0].stack,
 missingFrame:b=>b.trace.frames.pop(),overlappingFrame:b=>b.trace.frames.push(b.trace.frames[1]),
 storageIdentity:b=>b.trace.frames[1].storageAddress=b.trace.frames[0].address,
 target:b=>b.trace.structLogs[0].stack[0]='0x03',
 receipt:b=>b.trace.receipt.gasUsed='21019',outcome:b=>b.trace.failed=true,
 identity:b=>b.trace.receipt.transactionHash='0x'+'b'.repeat(64),
 sourceHash:b=>b.review.compilerInputSha256='wrong',mappingHash:b=>b.review.mappingSha256='wrong',
 missingEvaluation:b=>b.markers=b.markers.filter(m=>m.kind!=='evaluation_start'),
 duplicatedMarker:b=>b.markers.push(b.markers[0]),
 duplicatedCount:b=>b.markers.push({...b.markers[0],id:'same-evaluation-counted-twice'}),
 missingOracle:b=>b.workload.expectedEvaluationStarts=[],
 undefinedUnit:b=>b.workload.unit='function-entry',
 mismatchedStage:b=>b.workload.stageInventory=['unrecognized-stage'],
 duplicateStage:b=>b.workload.stageInventory.push('validateShape'),
 redefinedUnit:b=>b.workload.unit='policy-decision-attempt',
 unsupportedBaseline:b=>b.baseline='A',unknownBaseline:b=>b.baseline='SCOPE',
 missingDebug:b=>delete b.compiler.output.contracts['fixture.sol'].Policy.evm.deployedBytecode.functionDebugData,
 wrongEntry:b=>b.trace.frames[1].input='0x87654321',
 wrongAtom:b=>b.markers[2].astId=100,
 compoundAtom:b=>b.compiler.output.sources['fixture.sol'].ast.nodes[0].body.nodes[0].operator='&&',
 intrinsic:b=>b.trace.intrinsicGas=21001,
 accessList:b=>b.trace.accessList=[{address:'0x00'}],
 refund:b=>{b.trace.refundApplied=5000;b.trace.receipt.gasUsed='16018';},
 missingTerminal:b=>b.trace.structLogs.pop(),
 opcodeCost:b=>b.trace.structLogs[2].gasCost=9,
 missingInterior:b=>b.trace.structLogs[2].pc=3,
 unsupportedFork:b=>b.trace.hardfork='prague',
}))test(`reject ${name}`,()=>{const b=calibrationFixture();mutate(b);if(!['mappingHash','sourceHash'].includes(name))sealFixture(b);assert.throws(()=>validateCalibration(b));});
test('transaction refund is reconciled but never assigned to policy',()=>{const b=calibrationFixture();b.trace.refundApplied=2;b.trace.receipt.gasUsed='21016';const r=validateCalibration(b);assert.equal(r.gas.boundaries.policy_predicate,'8');assert.equal(r.gas.refundApplied,'2');assert.equal(r.gas.completePEC,null);});
test('unmapped source and explicitly shared instructions remain separate, not silently policy gas',()=>{const b=calibrationFixture();b.codes[1].sites=b.codes[1].sites.filter(s=>s.pc!==1);b.codes[1].sites.find(s=>s.pc===2).boundary='shared';const r=validateCalibration(sealFixture(b));assert.equal(r.gas.boundaries.unassigned,'2');assert.equal(r.gas.boundaries.shared,'2');assert.equal(r.gas.boundaries.policy_predicate,'4');assert.equal(r.gas.completePEC,null);});
test('compiled template masks only immutable PUSH data while keeping the full runtime hash',()=>{
 const b=calibrationFixture(),code=b.codes[0],compiled=b.compiler.output.contracts['fixture.sol'].Root.evm.deployedBytecode;
 compiled.object='600100';compiled.immutableReferences={1:[{start:1,length:1}]};code.bytecode='0x600200';code.codeHash=keccak256(code.bytecode);code.sites=[];
 assert.doesNotThrow(()=>validateCompilerCode(b.compiler,code));compiled.immutableReferences={};assert.throws(()=>validateCompilerCode(b.compiler,code),/runtime/);
 compiled.immutableReferences={1:[{start:0,length:1}]};assert.throws(()=>validateCompilerCode(b.compiler,code),/opcode/);
});
test('compiler-retained internal stage and helper entries use executed JUMP targets, never line hits',()=>{
 const b=calibrationFixture(),c=b.codes[1],length=b.compiler.input.sources['fixture.sol'].content.length;
 c.bytecode='0x6003565b5f5f1400';c.codeHash=keccak256(c.bytecode);c.sourceMap=`0:${length}:0;0:${length}:0;0:${length}:0;4:4:0;4:4:0;4:4:0;0:${length}:0`;
 c.sites=[0,2,3,4,5,6,7].map(pc=>({pc,sourceFile:'fixture.sol',sourceId:0,sourceRange:[4,5,6].includes(pc)?[4,4]:[0,length],boundary:'policy_predicate',reviewId:b.review.id}));
 const compiled=b.compiler.output.contracts['fixture.sol'].Policy.evm.deployedBytecode;compiled.object=c.bytecode.slice(2);compiled.sourceMap=c.sourceMap;compiled.functionDebugData.policy.entryPoint=3;
 const head={...b.trace.structLogs[0]},end={...b.trace.structLogs.at(-1),gas:971};
 b.trace.structLogs=[head,...[[0,'PUSH1',500,3,[]],[2,'JUMP',497,8,['03']],[3,'JUMPDEST',489,1,[]],[4,'PUSH0',488,2,[]],[5,'PUSH0',486,2,[]],[6,'EQ',484,3,[]],[7,'STOP',481,0,[]]].map(([pc,op,gas,gasCost,stack])=>({depth:2,pc,op,gas,gasCost,stack})),end];
 b.trace.frames[0].end=8;b.trace.frames[1]={...b.trace.frames[1],end:7,bytecode:c.bytecode,codeHash:c.codeHash};b.trace.receipt.gasUsed='21029';
 b.markers=b.markers.filter(m=>m.kind!=='external_entry');for(const m of b.markers){m.codeHash=c.codeHash;m.pc=m.kind==='predicate_check'?6:3;if(m.kind==='evaluation_start')m.entry={kind:'internal-jump'};}
 b.markers.push({...b.markers[0],id:'retained-helper',kind:'internal_helper'});b.workload.expectedEvaluationStarts[0].index=3;
 const r=validateCalibration(sealFixture(b));assert.equal(r.NE.counts.evaluation_start,1);assert.equal(r.NE.counts.internal_helper,1);assert.equal(r.NE.counts.predicate_check,1);assert.equal(r.NE.completeWorkloadNE,null);
 b.trace.structLogs[2].stack=['04'];assert.throws(()=>validateCalibration(b),/control-flow/);
});

test('file-byte SHA-256 hashes raw bytes rather than Buffer JSON',()=>{assert.equal(sha(Buffer.from('abc')),'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad');});
