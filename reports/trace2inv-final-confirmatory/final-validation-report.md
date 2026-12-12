# Final confirmatory validation: Trace2Inv historical applicability and IntentLock

Date frozen: 2026-12-12 (Asia/Kolkata)  
Status: bounded evaluation stopped at preregistered eligibility/matching gates; **no new confirmatory EVM cases were executed**.

## Verdict

**Historical exploit evaluation: NOT FEASIBLE / 0 of 27 incidents eligible.** The official benchmark contains 42 subject JSON files representing 27 unique exploit transactions. Each JSON provides a benchmark name/category, victim interface and implementation addresses, an exploit transaction hash, and lists of training/testing transaction hashes. It does not include the exploit calldata, traces, state snapshots, or replay recipes. Thus exact replay also requires incident-specific archive-chain state and historical RPC access.

The more fundamental issue is threat-model mismatch. The documented incidents exploit third-party protocol vulnerabilities (for example, oracle manipulation, reentrancy, access-control/authorization flaws, compromised keys, root/hash validation, logic errors, and arithmetic errors). IntentLock's OBER protects the outcomes of an owner-authorized execution by a user-controlled account. The benchmark does not establish that an incident's attacker acted through such an account with an owner-signed instruction violating an OBER constraint. Transforming an incident into a token-spend-limit or signed-policy scenario would change the exploit and cannot be counted as historical replay. All 27 incidents are enumerated with the specific published root-cause category and this exclusion reason in `historical-incident-screen.csv`.

**Comparative confirmation: NOT RUN.** The extant adapted TOU harness authorizes an agent and checks the per-transfer learned maximum. The actual IntentLock arm uses owner-signed intents and its own replay/precheck path. The two existing arms therefore do not satisfy the frozen matching condition that authorization, nonce/replay checks and prechecks remain identical. The prior 60-case adapted TOU–OBER measurements remain preserved as prior adapted evidence; they are not relabeled as this confirmatory evaluation. Executing a new comparison with the current mismatched arms would violate the preregistered matching gate. No new results, favorable or otherwise, are claimed here.

Accordingly, historical exploit blocking rate is **undefined (0 eligible incidents; no denominator)**. No new policy-violation prevention rate or false-positive rate is reported. Earlier synthetic results are not independent evidence for historical exploit efficacy, workload external validity, or preregistration.

## Preregistration and integrity

`osf-ready-preregistration.json` records hypotheses, threat models, arms, matching conditions, ground truth, metrics, seeds, exclusions, and the stop decision. It was written before any new confirmatory case execution and has not been published to OSF. SHA-256: `4d7649ab624da87c782759dccf4997c297c432c561a888b38f366d715a062423`.

The official benchmark was cloned read-only and checked out at commit `90a8f97ac93061516ca77c3c77466b7b630ec83d`. The inventory check found exactly 42 subject JSON files and 27 distinct exploit transaction hashes. `official-benchmark-manifest.json` includes the SHA-256 for each JSON. `source-manifest.json` binds the preregistration, incident screen, benchmark manifest, prior TOU/OBER test/collector sources, and prior raw execution files by hashes. No contract, test, prior result or manuscript was changed for this evaluation.

## What is needed for a future valid comparison

A future study needs (a) a common signed authorization, nonce and precheck envelope around both enforcement methods, with only the outcome detector toggled; (b) owner-controlled-account cases where the attack semantics are independently specified; (c) a frozen diverse workload and measured state-based ground truth; and (d) for any historical claim, evidence that a benchmark exploit is actually within this account-level threat model plus replayable historical state and transaction data. If no published incident meets that rule, report no historical EBR and make only bounded claims about the independently defined synthetic policy workload.

## Reproduction / audit commands

From the repository root:

```bash
python3 - <<'PY'
import csv, json, hashlib
p='reports/trace2inv-final-confirmatory/'
rows=list(csv.DictReader(open(p+'historical-incident-screen.csv')))
manifest=json.load(open(p+'official-benchmark-manifest.json'))
protocol=json.load(open(p+'osf-ready-preregistration.json'))
assert len(rows)==27 and len({r['exploit_tx'] for r in rows})==27
assert len(manifest['subjects'])==42 and manifest['unique_exploit_incidents']==27
assert not any(r['eligible_for_direct_intentlock_exploit_replay']=='True' for r in rows)
print('subjects=',len(manifest['subjects']),'incidents=',len(rows),'eligible=0')
print('protocol_sha256=',hashlib.sha256(open(p+'osf-ready-preregistration.json','rb').read()).hexdigest())
PY
```

This command validates the frozen screening artifacts; it does not execute contracts or manufacture experiment observations.
