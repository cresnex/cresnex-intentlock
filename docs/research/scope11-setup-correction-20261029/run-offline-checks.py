from pathlib import Path
import subprocess,json,re
R=Path.cwd();D=R/'docs/research/scope11-setup-correction-20261029';rows=[]
files=sorted((R/'web/scripts').glob('scope-phase3*.test.mjs'))+[R/'web/scripts/scope11-experiment.test.mjs',R/'web/scripts/scope11-setup-receipts.test.mjs']
for p in files:
 r=subprocess.run(['node',str(p)],cwd=R,capture_output=True,text=True)
 (D/(p.stem+'.tap')).write_text(r.stdout+r.stderr)
 counts={k:int(v) for k,v in re.findall(r'^# (tests|pass|fail|skipped) (\d+)$',r.stdout,re.M)}
 rows.append({'file':str(p.relative_to(R)),'exit':r.returncode,'counts':counts})
 if r.returncode or not counts.get('tests') or counts.get('fail'):break
(D/'node-summary.json').write_text(json.dumps(rows,indent=2));print(json.dumps(rows,indent=2))
if len(rows)!=len(files) or any(x['exit'] or x['counts'].get('fail') for x in rows):raise SystemExit(1)
for cmd,name in [(['npm','run','lint'],'frontend-lint'),(['npm','run','typecheck'],'frontend-typecheck'),(['npm','run','build'],'frontend-build')]:
 with (D/(name+'.log')).open('w') as f:r=subprocess.run(cmd,cwd=R/'web',stdout=f,stderr=subprocess.STDOUT)
 if r.returncode:raise SystemExit(name+' failed')
