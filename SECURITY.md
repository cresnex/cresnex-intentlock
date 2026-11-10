# Security policy

Cresnex IntentLock is an experimental security research prototype. It is **not approved for production custody or use with real assets**. Production security readiness is **NOT READY**. SCOPE v1.2 remains experimental, supported-token assumptions require validation, an independent audit is incomplete, and formal verification is **NOT RUN**.

## Reporting a suspected vulnerability

Do not post exploit details in a public issue, discussion, pull request, or presentation. The planned private repository `cresnex/cresnex-intentlock` has not yet been created, so GitHub private vulnerability reporting is not currently available through this project. Contact the project owner through an independently verified private channel and first agree on a safe disclosure route. Include the affected commit, a concise impact statement, and a minimal reproduction only after a private channel is established. Do not include private keys, seed phrases, or production credentials.

No response-time guarantee, bug bounty, or payment is promised. Do not test against public deployments, third-party systems, or assets you do not control.

## Research scope

Relevant areas include signature and nonce authorization, policy enforcement, rollback and outcome binding, strikes and quarantine, token interactions, frontend intent/hash binding, and build or release handling of signing material. A documented limitation is not automatically a vulnerability; report a concrete impact that exceeds the documented behavior.

Security reports and known limitations are maintained in [`docs/security/`](docs/security/). Changes to security-sensitive behavior require reproducible tests and specialist review. Research evidence must remain traceable and must not be rewritten to make results appear stronger.
