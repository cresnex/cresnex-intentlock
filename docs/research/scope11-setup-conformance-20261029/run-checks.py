import subprocess,json,re
from pathlib import Path
D=Path('docs/research/scope11-setup-conformance-20261029');results=[]
for name in ['scope11-setup-conformance','scope11-setup-receipts','scope11-experiment','scope-phase3-deadline-wait','scope-phase3-fixed-fees','scope-phase3-latency','scope-phase3-v2-adapter','scope-phase3-comparative-bridge']:
 r=subprocess.run(['node',f'web/scripts/{name}.test.mjs'],capture_output=True,text=True);(D/f'{name}.tap').write_text(r.stdout+r.stderr);counts={k:int(v)for k,v in re.findall(r'^# (tests|pass|fail|skipped) (\d+)$',r.stdout,re.M)};results.append({'name':name,'exit':r.returncode,**counts})
 if r.returncode or not counts.get('pass') or counts.get('fail'):raise SystemExit('offline check failed: '+name)
(D/'test-summary.json').write_text(json.dumps(results,indent=2))
for cmd,where,log in [(['forge','fmt','--check'],'contracts','format'),(['npm','run','lint'],'web','lint'),(['npm','run','typecheck'],'web','typecheck'),(['npm','run','build'],'web','build')]:
 with (D/(log+'.log')).open('w')as f:r=subprocess.run(cmd,cwd=where,stdout=f,stderr=subprocess.STDOUT)
 if r.returncode:raise SystemExit(log+' failed')
print('PASS',sum(x['pass']for x in results),'Node tests; format/lint/typecheck/build passed')
