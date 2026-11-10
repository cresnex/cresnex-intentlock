// Smoke-validation readbacks only. No state-changing calls or production changes.
import { extractDReceiptSignals, verifyStoredViolation } from "./paper-evidence.mjs";

const check = (ok, message) => { if (!ok) throw new Error(message); };
export const stable = value => JSON.stringify(value, (_, v) => typeof v === "bigint" ? v.toString() : v);

export async function captureSmokeState({ row, transaction, fixture, artifacts, accountRoles, publicClient }) {
  const account = fixture[row.baseline];
  const token = (address, functionName, args) => publicClient.readContract({ address, abi: artifacts.token.abi, functionName, args });
  const balances = {};
  for (const name of ["A", "B", "C", "D"]) {
    balances[name] = {
      usdc: await token(fixture.USDC, "balanceOf", [fixture[name]]),
      weth: await token(fixture.WETH, "balanceOf", [fixture[name]]),
    };
  }
  for (const [name, holder] of [["allowed", accountRoles.recipientAllowed.address], ["thief", accountRoles.thief.address]]) {
    balances[name] = { usdc: await token(fixture.USDC, "balanceOf", [holder]), weth: await token(fixture.WETH, "balanceOf", [holder]) };
  }
  const block = await publicClient.getBlock({ blockTag: "latest" });
  const agent = await publicClient.readContract({ address: fixture.D, abi: artifacts.D.abi, functionName: "agents", args: [accountRoles.agent.address] });
  return {
    balances,
    routerAllowance: await token(fixture.USDC, "allowance", [account, fixture.ROUTER]),
    unauthorizedAllowance: await token(fixture.USDC, "allowance", [account, accountRoles.spenderUnauthorized.address]),
    nonceUsed: await publicClient.readContract({ address: account, abi: artifacts[row.baseline].abi, functionName: "usedNonces", args: [transaction.nonce] }),
    agent: { registered: agent[0], quarantined: agent[1], strikes: agent[2] },
    threshold: await publicClient.readContract({ address: fixture.D, abi: artifacts.D.abi, functionName: "quarantineThreshold" }),
    agentOuterNonce: await publicClient.getTransactionCount({ address: accountRoles.agent.address, blockTag: "latest" }),
    ownerOuterNonce: await publicClient.getTransactionCount({ address: accountRoles.owner.address, blockTag: "latest" }),
    agentEth: await publicClient.getBalance({ address: accountRoles.agent.address }),
    block: { number: block.number, hash: block.hash, timestamp: block.timestamp },
  };
}

export function validateSmokeOutcome({ row, pre, post, signals, stored, receiptStatus }) {
  check(receiptStatus === "success", "unexpected outer receipt status");
  check(pre.nonceUsed === false && post.nonceUsed === true, "signed nonce not consumed exactly once");
  check(post.agentOuterNonce === pre.agentOuterNonce + 1, "outer transaction nonce increment");
  const permitted = structuredClone(pre.balances);
  if (row.scenario_id === "PILOT-01") {
    const amount = BigInt(row.parameters.amount);
    permitted[row.baseline].usdc -= amount;
    permitted.allowed.usdc += amount;
    check(stable(post.balances) === stable(permitted), "legitimate final balances mismatch");
    check(pre.routerAllowance === post.routerAllowance && pre.unauthorizedAllowance === post.unauthorizedAllowance, "unexpected allowance change");
    check(stable(pre.agent) === stable(post.agent), "success changed containment state");
    if (row.baseline === "D") check(signals.intentExecuted && !signals.intentViolation, "missing V2 success event");
    return { status: "VERIFIED", outcome: "LEGITIMATE_COMPLETION", rollbackExercised: false };
  }
  check(row.baseline === "D" && ["PILOT-03", "PILOT-05"].includes(row.scenario_id), "unsupported security-validation cell");
  check(stable(pre.balances) === stable(post.balances), "asset rollback failed");
  check(pre.routerAllowance === post.routerAllowance && pre.unauthorizedAllowance === post.unauthorizedAllowance, "allowance rollback failed");
  check(signals.intentViolation && !signals.intentExecuted && stored?.storedViolation && stored?.storedViolationMatchesEvent, "durable evidence missing/mismatched");
  check(post.agent.strikes === pre.agent.strikes + 1n, "strike increment mismatch");
  check(post.agent.quarantined === (post.agent.strikes >= post.threshold) && post.agent.registered, "quarantine semantics mismatch");
  check(Number(signals.intentViolationEvent.code) === (row.scenario_id === "PILOT-03" ? 1 : 2), "unexpected violation code");
  return { status: "VERIFIED", outcome: "POLICY_REJECTION_WITH_RETAINED_EVIDENCE",
    rollbackExercised: row.scenario_id === "PILOT-05",
    limitation: "PILOT-03 rejects before target execution; only PILOT-05 exercises the post-outcome rollback path. Observed assets/allowances only." };
}

export async function observeSmokeSecurity(context) {
  const { row, fixture, artifacts, publicClient, receipt, pre, post } = context;
  const signals = row.baseline === "D" ? extractDReceiptSignals({ receipt, account: fixture.D, abi: artifacts.D.abi }) : null;
  const stored = signals?.intentViolation ? await verifyStoredViolation({ publicClient, account: fixture.D, abi: artifacts.D.abi, event: signals.intentViolationEvent }) : null;
  const validation = validateSmokeOutcome({ row, pre, post, signals, stored, receiptStatus: receipt.status });
  return { pre, post, signals, stored, validation };
}
