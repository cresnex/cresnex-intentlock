# Phase 1 demonstration runbook

> Documentation-only corrected edition v1. The original handoff and its seal remain untouched. Use `phase1-corrections-v1.md` for the five-issue resolution table, verification instructions and dependency inventory. The original 537-file manifest is a **selective source/evaluation freeze**, not a fully hermetic compiler/library/runtime/build snapshot. This edition contains no new experimental results. **Formal verification NOT RUN.**


**Mode:** offline Foundry EVM; no network deployment, wallet, RPC or registry access. Preserve the isolated source copy at `$HOME/Documents/Codex/2026-11-09/referenced-chatgpt-conversation-this-is-an/outputs/intentlock-sdk-phase1/development`; execute future rehearsals only in a disposable full copy.

## Before the session

- Confirm the internal RC tarball, 537-file manifest, three handoff documents and accepted dry-run transcript are available locally.
- Have installed Foundry 1.9.0, solc 0.8.26, Python 3, ripgrep and Node >=22 (tested Node 24.22.1). The copied Solidity libraries and the SDK's installed 19-package dependency tree must be present. The demo does not install missing prerequisites.
- Keep the terminal readable. Close unrelated wallet/key windows; this demonstration requires none.
- Open `phase1-final-handoff-corrected-v1.md`, `phase1-viva-questions-corrected-v1.md`, `phase1-final-evidence/dry-run.log` and `sdk/release-evidence/anvil/results.json` in advance.
- Do not run `npm install`, `forge install`, reset/clean, or a broadcast script during the session. If a prerequisite is missing, show the recorded transcript honestly and describe live execution as blocked.

## Preserve evidence before running

Do not run the command in the original development root if its recorded log files must remain untouched. First verify and preserve the snapshot, then run from a disposable full copy as described in `phase1-corrections-v1.md`. The existing command writes logs relative to the copy in which it runs.

## One command

```bash
cd "$rehearsal_dir"  # disposable full copy created by the correction-summary procedure
bash scripts/phase1-demo.sh
```

The second line is the single demonstration command. Set `rehearsal_dir` using the full-copy procedure in `phase1-corrections-v1.md` first; do not point it at the preserved development root. Optional executable overrides: `INTENTLOCK_FORGE_BIN` and `INTENTLOCK_NODE_BIN`. The script resolves its own directory and can also be called using its absolute path from elsewhere.

## Expected checkpoints

1. `PASS frozen artifacts: 537 files; no changes`.
2. Two security tests pass. Each variant prints **ALLOW → BLOCK → ROLLBACK → QUARANTINE**.
3. The separate `ScopeV12PerformanceTest` passes: pure-validator frame 10,775→8,281 gas. Do not describe the whole test gas as validator gas.
4. SDK JSON says typecheck PASS, passed 43, failed 0.
5. The second checksum check passes and the last line begins **DEMO READY**.

| Stage | Assertion to explain | Intent nonce | Strikes / quarantine |
|---|---|---|---|
| ALLOW | Recipient receives 100,000,000 token units | Consumed | No policy strike |
| BLOCK | Wrong-owner signature is rejected | Unused | Unchanged |
| ROLLBACK | Insufficient-output swap restores protected balances, output supply and allowance | Consumed after a completed contained failure | Stored policy evidence; strike increments |
| QUARANTINE | Three policy strikes persist; subsequent valid intent rejected | Violation nonces consumed; next rejected intent unused | Three strikes and quarantined=true |

These stages are asserted inside the unchanged `contracts/test/phase1/Phase1Demo.t.sol` for V2 and candidate. The console markers are navigation aids; passing state assertions are the evidence.

## Supporting archived evidence

The script checks the existing `sdk/release-evidence/anvil/results.json`: 32 passing scenario groups, 36 actual receipts, node stopped. Of these, 20 are deployment/setup receipts and 16 are intent-execution receipts: 14 successful outer transactions and 2 reverted transactions. Some SDK rejection scenarios do not broadcast transactions. It does **not** recreate that chain history. Invalid-signature SDK denials there did not broadcast; separate expiry-race transactions mined and reverted. Do not present all blocked cases as reverted receipts.

The script reads the frozen gas CSV: **274,132→264,272**, saving **9,860 / 3.60%**, for the matched cold Swap account-call workload with eight asset-constraint entries involving three distinct token contracts. Six entries reference the same filler token; input/output matches occupy the final two positions. Other workloads may regress. It does not rerun that full benchmark or alter the CSV. Refunds, transaction fees and creation cost are distinct measurements.

## Troubleshooting and stop conditions

- Hash mismatch: stop. Do not regenerate the freeze to hide a changed source or result. Inspect the named difference and obtain a new reviewed baseline if needed.
- No tests selected, absent stage marker or nonzero script exit: **BLOCKED**; inspect `security-demo.log`. The accepted runner uses explicit contracts root and a tested filter.
- Foundry may announce dependency installation but immediately prints submodule skips. The runner sets process-only Git settings to skip already-copied libraries; no repository config is changed. A real missing library is a blocker, not permission to fetch it.
- Missing solc with `--offline`: use the installed approved compiler or stop; do not download during the demo.
- SDK/Node failure: inspect `sdk-check.log`; do not disable assertions.
- Read-only Foundry signature-cache warnings do not invalidate a passing suite. Compiler/build artifacts may update, but frozen source/evaluation hashes must remain identical.
- Keep the accepted recorded transcript as a fallback. Label it recorded evidence if live execution fails.

## Completion and cleanup

There is no network process to clean up and no funded wallet. Generated logs are written only under `docs/research/phase1-final-evidence`; SDK compilation may rewrite identical generated dist files. Existing benchmark and receipt evidence are not overwritten. The demo rewrites logs covered by the original handoff seal. Verify and preserve the original snapshot BEFORE rerunning; the preserved copy is `phase1-corrected-v1-evidence/original-sealed-snapshot`. Rerunning the existing demo in the development root changes its log hashes even if all 537 frozen artifacts still match. Preserve subsequent run logs separately and never overwrite the original seal or label new logs as its original snapshot. See the correction summary for the separate corrected manifest/seal instructions. Do not commit, push, publish, trigger CI or deploy as part of the session.

**Previously recorded dry-run status (not rerun for this correction):** passed, 2 security tests + 1 validator test + 43 SDK assertions; 537 artifact hashes unchanged. Presentation pacing is estimated, not a timed human rehearsal.
