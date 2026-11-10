# Phase 1 final documentation corrections — v1

**Documentation-only update. Phase 1 demonstration remains ready on the previously validated evidence. Formal verification NOT RUN.**

## Corrected documents

Use `phase1-final-handoff-corrected-v1.md`, `phase1-demo-runbook-corrected-v1.md` and `phase1-viva-questions-corrected-v1.md` for submission. The original three documents and their original seal remain unchanged. `phase1-reproducibility-dependencies-v1.md` records dependencies separately.

## Five-issue resolution table

| Issue | Correction | Verification | Status |
|---|---|---|---|
| Gas workload | Matched cold Swap workload with eight asset-constraint entries involving three distinct token contracts. Six entries reference the same filler token. Input/output matches are last. Other workloads can regress. | `AlgorithmEvaluation.t.sol::_packet`; frozen `gas-comparison.csv` rows for `swap-8-late` | RESOLVED |
| Viva coverage | Offline demo covers authentication rejection, policy rollback and quarantine. Separate tests/archived Anvil runs cover ordinary target failure and other categories. Outer out-of-gas was not experimentally demonstrated by this demo. | Unchanged `Phase1Demo.t.sol`; archived Anvil cases; account outer/inner frame source | RESOLVED |
| Anvil totals | 32 passing groups; 36 actual receipts = 20 deployment/setup + 16 intent-execution; intent receipts = 14 successful outer transactions + 2 reverted transactions. Some SDK rejections never broadcast. | Counted receipt labels/statuses and result entries directly in existing Anvil JSON | RESOLVED |
| Handoff seal | Original documents, evidence and seal preserved, with a separate original sealed snapshot. Corrected package has distinct manifest/seal names. Existing demo rewrites logs; future runs must use a disposable copy to leave original evidence untouched. | Original 537-file manifest and 18-file seal verify; preserved copy contains all 556 distinct referenced files including original seal | RESOLVED |
| Reproducibility | Original manifest is a selective source/evaluation freeze, not a fully hermetic snapshot. Compiler, libraries, runtime and build dependencies documented separately. | Foundry/remapping settings, library package versions, artifact compiler metadata, SDK package/lock/config | RESOLVED |

## Numerical results retained

- V2 **274,132 gas**, SCOPE v1.2 **264,272 gas**, difference **9,860 gas / 3.60%** for the specified account-call workload only.
- Existing +95 gas non-Swap regressions and +14,461 candidate-versus-v1.1 CREATE-region cost remain disclosed.
- Existing 691 Solidity, 43 SDK, 61 frontend checks, 32 Anvil groups and 36 receipt totals are unchanged.
- No new performance values or experimental results were generated. No dummy performance values were substituted; deterministic mock tokens and public dummy test keys remain legitimate test fixtures.
- Akhtar et al. (2024), DOI 10.1109/TDSC.2024.3356811, remains the selected **conceptual policy-enforcement base**. Its automata/composite-policy/weighted-set-cover method was not reproduced and is not a matched gas baseline. SIVA/OBER/EBAQ are descriptive component labels; no new novelty or formal-proof claim is added.

## Updated handoff verification instructions

Run the read-only verifier below from the isolated development root. It checks the preserved original snapshot against BOTH original manifests, and the separately named corrected manifest/seal. It does not run the demo or rewrite evidence.

```bash
python3 - <<'VERIFY'
from pathlib import Path
import hashlib, json
root = Path.cwd()
e = root / 'docs/research/phase1-corrected-v1-evidence'
snapshot = e / 'original-sealed-snapshot'
def verify(base, manifest):
    entries = json.loads(manifest.read_text())
    bad = [name for name, digest in entries.items()
           if not (base / name).is_file()
           or hashlib.sha256((base / name).read_bytes()).hexdigest() != digest]
    if bad:
        raise SystemExit('STOP: checksum mismatch: ' + ', '.join(bad[:10]))
    print('PASS', manifest.name, len(entries), 'files')
for name in ['frozen-artifacts.sha256.json', 'handoff-checksums.sha256.json']:
    verify(snapshot, snapshot / 'docs/research/phase1-final-evidence' / name)
verify(root, e / 'corrected-v1-inputs.sha256.json')
verify(root, e / 'corrected-v1-handoff-seal.sha256.json')
VERIFY
```

The original snapshot contains the original 537 frozen inputs, all original sealed documents/logs/scripts, the original manifest and seal, at their original relative paths. It is selective evidence preservation, not a standalone installed development environment.

**Before any future demo execution**, keep that snapshot unchanged. To preserve the current development-root logs as well, use a disposable full working copy. Example future procedure (not executed during this correction):

```bash
# From the isolated development root; requires enough disk space.
rehearsal_dir="$(mktemp -d /tmp/intentlock-phase1-rehearsal.XXXXXXXX)"
cp -a --reflink=auto "$PWD/." "$rehearsal_dir/"
(cd "$rehearsal_dir" && bash scripts/phase1-demo.sh)
```

This full copy includes installed dependencies; the selective sealed snapshot does not. The existing demo writes log files relative to the rehearsal copy and compiles its SDK dist there. It does not update the original handoff seal. New timing-dependent logs need a separately reviewed seal if distributed as a new recorded execution. Do not silently regenerate or overwrite either original seal or corrected-v1 seal to conceal a mismatch.

## Final Phase 1 submission checklist

- [x] Corrected handoff/runbook/viva use accurate constraint-entry terminology and retain measured values.
- [x] Other-workload regressions and separate measurement boundaries remain explicit.
- [x] Offline demo coverage is separated from archived Anvil and separate-test coverage.
- [x] No assertion that outer out-of-gas was experimentally demonstrated.
- [x] Receipt breakdown is counted from existing records, not fabricated.
- [x] Original handoff, original seal and frozen numerical evidence are unchanged and copied for preservation.
- [x] Corrected manifest and seal have new names; verification does not execute builds/tests.
- [x] Selective freeze limitations and separate dependency inventory are explicit.
- [x] Akhtar is conceptual background, not reproduced code, theorem transfer or matched gas baseline.
- [x] No dummy performance values introduced; mock fixtures clearly remain fixtures.
- [x] **Formal verification NOT RUN**; SCOPE v1.2 experimental; no production-readiness claim.
- [x] No Solidity/SDK/frontend/test/benchmark changes, commits, pushes, deployments or publishing.
- [ ] Human pacing rehearsal remains future work; previous technical dry-run results are historical evidence.

## Concise change summary

Added three corrected academic editions, this five-issue resolution/checklist document, a dependency inventory, and separately named corrected verification artifacts. Existing implementation and all numerical evidence were preserved. Validation consisted solely of source/evidence inspection, receipt arithmetic and SHA-256 checks; no tests, builds, demo, dependency audit or benchmark was rerun.
