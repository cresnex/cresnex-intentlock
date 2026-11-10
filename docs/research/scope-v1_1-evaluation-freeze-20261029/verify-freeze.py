"""Read-only verification of the sealed V1.1 candidate package and workspace bindings."""
from pathlib import Path
import json,hashlib,stat,subprocess
D=Path(__file__).resolve().parent;R=D.parents[2];F=D/'freeze-001'
def sha(p):
 x=hashlib.sha256()
 with Path(p).open('rb') as f:
  for c in iter(lambda:f.read(1024*1024),b''):x.update(c)
 return x.hexdigest()
m=json.loads((F/'MANIFEST.json').read_text());body={k:v for k,v in m.items() if k!='freeze_id'}
assert hashlib.sha256(json.dumps(body,sort_keys=True,separators=(',',':'),ensure_ascii=False).encode()).hexdigest()==m['freeze_id'],'freeze ID mismatch'
seal=json.loads((D/'SEAL.json').read_text());assert seal['freeze_id']==m['freeze_id'] and seal['manifest_sha256']==sha(F/'MANIFEST.json')
actual={str(p.relative_to(F)) for p in F.rglob('*') if p.is_file()};assert actual==set(m['files'])|{'MANIFEST.json'},'file-set mismatch'
for name,record in m['files'].items():
 p=F/name;assert not p.is_symlink() and p.stat().st_size==record['bytes'] and sha(p)==record['sha256'],name
for p in [F,*F.rglob('*')]:assert stat.S_IMODE(p.stat().st_mode)&0o222==0,'read-only guard missing: '+str(p)
for name,value in m['workspace_source_bindings'].items():assert sha(R/name)==value,'workspace differs: '+name
assert subprocess.check_output(['git','branch','--show-current'],cwd=R,text=True).strip()=='research/scope'
assert m['research_execution_authorized'] is False and m['anvil_execution_authorized'] is False
print(json.dumps({'status':'PASS','freeze_id':m['freeze_id'],'files_verified':len(m['files']),'workspace_source_bindings_verified':len(m['workspace_source_bindings']),'read_only_guard_verified':True,'execution_authorized':False},indent=2))
