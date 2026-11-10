// DRAFT: NOT typechecked or proved. Token scene is deliberately explicit.
// Whole token storage equality includes ALL holders, allowances, and total supply.
using FormalInputToken as inputToken;
using FormalOutputToken as outputToken;
// DRAFT: not typechecked or proved. See certora/report/report.md.
// No authentication, execution, validation, or transfer summaries are installed.
methods {
    function usedNonces(uint256) external returns (bool) envfree;
}
// Top-level reverts are outside this rule: EVM rollback applies directly there.
// The non-reverting, returned-failure branch must ALSO roll back token effects.
rule returnedFailureRollsBackAssetState() {
    env e;
    IntentTypesV2.IntentManifest m;
    IntentTypesV2.ExecutionCall[] calls;
    IntentTypesV2.Policy p;
    bytes signature;
    storage before = lastStorage;
    bool success; bytes32 evidence;
    success, evidence = executeIntent(e, m, calls, p, signature);
    require !success, "This rule covers the outer call returning failure, not success";
    storage after = lastStorage;
    assert after[inputToken] == before[inputToken],
        "A returned failure must restore every modeled input-token storage slot";
    assert after[outputToken] == before[outputToken],
        "A returned failure must restore every modeled output-token storage slot";
    assert after[nativeBalances] == before[nativeBalances],
        "A returned failure must restore native asset balances";
}

// Exercise the failure-return path, not merely top-level authentication reverts.
rule containedFailureIsReachable() {
    env e;
    IntentTypesV2.IntentManifest m;
    IntentTypesV2.ExecutionCall[] calls;
    IntentTypesV2.Policy p;
    bytes signature;
    bool success; bytes32 evidence;
    success, evidence = executeIntent@withrevert(e, m, calls, p, signature);
    bool reverted = lastReverted;
    satisfy !reverted && !success, "There exists an authenticated contained failure";
}

// Successful postcondition enforcement is a separate obligation: final asset
// bounds must hold even when the outer call returns true. Arbitrary asset index
// checks every listed constraint, not merely the first or the input token.
rule successfulExecutionRespectsAssetBounds() {
    env e;
    IntentTypesV2.IntentManifest m;
    IntentTypesV2.ExecutionCall[] calls;
    IntentTypesV2.Policy p;
    bytes signature;
    uint256 i;
    require i < p.assets.length, "Choose an existing signed asset constraint";
    address token;
    require token == p.assets[i].token, "Observe the token in this asset constraint";
    uint256 accountBefore = token.balanceOf(e, currentContract);
    uint256 recipientBefore = token.balanceOf(e, p.assets[i].recipient);
    bool success; bytes32 evidence;
    success, evidence = executeIntent@withrevert(e, m, calls, p, signature);
    bool reverted = lastReverted;
    uint256 accountAfter = token.balanceOf(e, currentContract);
    uint256 recipientAfter = token.balanceOf(e, p.assets[i].recipient);
    mathint spent = accountBefore > accountAfter ? accountBefore - accountAfter : 0;
    mathint received = recipientAfter > recipientBefore ? recipientAfter - recipientBefore : 0;
    assert reverted || !success ||
        (spent <= p.assets[i].maxSpend && received >= p.assets[i].minReceive &&
         accountAfter >= p.assets[i].minFinalBalance),
        "Successful execution must enforce signed max-spend, min-receive and final balance";
}
