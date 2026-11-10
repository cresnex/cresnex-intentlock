#!/usr/bin/env python3
"""Read-only integrity verification; never launches a chain or transaction."""
import csv
import hashlib
import json
from pathlib import Path
import subprocess

P = Path(__file__).resolve().parent
ROOT = P.parents[2]
sha = lambda p: hashlib.sha256(p.read_bytes()).hexdigest()


def verify():
    before = json.loads((P / 'preservation-before.json').read_text())
    for name, expected in before.items():
        assert sha(ROOT / name) == expected, f'preexisting evidence/source changed: {name}'
    assert subprocess.check_output(['git', 'branch', '--show-current'], cwd=ROOT, text=True).strip() == 'research/scope'
    assert subprocess.check_output(['git', 'for-each-ref', '--format=%(refname) %(objectname)'], cwd=ROOT) == (P / 'refs-before.txt').read_bytes()
    tests = json.loads((P / 'TEST-SUMMARY.json').read_text())
    assert tests['status'] == 'PASS'
    assert tests['foundry'] == {'Success': 551, 'Skipped': 1}
    assert tests['node_passed'] == 153 and tests['python_passed'] == 73
    candidate = json.loads((P / 'candidate-verification.json').read_text())
    assert candidate['status'] == 'PASS'
    assert candidate['freeze_id'] == '9cf8cdbfe0389bcd26dd596f4acd1393c444a81f0eb30a93afe3503a8b5b1bc8'
    rows = list(csv.DictReader((P / 'security-coverage-14-actions.csv').open()))
    assert len(rows) == 14 and all(x['live_status'] == 'NOT_EXECUTED_DISABLED' for x in rows)
    transitions = json.loads((P / 'offline-transition-results.json').read_text())
    assert transitions['actual_broadcasts'] == 0 and transitions['setup_transactions_executed'] == 0
    assert len(transitions['slots']) == 14
    for row in transitions['slots']:
        assert all(row[k] is None for k in ['receipt_gas_measured', 'complete_PEC', 'whole_program_NE', 'precise_mining_latency'])
    sealfile = P / 'ADAPTER-SEAL.json'
    if sealfile.exists():
        seal = json.loads(sealfile.read_text())
        sid = seal.pop('seal_id')
        assert hashlib.sha256(json.dumps(seal, sort_keys=True, separators=(',', ':')).encode()).hexdigest() == sid
        for name, record in seal['files'].items():
            assert sha(P / name) == record['sha256'], name
        for name, expected in seal['source_hashes'].items():
            assert sha(ROOT / name) == expected, name
    return {'status': 'PASS', 'preserved_preexisting_files': len(before), 'branch': 'research/scope',
            'refs_unchanged': True, 'actual_transactions': 0, 'live_security_collection_enabled': False}


if __name__ == '__main__':
    print(json.dumps(verify(), indent=2))
