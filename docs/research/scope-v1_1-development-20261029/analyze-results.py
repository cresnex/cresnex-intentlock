"""Read saved local Foundry outputs only; no RPC or execution."""
from pathlib import Path
import json,csv
D=Path(__file__).resolve().parent
load=lambda p:json.loads(Path(p).read_text())
prior=load(D.parent/'scope-v1-development-20261028/development-gas-results.json')['rows'];old={x['case']:x for x in prior}
new=load(D/'V1_1-bounded-differential.json');rows=[]
for suite in new.values():
 for name,test in suite['test_results'].items():
  assert test['status']=='Success'
  logs=test['decoded_logs']
  if not logs:continue
  label=logs[0];fields=dict(s.split(': ',1) for s in logs if ': ' in s);p=old[label]
  original=int(fields['V2 account-call gas (not receipt gas)']);v11=int(fields['SCOPE account-call gas (not receipt gas)']);v1=p['SCOPE_call_gas']
  assert original==p['V2_call_gas']
  for key,field in [('signed_input_sequence_hash','signed-input-sequence hash'),('pre_state_hash','protected pre-state hash'),('post_state_hash','protected post-state hash'),('V2_runtime_hash','V2 runtime code hash'),('V2_validator_hash','V2 validator code hash')]:assert p[key]==fields[field],(label,key)
  rows.append({'case':label,'test':name,'V2_gas':original,'V1_gas':v1,'V1_1_gas':v11,'saving_vs_V1':v1-v11,'saving_vs_V1_percent':100*(v1-v11)/v1,'saving_vs_V2':original-v11,'saving_vs_V2_percent':100*(original-v11)/original,'state_inputs_and_V2_runtime_match_preserved_baseline':True,'security_differential':'PASS','signed_input_sequence_hash':fields['signed-input-sequence hash'],'pre_state_hash':fields['protected pre-state hash'],'post_state_hash':fields['protected post-state hash'],'V1_1_runtime_hash':fields['SCOPE runtime code hash'],'V1_1_validator_hash':fields['SCOPE validator code hash'],'refund':int(fields['Foundry last-call refund']),'receipt_gas':None,'complete_PEC':None,'whole_program_NE':None})
assert len(rows)==22 and {x['case'] for x in rows}==set(old)
by={x['case']:x for x in rows};assert by['swap-8-late']['V1_1_gas']==by['swap-8-late-reverse-order']['V1_1_gas']
(D/'all-case-comparison.json').write_text(json.dumps({'units':'Foundry vm.lastCallGas().gasTotalUsed; 5M forwarded; cold account/slots; no receipt/PEC/NE certification','rows':rows,'worsened_vs_V1':[r['case'] for r in rows if r['saving_vs_V1']<0],'unchanged_vs_V1':[r['case'] for r in rows if r['saving_vs_V1']==0]},indent=2)+'\n')
with (D/'all-case-comparison.csv').open('w',newline='') as f:
 columns=['case','V2_gas','V1_gas','V1_1_gas','saving_vs_V1','saving_vs_V1_percent','saving_vs_V2','saving_vs_V2_percent'];w=csv.DictWriter(f,fieldnames=columns,extrasaction='ignore');w.writeheader();w.writerows(rows)
trace=load(D/'bounded-opcode-traces-002.json');t=next(iter(next(iter(trace.values()))['test_results'].values()));assert t['status']=='Success'
frames={};key=None
for s in t['decoded_logs']:
 if s.startswith(('short/','missing-input/')):key=s;frames[key]={}
 elif key and ': ' in s:a,b=s.split(': ',1);frames[key][a]=b
cost={0:0,1:3,2:5,3:3,4:5,5:5,6:5,7:5,8:8,9:8,11:5,16:3,17:3,18:3,19:3,20:3,21:3,22:3,23:3,24:3,25:3,26:3,27:3,28:3,29:3,48:2,51:2,52:2,53:3,54:2,55:3,56:2,58:2,70:2,80:2,81:3,82:3,83:3,86:8,87:10,88:2,89:2,90:2,91:1,95:2,243:0,253:0}
for n in range(96,160):cost[n]=3
def group(i):
 if i in [86,87,91]:return 'control_flow'
 if i in [53,54,55]:return 'calldata'
 if i==80 or 95<=i<160:return 'stack_push_dup_swap_pop'
 if 1<=i<=29:return 'arithmetic_comparison_bitwise'
 return 'other_fixed'
for k,f in frames.items():
 h=f.pop('opcode-counts-0-255').removeprefix('0x');counts=[int(h[i:i+64],16) for i in range(0,len(h),64)];assert len(counts)==256
 assert all(i in cost for i,c in enumerate(counts) if c)
 f['counts']=counts;f['frame_gas']=int(f.pop('validateShape frame gas'));f['fixed_opcode_gas']=sum(c*cost.get(i,0) for i,c in enumerate(counts));f['dynamic_residue']=f['frame_gas']-f['fixed_opcode_gas'];assert f['dynamic_residue']==9
explanations={}
for prefix in ['short','missing-input']:
 a,b,c=[frames[prefix+'/'+v] for v in ['V2','V1','V1.1']];groups={};deltas=[]
 for i in range(256):
  n=b['counts'][i]-a['counts'][i]
  if n:deltas.append({'opcode':hex(i),'count_delta':n,'fixed_gas_delta':n*cost[i]});g=group(i);groups[g]=groups.get(g,0)+n*cost[i]
 assert sum(groups.values())==b['frame_gas']-a['frame_gas']
 explanations[prefix]={'V2_frame':a['frame_gas'],'V1_frame':b['frame_gas'],'V1_1_frame':c['frame_gas'],'V1_overhead_vs_V2':b['frame_gas']-a['frame_gas'],'grouped_fixed_opcode_delta':groups,'opcode_deltas':deltas,'dynamic_residue_unchanged':9}
(D/'trace-accounting.json').write_text(json.dumps({'status':'PASS_LOCAL_DIAGNOSTIC_FRAME_ACCOUNTING_NOT_FULL_PEC','frames':frames,'regressions':explanations,'note':'Static opcode costs cover all executed opcodes in these pure frames. Dynamic residue 9 is preserved separately, not assigned to policy. Decoded optimized internal arguments are not trusted; address-filtered opcode counts and runtime hashes are used.'},indent=2)+'\n')
print('All 22 cases comparable; prior input/state/V2 hashes match. Worsened:',[r['case'] for r in rows if r['saving_vs_V1']<0]);print({k:v['grouped_fixed_opcode_delta'] for k,v in explanations.items()})
