from pathlib import Path
import subprocess,json,re
R=Path.cwd();D=R/'docs/research/scope11-small-validation-20261029';records=[]
files=sorted((R/'web/scripts').glob('scope-phase3*.test.mjs'))+[R/'web/scripts'/f'{name}.test.mjs'for name in ['scope11-experiment','scope11-setup-receipts','scope11-setup-conformance','scope11-swap-research','scope11-small-validation']]
for p in files:
 r=subprocess.run(['node',str(p)],capture_output=True,text=True);(D/(p.stem+'.tap')).write_text(r.stdout+r.stderr);counts={k:int(v)for k,v in re.findall(r'^# (tests|pass|fail|skipped) (\d+)$',r.stdout,re.M)};records.append({'file':str(p.relative_to(R)),'exit':r.returncode,**counts})
 if r.returncode or not counts.get('pass') or counts.get('fail'):raise SystemExit('Node preflight failed: '+str(p))
(D/'node-summary.json').write_text(json.dumps(records,indent=2))
forge=['forge','test','--offline','--threads','1','--fuzz-seed','0x7fcb5c43c45f4a18702ba9d58eac77cb95c02b4f011406c4143d7483c801f5f8','--out',str(D/'artifacts'),'--cache-path',str(D/'cache'),'--json']
with (D/'contract-tests.json').open('w')as out,(D/'contract-tests.stderr').open('w')as err:r=subprocess.run(forge,cwd=R/'contracts',stdout=out,stderr=err)
if r.returncode:raise SystemExit('Contract preflight failed')
for cmd,cwd,name in [(['forge','fmt','--check'],R/'contracts','format'),(['npm','run','lint'],R/'web','lint'),(['npm','run','typecheck'],R/'web','typecheck'),(['npm','run','build'],R/'web','build')]:
 with (D/(name+'.log')).open('w')as out:r=subprocess.run(cmd,cwd=cwd,stdout=out,stderr=subprocess.STDOUT)
 if r.returncode:raise SystemExit(name+' failed')
print('PASS: sequential offline preflight; Node tests',sum(x['pass']for x in records))
