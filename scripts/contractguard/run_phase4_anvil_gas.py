#!/usr/bin/env python3
"""Start an ephemeral mock-only Anvil chain and collect Phase 4 E/F receipt gas."""
from __future__ import annotations

import argparse
import os
import socket
import subprocess
import time
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--port", type=int, default=18545)
    parser.add_argument("--out", type=Path, default=ROOT / "reports/contractguard-phase4/anvil-gas.json")
    args = parser.parse_args()
    port = args.port
    url = f"http://127.0.0.1:{port}"
    try:
        with socket.create_connection(("127.0.0.1", port), timeout=0.2):
            raise SystemExit(f"port {port} is already in use; refusing to use an existing chain")
    except OSError:
        pass
    env = dict(os.environ, PHASE4_ANVIL_URL=url)
    proc = subprocess.Popen(
        ["anvil", "--host", "127.0.0.1", "--port", str(port), "--chain-id", "31337", "--silent"],
        cwd=ROOT,
        env=env,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.PIPE,
        text=True,
    )
    try:
        deadline = time.monotonic() + 15
        while time.monotonic() < deadline:
            if proc.poll() is not None:
                raise RuntimeError(f"Anvil exited early: {proc.stderr.read() if proc.stderr else ''}")
            try:
                req = urllib.request.Request(
                    url,
                    data=b'{"jsonrpc":"2.0","id":1,"method":"eth_chainId","params":[]}',
                    headers={"Content-Type": "application/json"},
                )
                with urllib.request.urlopen(req, timeout=1) as response:
                    if b"0x7a69" in response.read():
                        break
            except Exception:
                time.sleep(0.1)
        else:
            raise RuntimeError("timed out waiting for ephemeral local Anvil")
        out = args.out if args.out.is_absolute() else ROOT / args.out
        subprocess.run(
            ["node", "sdk/tools/phase4_anvil_gas.mjs", str(out)], cwd=ROOT, env=env, check=True
        )
    finally:
        proc.terminate()
        try:
            proc.wait(timeout=5)
        except subprocess.TimeoutExpired:
            proc.kill()
            proc.wait(timeout=5)


if __name__ == "__main__":
    main()
