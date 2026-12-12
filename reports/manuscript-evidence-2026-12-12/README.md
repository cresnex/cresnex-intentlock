# Cresnex IntentLock: manuscript evidence package

This package is a synthesis of preserved research artifacts, not a new experiment. Its [manuscript](manuscript.md) contains the architecture, mechanism pseudocode, methods, results, threat model, limitations, reproduction instructions, and a claim-to-evidence matrix. The vector figures in `figures/` are derived from the cited result JSON files by `make_figures.py`; they show exact counts and keep different studies separate. `evidence-manifest.json` records source and package hashes.

**Scope:** research-only V2 account and mock fixtures. No historical exploit blocking rate or production security claim is established. The final matched TOU comparison uses an adapted token hook, not the Trace2Inv software stack. The historical Trace2Inv screen stopped at its matching gate with 0/27 eligible incidents and no new EVM replay.

To verify this package without altering frozen artifacts:

```sh
python3 reports/manuscript-evidence-2026-12-12/verify_package.py
```

To regenerate only this package's figures:

```sh
python3 reports/manuscript-evidence-2026-12-12/make_figures.py
```

Do not combine denominators across studies. See the manuscript's study register before citing a result.
