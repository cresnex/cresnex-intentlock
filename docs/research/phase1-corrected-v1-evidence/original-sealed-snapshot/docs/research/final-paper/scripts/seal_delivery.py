"""Create a content-addressed paper delivery manifest; does not commit or publish."""
import hashlib,json
from pathlib import Path
P=Path(__file__).resolve().parents[1]
def sha(f):
 h=hashlib.sha256()
 with f.open('rb') as stream:
  for b in iter(lambda:stream.read(1048576),b''):h.update(b)
 return h.hexdigest()
files={}
for f in sorted(P.rglob('*')):
 if not f.is_file():continue
 rel=f.relative_to(P);parts=rel.parts
 if rel.name=='PACKAGE-SEAL.json' or '__pycache__' in parts or parts[0]=='tmp' or any(x in parts for x in ['contracts-out','contracts-cache']):continue
 files[str(rel)]=sha(f)
payload={'schema':'scope11-paper-delivery-v1','delivery_date':'2026-10-31','branch':'research/scope','submission_ready':False,'human_review_draft_complete':True,'security_status':'Two auth diagnostics passed; first containment submitted/incomplete; seven unexecuted; no retry','complete_PEC':None,'whole_program_NE':None,'precise_mining_latency':None,'files':files}
digest=hashlib.sha256(json.dumps(payload,sort_keys=True,separators=(',',':')).encode()).hexdigest()
(P/'PACKAGE-SEAL.json').write_text(json.dumps({'sha256':digest,'payload':payload},indent=2)+'\n');print(digest,len(files))
