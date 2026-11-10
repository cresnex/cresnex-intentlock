"""Offline QA for provenance, arithmetic, study separation and denominator integrity."""
import csv,itertools,json,re,unittest
from decimal import Decimal
from pathlib import Path
from build_data import ROOT,OUT,sha
class EvidenceTests(unittest.TestCase):
 def rows(self,name):
  with (OUT/'data'/name).open() as f:return list(csv.DictReader(f))
 def test_bound_sources_unchanged(self):
  for p,h in json.loads((OUT/'data/source-bindings.json').read_text()).items():self.assertEqual(sha(ROOT/p),h,p)
 def test_live_raw_evidence_unchanged(self):
  for p,h in json.loads((OUT/'data/live-evidence-index.json').read_text()).items():self.assertEqual(sha(ROOT/p),h,p)
 def test_independent_gas_arithmetic(self):
  for r in self.rows('paired-results.csv'):
   a,b=int(r['V2_receipt_gas']),int(r['V11_receipt_gas']);self.assertEqual(a-b,int(r['gas_saving']));self.assertLess(abs(Decimal(r['gas_saving_pct'])-100*Decimal(a-b)/a),Decimal('1e-24'))
 def test_transaction_fees_and_latency(self):
  for r in self.rows('selected-observations.csv'):
   self.assertEqual(int(r['fee_wei']),int(r['receipt_gas'])*int(r['effective_gas_price_wei']));self.assertEqual(int(r['effective_gas_price_wei']),2000000000)
   self.assertGreaterEqual(float(r['total_processing_ms']),float(r['submission_ms'])+float(r['receipt_observation_ms'])-.000001)
   for k in ['complete_PEC','whole_program_NE','precise_mining_latency']:self.assertEqual(r[k],'N/A')
 def test_studies_are_not_pooled_or_deduplicated_by_hash(self):
  r=self.rows('selected-observations.csv');expected={'exploratory':6,'validation':12,'replay_diagnostic':4,'auth_containment_diagnostic':2}
  for k,n in expected.items():self.assertEqual(sum(x['study']==k for x in r),n)
  self.assertEqual(len({(x['study'],x['id']) for x in r}),24)
  self.assertLess(len({x['transaction_hash'] for x in r}),len(r)) # identical hashes on isolated chains retain their distinct records
 def test_failure_enrollment_not_reclassified(self):
  r=self.rows('security-dispositions.csv');self.assertEqual(len(r),10);self.assertEqual(sum(x['status']=='OBSERVED_VALIDATED' for x in r),2);self.assertEqual(sum(x['status']=='FAILED_INCOMPLETE' for x in r),1);self.assertEqual(sum(x['status']=='NOT_EXECUTED' for x in r),7)
  for x in r:
   if x['status']=='NOT_EXECUTED':self.assertEqual(x['observed_transaction_hash'],'');self.assertTrue(x['planned_hash_only'])
  consumed=json.loads((ROOT/'docs/research/scope11-security-live-20261030/EXECUTION-CONSUMED.json').read_text());self.assertFalse(consumed['authorization_for_retry']);self.assertEqual(consumed['actual_setup'],21);self.assertEqual(consumed['actual_selected'],3)
 def test_all_development_cases_include_regressions(self):
  r=self.rows('development-all-cases.csv');self.assertEqual(len(r),22);d={x['case']:x for x in r};self.assertEqual(int(d['swap-2-early-fallback']['V1_minus_V2']),248);self.assertEqual(int(d['shape-missing-input']['V1_minus_V2']),2335);self.assertEqual(int(d['transfer-fallback']['V2_minus_V11']),0)
 def test_latency_regressions_retained(self):
  r=self.rows('paired-results.csv');self.assertEqual(sum(float(x['V11_minus_V2_total_ms'])>0 for x in r if x['study']=='validation'),4)
 def test_po_from_explicit_atoms(self):
  p=json.loads((ROOT/'docs/research/scope-phase2-approved-smoke-20261027/predicate-sets-and-jaccard.json').read_text());sets=[x for x in p['sets'].values() if x['status']=='COMPLETE_DEFINED_LITERAL_FIELD_SET'];pairs=[(set(a['atoms']),set(b['atoms'])) for a,b in itertools.combinations(sets,2) if a['module']==b['module']];self.assertEqual(len(pairs),1);a,b=pairs[0];self.assertEqual(len(a&b),12);self.assertEqual(len(a|b),12)
 def test_bibliography_and_citations(self):
  refs=json.loads((OUT/'references/verified.json').read_text());keys={r['key'] for r in refs};self.assertEqual(len(keys),16);s=(OUT/'MANUSCRIPT.md').read_text();used=set(re.findall(r'(?<!-)\[([a-z][a-z0-9]+)\]',s));self.assertEqual(used,keys)
  dois=[r['doi'].lower() for r in refs if r['doi']];self.assertEqual(len(dois),len(set(dois)))
  for r in refs:self.assertTrue(r['url'].startswith('https://'));self.assertTrue(r['verification']);self.assertTrue(r['publication_type'])
  self.assertNotIn('<!-- GENERATED_',s)
 def test_figure_provenance(self):
  records=json.loads((OUT/'data/figure-provenance.json').read_text())
  for name,r in records.items():
   self.assertEqual(sha(OUT/r['script']),r['script_sha256'])
   for ext in ['svg','png']:self.assertEqual(sha(OUT/'figures'/f'{name}.{ext}'),r[ext+'_sha256'])
  self.assertEqual(sha(OUT/'data/paired-results.csv'),records['receipt-gas']['data_sha256'])
 def test_partial_receipt_not_promoted(self):
  d=json.loads((OUT/'data/incomplete-containment-observation.json').read_text());self.assertEqual(d['receipt_gas'],434188);self.assertEqual(d['receipt_status'],'0x1');self.assertFalse(d['research_measurement']);self.assertEqual(d['security_classification'],'UNRESOLVED: trace validation failed');self.assertTrue(d['cleanup_verified']);self.assertTrue(d['shutdown_verified'])
 def test_prior_preservation(self):
  before=json.loads((OUT/'qa/preservation-before.json').read_text());bad=[]
  for p,h in before.items():
   path=ROOT/p
   if not path.exists() or sha(path)!=h:bad.append(p)
  self.assertEqual(bad,[])
if __name__=='__main__':unittest.main(verbosity=2)
