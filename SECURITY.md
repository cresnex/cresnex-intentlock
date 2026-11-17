# Security status

Cresnex IntentLock is an experimental security research prototype. It is not approved for production custody.

This paper branch contains an unresolved SCOPE v1.1 behavior: an ERC-20-like token that returns `false` without transferring can be treated as successful for an intent with no positive minimum-receipt requirement. `contracts/test/research/F01ScopeV11.t.sol` reproduces this behavior through the actual signed-intent entry point. Do not use this branch with valuable assets.

Supported-token behavior must be validated against the exact token set and policy assumptions. The selected Foundry tests do not establish safety for arbitrary or hostile tokens.

Formal verification is **NOT RUN**. An independent security review is incomplete. Production readiness is **NOT READY**. A passing test suite means only that the selected cases ran as asserted; it does not clear the F-01 limitation or establish comprehensive security.
