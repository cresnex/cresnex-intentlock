#!/usr/bin/env python3
import csv,hashlib,json,pathlib,subprocess
p=pathlib.Path(__file__).resolve().parent
root=p.parents[2]
h=lambda f:hashlib.sha256(f.read_bytes()).hexdigest()
before=json.loads((p/'preservation-before.json').read_text())
for name,digest in before.items():
 assert h(root/name)==digest, name
assert subprocess.check_output(['git','branch','--show-current'],cwd=root,text=True).strip()=='research/scope'
assert subprocess.check_output(['git','for-each-ref','--format=%(refname) %(objectname)'],cwd=root,text=True)==(p/'refs-before.txt').read_text()
old=root/'docs/research/scope11-small-validation-20261029'
s=json.loads((old/'EVIDENCE-SEAL.json').read_text()); sid=s.pop('seal_id')
assert hashlib.sha256(json.dumps(s,sort_keys=True,separators=(',',':')).encode()).hexdigest()==sid
for name,record in s['files'].items(): assert h(old/name)==record['sha256'],name
f=json.loads((p/'security-fixtures.json').read_text())
assert f['execution_enabled'] is False and f['approval'] is None
assert (f['total_selected_transactions'],f['total_setup_transactions'],f['total_broadcasts'])==(14,42,56)
e=json.loads((p/'test-evidence.json').read_text())
for name,digest in e['source_sha256'].items(): assert h(root/name)==digest
assert h(root/e['source_test_result'])==e['source_test_result_sha256']
assert set(e['algorithms'])=={'SIVA','OBER','EBAQ','SCOPE V1.1'}
for name in ['algorithm-test-matrix.csv','security-readiness.csv','manuscript-checklist.csv']:
 assert list(csv.DictReader((p/name).open())),name
print(json.dumps({'status':'PASS','preserved_files':len(before),'accepted_evidence_seal':sid,'branch':'research/scope','refs_unchanged':True,'live_execution_enabled':False,'new_transactions':0},indent=2))
