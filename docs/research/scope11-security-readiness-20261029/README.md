# SCOPE V1.1 paper and security readiness — offline review

No Anvil was launched and no transaction was broadcast. Work remained on research/scope. Original V2, accepted V1.1, prior evidence and Git refs are unchanged: 2,949 preexisting files were checked byte-for-byte.

## Deliverables

- ALGORITHM-DEFINITIONS.md: source-derived formal specifications, pseudocode, conditional invariants, assumptions and complexity for SIVA, OBER, EBAQ and SCOPE V1.1. The first three labels/expansions are newly assigned descriptive manuscript terminology, not historical algorithm names or proof of novelty.
- algorithm-test-matrix.csv and test-evidence.json: implementation/function mappings and verified existing passing test evidence. Historical 551 passing contract tests / one optional recorder skipped are cited as prior evidence, not rerun this task.
- SECURITY-BATCH.md and security-fixtures.json: exact prospective paired inputs, expected states, signatures and evidence bindings. These are expectations, not live security observations.
- security-readiness.csv: supported semantics, unsupported collector paths and required adapters.
- EXPERIMENT-PRIORITIES.md: security/metric evidence before additional identical-state gas repetition; limitations of the remaining 84-pair plan and validation-study accounting.
- manuscript-checklist.csv: four algorithms, literature, novelty, seven metrics, results and missing evidence.

## Proposed next batch

Three cohort sequences per implementation, six fresh local chains, 42 setup transactions and 14 selected actions (56 total). Authentication, replay and the strike/rollback/quarantine sequence require a narrowly scoped sequence-aware security adapter first. No live approval or activation is included. Additional malformed-calldata, administrative and target-failure cohorts remain outside this minimal budget.

The wrong-recipient mock is expected to produce MinOutputNotMet through the intended recipient's missing gain; do not relabel it WrongRecipient. Policy violations can return transaction status 1 while recording failure and rolling back inner effects. Replay requires a new EOA transaction nonce with the same signed intent. All applicable incomplete observations must remain unresolved rather than being discarded to improve denominators.

## Validation

Nine new offline fixture tests passed, including cryptographic/ABI binding and negative mutations. Run using the existing repository toolchain environment: node docs/research/scope11-security-readiness-20261029/security-fixtures.test.mjs. No EVM execution is performed by these tests. verify-readiness.py checks source identities, accepted evidence seal, preservation, Git refs and disabled execution; its recorded result is FINAL-VALIDATION.json.

Complete policy-only PEC, whole-program NE and precise mining latency remain N/A. Receipt gas is not PEC; existing test coverage is not new matched live security evidence. Literature citations and novelty require a separate source review. This package does not certify production security or authorize measurements, push or merge.
