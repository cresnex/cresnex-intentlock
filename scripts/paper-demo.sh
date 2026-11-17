#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FORGE_BIN="${FORGE_BIN:-$(command -v forge || true)}"
if [[ -z "$FORGE_BIN" ]]; then
  FORGE_BIN="/home/roo/.foundry/bin/forge"
fi
if [[ ! -x "$FORGE_BIN" ]]; then
  echo "ERROR: Foundry forge executable not found. Set FORGE_BIN explicitly." >&2
  exit 127
fi

echo "Paper demo branch: $(git -C "$ROOT" branch --show-current)"
echo "Git commit: $(git -C "$ROOT" rev-parse HEAD)"
"$FORGE_BIN" --version

echo "Checking source-bound paper evidence (no files are rewritten)..."
python3 - "$ROOT" <<'PY'
import hashlib, json, pathlib, sys
root = pathlib.Path(sys.argv[1])
bindings = json.loads((root / "docs/research/final-paper/data/source-bindings.json").read_text())
missing, mismatch = [], []
for name, expected in bindings.items():
    path = root / name
    if not path.is_file():
        missing.append(name)
    elif hashlib.sha256(path.read_bytes()).hexdigest() != expected:
        mismatch.append(name)
print(f"source bindings: {len(bindings)-len(missing)-len(mismatch)}/{len(bindings)} PASS")
if missing or mismatch:
    print("missing:", *missing, sep="\n  ")
    print("mismatched:", *mismatch, sep="\n  ")
    raise SystemExit(1)
index = json.loads((root / "docs/research/final-paper/data/live-evidence-index.json").read_text())
ok = 0
missing_live, mismatch_live = [], []
for name, expected in index.items():
    path = root / name
    if not path.is_file():
        missing_live.append(name)
    elif hashlib.sha256(path.read_bytes()).hexdigest() != expected:
        mismatch_live.append(name)
    else:
        ok += 1
print(f"live-evidence index: {ok}/{len(index)} exact; incomplete historical record")
if missing_live:
    print("missing live items:", *missing_live, sep="\n  ")
if mismatch_live:
    print("hash-mismatched live items:", *mismatch_live, sep="\n  ")
PY

cd "$ROOT/contracts"
"$FORGE_BIN" test --offline --match-path 'test/research/F01ScopeV11.t.sol' -vv
"$FORGE_BIN" test --offline --match-path 'test/research/ScopeV11.t.sol' --match-test 'testScope(GasSwap8Late|InvalidAuthentication|OverspendRollbackEvidence|WrongRecipientRollbackEvidence|Replay|QuarantineRetainsEvidenceAndDenies|TargetFailure|PostconditionCannotReuseShapeDecision)' -vv
"$FORGE_BIN" test --offline --match-path 'test/research/Scope11EvaluationReadiness.t.sol' -vv
"$FORGE_BIN" test --offline --match-path 'test/research/ScopeFailureRegression.t.sol' -vv
"$FORGE_BIN" test --offline --match-path 'test/research/ScopeInstrumentationValidation.t.sol' -vv
"$FORGE_BIN" test --offline --match-path 'test/research/ScopeSecurityDriverConformance.t.sol' -vv

cat <<'EOF'
DEMO COMPLETE: selected in-process Foundry cases passed.
F-01 is deliberately reproduced and documented; this is not security validation.
The gas logs from ScopeV11.t.sol measure a Foundry account-call frame, not receipt gas.
Historical manuscript receipt-gas figures remain separately source-bound archived evidence;
this command does not claim to recreate those Anvil receipts.
EOF
