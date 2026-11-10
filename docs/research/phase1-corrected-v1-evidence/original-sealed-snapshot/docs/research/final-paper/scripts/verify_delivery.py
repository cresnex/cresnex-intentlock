"""Verify a sealed delivery and its original evidence, without rewriting anything."""
import hashlib,json,sys
from pathlib import Path
P=Path(__file__).resolve().parents[1];R=P.parents[2]
def sha(p):
 h=hashlib.sha256()
 with p.open('rb') as f:
  for b in iter(lambda:f.read(1048576),b''):h.update(b)
 return h.hexdigest()
s=json.loads((P/'PACKAGE-SEAL.json').read_text());payload=s['payload'];actual=hashlib.sha256(json.dumps(payload,sort_keys=True,separators=(',',':')).encode()).hexdigest();errors=[]
if actual!=s['sha256']:errors.append('seal payload hash mismatch')
for rel,h in payload['files'].items():
 if not (P/rel).is_file() or sha(P/rel)!=h:errors.append('delivered file '+rel)
for name in ['source-bindings.json','live-evidence-index.json']:
 for rel,h in json.loads((P/'data'/name).read_text()).items():
  if not (R/rel).is_file() or sha(R/rel)!=h:errors.append('original evidence '+rel)
print(json.dumps({'status':'PASS' if not errors else 'FAIL','seal':s['sha256'],'delivered_files':len(payload['files']),'errors':errors},indent=2));sys.exit(bool(errors))
