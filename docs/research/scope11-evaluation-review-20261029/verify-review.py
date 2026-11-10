"""Offline review verification and in-memory negative tests. No chain/RPC/signing APIs."""
from pathlib import Path
import json,csv,hashlib,copy,itertools,unittest,sys
D=Path(__file__).resolve().parent;R=D.parents[2];J=R/'docs/research/scope11-journal-package-20261029';S=R/'docs/research/scope11-swap-research-20261029'
load=lambda p:json.loads(p.read_text());H=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
def check_schedule(review,plan):
 assert review['status']=='OFFLINE_REVIEW_NO_EXECUTION'and review['reviewed_source_plan_sha256']==H(J/'repeated-plan.json')
 assert review['analysis_mode']=='DESCRIPTIVE_ONLY_NO_INFERENTIAL_SIGNIFICANCE'
 assert (review['planned_pairs'],review['distinct_contexts'],review['selected_slots'],review['setup_transactions'])==(90,3,180,1260)
 assert review['complete_PEC']is None and review['whole_program_NE']is None and review['precise_mining_latency']is None
 assert len(plan['rows'])==180 and len({r['trial_id']for r in plan['rows']})==180 and len({r['pair_id']for r in plan['rows']})==90
 for context,v in review['contexts'].items():
  rows=[r for r in plan['rows']if r['scenario']==context and r['within_pair']==1]
  assert len(rows)==v['pairs']==30 and sum(r['arm_order']=='AB'for r in rows)==v['AB']==15 and sum(r['arm_order']=='BA'for r in rows)==v['BA']==15
  assert v['scenario_positions']=={str(i):sum(r['scenario_position']==i for r in rows)for i in [1,2,3]}
 assert review['arm_order_balanced']is True and review['scenario_position_exactly_balanced']is False
 return True
def check_batch(batch,plan):
 assert batch['status']=='PROPOSED_NOT_AUTHORIZED'and batch['execution_enabled']is False and batch['main_experiment_credit']==0
 assert (batch['pairs'],batch['selected_transactions'],batch['setup_transactions'],batch['total_broadcasts'])==(6,12,84,96)
 assert batch['source_plan_sha256']==H(J/'repeated-plan.json')and batch['source_blocks']==[1,11]
 rows=batch['rows'];assert len(rows)==12 and len({r['trial_id']for r in rows})==12 and len({r['pair_id']for r in rows})==6
 original=[r for r in plan['rows']if r['block']in [1,11]]
 for i,(r,source)in enumerate(zip(rows,original),1):
  assert r['validation_slot']==i and r['source_planned_slot']==source['planned_slot']and r['trial_id']=='validation-v1/'+source['trial_id']and r['pair_id']=='validation-v1/'+source['pair_id']
  assert r['implementation']==source['implementation']and r['source_packet_index']==source['source_packet_index']and r['source_transaction_hash']==source['source_transaction_hash']and r['main_experiment_credit']==0
 for c in {r['scenario']for r in rows}:assert {r['arm_order']for r in rows if r['scenario']==c}=={'AB','BA'}
 patterns={b:{r['scenario']:r['arm_order']for r in plan['rows']if r['block']==b and r['within_pair']==1}for b in range(1,31)}
 first=next((a,b)for a,b in itertools.combinations(range(1,31),2)if all(patterns[a][c]!=patterns[b][c]for c in patterns[a]))
 assert first==(1,11)
 return True
