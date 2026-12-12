#!/usr/bin/env python3
"""Read-only SHA-256 verification of evidence and derived manuscript artifacts."""
import hashlib
import json
from pathlib import Path

root = Path(__file__).resolve().parents[2]
manifest = json.loads((Path(__file__).resolve().parent / "evidence-manifest.json").read_text())
for category in ("preserved_evidence", "research_sources", "package_files"):
    entries = manifest[category]
    for relative, expected in entries.items():
        actual = hashlib.sha256((root / relative).read_bytes()).hexdigest()
        if actual != expected:
            raise SystemExit(f"MISMATCH {relative}: expected {expected}, got {actual}")
    print(f"{category}: {len(entries)} hashes match")
print("Package integrity: PASS; hash matching does not independently date protocol freeze.")
