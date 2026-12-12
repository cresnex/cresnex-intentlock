#!/usr/bin/env python3
"""Read-only inventory and JavaScript syntax audit for pinned source clone."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import subprocess


EXPECTED = "0226a5958680c26715d424cb95cde3512da6122a"


def git(root: Path, *args: str) -> str:
    return subprocess.run(["git", "-C", str(root), *args], check=True,
                          capture_output=True, text=True).stdout.strip()


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("repository", type=Path)
    parser.add_argument("--syntax-check", action="store_true")
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()
    root = args.repository.resolve()
    commit = git(root, "rev-parse", "HEAD")
    tracked = git(root, "ls-files").splitlines()
    tree = subprocess.run(["git", "-C", str(root), "ls-tree", "-r", "--full-tree", "HEAD"],
                          check=True, capture_output=True).stdout
    numbered = sorted(p for p in root.glob("exp2/**/test/*.js") if re.search(r"\d+test$", p.stem))
    errors = []
    if args.syntax_check:
        for path in numbered:
            run = subprocess.run(["node", "--check", str(path)], capture_output=True, text=True)
            if run.returncode:
                errors.append({"path": str(path.relative_to(root)), "stderr": run.stderr.strip()})
    subjects = []
    for directory in sorted(p for p in root.glob("exp2/*/*") if p.is_dir() and (p / "contracts").is_dir()):
        subjects.append({"path": str(directory.relative_to(root)),
                         "test_js": len(list((directory / "test").glob("*.js"))),
                         "training_js": len(list((directory / "train").glob("*.js"))),
                         "truffle_config": (directory / "truffle-config.js").exists()})
    result = {"expected_commit": EXPECTED, "actual_commit": commit, "commit_matches": commit == EXPECTED,
              "tracked_file_count": len(tracked), "git_tree_sha256": hashlib.sha256(tree).hexdigest(),
              "subject_directories": subjects, "numbered_test_scripts": len(numbered),
              "syntax_check_requested": args.syntax_check,
              "syntax_passed": len(numbered) - len(errors) if args.syntax_check else None,
              "syntax_failed": len(errors), "syntax_failures": errors}
    encoded = json.dumps(result, indent=2, sort_keys=True) + "\n"
    if args.output:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(encoded)
    print(encoded, end="")
    if not result["commit_matches"] or errors:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
