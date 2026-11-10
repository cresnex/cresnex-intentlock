"""Offline audit only: no chain process, RPC, transaction or evidence overwrite."""
from pathlib import Path
import json,hashlib,subprocess
D=Path(__file__).resolve().parent; R=D.parents[2]; run=D/'run-001'
def load(p):return json.loads(p.read_text())
def save(name,x):
 with (D/name).open('x') as f:json.dump(x,f,indent=2);f.write('\n')
old=load(D/'protected-before.json');changes=[p for p,h in old.items() if not (R/p).is_file() or hashlib.sha256((R/p).read_bytes()).hexdigest()!=h]
assert not changes,changes
assert subprocess.check_output(['git','branch','--show-current'],cwd=R,text=True).strip()=='research/scope'
assert subprocess.check_output(['git','for-each-ref','--format=%(refname) %(objectname)'],cwd=R,text=True)==(D/'refs-before.txt').read_text()
a=load(run/'1-V2-observation.json'); reset=load(run/'1-V2-reset.json'); f=load(run/'2-V1_1-FAILURE.json')
journals={p.name:[json.loads(l) for l in p.read_text().splitlines()] for p in run.glob('*-rpc.jsonl')}
sends=[(name,x) for name,rows in journals.items() for x in rows if x.get('method')=='eth_sendRawTransaction']
assert len(sends)==9 and len(journals)==2
assert reset['verified'] is True and reset['reset']==a['before']
assert a['receipt']['status']=='success' and a['receipt']['gasUsed']=='222366'
assert a['after']['used']['11001'] is True and a['after']['agent']==[True,False,'0']
assert a['after']['tokens']['0xe7f1725e7734ce288f8367e1bb143e90bb3f0512']['balances']['0x5fbdb2315678afecb367f032d93f642f64180aa3']=='999900000000'
second=journals['2-V1_1-rpc.jsonl']; submitted=next(x['result'] for x in second if x.get('method')=='eth_sendRawTransaction');receipt=next(x for x in second if x.get('method')=='eth_getTransactionReceipt')
assert receipt['result'] is None and f['step']==1 and f['selected_may_have_been_submitted'] is False
assert all(any(x.get('lifecycle')=='STOP' and x['exitCode']==0 for x in rows) for rows in journals.values())
counts={'successful_setup_receipts':7,'setup_submitted_incompletely_observed':1,'selected_submitted':1,'selected_receipt_success':1,'selected_not_submitted':5,'retries':0,'paired_comparisons_complete':0}
raw=bytes.fromhex(a['transaction']['input'][2:]);intrinsic=21000+sum(4 if b==0 else 16 for b in raw)
metrics={'actual_receipt_gas':222366,'effective_gas_price_wei':2000000000,'paid_fee_wei':222366*2000000000,'calldata_bytes':len(raw),'cancun_intrinsic_transaction_gas':intrinsic,'historical_Foundry_account_call_gas':198482,'receipt_minus_historical_call_gas':222366-198482,'unexplained_reconciliation_residual_if_subtract_intrinsic':222366-198482-intrinsic,'reconciliation_certified':False,'V11_receipt_gas':None,'paired_delta_gas':None,'paired_delta_percent':None,'complete_PEC':None,'whole_program_NE':None,'precise_mining_latency':None}
ph=a['timing']['timeline']['phases']; gaps=[int(x['start_ns'])-int(a['timing']['timeline']['polls'][i-1]['end_ns']) for i,x in enumerate(a['timing']['timeline']['polls']) if i]
assert all(x>=25000000 for x in gaps)
telemetry={'summary':a['timing']['summary'],'phases':ph,'polls':a['timing']['timeline']['polls'],'waits':a['timing']['timeline']['waits'],'query_gap_ns':gaps,'persistence':a['timing']['persistence']}
result={'status':'STOPPED_NO_RETRY','candidate':load(D/'experiment-freeze-001/MANIFEST.json')['candidate'],'experiment_freeze':a['freeze'],'counts':counts,'first_selected':{'id':a['id'],'hash':a['hash'],'metrics':metrics,'latency':telemetry,'expected_outcome_verified':True,'cross_arm_economic_equivalence':None,'reset_verified':True},'incomplete_setup':{'id':f['id'],'hash':submitted,'owner_nonce':0,'classification':'SETUP_SUBMITTED_BUT_INCOMPLETELY_OBSERVED','receipt':None,'cause':'single immediate setup receipt lookup returned null; mining versus receipt-visibility cause not observed','selected_action_submitted':False},'preservation':{'checked_files':len(old),'changed_files':changes,'git_refs_unchanged':True},'limitations':['Raw per-action economic_equivalence=true verifies expected fixture effects only; no matched V1.1 action exists, so cross-arm equivalence is N/A.','No gas comparison, ARR/LCR/RC population, PEC/NE certification or performance significance is supported.']}
save('PARTIAL-ANALYSIS.json',result)
print(json.dumps({'status':result['status'],'counts':counts,'protected_files_unchanged':len(old)},indent=2))
