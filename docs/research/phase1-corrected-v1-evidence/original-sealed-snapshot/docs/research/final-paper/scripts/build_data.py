"""Offline-only evidence extraction. Never starts a chain or sends a transaction."""
import csv, hashlib, json, re
from decimal import Decimal
from pathlib import Path
ROOT=Path(__file__).resolve().parents[4]
OUT=ROOT/'docs/research/final-paper'

def sha(p):
 h=hashlib.sha256()
 with open(p,'rb') as f:
  for b in iter(lambda:f.read(1048576),b''):h.update(b)
 return h.hexdigest()
def number(v):
 if v in ('success','reverted'):return int(v=='success')
 return int(v,16) if isinstance(v,str) and v.startswith('0x') else int(v)
def writejson(p,d):p.write_text(json.dumps(d,indent=2)+'\n')
def csvout(name,rows):
 with (OUT/'data'/name).open('w') as f:
  w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
def saving(a,b):
 if a<=0:raise ValueError('positive baseline required')
 return a-b,Decimal(a-b)*100/Decimal(a)
def main():
 sources={};rows=[]
 studies={'exploratory':'scope11-swap-research-20261029/run-001/RESULTS.json','validation':'scope11-small-validation-20261029/run-001/RESULTS.json','replay_diagnostic':'scope11-replay-conformance-runs/run-001/RESULTS.json','auth_containment_diagnostic':'scope11-security-conformance-runs/run-001/FAILED.json'}
 for study,rel in studies.items():
  p=ROOT/'docs/research'/rel;sources[str(p.relative_to(ROOT))]=sha(p);d=json.loads(p.read_text())
  seen=set()
  for index,r in enumerate(d['rows']):
   if r['id'] in seen:raise ValueError('duplicate trial id')
   seen.add(r['id']);o=r.get('observation',r);receipt=o['receipt'];t=o['timing']['summary'];tx=o['transaction'];g=number(receipt['gasUsed']);price=number(receipt['effectiveGasPrice']);th=receipt['transactionHash']
   if th!=tx['hash'] or number(tx['chainId'])!=31337:raise ValueError('transaction/chain mismatch')
   if number(tx['maxFeePerGas'])!=2000000000 or number(tx['maxPriorityFeePerGas'])!=2000000000:raise ValueError('fee mismatch')
   row=dict(study=study,id=r['id'],arm=r['arm'],source=str(p.relative_to(ROOT)),source_sha256=sources[str(p.relative_to(ROOT))],source_row=index,freeze=d.get('freeze',d.get('freeze_id')),transaction_hash=th,receipt_status=number(receipt['status']),receipt_gas=g,effective_gas_price_wei=price,fee_wei=g*price,submission_ms=t['submission_ms'],receipt_observation_ms=t['receipt_observation_ms'],total_processing_ms=t['total_processing_ms'],classification=r.get('outcome',r.get('result',{})).get('classification'),complete_PEC='N/A',whole_program_NE='N/A',precise_mining_latency='N/A')
   for k in ['submission_ms','receipt_observation_ms','total_processing_ms']:
    if row[k]<0:raise ValueError('negative latency')
   rows.append(row)
 csvout('selected-observations.csv',rows)
 pairs=[]
 for study in ['exploratory','validation']:
  groups={}
  for r in rows:
   if r['study']==study:groups.setdefault(r['id'].rsplit('/',1)[0],{})[r['arm']]=r
  for group,arms in groups.items():
   if set(arms)!={'V2','V1.1'}:raise ValueError('incomplete pair')
   a,b=arms['V2'],arms['V1.1'];delta,pct=saving(a['receipt_gas'],b['receipt_gas'])
   pairs.append(dict(study=study,pair_id=group,cohort='STRUCTURAL_REJECTION' if 'reject-' in group else 'LEGITIMATE_SWAP',V2_receipt_gas=a['receipt_gas'],V11_receipt_gas=b['receipt_gas'],gas_saving=delta,gas_saving_pct=str(pct),V2_submission_ms=a['submission_ms'],V11_submission_ms=b['submission_ms'],V2_receipt_ms=a['receipt_observation_ms'],V11_receipt_ms=b['receipt_observation_ms'],V2_total_ms=a['total_processing_ms'],V11_total_ms=b['total_processing_ms'],V11_minus_V2_total_ms=b['total_processing_ms']-a['total_processing_ms']))
 csvout('paired-results.csv',pairs)
 # Reconcile the independently preserved validation CSV, without importing its percentages.
 saved=list(csv.DictReader((ROOT/'docs/research/scope11-small-validation-20261029/paired-results.csv').open()))
 for a,b in zip([p for p in pairs if p['study']=='validation'],saved):
  assert a['pair_id']==b['pair_id'] and a['gas_saving']==int(b['gas_saving'])
  assert abs(Decimal(a['gas_saving_pct'])-Decimal(b['gas_saving_pct']))<Decimal('1e-24')
 # All historical development cases, including V1 regressions and unchanged cases.
 dev=ROOT/'docs/research/scope-v1_1-development-20261029/REPORT-v1.md';sources[str(dev.relative_to(ROOT))]=sha(dev)
 diagnostic=[]
 for l in dev.read_text().splitlines():
  m=re.match(r'\| ([a-z][a-z0-9-]+) \| ([\d,]+) \| ([\d,]+) \| ([\d,]+) \|',l)
  if m:
   case,a,b,c=m.groups();a,b,c=map(lambda x:int(x.replace(',','')),[a,b,c]);delta,pct=saving(a,c)
   diagnostic.append(dict(case=case,V2_account_call_gas=a,V1_account_call_gas=b,V11_account_call_gas=c,V1_minus_V2=b-a,V2_minus_V11=delta,V2_saving_pct=str(pct),kind='Foundry account-call diagnostic; not receipt gas',source=str(dev.relative_to(ROOT)),source_sha256=sources[str(dev.relative_to(ROOT))]))
 assert len(diagnostic)==22;csvout('development-all-cases.csv',diagnostic)
 # Scope all dispositions; never describe a precomputed unsent hash as an observed submission.
 f=ROOT/'docs/research/scope11-security-live-20261030/FAILURE-SUMMARY.json';summary=json.loads(f.read_text());dis=[]
 for d in summary['dispositions']:
  dis.append(dict(id=d['id'],status=d['status'],observed_transaction_hash=d['transaction_hash'] if d['status']!='NOT_EXECUTED' else '',planned_hash_only=d['transaction_hash'] if d['status']=='NOT_EXECUTED' else '',reason='security trace size limit' if d['status']=='FAILED_INCOMPLETE' else ('stopped after preceding failure' if d['status']=='NOT_EXECUTED' else 'validated')))
 csvout('security-dispositions.csv',dis)
 # Evidence bindings, no copying or rewriting accepted raw journals.
 bindpaths=list(sources)
 for rel in ['docs/research/scope11-journal-package-20261029/results-index.json','docs/research/scope11-journal-package-20261029/PACKAGE-SEAL.json','docs/research/scope11-small-validation-20261029/EVIDENCE-SEAL.json','docs/research/scope11-security-driver-20261030/TEST-SUMMARY.json','docs/research/scope11-security-live-20261030/FAILURE-SUMMARY.json','docs/research/scope11-security-live-20261030/APPROVAL.json']:
  bindpaths.append(rel)
 for study,rel in studies.items():
  journal=(ROOT/'docs/research'/rel).parent/'raw-journal.jsonl'
  if journal.exists():bindpaths.append(str(journal.relative_to(ROOT)))
 writejson(OUT/'data/source-bindings.json',{p:sha(ROOT/p) for p in sorted(set(bindpaths))})
 for name,paths in [('live-evidence-index.json',['docs/research/scope11-security-live-20261030','docs/research/scope11-security-conformance-runs/run-001'])]:
  writejson(OUT/'data'/name,{str(p.relative_to(ROOT)):sha(p) for base in paths for p in sorted((ROOT/base).rglob('*')) if p.is_file()})
 totals=dict(validated_selected_rows=len(rows),exploratory_actions=6,validation_actions=12,replay_diagnostics=4,new_validated_auth_diagnostics=2,new_incomplete_submissions=1,new_not_executed=7,new_setup_transactions=21,new_total_broadcasts=24,validation_total_latency_regressions=sum(p['V11_minus_V2_total_ms']>0 for p in pairs if p['study']=='validation'),complete_PEC=None,whole_program_NE=None,precise_mining_latency=None)
 writejson(OUT/'data/extraction-summary.json',totals)
 print(json.dumps(totals))
if __name__=='__main__':main()
