"""Read-only local Git/documentation audit; no chain or research execution."""
from pathlib import Path
import subprocess,json,hashlib
D=Path(__file__).resolve().parent;R=D.parents[2]
commits=subprocess.check_output(['git','rev-list','--all'],cwd=R,text=True).splitlines();matches=[]
pattern=r'(^|[^[:alnum:]_])(SIVA|OBER|EBAQ)($|[^[:alnum:]_])'
for c in commits:
 cmd=['git','grep','-i','-n','-I','-E',pattern,c,'--','README*','docs','paper-artifacts/system','contracts/src','scripts','src','research']
 r=subprocess.run(cmd,cwd=R,text=True,capture_output=True)
 if r.returncode not in [0,1]:raise RuntimeError(r.stderr)
 if r.stdout:matches.extend(r.stdout.splitlines())
tracked=subprocess.check_output(['git','ls-files','contracts/src','docs','README.md','paper-artifacts/system'],cwd=R,text=True).splitlines()
work=[]
for root in ['contracts/src','contracts/research','docs','paper-artifacts/system','README.md']:
 cmd=['rg','-i','-n','-I','-e',r'\b(SIVA|OBER|EBAQ)\b',root,'--glob','!**/scope11-small-validation-20261029/**','--glob','!**/scope11-evaluation-review-20261029/**','--glob','!**/artifacts/**','--glob','!**/cache/**','--glob','!*.jsonl','--glob','!*.patch','--glob','!*.tap','--glob','!*.log','--glob','!*.yul']
 r=subprocess.run(cmd,cwd=R,text=True,capture_output=True)
 if r.returncode not in [0,1]:raise RuntimeError(r.stderr)
 work.extend(r.stdout.splitlines())
result={'status':'READ_ONLY_AUDIT_COMPLETE','reachable_local_commits_searched':len(commits),'commits':commits,'historical_exact_label_matches':matches,'working_tree_exact_label_matches':work,'history_scope':'Reachable local commits; README/docs/system artifacts and implementation/script source paths. Not external papers, remote-only history, or binary vendor audits.','labels':{k:{'formal_name_support':'UNSUPPORTED_IN_SEARCHED_LOCAL_EVIDENCE','authoritative_mapping':None,'component_mappings_may_be_described_but_not_claimed_as_authoritative':True}for k in ['SIVA','OBER','EBAQ']},'source_sha256':{p:hashlib.sha256((R/p).read_bytes()).hexdigest()for p in ['contracts/src/CresnexIntentLockAccountV2.sol','contracts/src/policies/Phase4PolicyValidator.sol','contracts/src/interfaces/ICresnexIntentLockV2.sol']}}
with(D/'algorithm-history-audit.json').open('x')as f:json.dump(result,f,indent=2);f.write('\n')
print('Commits',len(commits),'historical label matches',len(matches),'working matches',len(work))