def verify_all():
 seal=load(J/'PACKAGE-SEAL.json');sid=seal.pop('package_id');assert hashlib.sha256(json.dumps(seal,sort_keys=True,separators=(',',':')).encode()).hexdigest()==sid
 for n,rec in seal['files'].items():assert H(J/n)==rec['sha256']and(J/n).stat().st_size==rec['bytes']
 plan=load(J/'repeated-plan.json');review=load(D/'schedule-review.json');batch=load(D/'validation-batch-plan.json');check_schedule(review,plan);check_batch(batch,plan)
 f=load(S/'experiment-freeze-003/MANIFEST.json');req=load(D/'freeze-requirements.json');assert req['execution_enabled']is False and req['human_approval']is None and req['source_environment']==f['environment']and req['selected_fees']==f['selected_fees']and req['selected_observer']==f['selected_observer']and req['setup_observer']==f['setup_observer']
 matrix=list(csv.DictReader((D/'security-readiness.csv').open()));assert len(matrix)==13 and {r['id']for r in matrix}=={f'S{i}'for i in range(1,12)}|{'M1','M2'}
 tests=(R/'contracts/test/research/ScopeV11.t.sol').read_text()+(R/'contracts/test/research/Scope11EvaluationReadiness.t.sol').read_text()
 for row in matrix:
  assert row['execution_authorized']=='false'and row['current_matched_live_status'].startswith('N/A_')
  for name in row['existing_foundry_fixture'].split('; '):assert 'function '+name+'('in tests,name
 names=load(D/'algorithm-name-search.json');assert names['matches']==[]and names['result']=='NO_AUTHORITATIVE_DEFINITION_OR_MAPPING_FOUND'
 for heading in ['Abstract','Introduction and research gap','Related work','System architecture','SIVA','OBER','EBAQ','SCOPE','Experimental methodology','Results and statistical analysis','Security evaluation','Discussion, limitations and threats to validity','Conclusion']:
  assert heading in (D/'MANUSCRIPT-STRUCTURE.md').read_text(),heading
 if(D/'REVIEW-SEAL.json').exists():
  s=load(D/'REVIEW-SEAL.json');pid=s.pop('review_id');assert hashlib.sha256(json.dumps(s,sort_keys=True,separators=(',',':')).encode()).hexdigest()==pid
  for n,v in s['files'].items():assert H(D/n)==v['sha256']and(D/n).stat().st_size==v['bytes']and(D/n).stat().st_mode&0o222==0
 return {'status':'PASS','accepted_journal_package':sid,'contexts_verified':3,'pairs_verified':90,'selected_design_slots':180,'validation_design_slots':12,'new_transactions':0,'security_rows':13,'SIVA_OBER_EBAQ':'UNRESOLVED_NOT_INVENTED'}
class NegativeTests(unittest.TestCase):
 def setUp(self):self.plan=load(J/'repeated-plan.json');self.review=load(D/'schedule-review.json');self.batch=load(D/'validation-batch-plan.json')
 def test_verified_plan_and_batch(self):self.assertTrue(check_schedule(self.review,self.plan));self.assertTrue(check_batch(self.batch,self.plan))
 def test_false_independent_context_count(self):self.review['distinct_contexts']=90;self.assertRaises(AssertionError,check_schedule,self.review,self.plan)
 def test_false_full_balance_claim(self):self.review['scenario_position_exactly_balanced']=True;self.assertRaises(AssertionError,check_schedule,self.review,self.plan)
 def test_inferential_mode_not_default(self):self.review['analysis_mode']='P_VALUE_SIGNIFICANT';self.assertRaises(AssertionError,check_schedule,self.review,self.plan)
 def test_modified_order_counts(self):self.review['contexts']['scope11/swap-k2-early']['AB']=16;self.assertRaises(AssertionError,check_schedule,self.review,self.plan)
 def test_no_main_credit_for_validation(self):self.batch['main_experiment_credit']=12;self.assertRaises(AssertionError,check_batch,self.batch,self.plan)
 def test_no_live_flag(self):self.batch['execution_enabled']=True;self.assertRaises(AssertionError,check_batch,self.batch,self.plan)
 def test_wrong_validation_packet(self):self.batch['rows'][0]['source_packet_index']=99;self.assertRaises(AssertionError,check_batch,self.batch,self.plan)
 def test_wrong_validation_selection(self):self.batch['source_blocks']=[1,2];self.assertRaises(AssertionError,check_batch,self.batch,self.plan)
 def test_uncertified_field_not_zero(self):self.review['whole_program_NE']=0;self.assertRaises(AssertionError,check_schedule,self.review,self.plan)
if __name__=='__main__':
 if'--self-test'in sys.argv:unittest.main(argv=[sys.argv[0]],verbosity=2)
 else:print(json.dumps(verify_all(),indent=2))
