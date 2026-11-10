// DRAFT: not typechecked or proved. See certora/report/report.md.
// No authentication, execution, validation, or transfer summaries are installed.
methods {
    function usedNonces(uint256) external returns (bool) envfree;
}
// Quarantine is checked on the actual caller, before any nonce is consumed.
rule quarantinedCallerCannotExecute() {
    env e;
    IntentTypesV2.IntentManifest m;
    IntentTypesV2.ExecutionCall[] calls;
    IntentTypesV2.Policy p;
    bytes signature;
    require currentContract.agents[e.msg.sender].quarantined,
        "The property concerns a caller quarantined in the prestate";
    storage before = lastStorage;
    executeIntent@withrevert(e, m, calls, p, signature);
    bool reverted = lastReverted;
    storage after = lastStorage;
    assert reverted, "A quarantined caller must revert";
    assert after == before, "A quarantined caller must not change any modeled state";
}

// User-facing agent identity cannot bypass the caller's quarantine check.
rule quarantinedManifestAgentCannotExecute() {
    env e;
    IntentTypesV2.IntentManifest m;
    IntentTypesV2.ExecutionCall[] calls;
    IntentTypesV2.Policy p;
    bytes signature;
    require currentContract.agents[m.agent].quarantined,
        "The signed manifest names a quarantined agent";
    executeIntent@withrevert(e, m, calls, p, signature);
    bool reverted = lastReverted;
    assert reverted, "A quarantined manifest agent must not execute";
}
