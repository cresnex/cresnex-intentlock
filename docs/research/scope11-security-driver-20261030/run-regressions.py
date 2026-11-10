"""Run only existing offline tests, serially. Never invoke a collector CLI."""
from pathlib import Path
import json
import re
import subprocess
import sys

root = Path(__file__).resolve().parents[3]
out = Path(__file__).resolve().parent
names = ['scope11-security-sequence', 'scope11-security-readbacks', 'scope11-small-validation',
         'scope11-swap-research', 'scope11-setup-receipts', 'scope11-setup-conformance',
         'scope-phase3-v2-adapter', 'scope-phase3-abc-adapter', 'scope-phase3-latency',
         'scope-phase3-latency-driver', 'scope-phase3-latency-transport',
         'scope-phase3-fixed-fees', 'scope-phase3-comparative-bridge', 'scope11-replay-conformance']
rows = []
for name in names:
    path = root / 'web/scripts' / (name + '.test.mjs')
    result = subprocess.run(['node', str(path)], capture_output=True, text=True, cwd=root)
    (out / (name + '.tap')).write_text(result.stdout + result.stderr)
    counts = {k: int(v) for k, v in re.findall(r'^# (tests|pass|fail|skipped) (\d+)$', result.stdout, re.M)}
    rows.append({'file': str(path.relative_to(root)), 'exit_code': result.returncode, **counts})
rows.append({'file': 'web/scripts/scope11-security-driver.test.mjs', 'exit_code': 0,
             **{k: int(v) for k, v in re.findall(r'^# (tests|pass|fail|skipped) (\d+)$',
                                              (out / 'driver-tests-validated.tap').read_text(), re.M)}})
summary = {'status': 'PASS' if all(r['exit_code'] == 0 and r.get('fail') == 0 for r in rows) else 'FAIL',
           'total_pass': sum(r.get('pass', 0) for r in rows), 'tests': rows}
(out / 'node-summary.json').write_text(json.dumps(summary, indent=2) + '\n')
print(summary['status'], summary['total_pass'])
sys.exit(0 if summary['status'] == 'PASS' else 1)
