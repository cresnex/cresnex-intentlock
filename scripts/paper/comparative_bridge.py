#!/usr/bin/env python3
"""Approval-scoped bridge. Offline preparation is default; no implicit RPC endpoint."""
import argparse
import json
import subprocess
import sys
import platform
from scope3_common import ROOT, CONFIG, load, new_directory, write_json, digest
from scope3_cli import environment_manifest
from scope3_comparative import validate_comparative, eligibility_matrix

PROGRAM = r'''
import { readFileSync, appendFileSync } from 'node:fs';
import { buildRequest, buildPilotRequest, approvalTemplate, runBridge } from './web/scripts/scope-phase3-comparative-bridge.mjs';
import { createFixtureFactory } from './web/scripts/scope-phase3-comparative-fixtures.mjs';
const x = JSON.parse(readFileSync(0, 'utf8'));
if (['freeze-offline','freeze-pilot'].includes(x.action)) {
 const request = x.action==='freeze-pilot' ? await buildPilotRequest(x.environment) : await buildRequest(x.environment);
 console.log(JSON.stringify({request, conformance_template: approvalTemplate(request, 'selected-input-conformance'), pilot_template: approvalTemplate(request, 'paired-pilot')}));
} else {
 let factory;
 if (x.action === 'validate-offline') factory = createFixtureFactory();
 else {
   const { createApprovedRuntime } = await import('./web/scripts/scope-phase3-comparative-runtime.mjs');
   factory = createApprovedRuntime({request:x.request, grant:x.grant, mode:x.mode, logDirectory:x.output, conformance:x.conformance});
 }
 const result = await runBridge({request:x.request, environment:x.environment, mode:x.mode, grant:x.grant,
   conformance:x.conformance, factory, journal: row => appendFileSync(x.output+'/raw-journal.jsonl', JSON.stringify(row, (_,v)=>typeof v==='bigint'?String(v):v)+'\n')});
 console.log(JSON.stringify(result));
}
'''


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('action', choices=['freeze-offline', 'freeze-pilot', 'validate-offline', 'execute-selected-conformance', 'execute-pilot'])
    parser.add_argument('--request')
    parser.add_argument('--approval')
    parser.add_argument('--conformance')
    parser.add_argument('--output', required=True)
    args = parser.parse_args()
    if args.action not in ['freeze-offline', 'freeze-pilot'] and not args.request:
        parser.error('--request required')
    if args.action.startswith('execute-') and not args.approval:
        parser.error('separate human approval receipt required')
    if args.action == 'execute-pilot' and not args.conformance:
        parser.error('exact selected-input conformance required')
    environment = environment_manifest(load(CONFIG))
    environment.pop('environment_hash', None)
    environment['python_version'] = sys.version
    environment['machine'] = platform.machine()
    from pathlib import Path
    environment['cpu_models'] = sorted(set(line.split(':', 1)[1].strip() for line in Path('/proc/cpuinfo').read_text().splitlines() if line.startswith('model name')))
    environment['environment_hash'] = digest(environment)
    output = new_directory(args.output)
    write_json(output / 'environment.json', environment)
    payload = {'action': args.action, 'environment': environment, 'output': str(output),
               'mode': {'validate-offline': 'offline', 'execute-selected-conformance': 'selected-input-conformance', 'execute-pilot': 'paired-pilot'}.get(args.action),
               'request': load(args.request) if args.request else None, 'grant': load(args.approval) if args.approval else None,
               'conformance': load(args.conformance) if args.conformance else None}
    run = subprocess.run(['node', '--input-type=module', '-e', PROGRAM], input=json.dumps(payload), cwd=ROOT, text=True, capture_output=True)
    if run.returncode:
        write_json(output / 'error.json', {'status': 'REJECTED_OR_FAILED', 'stderr': run.stderr, 'exit_code': run.returncode})
        raise SystemExit(run.stderr)
    result = json.loads(run.stdout)
    if args.action in ['freeze-offline', 'freeze-pilot']:
        result['eligibility_matrix'] = eligibility_matrix(result['request'])
        result['d_readiness'] = {'status': 'OFFLINE_BINDINGS_VERIFIED_LIVE_NOT_RUN', 'inputs': result['request']['exact_d_inputs'], 'separate_conformance_approval_required': True}
        for name, value in result.items():
            write_json(output / (name + '.json'), value)
    else:
        write_json(output / 'result.json', result)
        if result['status'] != 'PASS':
            raise SystemExit('Excluded/failed trials retained in result and raw journal; no retry.')
        report = validate_comparative(payload['request'], result)
        write_json(output / 'validation.json', report)
    print(str(output))


if __name__ == '__main__':
    main()
