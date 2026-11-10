from pathlib import Path
import json,hashlib,csv
p=Path(__file__).resolve().parents[2];e=p/'docs/research/phase1-final-evidence'
manifest=json.loads((e/'frozen-artifacts.sha256.json').read_text());bad=[n for n,h in manifest.items() if not (p/n).is_file() or hashlib.sha256((p/n).read_bytes()).hexdigest()!=h]
if bad:raise SystemExit('BLOCKED: frozen files changed: '+', '.join(bad[:10]))
rows=list(csv.DictReader((p/'gas-comparison.csv').open()))
a=next(r for r in rows if r['workload']=='swap-8-late' and r['implementation']=='V2');b=next(r for r in rows if r['workload']=='swap-8-late' and r['implementation']=='SCOPE-v1.2-candidate')
assert a['measurement']==b['measurement']=='account_call_cold_5M_frame';assert int(a['account_call_gas'])==274132 and int(b['account_call_gas'])==264272
saved=274132-264272;pct=saved/274132*100
receipt=json.loads((p/'sdk/release-evidence/anvil/results.json').read_text());assert receipt['completed'] and receipt['passed']==32 and len(receipt['transactions'])==36 and receipt['anvilStopped']
audit=json.loads((p/'sdk/release-evidence/npm-audit-registry.json').read_text());assert audit['metadata']['vulnerabilities']['total']==0
result={'frozenFilesVerified':len(manifest),'frozenFilesChanged':bad,'scopeGas':{'baseline':274132,'candidate':264272,'saving':saved,'percent':pct,'boundary':'archived matched cold eight-asset late-scan account-call frame, 5M gas provision; not receipt gas'},'archivedAnvil':{'groups':32,'receipts':36,'reexecuted':False},'archivedRegistryAuditKnownVulnerabilities':0,'formalVerification':'NOT RUN'}
(e/'artifact-verification.json').write_text(json.dumps(result,indent=2))
print(f'PASS frozen artifacts: {len(manifest)} files; no changes')
print(f'ARCHIVED SCOPE RESULT: 274132 -> 264272 account-call gas; {saved} saved ({pct:.2f}%) only for matched cold eight-asset swap')
