"""Shared offline-only Phase 3 integrity and canonicalization helpers."""
import hashlib
import json
import math
from pathlib import Path

from analyze_scope_baseline import decode, require

ROOT = Path(__file__).resolve().parents[2]
CONFIG = ROOT / "docs/research/scope-phase3/offline-config.json"
SYNTHETIC = "SYNTHETIC_TEST_NOT_MEASURED"
GENERATED = "GENERATED_UNEXECUTED_INPUTS"


def canonical(value):
    def normalize(x):
        if isinstance(x, float):
            require(math.isfinite(x), "nonfinite canonical value")
            return int(x) if x.is_integer() else x
        if isinstance(x, list) or isinstance(x, tuple):
            return [normalize(y) for y in x]
        if isinstance(x, dict):
            require(all(isinstance(k, str) for k in x), "canonical object keys must be strings")
            return {k: normalize(v) for k, v in x.items()}
        return x
    return json.dumps(normalize(value), sort_keys=True, separators=(",", ":"), ensure_ascii=True, allow_nan=False)


def digest(value):
    return hashlib.sha256(canonical(value).encode()).hexdigest()


def file_hash(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def load(path):
    return decode(Path(path).read_text())


def integer(value):
    require(not isinstance(value, bool) and isinstance(value, (str, int)), "integer quantity required")
    if isinstance(value, str):
        require(value.isascii() and value.isdigit() and str(int(value)) == value, "noncanonical integer")
    result = int(value)
    require(result >= 0, "negative quantity")
    return result


def new_directory(path):
    target = Path(path).resolve()
    require(not target.exists(), "refusing existing output")
    require(not target.is_relative_to((ROOT / "paper-artifacts").resolve()), "frozen artifact output forbidden")
    require(target.parent.is_dir(), "output parent must exist")
    target.mkdir(exist_ok=False)
    return target


def write_json(path, value):
    with Path(path).open("x") as output:
        json.dump(value, output, indent=2, sort_keys=True, allow_nan=False)
        output.write("\n")


def hash_stream(seed, tag, cell, block=0, case=0, index=0):
    # Appendix A intentionally uses ordered, compact JSON arrays, not object keys.
    value = [seed, tag, cell, str(block), str(case), str(index)]
    return hashlib.sha256(json.dumps(value, separators=(",", ":")).encode()).digest()


def jaccard(left, right):
    a = {canonical(x) for x in left}
    b = {canonical(x) for x in right}
    return len(a & b) / len(a | b) if a | b else None


def group_overlap(groups):
    # Positions remain distinct even when their atom sets are identical.
    pairs = [{"left": i, "right": j, "value": jaccard(groups[i], groups[j])}
             for i in range(len(groups)) for j in range(i + 1, len(groups))]
    values = [p["value"] for p in pairs if p["value"] is not None]
    return {"unit": "within_policy_asset_constraint_groups", "pairs": pairs,
            "mean": sum(values) / len(values) if values else None}


def manifest_check(manifest):
    require(manifest["origin"] == GENERATED, "workload manifest is not generated/unexecuted")
    unsigned = {k: v for k, v in manifest.items() if k != "manifest_hash"}
    require(manifest["manifest_hash"] == digest(unsigned), "manifest integrity mismatch")
    cases = manifest["cases"] + manifest.get("warmups", [])
    fixture = manifest["fixture"]
    require(fixture["fixture_hash"] == digest({k: v for k, v in fixture.items() if k != "fixture_hash"}), "fixture integrity mismatch")
    require(len({c["id"] for c in cases}) == len(cases), "duplicate case ID")
    require(len({c["nonce"] for c in cases}) == len(cases), "duplicate nonce")
    for case in cases:
        require(case["semantics_hash"] == digest({k: v for k, v in case.items() if k != "semantics_hash"}), "case integrity mismatch")
        require(0 < integer(case["nonce"]) < 2**256, "invalid signed nonce")
    return manifest
