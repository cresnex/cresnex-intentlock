#!/usr/bin/env python3
"""Freeze a safe-path profile from raw debug_traceTransaction JSON files."""
import argparse
import hashlib
import json
from pathlib import Path
from paper_reimplementation import trace_path_segments


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--training", nargs="+", required=True, help="raw geth/Anvil trace JSON files")
    parser.add_argument("--output", required=True)
    args = parser.parse_args()
    output = Path(args.output)
    if output.exists():
        raise SystemExit(f"refusing to overwrite frozen profile: {output}")
    paths: set[str] = set()
    inputs = []
    for raw_path in args.training:
        path = Path(raw_path)
        raw = path.read_bytes()
        trace = json.loads(raw)
        observed = trace_path_segments(trace)
        paths.update(segment["path_id"] for segment in observed)
        inputs.append({"path": str(path), "sha256": hashlib.sha256(raw).hexdigest(),
                       "trace_steps": len(trace.get("structLogs", [])),
                       "observed_segments": len(observed)})
    profile = {"schema": "contractguard-paper-guided-trace-profile-v1",
               "detector": "offline dynamic PC-segment signatures with observed message-call context",
               "training_inputs": inputs, "safe_path_ids": sorted(paths),
               "profile_sha256": hashlib.sha256("\n".join(sorted(paths)).encode()).hexdigest(),
               "frozen": True,
               "limitations": ["not bytecode instrumentation", "offline only; cannot revert on chain",
                               "internal Solidity call contexts are not named", "no virtual branches"]}
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(json.dumps(profile, indent=2, sort_keys=True) + "\n")
    print(json.dumps({"frozen": True, "profile": str(output), "safe_path_count": len(paths),
                      "profile_sha256": profile["profile_sha256"]}, sort_keys=True))


if __name__ == "__main__":
    main()
