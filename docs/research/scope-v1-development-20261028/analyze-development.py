"""Read saved Foundry diagnostics only. No transactions, RPC or gas estimates."""
from pathlib import Path
import json,csv,hashlib,subprocess,os,platform
D=Path(__file__).resolve().parent;ROOT=D.parents[2]
load=lambda p:json.loads(Path(p).read_text())
sha=lambda p:hashlib.sha256(Path(p).read_bytes()).hexdigest()
raw=load(D/'gas-security-diagnostics.json');full=load(D/'full-contract-regression.json')
assert sum(len(s['test_results']) for s in full.values())==454
assert all(t['status']=='Success' for s in full.values() for t in s['test_results'].values())
rows=[]
for suite in raw.values():
 for name,t in suite['test_results'].items():
  assert t['status']=='Success';logs=t['decoded_logs'];fields=dict(s.split(': ',1) for s in logs if ': ' in s)
  a=int(fields['V2 account-call gas (not receipt gas)']);b=int(fields['SCOPE account-call gas (not receipt gas)']);delta=a-b
  assert delta==int(fields['V2 minus SCOPE gas'])
  rows.append({'case':logs[0],'test':name,'V2_call_gas':a,'SCOPE_call_gas':b,'V2_minus_SCOPE_gas':delta,'percent_reduction':100*delta/a,'last_call_refund':int(fields['Foundry last-call refund']),
   'signed_input_sequence_hash':fields['signed-input-sequence hash'],'pre_state_hash':fields['protected pre-state hash'],'post_state_hash':fields['protected post-state hash'],
   'V2_runtime_hash':fields['V2 runtime code hash'],'SCOPE_runtime_hash':fields['SCOPE runtime code hash'],'V2_validator_hash':fields['V2 validator code hash'],'SCOPE_validator_hash':fields['SCOPE validator code hash'],
   'security_equivalence_in_test':'PASS: exact inputs, pre/post protected state, decisions/revert/return/evidence and logs; no general audit claim',
   'measurement':'Foundry vm.lastCallGas().gasTotalUsed; external account call; 5M forwarded gas; cold account/slots; not receipt gas or policy-only PEC',
   'sequence_rule':'Final call only for replay, cross-policy two-call sequence and four-call quarantine sequence; prior calls assert history/state but are not summed.',
   'receipt_transaction_gas':None,'complete_policy_PEC':None,'whole_program_NE':None,'whole_test_function_gas_EXCLUDED':t['kind']['Unit']['gas']})
assert len(rows)==22
by={r['case']:r for r in rows};assert by['swap-8-late']['V2_call_gas']==by['swap-8-late-reverse-order']['V2_call_gas'];assert by['swap-8-late']['SCOPE_call_gas']==by['swap-8-late-reverse-order']['SCOPE_call_gas']
(D/'development-gas-results.json').write_text(json.dumps({'status':'MEASURED_LOCAL_FOUNDRY_DEVELOPMENT_DIAGNOSTICS_NOT_RESEARCH_RECEIPTS','rows':rows,'source_json_sha256':sha(D/'gas-security-diagnostics.json'),'no_certified_PEC_or_NE':True},indent=2)+'\n')
with (D/'development-gas-results.csv').open('w',newline='') as f:
 columns=['case','V2_call_gas','SCOPE_call_gas','V2_minus_SCOPE_gas','percent_reduction','last_call_refund','signed_input_sequence_hash','pre_state_hash','post_state_hash'];w=csv.DictWriter(f,fieldnames=columns,extrasaction='ignore');w.writeheader();w.writerows(rows)
contracts={}
for name in ['CresnexIntentLockAccountV2','CresnexIntentLockAccountScopeV1','Phase4PolicyValidator','ScopeV1PolicyValidator']:
 p=D/'artifacts'/f'{name}.sol'/f'{name}.json';a=load(p);contracts[name]={'artifact_sha256':sha(p),'runtime_template_bytes':len(a['deployedBytecode']['object'].removeprefix('0x'))//2,'creation_template_bytes':len(a['bytecode']['object'].removeprefix('0x'))//2,'compiler':a['metadata']['compiler'],'settings':a['metadata']['settings']}
 for k,v in [('evmVersion','cancun'),('viaIR',True)]:assert contracts[name]['settings'][k]==v
 assert contracts[name]['settings']['optimizer']=={'enabled':True,'runs':200}
env={'branch':subprocess.check_output(['git','branch','--show-current'],cwd=ROOT,text=True).strip(),'HEAD':subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip(),'forge':subprocess.check_output(['forge','--version'],text=True),'solc':subprocess.check_output([os.environ['FOUNDRY_SOLC'],'--version'],text=True),'solc_binary_sha256':sha(os.environ['FOUNDRY_SOLC']),'os':platform.platform(),'contracts':contracts,'fuzz_runs_per_fuzz_test':256,'RPC_used':False,'Anvil_launched':False,'out_and_cache':'Isolated under this output directory; original contracts/out and contracts/cache preserved.'}
(D/'environment-and-artifacts.json').write_text(json.dumps(env,indent=2)+'\n')
print('454 full-suite passes; 22 development diagnostic rows; reverse-order equality verified.')
for name in ['swap-2-early-fallback','swap-4-late','swap-8-late','shape-missing-input','transfer-fallback']:r=by[name];print(name,r['V2_call_gas'],r['SCOPE_call_gas'],r['V2_minus_SCOPE_gas'],round(r['percent_reduction'],6))
