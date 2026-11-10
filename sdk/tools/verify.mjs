import ts from 'typescript';
import { fileURLToPath } from 'node:url';
import path from 'node:path';
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const file = ts.readConfigFile(path.join(root,'tsconfig.json'),ts.sys.readFile);
const config = ts.parseJsonConfigFileContent(file.config,ts.sys,root);
const program = ts.createProgram(config.fileNames,config.options);
const diagnostics = ts.getPreEmitDiagnostics(program);
if(diagnostics.length) throw new Error(ts.formatDiagnosticsWithColorAndContext(diagnostics,{getCanonicalFileName:f=>f,getCurrentDirectory:()=>root,getNewLine:()=> '\n'}));
const emitted=program.emit();
if(emitted.emitSkipped) throw new Error('SDK build did not emit');
const { cases } = await import('../test/cases.mjs');
let passed=0;const failures=[];
for(const {name,run} of cases){try{await run();passed++;}catch(error){failures.push({name,message:error.message});}}
console.log(JSON.stringify({typecheck:'PASS',passed,failed:failures.length,failures},null,2));
if(failures.length)process.exitCode=1;
