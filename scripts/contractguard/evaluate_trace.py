#!/usr/bin/env python3
"""Evaluate one raw EVM trace against an immutable training profile."""
import argparse
import hashlib
import json
from pathlib import Path
from paper_reimplementation import observe_trace


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--profile", required=True)
    parser.add_argument("--trace", required=True)
    parser.add_argument("--output", required=True)
    args = parser.parse_args()
    profile_raw = Path(args.profile).read_bytes()
    profile = json.loads(profile_raw)
    if profile.get("schema") != "contractguard-paper-guided-trace-profile-v1" or not profile.get("frozen"):
        raise SystemExit("invalid or unfrozen training profile")
    trace_raw = Path(args.trace).read_bytes()
    trace = json.loads(trace_raw)
    result = observe_trace(trace, set(profile["safe_path_ids"]))
    result.update({"profile_sha256": hashlib.sha256(profile_raw).hexdigest(),
                   "trace_sha256": hashlib.sha256(trace_raw).hexdigest(),
                   "trace_steps": len(trace.get("structLogs", []))})
    output = Path(args.output)
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(json.dumps(result, indent=2, sort_keys=True) + "\n")
    print(json.dumps({"observed": result["observed"], "anomaly": result["anomaly"],
                      "enforced": result["enforced"], "trace_sha256": result["trace_sha256"]}, sort_keys=True))


if __name__ == "__main__":
    main()
