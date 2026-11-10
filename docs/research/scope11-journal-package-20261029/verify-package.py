"""Read-only package/evidence checks and in-memory negative tests; no research execution."""
from pathlib import Path
import json,csv,hashlib,copy,sys,unittest,subprocess
D=Path(__file__).resolve().parent;R=D.parents[2];S=R/'docs/research/scope11-swap-research-20261029'
load=lambda p:json.loads(p.read_text());H=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
def verify_index(index):
 assert index['selected_actions']==6 and len(index['records'])==6 and index['distinct_transaction_hashes']==3
 assert index['complete_PEC']is None and index['whole_program_NE']is None and index['precise_mining_latency']is None
 assert len({r['record_id']for r in index['records']})==6
 for name,rec in index['source_objects'].items():
  p=R/name;assert p.is_file() and p.stat().st_size==rec['bytes'] and H(p)==rec['sha256'],name
 f=load(S/'experiment-freeze-003/MANIFEST.json')
 for slot,record in enumerate(index['records'],1):
  row=load(R/record['source_objects']['observation']);assert record['slot']==slot and row['id']==f['order'][slot-1]==record['action_id']
  assert record['record_id']==f"{index['source_freeze']}/slot-{slot:02d}" and record['transaction_hash']==row['hash']
  assert record['receipt_gas']==int(row['receipt']['gasUsed']) and record['receipt_status']==row['receipt']['status']
  assert record['runtime_hashes']==row['hashes']==f['proposal']['arms'][record['implementation']]['expected_runtime_hashes']
  assert load(D/record['extracted_receipt'])==row['raw_receipt']
  assert row['raw_selected']==f['packets'][slot-1]['serialized']
  assert record['cohort']==('LEGITIMATE_SWAP'if row['receipt']['status']=='success'else'STRUCTURAL_REJECTION')
 assert sum(r['cohort']=='LEGITIMATE_SWAP'for r in index['records'])==4
 return True
def verify_plan(plan):
 assert plan['status']=='DESIGN_ONLY_NOT_AUTHORIZED'and plan['execution_enabled']is False
 assert plan['distinct_contexts']==3 and plan['blocks']==30 and plan['planned_pairs']==90 and plan['planned_selected_transactions']==180 and plan['planned_setup_transactions']==1260 and plan['warmups']==0
 rows=plan['rows'];assert len(rows)==180 and len({r['trial_id']for r in rows})==180
 f=load(S/'experiment-freeze-003/MANIFEST.json');seed=plan['seed'];assert seed=='scope11-repeatability-design-v1-2026-10-29'
 h=lambda *x:hashlib.sha256(json.dumps([seed,*x],separators=(',',':')).encode()).hexdigest()
 expected=[]
 for b in range(30):
  cases=sorted(f['proposal']['pairs'],key=lambda p:(h('scenario-order',b,p['id']),p['id']))
  for rank,p in enumerate(cases,1):
   first=set(sorted(range(30),key=lambda i:(h('arm-balance',p['id'],i),i))[:15]);arms=['V2','V1.1']if b in first else['V1.1','V2']
   for position,arm in enumerate(arms,1):expected.append((b+1,rank,p['id'],position,arm,'AB'if arms[0]=='V2'else'BA'))
 assert [(r['block'],r['scenario_position'],r['scenario'],r['within_pair'],r['implementation'],r['arm_order'])for r in rows]==expected
 for slot,r in enumerate(rows,1):
  assert r['planned_slot']==slot and r['state']=='DESIGN_ONLY_NOT_AUTHORIZED'and r['setup_transactions']==7
  assert f['order'][r['source_packet_index']]==r['source_action_id']==r['scenario']+'/'+r['implementation']
  assert r['source_transaction_hash']==f['packets'][r['source_packet_index']]['hash']
 for scenario in {r['scenario']for r in rows}:
  starts=[r for r in rows if r['scenario']==scenario and r['within_pair']==1];assert len(starts)==30 and sum(r['arm_order']=='AB'for r in starts)==15
 return True
