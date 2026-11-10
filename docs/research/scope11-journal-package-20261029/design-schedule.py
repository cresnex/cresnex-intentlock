"""Deterministic future schedule generator only. No signing, transport, or execution."""
from pathlib import Path
import hashlib,json,csv
D=Path(__file__).resolve().parent;R=D.parents[2]
F=R/'docs/research/scope11-swap-research-20261029/experiment-freeze-003/MANIFEST.json';f=json.loads(F.read_text());seed='scope11-repeatability-design-v1-2026-10-29';N=30
H=lambda *x:hashlib.sha256(json.dumps([seed,*x],separators=(',',':')).encode()).hexdigest()
orders={p['id']:set(sorted(range(N),key=lambda b:(H('arm-balance',p['id'],b),b))[:N//2])for p in f['proposal']['pairs']}
rows=[]
for b in range(N):
 for rank,p in enumerate(sorted(f['proposal']['pairs'],key=lambda p:(H('scenario-order',b,p['id']),p['id'])),1):
  arms=['V2','V1.1']if b in orders[p['id']]else['V1.1','V2'];pair_id=f'repeat/block-{b+1:02d}/{p["id"]}'
  for within,arm in enumerate(arms,1):
   original_id=p['id']+'/'+arm;packet_index=f['order'].index(original_id)
   rows.append({'planned_slot':len(rows)+1,'block':b+1,'scenario_position':rank,'pair_id':pair_id,'scenario':p['id'],'cohort':'LEGITIMATE_SWAP'if p['expected']['receipt_status']==1 else'STRUCTURAL_REJECTION','arm_order':'AB'if arms[0]=='V2'else'BA','within_pair':within,'implementation':arm,'trial_id':pair_id+'/'+arm,'source_action_id':original_id,'source_packet_index':packet_index,'source_transaction_hash':f['packets'][packet_index]['hash'],'expected_receipt_status':p['expected']['receipt_status'],'setup_transactions':7,'state':'DESIGN_ONLY_NOT_AUTHORIZED'})
plan={'schema':'scope11-repeatability-design-v1','status':'DESIGN_ONLY_NOT_AUTHORIZED','execution_enabled':False,'seed':seed,'seed_note':'Prospectively chosen for repeatability study after exploratory results; not a confirmatory holdout seed','source_freeze':f['freeze_id'],'source_manifest_sha256':hashlib.sha256(F.read_bytes()).hexdigest(),'blocks':N,'distinct_contexts':3,'pairs_per_context':N,'planned_pairs':90,'planned_selected_transactions':180,'planned_setup_transactions':1260,'warmups':0,'rows':rows}
with(D/'repeated-plan.json').open('x')as out:json.dump(plan,out,indent=2);out.write('\n')
with(D/'repeated-schedule.csv').open('x',newline='')as out:w=csv.DictWriter(out,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
assert len(rows)==180 and len({r['trial_id']for r in rows})==180
for p in f['proposal']['pairs']:
 subset=[r for r in rows if r['scenario']==p['id'] and r['within_pair']==1];assert len(subset)==30 and sum(r['arm_order']=='AB'for r in subset)==15
print('Design only: 30 balanced pairs/context, 3 contexts, 180 selected slots; no execution.')
