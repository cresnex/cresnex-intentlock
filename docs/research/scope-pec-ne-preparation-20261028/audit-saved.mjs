// Existing evidence only. Imports contain no call to a live runtime.
import {readFileSync,writeFileSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import {keccak256} from '../../../web/node_modules/viem/_esm/index.js';
import {loadTraceProvenanceContext,buildPcSourceTable} from '../../../web/scripts/paper-trace-provenance.mjs';
import {attributeSaved} from '../../../web/scripts/scope-phase2-source-attribution.mjs';
import {validateCompilerCode,sha,validateCalibration} from '../../../web/scripts/scope-pec-ne-offline.mjs';
import {calibrationFixture} from '../../../web/scripts/scope-pec-ne-fixtures.mjs';
const root=fileURLToPath(new URL('../../../',import.meta.url)),dir=fileURLToPath(new URL('./',import.meta.url));
const load=p=>JSON.parse(readFileSync(root+p,'utf8')),write=(name,x)=>writeFileSync(dir+'v3-'+name,JSON.stringify(x,null,2)+'\n',{flag:'wx'});
const ctx=loadTraceProvenanceContext(),buildPath=`contracts/out/build-info/${ctx.buildId}.json`,build=load(buildPath),compiler={version:build.solcVersion,input:build.input,output:build.output};
const journal=readFileSync(root+'docs/research/scope-phase3-research-pilot-20261028/pilot-001/raw-journal.jsonl','utf8').trim().split('\n').map(JSON.parse);
const contracts=[['A','src/baselines/SignatureOnlyAccount.sol','SignatureOnlyAccount'],['B','src/baselines/SpendLimitGuardAccount.sol','SpendLimitGuardAccount'],['C','src/baselines/PathAndSpendGuardAccount.sol','PathAndSpendGuardAccount'],['D','src/CresnexIntentLockAccountV2.sol','CresnexIntentLockAccountV2'],['D-validator','src/policies/Phase4PolicyValidator.sol','Phase4PolicyValidator']];
const artifacts=[];
for(const [baseline,path,name]of contracts){
 const artifactPath=`contracts/out/${name}.sol/${name}.json`,a=load(artifactPath),code={sourcePath:path,contractName:name,bytecode:a.deployedBytecode.object,codeHash:keccak256(a.deployedBytecode.object),sourceMap:a.deployedBytecode.sourceMap,sites:[]};
 const model=validateCompilerCode(compiler,code);
 const runtimeMatches=[];
 for(const row of journal)if(row.transport?.method==='eth_getCode'&&row.transport.result!=='0x'){
  try{const observed={...code,bytecode:row.transport.result,codeHash:keccak256(row.transport.result)};validateCompilerCode(compiler,observed);const key=`${row.trial_id}/${row.transport.params[0]}`;if(!runtimeMatches.some(x=>x.key===key))runtimeMatches.push({key,runtimeHash:observed.codeHash});}catch{/* Other code belongs to a different contract; never classify by address alone. */}
 }
 const entries=[...model.table.values()],source=Buffer.from(build.input.sources[path].content),actual=readFileSync(root+'contracts/'+path);if(!source.equals(actual))throw Error('current source/compiler input mismatch');
 artifacts.push({baseline,path,contract:name,artifactPath,artifactSha256:sha(readFileSync(root+artifactPath)),sourceSha256:sha(actual),compiledTemplateKeccak:code.codeHash,
  runtimeTemplateMatches:runtimeMatches,pcSourceEntries:entries.length,unmappedOrGeneratedSourceEntries:entries.filter(e=>e.fileId<0).length,
  artifactFunctionDebugEntries:Object.keys(model.compiled.functionDebugData??{}).length,sourceMapSha256:sha(code.sourceMap),immutableReferences:a.deployedBytecode.immutableReferences,
  compilerBytecodeAndSourceMapMatch:true,primaryPEC:null,primaryNE:null});
}
const old=attributeSaved(root+'docs/research/scope-smoke-validation/raw-profile/observations.jsonl',root+'docs/research/scope-smoke-validation/analysis/validated-smoke.json');
write('saved-partial-replay.json',old);
const fixture=calibrationFixture();write('synthetic-calibration-bundle.json',fixture);write('synthetic-calibration-validation.json',validateCalibration(fixture));
const pilotPath='docs/research/scope-phase3-research-pilot-20261028/freeze-001/request.json',pilot=load(pilotPath);
if(pilot.request_hash!=='6dd5ce1655e1a608da41dbfc6399a3a7266ea30cbe724666ef8eb5f596f450c6')throw Error('wrong accepted pilot');
write('compiler-evidence-audit.json',{status:'OFFLINE_COMPILER_AND_HISTORICAL_TRACE_AUDIT_NOT_CERTIFICATION',buildPath,buildId:ctx.buildId,buildSha256:sha(readFileSync(root+buildPath)),compilerVersion:build.solcLongVersion,settings:build.input.settings,
 compilerInputSha256:sha(build.input),compilerOutputSha256:sha(build.output),artifacts,
 priorDiagnosticInputSha256:sha(readFileSync(root+'docs/research/scope-instrumentation-validation/compiler-diagnostic-standard-input.json')),
 priorDiagnosticOutputSha256:sha(readFileSync(root+'docs/research/scope-instrumentation-validation/compiler-diagnostic-standard-output.json')),
 preservedResearchRequestHash:pilot.request_hash,preservedJournalSha256:sha(readFileSync(root+'docs/research/scope-phase3-research-pilot-20261028/pilot-001/raw-journal.jsonl')),
 researchPilotOpcodeTraces:journal.filter(x=>x.transport?.method?.startsWith('debug_')).length,
 limitations:['Masked templates verify instruction layout; full deployed runtime hashes stay distinct and must also match the deployment freeze.','Current standard build omits functionDebugData. Prior diagnostic output supplies it only for D and validator.','Accepted research pilot has no opcode traces. Historical source attribution remains partial and was not relabeled as pilot evidence.']});
console.log('Five compiler contracts audited, saved Phase 2 partial traces replayed, one synthetic calibration validated. No RPC or chain launched.');
