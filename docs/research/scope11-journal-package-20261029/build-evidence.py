"""Offline-only extraction; no RPC, process launch, signing, or transaction submission."""
from pathlib import Path
import json,hashlib,csv
from decimal import Decimal
D=Path(__file__).resolve().parent;R=D.parents[2];S=R/'docs/research/scope11-swap-research-20261029'
load=lambda p:json.loads(p.read_text());H=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
def put(name,obj):
 p=D/name;p.parent.mkdir(parents=True,exist_ok=True)
 with p.open('x')as f:json.dump(obj,f,indent=2);f.write('\n')
def table(name,rows):
 p=D/name;p.parent.mkdir(parents=True,exist_ok=True)
 with p.open('x',newline='')as f:
  w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
seal=load(S/'EVIDENCE-SEAL-004.json');sid=seal.pop('seal_id');assert hashlib.sha256(json.dumps(seal,sort_keys=True,separators=(',',':')).encode()).hexdigest()==sid
for name,rec in seal['files'].items():assert (S/name).stat().st_size==rec['bytes'] and H(S/name)==rec['sha256'],name
f=load(S/'experiment-freeze-003/MANIFEST.json');fid=f.pop('freeze_id');assert hashlib.sha256(json.dumps(f,separators=(',',':'),ensure_ascii=False).encode()).hexdigest()==fid
for name,h in f['files'].items():assert H(R/name)==h,name
results=load(S/'run-001/RESULTS.json');assert results['status']=='COMPLETE' and len(results['rows'])==6 and results['failure']is None
records=[];objects={};latency=[];boundaries=[]
for slot,row in enumerate(results['rows'],1):
 assert row['id']==f['order'][slot-1] and row['raw_selected']==f['packets'][slot-1]['serialized'] and row['hash']==f['packets'][slot-1]['hash']
 pair=next(p for p in f['proposal']['pairs']if row['id']in p['selected_action_ids']);legit=pair['expected']['receipt_status']==1
 stem=f"{slot}-{row['arm'].replace('.','_')}";paths={k:S/'run-001'/f'{stem}-{suffix}'for k,suffix in [('observation','observation.json'),('preflight','preflight.json'),('reset','reset.json'),('journal','rpc.jsonl'),('process_log','anvil.log')]}
 assert row['receipt']['status']==('success'if legit else'reverted');reset=load(paths['reset']);assert reset['verified']and reset['reset']==row['before']
 journal=[json.loads(x)for x in paths['journal'].read_text().splitlines()];starts=[x for x in journal if x.get('lifecycle')=='START'];stops=[x for x in journal if x.get('lifecycle')=='STOP'];sends=[x for x in journal if x.get('method')=='eth_sendRawTransaction'];assert len(starts)==len(stops)==1 and stops[0]['exitCode']==0 and len(sends)==8 and sends[7]['params'][0]==row['raw_selected']
 for key,path in paths.items():objects[str(path.relative_to(R))]={'sha256':H(path),'bytes':path.stat().st_size}
 put(f'receipts/slot-{slot:02d}.json',row['raw_receipt'])
 rec={'record_id':f'{fid}/slot-{slot:02d}','slot':slot,'action_id':row['id'],'scenario':pair['id'],'implementation':row['arm'],'cohort':'LEGITIMATE_SWAP'if legit else'STRUCTURAL_REJECTION','transaction_hash':row['hash'],'block_hash':row['receipt']['blockHash'],'pid':starts[0]['pid'],'endpoint':starts[0]['endpoint'],'receipt_status':row['receipt']['status'],'receipt_gas':int(row['receipt']['gasUsed']),'effective_gas_price_wei':row['receipt']['effectiveGasPrice'],'signed_packet_index':slot-1,'runtime_hashes':row['hashes'],'expected_outcome':pair['expected'],'actual_classification':row['outcome']['classification'],'reset_verified':True,'shutdown_exit_code':stops[0]['exitCode'],'setup_receipt_count':7,'source_objects':{k:str(v.relative_to(R))for k,v in paths.items()},'source_json_pointers':{'receipt':'/raw_receipt','protected_pre_state':'/before','protected_post_state':'/after','signed_input':'/raw_selected','latency':'/timing','runtime_hashes':'/hashes'},'extracted_receipt':f'receipts/slot-{slot:02d}.json'}
 records.append(rec)
 summary=row['timing']['summary'];latency.append({'slot':slot,'scenario':pair['id'],'implementation':row['arm'],'cohort':rec['cohort'],'submission_ns':summary['submission_ns'],'receipt_observation_ns':summary['receipt_observation_ns'],'total_processing_ns':summary['total_processing_ns'],'preparation_ns':summary['preparation_ns'],'signing_ns':summary['signing_ns'],'post_state_validation_ns':summary['post_state_validation_ns'],'submission_ms':str(Decimal(summary['submission_ns'])/1000000),'receipt_observation_ms':str(Decimal(summary['receipt_observation_ns'])/1000000),'total_processing_ms':str(Decimal(summary['total_processing_ns'])/1000000),'precise_mining_latency':'N/A','record_id':rec['record_id']})
