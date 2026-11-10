import csv,json
from pathlib import Path
P=Path(__file__).resolve().parents[1]
def read(n):return list(csv.DictReader((P/'data'/n).open()))
def table(headers,rows):return '\n'.join(['| '+' | '.join(headers)+' |','| '+' | '.join(['---']*len(headers))+' |']+['| '+' | '.join(map(str,r))+' |' for r in rows])
def main():
 pairs=read('paired-results.csv');exp=[p for p in pairs if p['study']=='exploratory'];val=[p for p in pairs if p['study']=='validation']
 gas=table(['Context','V2 receipt gas','V1.1 receipt gas','Saving (gas)','Saving (%)'],[[r['pair_id'].split('/')[-1],f"{int(r['V2_receipt_gas']):,}",f"{int(r['V11_receipt_gas']):,}",f"{int(r['gas_saving']):,}",f"{float(r['gas_saving_pct']):.4f}"] for r in exp])
 vt=table(['Block/context','V2 gas','V1.1 gas','V2 total (ms)','V1.1 total (ms)','V1.1 minus V2 (ms)'],[[r['pair_id'].replace('validation-v1/repeat/','').replace('/scope11/',' / '),r['V2_receipt_gas'],r['V11_receipt_gas'],f"{float(r['V2_total_ms']):.3f}",f"{float(r['V11_total_ms']):.3f}",f"{float(r['V11_minus_V2_total_ms']):+.3f}"] for r in val])
 obs=read('selected-observations.csv');lat=table(['Study/context','Arm','Submission (ms)','Receipt observation (ms)','Total (ms)'],[[r['study']+' / '+r['id'].replace('/V1.1','').replace('/V2','').replace('scope11/',''),r['arm']]+[f"{float(r[k]):.3f}" for k in ['submission_ms','receipt_observation_ms','total_processing_ms']] for r in obs if r['study']=='exploratory'])
 refs=(P/'references/REFERENCES.md').read_text().split('\n\n',2)[-1]
 src=(P/'MANUSCRIPT.template.md').read_text()
 for key,text in [('EXPLORATORY_TABLE',gas),('VALIDATION_TABLE',vt),('LATENCY_TABLE',lat),('REFERENCES',refs)]:src=src.replace('<!-- GENERATED_'+key+' -->',text)
 assert '<!-- GENERATED_' not in src
 (P/'MANUSCRIPT.md').write_text(src)
 (P/'RESULTS-TABLES.md').write_text('# Observed results\n\nReceipt gas is supplementary; full PEC/NE are N/A. No studies are pooled.\n\n'+gas+'\n\n## Counterbalanced validation\n\n'+vt+'\n\n## Exploratory latency\n\n'+lat+'\n')
 d=read('development-all-cases.csv')
 (P/'DEVELOPMENT-COMPARISON.md').write_text('# All historical development gas diagnostics\n\nExternal account-call gas; not whole test-function gas, transaction receipt gas or complete PEC. All 22 cases are retained. Positive V1-minus-V2 is a regression. Positive saving is V2 minus V1.1. Source: accepted REPORT-v1.md, bound in the CSV.\n\n'+table(['Case','V2','V1','V1.1','V1 minus V2','Saving vs V2','Saving %'],[[r['case'],r['V2_account_call_gas'],r['V1_account_call_gas'],r['V11_account_call_gas'],f"{int(r['V1_minus_V2']):+}",r['V2_minus_V11'],f"{float(r['V2_saving_pct']):.4f}"] for r in d])+'\n')
 (P/'LATENCY-ALL-OBSERVATIONS.md').write_text('# All validated selected-action latency observations\n\nStudies remain separate. The incomplete containment action is not replaced by a successful row. All values are milliseconds. Receipt observation is not mining latency.\n\n'+table(['Study','Trial','Submission','Receipt observation','Total'],[[r['study'],r['id']]+[f"{float(r[k]):.6f}" for k in ['submission_ms','receipt_observation_ms','total_processing_ms']] for r in obs])+'\n')
 print('Built manuscript tables, full development and latency appendices')
if __name__=='__main__':main()
