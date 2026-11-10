#!/usr/bin/env python3
"""Read-only package/freeze/source integrity. No Anvil, network or transactions."""
from pathlib import Path
import csv
import hashlib
import json
import subprocess

P = Path(__file__).resolve().parent
ROOT = P.parents[2]
sha = lambda p: hashlib.sha256(p.read_bytes()).hexdigest()
canonical_hash = lambda x: hashlib.sha256(json.dumps(x, sort_keys=True, separators=(',', ':')).encode()).hexdigest()


def verify():
    old = json.loads((P / 'preservation-before.json').read_text())
    for name, digest in old.items():
        assert sha(ROOT / name) == digest, f'preexisting source/evidence changed: {name}'
    assert subprocess.check_output(['git', 'branch', '--show-current'], cwd=ROOT, text=True).strip() == 'research/scope'
    assert subprocess.check_output(['git', 'for-each-ref', '--format=%(refname) %(objectname)'], cwd=ROOT) == (P / 'refs-before.txt').read_bytes()
    freeze = json.loads((P / 'experiment-freeze-001/MANIFEST.json').read_text())
    fid = freeze.pop('freeze_id')
    assert canonical_hash(freeze) == fid == '4e79d109186294e027ee992bfb99d1baf9ad89822fc5379d0281a7f2bc2285cd'
    assert freeze['max_selected'] == 4 and freeze['max_setup'] == 14
    assert freeze['research_collection_enabled'] is False
    assert freeze['approval_status_at_freeze'] == 'NOT_GRANTED'
    template = json.loads((P / 'experiment-freeze-001/APPROVAL-TEMPLATE.json').read_text())
    assert template['approved'] is False and template['separate_human_execution_authorization'] is None
    for name, digest in freeze['files'].items():
        assert sha(ROOT / name) == digest, name
    for entry in freeze['environment']['binaries'].values():
        assert sha(Path(entry['path'])) == entry['sha256'], entry['path']
    result = json.loads((P / 'OFFLINE-RESULTS.json').read_text())
    assert result['origin'] == 'SYNTHETIC_REPLAY_DRIVER_NOT_MEASURED'
    assert result['actual_anvil_launches'] == 0 and result['actual_broadcasts'] == 0
    assert len(result['rows']) == 4 and result['in_memory_protocol_submissions'] == 18
    coverage = list(csv.DictReader((P / 'four-action-coverage.csv').open()))
    assert len(coverage) == 4 and all(r['real_execution'] == 'NOT_EXECUTED' for r in coverage)
    assert all(result[k] is None for k in ['complete_PEC', 'whole_program_NE', 'precise_mining_latency'])
    tests = json.loads((P / 'TEST-SUMMARY.json').read_text())
    assert tests['status'] == 'PASS' and tests['node_passed'] == 201 and tests['python_passed'] == 76
    assert tests['foundry'] == {'Success': 551, 'Skipped': 1}
    candidate = json.loads((P / 'candidate-verification.json').read_text())
    assert candidate['status'] == 'PASS' and candidate['freeze_id'] == freeze['candidate']
    seal_file = P / 'DRIVER-SEAL.json'
    if seal_file.exists():
        seal = json.loads(seal_file.read_text())
        sid = seal.pop('seal_id')
        assert canonical_hash(seal) == sid
        for name, entry in seal['files'].items():
            assert sha(P / name) == entry['sha256'], name
    return {'status': 'PASS', 'branch': 'research/scope', 'preserved_files': len(old),
            'refs_unchanged': True, 'replay_freeze_id': fid, 'execution_approved': False,
            'actual_chain_launches': 0, 'actual_transactions': 0}


if __name__ == '__main__':
    print(json.dumps(verify(), indent=2))
