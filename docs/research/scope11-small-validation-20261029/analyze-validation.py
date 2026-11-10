"""Offline derivation only; no chain, signing or transport."""
from pathlib import Path
import json,csv,hashlib,subprocess
from decimal import Decimal
D=Path(__file__).resolve().parent;R=D.parents[2];load=lambda p:json.loads(p.read_text())
f=load(D/'execution-freeze-001/MANIFEST.json');r=load(D/'run-001/RESULTS.json');assert r['status']=='COMPLETE'and len(r['rows'])==12 and r['failure']is None
slots=[];pairs=[];rpc_errors=[]
for i,row in enumerate(r['rows']):
 slot=f['validation_plan']['rows'][i];assert row['id']==slot['trial_id']and row['validation_slot']==slot and row['main_experiment_credit']==0
 stem=f'{i+1}-{row["arm"].replace(".","_")}';reset=load(D/f'run-001/{stem}-reset.json');assert reset['verified']and reset['reset']==row['before'];assert row['raw_selected']==f['packets'][i]['serialized']
 timeline=row['timing']['timeline'];summary=row['timing']['summary'];record={'validation_slot':i+1,'source_slot':slot['source_planned_slot'],'block':slot['block'],'pair_id':slot['pair_id'],'scenario':slot['scenario'],'cohort':slot['cohort'],'arm_order':slot['arm_order'],'implementation':row['arm'],'disposition':'VERIFIED_SUCCESS'if row['receipt']['status']=='success'else'VERIFIED_EXPECTED_STRUCTURAL_REJECTION','receipt_gas':int(row['receipt']['gasUsed']),'submission_ms':summary['submission_ms'],'receipt_observation_ms':summary['receipt_observation_ms'],'total_processing_ms':summary['total_processing_ms'],'transaction_hash':row['hash'],'effective_gas_price_wei':row['receipt']['effectiveGasPrice'],'paid_fee_wei':str(int(row['receipt']['gasUsed'])*int(row['receipt']['effectiveGasPrice'])),'selected_queries':len(timeline['polls']),'reset_verified':True,'source_observation':f'run-001/{stem}-observation.json'};slots.append(record)
 for line in(D/f'run-001/{stem}-rpc.jsonl').read_text().splitlines():
  q=json.loads(line)
  if q.get('error'):rpc_errors.append({'slot':i+1,'method':q['method'],'error':q['error'],'expected_preflight_simulation':q['method']=='eth_call'and q['error'].get('data')=='0xd06b96b1'})
for pair_id in dict.fromkeys(s['pair_id']for s in slots):
 group=[s for s in slots if s['pair_id']==pair_id];assert len(group)==2;by={s['implementation']:s for s in group};a,b=by['V2'],by['V1.1'];delta=a['receipt_gas']-b['receipt_gas'];original=[row for row in r['rows']if row['validation_slot']['pair_id']==pair_id];x,y=original
 assert x['raw_selected']==y['raw_selected']
 for phase in ['before','after']:
  xx=json.loads(json.dumps(x[phase]));yy=json.loads(json.dumps(y[phase]));xx.pop('block');yy.pop('block');xx.pop('native');yy.pop('native');assert xx==yy,(pair_id,phase)
 pairs.append({'pair_id':pair_id,'block':a['block'],'scenario':a['scenario'],'cohort':a['cohort'],'arm_order':a['arm_order'],'V2_receipt_gas':a['receipt_gas'],'V11_receipt_gas':b['receipt_gas'],'gas_saving':delta,'gas_saving_pct':str(Decimal(delta)*100/Decimal(a['receipt_gas'])),'V2_total_ms':a['total_processing_ms'],'V11_total_ms':b['total_processing_ms'],'V11_minus_V2_total_ms':b['total_processing_ms']-a['total_processing_ms'],'protected_state_equivalent':True})
assert len(rpc_errors)==4 and all(e['expected_preflight_simulation']for e in rpc_errors)
for scenario in {s['scenario']for s in slots}:
 for arm in ['V2','V1.1']:assert len({s['receipt_gas']for s in slots if s['scenario']==scenario and s['implementation']==arm})==1
old=load(D/'protected-before.json');assert all((R/n).is_file()and hashlib.sha256((R/n).read_bytes()).hexdigest()==h for n,h in old.items());assert subprocess.check_output(['git','for-each-ref','--format=%(refname) %(objectname)'],cwd=R,text=True)==(D/'refs-before.txt').read_text()
result={'status':'PASS','freeze':f['freeze_id'],'validation_only':True,'main_experiment_credit':0,'all_planned_slots':12,'complete_pairs':6,'setup_transactions':84,'gas_reproducible_in_this_batch':True,'no_population_independence_claim':True,'preserved_files':len(old),'slots':slots,'pairs':pairs,'rpc_error_responses':rpc_errors,'unexpected_rpc_errors':0,'complete_PEC':None,'whole_program_NE':None,'precise_mining_latency':None}
with(D/'ANALYSIS.json').open('x')as out:json.dump(result,out,indent=2);out.write('\n')
for name,rows in [('trial-results.csv',slots),('paired-results.csv',pairs)]:
 with(D/name).open('x',newline='')as out:w=csv.DictWriter(out,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
print(json.dumps({'status':'PASS','pairs':pairs,'preserved_files':len(old)},indent=2))
