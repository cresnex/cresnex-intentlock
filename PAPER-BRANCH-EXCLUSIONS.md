# Paper branch curation and exclusions

This branch is a derived research view based on parent snapshot `10eb488b1b79f9f6302742119c02874e1fc85713`. No original checkout or frozen evidence was edited. Git records the curation as deletions from this branch; the parent snapshot remains in history and other local branches remain untouched.

## Retained for the v1.1 study

- IntentLock V2 account, shared intent types, V2 interface and Phase 4 policy validator.
- SCOPE v1 and v1.1 implementation files; v1 is required by the v1.1 test comparator.
- Vendored `forge-std` and OpenZeppelin libraries.
- Mock ERC-20/DEX router and the V2 unit-test harness required by the selected tests.
- SCOPE v1.1 gas, security conformance, failure regression, instrumentation, evaluation-readiness and F-01 tests.
- The manuscript package and the exact archived research records bound by its `source-bindings.json` and `live-evidence-index.json`.

## Removed from this branch tree

- Product integrations: `sdk/`, `web/`, `cre/`, `subgraph/`, `x402-demo/`, and `shared/`.
- SCOPE v1.2, V3, CRE contracts and tests, unrelated baselines/mocks, broad fuzz/invariant/unit suites, deployment scripts, and Certora draft material.
- Phase 1 handoff snapshots, generic audit logs, unrelated reports, package manifests for the full product, and generated/editor files outside the retained manuscript package.
- Generated Foundry compiler JSON/cache under the manuscript's historical `qa` directory and rendered temporary PDF-review PNGs. The source paper, report logs, figures, final PDF, raw data, and original historical seal remain; the parent commit retains removed generated copies.
- Unrelated project-level workflows, deployment instructions, and feature documentation.

These exclusions narrow this branch to the paper question. They are not claims that removed components are unnecessary to the full product, and they do not delete them from the parent commit.

## Evidence and seal limits

The 13 source-bound file hashes are checked by `scripts/paper-demo.sh`. The broader historical live-evidence index remains incomplete: the approval runner is absent from the flattened parent snapshot and `execution.stderr` does not match the historical digest. These records were not repaired or regenerated. The paper package's `PACKAGE-SEAL.json` is retained byte-for-byte as a historical seal; it describes its original wider package, not this curated branch tree. The branch's generated `PAPER_BRANCH_SHA256SUMS.json` provides a separate checksum list for included regular files and excludes itself and the approved-path list, which are documented separately.
