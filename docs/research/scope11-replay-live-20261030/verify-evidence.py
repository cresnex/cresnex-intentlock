#!/usr/bin/env python3
"""Read-only conformance evidence integrity; never launches chains/transactions."""
from pathlib import Path
import hashlib
import json
import subprocess

P = Path(__file__).resolve().parent
ROOT = P.parents[2]
RUN = ROOT / 'docs/research/scope11-replay-conformance-runs/run-001'
sha = lambda p: hashlib.sha256(p.read_bytes()).hexdigest()
canonical_hash = lambda x: hashlib.sha256(json.dumps(x, sort_keys=True, separators=(',', ':')).encode()).hexdigest()


def verify():
    before = json.loads((P / 'preservation-before.json').read_text())
    for name, digest in before.items():
        assert sha(ROOT / name) == digest, name
    assert subprocess.check_output(['git', 'branch', '--show-current'], cwd=ROOT, text=True).strip() == 'research/scope'
    assert subprocess.check_output(['git', 'for-each-ref', '--format=%(refname) %(objectname)'], cwd=ROOT) == (P / 'refs-before.txt').read_bytes()
    f = json.loads((ROOT / 'docs/research/scope11-replay-driver-20261029/experiment-freeze-001/MANIFEST.json').read_text())
    fid = f.pop('freeze_id')
    assert canonical_hash(f) == fid == '4e79d109186294e027ee992bfb99d1baf9ad89822fc5379d0281a7f2bc2285cd'
    for name, digest in f['files'].items():
        assert sha(ROOT / name) == digest, name
    d = json.loads((RUN / 'RESULTS.json').read_text())
    assert d['status'] == 'PASS' and d['freeze_id'] == fid
    assert d['origin'] == 'OWNED_LOOPBACK_REPLAY_CONFORMANCE_DIAGNOSTIC'
    assert [x['id'] for x in d['rows']] == [x['id'] for x in f['actions']]
    assert len(d['rows']) == 4 and len(d['arms']) == 2
    assert sum(len(x['setups']) for x in d['arms']) == 14
    assert all(x['status'] == 'OBSERVED_VALIDATED' for x in d['dispositions'])
    assert all(a['reset'] == {'fixture': True, 'genesis': True, 'shutdown': True} for a in d['arms'])
    assert d['research_measurements'] == 0
    assert all(d[k] is None for k in ['complete_PEC', 'whole_program_NE', 'precise_mining_latency'])
    audit = json.loads((P / 'INDEPENDENT-AUDIT.json').read_text())
    assert audit['status'] == 'PASS' and audit['total_submissions'] == 18 and audit['retries'] == 0
    journal = [json.loads(line) for line in (RUN / 'raw-journal.jsonl').read_text().splitlines()]
    assert sum(x.get('method') == 'eth_sendRawTransaction' for x in journal) == 18
    assert not any(x.get('error') for x in journal)
    assert sum(x.get('kind') == 'OWNED_SHUTDOWN_VERIFIED' for x in journal) == 2
    consumed = json.loads((P / 'EXECUTION-CONSUMED.json').read_text())
    assert consumed['status'] == 'CONSUMED_COMPLETE' and not consumed['authorization_for_additional_executions']
    sealfile = P / 'EVIDENCE-SEAL.json'
    if sealfile.exists():
        seal = json.loads(sealfile.read_text())
        sid = seal.pop('seal_id')
        assert canonical_hash(seal) == sid
        for name, record in seal['files'].items():
            assert sha(P / name) == record['sha256'], name
        for name, record in seal['run_files'].items():
            assert sha(RUN / name) == record['sha256'], name
    return {'status': 'PASS', 'freeze_id': fid, 'selected_diagnostics': 4, 'setup_transactions': 14,
            'retries': 0, 'preserved_preexisting_files': len(before), 'refs_unchanged': True,
            'frozen_sources_changed': False, 'research_measurements': 0}


if __name__ == '__main__':
    print(json.dumps(verify(), indent=2))
