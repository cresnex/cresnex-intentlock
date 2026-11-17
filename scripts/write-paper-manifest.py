#!/usr/bin/env python3
"""Generate deterministic path and SHA-256 manifests for the curated paper tree."""

from __future__ import annotations

import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PATHS_NAME = "PAPER_BRANCH_FILES.txt"
HASHES_NAME = "PAPER_BRANCH_SHA256SUMS.json"
SKIP_DIRS = {".git"}
GENERATED_DIRS = {"contracts/out", "contracts/cache"}


def included_files() -> list[Path]:
    result = []
    for path in ROOT.rglob("*"):
        if not path.is_file():
            continue
        relative = path.relative_to(ROOT)
        if relative.as_posix() in {PATHS_NAME, HASHES_NAME}:
            continue
        if any(part in SKIP_DIRS for part in relative.parts):
            continue
        if any(
            relative.as_posix() == directory
            or relative.as_posix().startswith(directory + "/")
            for directory in GENERATED_DIRS
        ):
            continue
        result.append(path)
    return sorted(result, key=lambda item: item.relative_to(ROOT).as_posix())


files = included_files()
relative_paths = [path.relative_to(ROOT).as_posix() for path in files]
path_bytes = ("\n".join(relative_paths) + "\n").encode()
(ROOT / PATHS_NAME).write_bytes(path_bytes)

manifest = {
    "algorithm": "SHA-256",
    "file_count": len(files),
    "path_list": PATHS_NAME,
    "path_list_sha256": hashlib.sha256(path_bytes).hexdigest(),
    "manifest_excluded_from_its_own_hashes": HASHES_NAME,
    "excluded_generated_directories": ["contracts/out/", "contracts/cache/"],
    "files": {
        relative: hashlib.sha256(path.read_bytes()).hexdigest()
        for relative, path in zip(relative_paths, files, strict=True)
    },
}
(ROOT / HASHES_NAME).write_text(
    json.dumps(manifest, indent=2, sort_keys=True) + "\n", encoding="utf-8"
)
print(f"Wrote {PATHS_NAME} and {HASHES_NAME}: {len(files)} files")
