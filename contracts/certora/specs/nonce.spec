// DRAFT: not typechecked or proved. See certora/report/report.md.
// No authentication, execution, validation, or transfer summaries are installed.
methods {
    function usedNonces(uint256) external returns (bool) envfree;
}
// A nonce already consumed or cancelled cannot authorize another intent.
rule usedNonceRejectsExecution() {
    env e;
    IntentTypesV2.IntentManifest m;
    IntentTypesV2.ExecutionCall[] calls;
    IntentTypesV2.Policy p;
    bytes signature;
    require usedNonces(m.nonce), "The property concerns an already-consumed nonce";
    executeIntent@withrevert(e, m, calls, p, signature);
    bool reverted = lastReverted;
    assert reverted, "A used nonce must reject execution";
}

// Any non-reverting outer execution, including returned failure, consumes its nonce.
rule completedExecutionConsumesNonce() {
    env e;
    IntentTypesV2.IntentManifest m;
    IntentTypesV2.ExecutionCall[] calls;
    IntentTypesV2.Policy p;
    bytes signature;
    executeIntent@withrevert(e, m, calls, p, signature);
    bool reverted = lastReverted;
    bool consumed = usedNonces(m.nonce);
    assert reverted || consumed, "An accepted attempt must consume its nonce";
}

// Check every account entry point, including owner nonce cancellation and admin paths.
rule consumedNonceNeverBecomesUnused(method f) {
    env e; calldataarg args; uint256 nonce;
    bool before = usedNonces(nonce);
    currentContract.f@withrevert(e, args);
    bool after = usedNonces(nonce);
    assert !before || after, "Nonce consumption must be permanent";
}

// Reachability obligation: must accompany the safety rules; no signature bypass.
rule acceptedAttemptIsReachable() {
    env e;
    IntentTypesV2.IntentManifest m;
    IntentTypesV2.ExecutionCall[] calls;
    IntentTypesV2.Policy p;
    bytes signature;
    executeIntent@withrevert(e, m, calls, p, signature);
    bool reverted = lastReverted;
    bool consumed = usedNonces(m.nonce);
    satisfy !reverted && consumed, "There exists a genuine accepted attempt";
}
