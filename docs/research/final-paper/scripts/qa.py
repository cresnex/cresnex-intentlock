"""Offline manuscript QA. No chain/RPC calls. No mutation of accepted evidence."""
import csv,hashlib,json,re,subprocess,sys
from pathlib import Path
from build_data import ROOT,OUT,sha
from pypdf import PdfReader
import pdfplumber

def write(n,v):(OUT/'qa'/n).write_text(json.dumps(v,indent=2)+'\n')
def main():
 p=OUT/'MANUSCRIPT.md';s=p.read_text();refs=json.loads((OUT/'references/verified.json').read_text());observations=list(csv.DictReader((OUT/'data/selected-observations.csv').open()));pairs=list(csv.DictReader((OUT/'data/paired-results.csv').open()))
 errors=[]
 for fn in ['source-bindings.json','live-evidence-index.json']:
  d=json.loads((OUT/'data'/fn).read_text())
  for path,h in d.items():
   if not (ROOT/path).is_file() or sha(ROOT/path)!=h:errors.append('binding '+path)
 before=json.loads((OUT/'qa/preservation-before.json').read_text())
 for path,h in before.items():
  if not (ROOT/path).is_file() or sha(ROOT/path)!=h:errors.append('preservation '+path)
 branch=subprocess.check_output(['git','branch','--show-current'],cwd=ROOT,text=True).strip()
 refs_now=subprocess.check_output(['git','for-each-ref','--format=%(refname) %(objectname)'],cwd=ROOT,text=True)
 if branch!='research/scope':errors.append('branch changed')
 if refs_now!=(OUT/'qa/refs-before.txt').read_text():errors.append('Git refs changed')
 keys={r['key'] for r in refs};used=set(re.findall(r'\[([a-z][a-z0-9]+)\]',s))
 if used!=keys:errors.append('citation mismatch')
 for pattern in ['<!-- GENERATED_', 'TODO', 'TBD', 'INSERT RESULTS']:
  if pattern in s:errors.append('unfinished '+pattern)
 pdf=OUT/'output/pdf/scope-v1_1-journal-draft.pdf';reader=PdfReader(pdf);texts=[page.extract_text() or '' for page in reader.pages];text='\n'.join(texts)
 if len(reader.pages)<10:errors.append('unexpectedly short PDF')
 for claim in ['222,366','221,195','300,276','292,883','80,878','77,806','0.5266','2.4621','3.7983','security trace size limit','References','precise mining latency']:
  if claim not in text:errors.append('PDF missing '+claim)
 geometry=[]
 with pdfplumber.open(pdf) as doc:
  for i,page in enumerate(doc.pages):
   chars=page.chars;outside=[c for c in chars if c['x0']<45 or c['x1']>page.width-45 or c['top']<20 or c['bottom']>page.height-20]
   geometry.append(dict(page=i+1,characters=len(chars),outside_safe_page_bounds=len(outside)))
   if outside:errors.append(f'PDF bounds page {i+1}')
   if any(c['text']=='\ufffd' for c in chars):errors.append(f'PDF replacement glyph page {i+1}')
 write('pdf-checks.json',dict(pages=len(reader.pages),geometry=geometry,core_claims_present=not any(x.startswith('PDF missing') for x in errors),visual_review='All14 pages inspected in contact sheets; separator artifact corrected; results tables subsequently checked at full size.'))
 # Explicit numerical claim ledger: raw row selectors remain the authority.
 claims=[]
 for pair in pairs:
  claims.append(dict(type='paired receipt gas',study=pair['study'],pair=pair['pair_id'],baseline=int(pair['V2_receipt_gas']),candidate=int(pair['V11_receipt_gas']),difference=int(pair['gas_saving']),percentage=pair['gas_saving_pct'],derivation='(V2-V11)/V2*100; independently tested with Decimal',source='data/paired-results.csv',raw_binding='data/selected-observations.csv -> source/source_row/source_sha256'))
 for r in observations:
  claims.append(dict(type='gas/latency/fee',study=r['study'],id=r['id'],source=r['source'],row=r['source_row'],sha256=r['source_sha256'],values={k:r[k] for k in ['receipt_gas','effective_gas_price_wei','fee_wei','submission_ms','receipt_observation_ms','total_processing_ms']}))
 claims += [dict(type='trace serialization capacity',source='qa/trace-size-root-cause.json',values=json.loads((OUT/'qa/trace-size-root-cause.json').read_text())),dict(type='incomplete receipt; not completed security evidence',source='data/incomplete-containment-observation.json',values=json.loads((OUT/'data/incomplete-containment-observation.json').read_text())),dict(type='counts',source='data/extraction-summary.json',values=json.loads((OUT/'data/extraction-summary.json').read_text())),dict(type='development values and V1 regressions',source='data/development-all-cases.csv',source_binding='accepted REPORT-v1.md; all22 cases retained'),dict(type='PO count',source='docs/research/scope-phase2-approved-smoke-20261027/predicate-sets-and-jaccard.json',values={'intersection':12,'union':12,'eligible_pairs':1,'excluded_pairs':14},validation='test_po_from_explicit_atoms'),dict(type='compiler, ABI limits and sequence constants',sources=['contracts/foundry.toml','contracts/src/IntentTypesV2.sol','contracts/src/CresnexIntentLockAccountV2.sol','contracts/research/scope-v1_1/ScopeV11PolicyValidator.sol','web/scripts/scope-phase3-latency.mjs','web/scripts/scope11-setup-receipts.mjs'],note='Source-derived constants, not research measurements; full preservation hashes checked.'),dict(type='historical test counts',source='docs/research/scope11-security-driver-20261030/TEST-SUMMARY.json',values={'foundry':553,'optional_skip':1,'node':224,'python':78},note='Manuscript explicitly labels historical record; new run results reported separately.'),dict(type='bibliographic years, volumes/pages/DOIs',source='references/verified.json',validation='Primary records and version notes, not experimental measurements.')]
 (OUT/'data/numerical-claim-ledger.json').write_text(json.dumps(claims,indent=2)+'\n')
 write('preservation-result.json',dict(status='PASS' if not any(x.startswith(('preservation','binding','Git refs','branch')) for x in errors) else 'FAIL',prior_files_checked=len(before),branch=branch,refs_unchanged=refs_now==(OUT/'qa/refs-before.txt').read_text(),source_bindings='data/source-bindings.json',new_live_evidence='data/live-evidence-index.json'))
 result=dict(status='PASS' if not errors else 'FAIL',errors=errors,pages=len(reader.pages),reference_records=len(refs),validated_rows=len(observations),pairs=len(pairs),prior_files_checked=len(before),claim_audit='Automated core arithmetic/row/citation/hash/layout checks plus source-derived narrative ledger; not automated proof of every prose assertion.',new_research_transactions=0)
 write('QA-RESULT.json',result);print(json.dumps(result));return bool(errors)
if __name__=='__main__':sys.exit(main())
