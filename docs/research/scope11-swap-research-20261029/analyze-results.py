"""Offline report derivation. No chain, RPC, transaction submission or evidence overwrite."""
from pathlib import Path
import json,hashlib,subprocess
D=Path(__file__).resolve().parent;R=D.parents[2];run=D/'run-001'
load=lambda p:json.loads(p.read_text());f=load(D/'experiment-freeze-003/MANIFEST.json');r=load(run/'RESULTS.json');old=load(D/'protected-before.json')
assert all((R/n).is_file() and hashlib.sha256((R/n).read_bytes()).hexdigest()==h for n,h in old.items())
assert subprocess.check_output(['git','for-each-ref','--format=%(refname) %(objectname)'],cwd=R,text=True)==(D/'refs-before.txt').read_text()
observed={x['id']:x for x in r['rows']};slots=[];completed=[]
for i,id in enumerate(f['order']):
 arm='V1.1'if id.endswith('/V1.1')else'V2';stem=f'{i+1}-{arm.replace(".","_")}'
 row=observed.get(id);journal=run/(stem+'-rpc.jsonl');rpc=[json.loads(l)for l in journal.read_text().splitlines()]if journal.exists()else[]
 sends=[x for x in rpc if x.get('method')=='eth_sendRawTransaction'];reset=load(run/(stem+'-reset.json'))if(run/(stem+'-reset.json')).exists()else None
 entry={'slot':i+1,'id':id,'arm':arm,'status':'NOT_EXECUTED','receipt_gas':None,'reason':None}
 if row:
  assert len(sends)==8 and sends[-1]['params'][0]==row['raw_selected'] and sends[-1]['result']==row['hash']
  assert row['raw_selected']==f['packets'][i]['serialized'] and row['hash']==f['packets'][i]['hash']
  pair=next(p for p in f['proposal']['pairs']if id in p['selected_action_ids']);legit=pair['expected']['receipt_status']==1
  assert row['receipt']['status']==('success'if legit else'reverted')
  assert row['receipt']['effectiveGasPrice']=='2000000000' and row['fees']['block']['baseFeePerGas']=='0'
  assert row['after']['used'][pair['manifest']['nonce']]==legit and row['after']['agent']==[True,False,'0']
  assert row['after']['nonces'][f['proposal']['agent']]==1
  assert row['after']['tokens'][f['proposal']['input']]['balances'][f['proposal']['account']]==pair['expected']['input_account_balance']
  assert row['after']['tokens'][f['proposal']['output']]['balances'][f['proposal']['recipient']]==pair['expected']['recipient_output']
  assert row['hashes']==f['proposal']['arms'][arm]['expected_runtime_hashes']
  assert row['timing']['persistence']['after_timing']and row['timing']['persistence']['status']=='PASS'
  for k,q in enumerate(row['timing']['timeline']['polls']):
   assert q['error']is None
   if k:assert int(q['start_ns'])-int(row['timing']['timeline']['polls'][k-1]['end_ns'])>=25000000
  reset_ok=reset is not None and reset['verified'] and reset['reset']==row['before']
  stops=[x for x in rpc if x.get('lifecycle')=='STOP'];shutdown_ok=len(stops)==1 and stops[0]['exitCode']==0
  if not legit:assert row['post_timing_revert_trace']['output'].startswith('0xd06b96b1')
  data=bytes.fromhex(row['transaction']['input'][2:]);intrinsic=21000+sum(4 if b==0 else 16 for b in data)
  entry.update(status='VERIFIED'if reset_ok and shutdown_ok else'INCOMPLETE_VALIDATION',receipt_gas=int(row['receipt']['gasUsed']),receipt_status=row['receipt']['status'],hash=row['hash'],reset_verified=reset_ok,shutdown_verified=shutdown_ok,latency=row['timing']['summary'],selected_queries=len(row['timing']['timeline']['polls']),selected_waits=row['timing']['timeline']['waits'],paid_fee_wei=str(int(row['receipt']['gasUsed'])*int(row['receipt']['effectiveGasPrice'])),intrinsic_gas=intrinsic,setup_receipts=7,outcome=row['outcome']['classification'])
  if entry['status']=='VERIFIED':completed.append(id)
 else:
  fail=run/(stem+'-FAILURE.json');entry['reason']=load(fail)['reason']if fail.exists()else'stopped before this slot'
  if sends and len(sends)>7:entry['status']='SUBMITTED_INCOMPLETELY_VALIDATED';entry['transaction_hash']=sends[-1].get('result')
 slots.append(entry)
pairs=[];development=[(198482,197311),(267232,259839),(35146,32074)]
for i,pair in enumerate(f['proposal']['pairs']):
 entries=[next(x for x in slots if x['id']==id)for id in pair['selected_action_ids']];by={e['arm']:e for e in entries};v2=by['V2'];v11=by['V1.1'];ok=all(e['status']=='VERIFIED'for e in entries)
 comparison={'pair':pair['id'],'V2_receipt_gas':v2['receipt_gas'],'V11_receipt_gas':v11['receipt_gas'],'saving_gas':v2['receipt_gas']-v11['receipt_gas']if ok else None,'saving_percent':100*(v2['receipt_gas']-v11['receipt_gas'])/v2['receipt_gas']if ok else None,'paired_verified':ok,'expected_receipt_status':pair['expected']['receipt_status'],'historical_development_account_call_gas':{'V2':development[i][0],'V11':development[i][1]}}
 if ok:
  a=observed[v2['id']];b=observed[v11['id']];assert a['raw_selected']==b['raw_selected'] and a['transaction']['input']==b['transaction']['input']
  for key in ['before','after']:
   x=json.loads(json.dumps(a[key]));y=json.loads(json.dumps(b[key]));x.pop('block');y.pop('block');x.pop('native');y.pop('native');assert x==y,(pair['id'],key)
  comparison['protected_economic_equivalence']=True
 pairs.append(comparison)
result={'status':r['status'],'freeze':f['freeze_id'],'slots':slots,'pairs':pairs,'verified_slots':len(completed),'preserved_files':len(old),'prior_partial_result_pooled':False,'complete_PEC':None,'whole_program_NE':None,'precise_mining_latency':None}
with(D/'ANALYSIS.json').open('x')as out:json.dump(result,out,indent=2);out.write('\n')
print(json.dumps({'status':r['status'],'verified_slots':len(completed),'pairs':pairs},indent=2))
