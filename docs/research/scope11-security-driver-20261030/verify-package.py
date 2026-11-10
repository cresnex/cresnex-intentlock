#!/usr/bin/env python3
"""Read-only package verification; no Anvil, network or transactions."""
from pathlib import Path
import hashlib
import json
import subprocess
import csv

P = Path(__file__).resolve().parent
ROOT = P.parents[2]
sha = lambda p: hashlib.sha256(p.read_bytes()).hexdigest()
canonical_hash = lambda x: hashlib.sha256(json.dumps(x, sort_keys=True, separators=(',', ':')).encode()).hexdigest()


def verify():
    old = json.loads((P / 'preservation-before.json').read_text())
    for name, expected in old.items():
        assert sha(ROOT / name) == expected, name
    assert subprocess.check_output(['git', 'branch', '--show-current'], cwd=ROOT, text=True).strip() == 'research/scope'
    assert subprocess.check_output(['git', 'for-each-ref', '--format=%(refname) %(objectname)'], cwd=ROOT) == (P / 'refs-before.txt').read_bytes()
    ids = []
    for directory, expected_id, count, setup, resultfile in [
        ('auth-containment-freeze-002', '2702f54bb455702d3784b5771d263e6b6d6d9224531689530ea620aa84944ad7', 10, 28, 'OFFLINE-PRIMARY-002.json'),
        ('target-failure-freeze-002', '5eb365f06cc57dd494640ca0c60211007a62afe0b50016378caa70054fd841be', 2, 14, 'OFFLINE-TARGET-002.json')]:
        f = json.loads((P / directory / 'MANIFEST.json').read_text())
        fid = f.pop('freeze_id')
        assert canonical_hash(f) == fid == expected_id
        assert f['max_selected'] == count and f['max_setup'] == setup
        assert f['research_collection_enabled'] is False and f['approval_status'] == 'NOT_GRANTED'
        grant = json.loads((P / directory / 'APPROVAL-TEMPLATE.json').read_text())
        assert grant['approved'] is False and grant['separate_human_execution_authorization'] is None
        for name, digest in f['files'].items():
            assert sha(ROOT / name) == digest, name
        d = json.loads((P / resultfile).read_text())
        assert d['status'] == 'PASS' and d['origin'] == 'SYNTHETIC_SECURITY_DRIVER_NOT_MEASURED'
        assert len(d['rows']) == count and d['actual_transactions'] == d['actual_chain_launches'] == 0
        assert [r['id'] for r in d['rows']] == [a['id'] for a in f['actions']]
        assert all(d[k] is None for k in ['complete_PEC', 'whole_program_NE', 'precise_mining_latency'])
        ids.append(fid)
    tests = json.loads((P / 'TEST-SUMMARY.json').read_text())
    assert tests['status'] == 'PASS' and tests['foundry'] == {'Success': 553, 'Skipped': 1}
    assert tests['node_passed'] == 224 and tests['python_passed'] == 78
    coverage = list(csv.DictReader((P / 'matched-security-coverage.csv').open()))
    assert len(coverage) == 12 and all(r['live_status'] == 'NOT_EXECUTED' for r in coverage)
    seal_file = P / 'PACKAGE-SEAL.json'
    if seal_file.exists():
        seal = json.loads(seal_file.read_text())
        sid = seal.pop('seal_id')
        assert canonical_hash(seal) == sid
        for name, entry in seal['files'].items():
            assert sha(P / name) == entry['sha256'], name
    return {'status': 'PASS', 'branch': 'research/scope', 'preserved_files': len(old),
            'refs_unchanged': True, 'production_or_candidate_changes': False,
            'actual_chain_launches': 0, 'actual_transactions': 0, 'execution_approved': False,
            'final_freezes': ids}


if __name__ == '__main__':
    print(json.dumps(verify(), indent=2))