def verify_all():
 seal=load(S/'EVIDENCE-SEAL-004.json');sid=seal.pop('seal_id');assert hashlib.sha256(json.dumps(seal,sort_keys=True,separators=(',',':')).encode()).hexdigest()==sid
 for name,r in seal['files'].items():assert H(S/name)==r['sha256'] and (S/name).stat().st_size==r['bytes']
 index=load(D/'results-index.json');plan=load(D/'repeated-plan.json');verify_index(index);verify_plan(plan)
 for name,cohort,count in [('legitimate-swap','LEGITIMATE_SWAP',2),('structural-rejection','STRUCTURAL_REJECTION',1)]:
  rows=list(csv.DictReader((D/f'tables/{name}.csv').open()));assert len(rows)==count and all(r['cohort']==cohort for r in rows)
  for row in rows:
   assert int(row['saving_gas'])==int(row['V2_receipt_gas'])-int(row['V11_receipt_gas'])
   assert row['paired_observations']=='1'
 lat=list(csv.DictReader((D/'tables/trial-latency.csv').open()));assert len(lat)==6
 for r in lat:
  obs=load(R/index['records'][int(r['slot'])-1]['source_objects']['observation'])
  for key in ['submission_ns','receipt_observation_ns','total_processing_ns']:assert r[key]==obs['timing']['summary'][key]
 assert load(D/'figure-data.json')['receipt_gas']==list(csv_to_pairs())
 if (D/'PACKAGE-SEAL.json').exists():
  package=load(D/'PACKAGE-SEAL.json');pid=package.pop('package_id');assert hashlib.sha256(json.dumps(package,sort_keys=True,separators=(',',':')).encode()).hexdigest()==pid
  for name,r in package['files'].items():assert H(D/name)==r['sha256'] and (D/name).stat().st_size==r['bytes'] and (D/name).stat().st_mode&0o222==0
 return {'status':'PASS','accepted_seal_files_verified':len(seal['files']),'indexed_transactions':6,'planned_unexecuted_slots':180,'current_research_transactions':0}
def csv_to_pairs():
 # Figure tables must retain exactly the two separate cohort table series.
 keys_int=['V2_receipt_gas','V11_receipt_gas','saving_gas','paired_observations']
 for path in [D/'tables/legitimate-swap.csv',D/'tables/structural-rejection.csv']:
  for row in csv.DictReader(path.open()):
   for key in keys_int:row[key]=int(row[key])
   yield row
class NegativeTests(unittest.TestCase):
 def setUp(self):self.index=load(D/'results-index.json');self.plan=load(D/'repeated-plan.json')
 def test_valid_repeated_hashes_are_not_duplicate_observations(self):self.assertTrue(verify_index(self.index))
 def test_wrong_gas_rejected(self):self.index['records'][0]['receipt_gas']+=1;self.assertRaises(AssertionError,verify_index,self.index)
 def test_duplicate_record_rejected(self):self.index['records'][1]=copy.deepcopy(self.index['records'][0]);self.assertRaises(AssertionError,verify_index,self.index)
 def test_uncertified_metric_cannot_become_zero(self):self.index['complete_PEC']=0;self.assertRaises(AssertionError,verify_index,self.index)
 def test_mixed_rejection_cohort_rejected(self):self.index['records'][4]['cohort']='LEGITIMATE_SWAP';self.assertRaises(AssertionError,verify_index,self.index)
 def test_live_design_flag_rejected(self):self.plan['execution_enabled']=True;self.assertRaises(AssertionError,verify_plan,self.plan)
 def test_wrong_arm_order_rejected(self):self.plan['rows'][0]['implementation']='V1.1'if self.plan['rows'][0]['implementation']=='V2'else'V2';self.assertRaises(AssertionError,verify_plan,self.plan)
 def test_fake_distinct_context_count_rejected(self):self.plan['distinct_contexts']=90;self.assertRaises(AssertionError,verify_plan,self.plan)
 def test_wrong_source_packet_rejected(self):self.plan['rows'][0]['source_packet_index']=5;self.assertRaises(AssertionError,verify_plan,self.plan)
if __name__=='__main__':
 if '--self-test'in sys.argv:unittest.main(argv=[sys.argv[0]],verbosity=2)
 else:print(json.dumps(verify_all(),indent=2))
