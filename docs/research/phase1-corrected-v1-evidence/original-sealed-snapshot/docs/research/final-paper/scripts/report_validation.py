import collections,json,re
from pathlib import Path
P=Path(__file__).resolve().parents[1];Q=P/'qa';counts=collections.Counter()
for suite in json.loads((Q/'contracts-tests.json').read_text()).values():
 for t in suite.get('test_results',{}).values():counts[t['status']]+=1
node=[]
for f in sorted(Q.glob('*.tap')):
 c={k:int(v) for k,v in re.findall(r'^# (tests|pass|fail|skipped) (\d+)$',f.read_text(),re.M)};node.append(dict(file=f.name,**c))
assert counts=={'Success':553,'Skipped':1};assert len(node)==15 and sum(x.get('pass',0) for x in node)==224 and not sum(x.get('fail',0) for x in node)
assert 'Ran 78 tests' in (Q/'python-tests.log').read_text() and (Q/'python-tests.log').read_text().rstrip().endswith('OK')
assert 'Ran 13 tests' in (Q/'evidence-tests.log').read_text() and (Q/'evidence-tests.log').read_text().rstrip().endswith('OK')
assert 'prerendered as static content' in (Q/'web-build.log').read_text()
r={'status':'PASS_WITH_DOCUMENTED_CLEAN_BUILD_LIMITATION','contract_tests':dict(counts),'node_tests':{'passed':224,'suites':node},'python_tests_passed':78,'paper_evidence_tests_passed':13,'format':'PASS','build':'PASS_CACHE_VALIDATED_NO_SOURCE_CHANGES','lint':'PASS','typecheck':'PASS','frontend_build':'PASS_SINGLE_WORKER','successful_service':{'result':'success','exit_code':0,'runtime_seconds':356.659,'memory_peak':'2.6G','swap':'0B','memory_cap':'4G','tasks_cap':64,'forge_threads':1},'failed_clean_build':{'result':'oom-kill','memory_peak':'4G','tests_passed_from_attempt':0,'retained':'qa/oom-attempt/'},'copied_cache_attempt':'Stopped after path change invalidated all compiler artifacts; not counted as passing','new_anvil_launches_during_offline_validation':0,'new_transactions_during_offline_validation':0,'production_source_changes':False,'submission_ready':False}
(Q/'REGRESSION-RESULTS.json').write_text(json.dumps(r,indent=2)+'\n')
(P/'VALIDATION-REPORT.md').write_text('''# Final validation report —31October2026

The manuscript and offline checks are complete. Scientific completeness is explicitly limited; this is not a journal-submission certificate.

| Check | Actual result |
|---|---|
| Full contract tests, one Forge worker | 553 PASS, one optional recorder SKIP |
| Node adapter/bridge/security/receipt regressions | 224 PASS across15 suites; zero failures |
| Python coordinator/analyzer tests | 78 PASS |
| Paper provenance/arithmetic/denominator/figure tests | 13 PASS |
| Format | PASS |
| Existing-build validation | PASS; compiler cache confirms no changed source; compilation skipped |
| Frontend lint/typecheck/build | PASS; one-worker production build |
| Preservation | All3143 pre-existing file hashes and Git refs unchanged |
| PDF | 14pages; all pages visually reviewed; text/geometry/citation checks PASS |
| Successful scoped process | 2.6GiB peak, zero swap,4GiB cap |

## Failed/interrupted build attempts retained

A clean116-file viaIR rebuild exceeded the4GiB process cap and was killed safely. It is not a pass. A copied-cache attempt invalidated artifacts because of changed output paths and was deliberately stopped. The subsequent successful run used the unchanged original project cache paths, with identical compiler/settings, and reran the actual tests. A clean rebuild within4GiB therefore remains an environment limitation. No dependency, memory cap or compiler upgrade was used to hide it. Initial interruption/permission-review timeout did not produce test credit.

Existing compiler lint warnings remain in the build log; no production security logic was changed to suppress them. No Anvil was launched by the offline check script.

## Research and diagnostic conclusions

The accepted exploratory study shows legitimate receipt-gas savings of0.5266% and2.4621%, separately from3.7983% structural-rejection savings. The six validation pairs reproduce those context-specific values; total processing latency worsens in four of six pairs. No independent-workload, significance or10% claim follows.

The newly approved security batch validated two bad-signature actions, then stopped on the first V2 containment action after submission. Seven actions did not execute. The recorded incomplete receipt gas is434188, a diagnostic value only. Its combined trace exceeds the frozen size guard, so live rollback/evidence/quarantine certification remains incomplete. Twenty-one setup transactions and three selected submissions occurred, with no retry and verified cleanup/shutdown. Existing replay diagnostics remain a separate successful cohort.

PEC, whole-program NE and precise mining latency remain N/A. ARR/LCR/RC are not generalized from tiny deterministic cohorts. Complete corpus75/shortlist30/base-paper comparison is unavailable. These limitations are visible in the abstract, results, conclusion and reviewer-risk matrix.

## Delivery assessment

Ready for author/mentor human review: **YES**. Ready for journal submission: **NO**. Next engineering prerequisite is an offline bounded trace-observation correction that retains complete required evidence, followed by a successor freeze and separate live approval. Further performance work should prioritize distinct workloads over simply running the remaining84 identical-context pairs.
''')
print(json.dumps({k:v for k,v in r.items() if k!='node_tests'}))
