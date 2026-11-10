# Readiness and proposed future command — NOT EXECUTION APPROVAL

The driver is offline-validated for the exact replay-only procedure. It is ready to request a separate, four-diagnostic owned-Anvil conformance authorization once this diff/freeze is accepted. It is not live-validated, and no current approved grant exists. The template remains false. No auth, containment, security research batch, repeated experiment or SCOPE change is included.

Before any future launch, verify the full freeze ID, all bound sources and executable/dependency identities on research/scope, the original candidate verifier and the accepted sequence-adapter package verifier. Review the native-funding correction described in STATE-READBACK-REVIEW.md. Keep all historical evidence intact. Run in the same resource-limited user scope and use a fresh dedicated diagnostic path.

Only after explicit human approval, a separately recorded approval document may authorize this freeze, exact MODE and action list with max_selected=4/max_setup=14, no retries and research=false. Do not change APPROVAL-TEMPLATE.json in place; preserve this package. Old research approvals cannot authorize this driver.

Proposed command shape from the repository root, after approval (not executed):

```sh
node web/scripts/scope11-replay-conformance.mjs execute \
  docs/research/scope11-replay-driver-20261029/experiment-freeze-001/MANIFEST.json \
  /absolute/path/to/separately-approved-replay-grant.json \
  docs/research/scope11-replay-conformance-runs/run-001
```

The command performs only V1.1 then V2, each seven setup packets followed by legitimate execution and replay. Existing output path causes rejection. Guard failure stops subsequent selected actions, retains original hashes/partial evidence and cleans up; there is no retry. Passing requires both sequences' exact economic/state outcomes, actual trace/receipt classification, unchanged evidence/strike/quarantine state and verified fixture/genesis reset/shutdown.

The frozen configuration contains real toolchain versions and hashes; binaries, source/dependency hashes, RPC observation and EIP-1559 settings must still match. Runtime account/validator hashes are checked on chain, not inferred from deployment success. Anvil is owned, loopback-only, chain 31337/Cancun, with no fork and mock assets/test accounts. No external endpoint override is accepted.

Remaining limitations after a successful replay run would include authentication and containment/evidence/quarantine real conformance, wider security cohorts, arbitrary target behavior, and independent PEC/NE certification. This proposal does not authorize those follow-ups. Complete PEC, whole-program NE and precise mining latency stay N/A. Do not infer new research measurements or broad security assurance from diagnostic success.
