# Offline reproduction and evidence boundaries

Repository: `Nullxnex/cresnex-intentlock`, local branch `research/scope`. No commit/push is implied. Baseline HEAD `60fcd0a715fe4dd05bcf0771d69b5e99c775857f`; uncommitted research files require their recorded source hashes.

## Preserved identities

- SCOPE V1.1 candidate: `9cf8cdbfe0389bcd26dd596f4acd1393c444a81f0eb30a93afe3503a8b5b1bc8`.
- Exploratory six-action execution freeze: `c8756d258702482b65d30d94ebe8345308e663352d6c6cafe4faf0e21a719590`.
- Small validation execution freeze: `fc19631a3ef342d46c9634c2c08f54f338d551d0df57e846b0b65164a8fc5658`.
- Replay diagnostic: `4e79d109186294e027ee992bfb99d1baf9ad89822fc5379d0281a7f2bc2285cd`.
- Incomplete authentication/containment diagnostic: `2702f54bb455702d3784b5771d263e6b6d6d9224531689530ea620aa84944ad7`.
- Earlier A/D pilot freeze `6dd5ce1655e1a608da41dbfc6399a3a7266ea30cbe724666ef8eb5f596f450c6` and all historical evidence remain untouched; not pooled as SCOPE observations.

The full source/results paths and hashes are in `data/source-bindings.json`, the all-six accepted research index in the original journal package, and the new failed-run index in `data/live-evidence-index.json`. Receipts and signed inputs remain in their original raw journals/results; the paper stores derived tables, not rewritten evidence.

Pinned submodules: forge-std `77041d2ce690e692d6e03cc812b57d1ddaa4d505`; OpenZeppelin `e4f70216d759d8e6a64144a9e1f7bbeed78e7079`. Compiler 0.8.26, optimizer200, viaIR, Cancun. Local toolchain Foundry1.7.1, Node22.22.2, npm10.9.7. The complete runtime identities and signed fields are in each study's immutable freeze/raw records.

## Data and manuscript (offline only)

Run from `$HOME/Desktop/intentlock/source-audit`:

```bash
python3 docs/research/final-paper/scripts/build_data.py
python3 docs/research/final-paper/scripts/build_references.py
python3 docs/research/final-paper/scripts/build_tables.py
python3 docs/research/final-paper/scripts/test_evidence.py
```

`MANUSCRIPT.template.md` is the editable source. `MANUSCRIPT.md` contains generated source-bound tables and bibliography. Editing only the latter will be overwritten by rebuilding; edit the template or curated reference script for durable changes. Bibliographic URL validation is dated30October2026, not an assertion that living standards will never change.

For figures/PDF use the bundled runtime, without installing packages:

```bash
export PYTHONPATH=$HOME/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/lib/python3.12/site-packages
$HOME/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 docs/research/final-paper/scripts/figures.py
$HOME/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3 docs/research/final-paper/scripts/build_pdf.py
```

Figures use ReportLab's standard chart/graphics library. Editable SVG is primary; the manuscript PNGs are rasterized with bundled Sharp. No matplotlib or TeX installation is required or performed. The PDF is compiled by ReportLab, not a claimed successful LaTeX build. Convert the SVGs to PNG with the same paths in the figure script using Sharp at180dpi when changing figures. PDF-skill users should also follow their authoring marker instruction.

## Offline project checks

`bash docs/research/final-paper/scripts/validate-project.sh` runs formatting/build, the full Foundry suite with one thread, fifteen existing Node fixture/regression suites, Python tests, frontend lint/typecheck and a one-worker build. It **does not launch Anvil or invoke collector CLIs**. Use the reviewed temporary user scope:

```bash
systemd-run --user --wait --pipe --collect \
  -p MemoryMax=4G -p MemorySwapMax=0 -p TasksMax=64 \
  bash $HOME/Desktop/intentlock/source-audit/docs/research/final-paper/scripts/validate-project.sh
```

The completed run reuses the unchanged project compiler cache at its original paths and writes new logs here. A clean116-file rebuild exceeded the4GiB limit and remains a failed attempt; copying the cache to different output paths invalidated it and was stopped. Neither is counted as a passing clean build. The successful cache validation/tests must be reported separately from that limitation. Do not run older package-generation scripts that overwrite accepted logs. Initial interrupted/permission-timeout attempts remain documented separately; only completed checks count as passing.

No command here authorizes replaying accepted transactions. The consumed diagnostic approval is not renewable by rerunning a file. A trace-observation correction and new live conformance require separate review/freeze/approval. The remaining84 pairs, full corpus and V1.2 remain outside scope.

## Package integrity

`python3 docs/research/final-paper/scripts/qa.py` checks bound source/evidence hashes, branch refs, PDF content/layout checks and the manuscript citation/number audit. `PACKAGE-SEAL.json` identifies delivered files after final QA. New render/cache files are excluded from the seal's delivered-file list; raw accepted evidence is covered through hash bindings and preservation checks.