for path in [S/'EVIDENCE-SEAL-004.json',S/'experiment-freeze-003/MANIFEST.json',S/'experiment-freeze-003/APPROVAL.json',S/'INDEPENDENT-AUDIT.json',S/'RPC-CLASSIFICATION.json']:
 objects[str(path.relative_to(R))]={'sha256':H(path),'bytes':path.stat().st_size}
pairs=[];historical=[(198482,197311),(267232,259839),(35146,32074)]
for i,pair in enumerate(f['proposal']['pairs']):
 arms={r['implementation']:r for r in records if r['scenario']==pair['id']};a=arms['V2'];b=arms['V1.1'];delta=a['receipt_gas']-b['receipt_gas'];pct=Decimal(delta)*100/Decimal(a['receipt_gas']);assert a['transaction_hash']==b['transaction_hash']
 pairs.append({'scenario':pair['id'],'cohort':a['cohort'],'V2_receipt_gas':a['receipt_gas'],'V11_receipt_gas':b['receipt_gas'],'saving_gas':delta,'saving_pct':f'{pct:.9f}','percent_denominator':'V2_receipt_gas','paired_observations':1,'V2_record_id':a['record_id'],'V11_record_id':b['record_id']})
 for arm,j in [('V2',0),('V1.1',1)]:
  rr=next(r for r in results['rows']if r['id']==arms[arm]['action_id']);data=bytes.fromhex(rr['transaction']['input'][2:]);intrinsic=21000+sum(4 if x==0 else 16 for x in data);call=historical[i][j]
  boundaries.append({'scenario':pair['id'],'cohort':arms[arm]['cohort'],'implementation':arm,'historical_foundry_account_call_gas':call,'actual_receipt_gas':arms[arm]['receipt_gas'],'receipt_minus_historical_call_gas':arms[arm]['receipt_gas']-call,'intrinsic_transaction_gas':intrinsic,'reconciliation_residual_not_attributed':arms[arm]['receipt_gas']-call-intrinsic,'complete_PEC':'N/A','whole_program_NE':'N/A'})
index={'schema':'scope11-six-action-journal-index-v1','status':'VERIFIED_ACCEPTED_EVIDENCE','source_freeze':fid,'source_seal':sid,'source_seal_files_verified':len(seal['files']),'selected_actions':6,'distinct_transaction_hashes':len({r['transaction_hash']for r in records}),'setup_transactions':42,'record_identity':'source_freeze + slot; transaction hash alone is not unique across isolated chains','records':records,'source_objects':objects,'complete_PEC':None,'whole_program_NE':None,'precise_mining_latency':None,'prior_partial_result':'Preserved separately and excluded from every table and denominator here.'}
put('results-index.json',index);put('figure-data.json',{'schema':'scope11-journal-figure-data-v1','origin':'EXTRACTION_OF_ACCEPTED_MEASUREMENTS_NO_NEW_COLLECTION','receipt_gas':pairs,'latency':latency,'plot_requirements':['Separate legitimate and structural rejection panels','Show one pair per context; no invented error bars','Do not connect gas with latency causally','No general or statistically significant improvement claim'],'rendered_figures':False})
table('tables/legitimate-swap.csv',[p for p in pairs if p['cohort']=='LEGITIMATE_SWAP']);table('tables/structural-rejection.csv',[p for p in pairs if p['cohort']=='STRUCTURAL_REJECTION']);table('tables/trial-latency.csv',latency);table('tables/gas-boundaries.csv',boundaries);table('figures/receipt-gas.csv',pairs);table('figures/latency.csv',latency)
print(json.dumps({'status':'PASS','source_seal_files_verified':len(seal['files']),'indexed_actions':len(records),'pairs':pairs},indent=2))
