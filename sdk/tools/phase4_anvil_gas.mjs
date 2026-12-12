import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import {
  createPublicClient, createWalletClient, defineChain, encodeFunctionData, http,
  encodeAbiParameters, decodeFunctionResult, decodeEventLog,
} from '../node_modules/viem/_esm/index.js';
import { privateKeyToAccount } from '../node_modules/viem/_esm/accounts/index.js';

const repo = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const contracts = path.join(repo, 'contracts');
const outPath = process.argv[2] ?? path.join(repo, 'reports/contractguard-phase4/anvil-gas.json');
const anvilUrl = process.env.PHASE4_ANVIL_URL ?? 'http://127.0.0.1:8545';
const owner = privateKeyToAccount('0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80');
const agent = privateKeyToAccount(`0x${'22'.repeat(32)}`);
const recipient = '0x000000000000000000000000000000000000bEEF';
const amount = 100_000_000n;
const initial = 300_000_000n;
const output = 2_000_000_000_000_000_000n;
const chain = defineChain({
  id: 31337, name: 'Ephemeral Phase 4 Anvil',
  nativeCurrency: { name: 'Ether', symbol: 'ETH', decimals: 18 },
  rpcUrls: { default: { http: [anvilUrl] } },
});
const pub = createPublicClient({ chain, transport: http(anvilUrl) });
const ownerWallet = createWalletClient({ account: owner, chain, transport: http(anvilUrl) });
const agentWallet = createWalletClient({ account: agent, chain, transport: http(anvilUrl) });
await pub.request({ method: 'anvil_setBalance', params: [agent.address, '0x3635c9adc5dea00000'] });

function artifact(file, name) {
  const p = path.join(contracts, 'out', file, `${name}.json`);
  return JSON.parse(fs.readFileSync(p, 'utf8'));
}
const accountArt = artifact('Phase4TrainingControlFlowAccount.sol', 'Phase4TrainingControlFlowAccount');
const inputArt = artifact('Phase3InstrumentedPathERC20.sol', 'Phase3InstrumentedPathERC20');
const outputArt = artifact('Phase4ReceiptToken.sol', 'Phase4ReceiptToken');
const routerArt = artifact('InstrumentedUniswapV3Router.sol', 'InstrumentedUniswapV3Router');

const receiptRows = [];
async function sendTx(label, wallet, request) {
  const hash = await wallet.writeContract(request);
  const receipt = await pub.waitForTransactionReceipt({ hash });
  if (receipt.status !== 'success') throw new Error(`${label} transaction reverted: ${hash}`);
  return { label, hash, gasUsed: receipt.gasUsed.toString(), blockNumber: receipt.blockNumber.toString(), receipt };
}
async function deploy(label, wallet, art, args = []) {
  const hash = await wallet.deployContract({ abi: art.abi, bytecode: art.bytecode.object, args });
  const receipt = await pub.waitForTransactionReceipt({ hash });
  if (receipt.status !== 'success' || !receipt.contractAddress) throw new Error(`${label} deployment failed`);
  return { address: receipt.contractAddress, receipt: { label, hash, gasUsed: receipt.gasUsed.toString(), blockNumber: receipt.blockNumber.toString() } };
}

const routerFunction = routerArt.abi.find(x => x.type === 'function' && x.name === 'exactInputSingle' && x.inputs[0]?.components?.length === 8);
const executedTopic = '0xce225782647e8b9b9ca0ab517ff23480d344df387c7543aaeedc1d8e91275f6a';
const violationTopic = '0x7f12f0190c57ccbf336aa4d4d2d75a0d08dce1cc97b3daebd86bf6db9d095056';
const internalPathTopic = '0x4b52cd262b61259df2155e0eae1eb49f13e896cc1a6f03d5cb784a6ae3c283c1';
const failedTopic = '0x4aae39c04b40605d9a800c82f3e39eb9f16dd9c341b738f4c4f6d6d2e72e25b5';

async function runTrial(caseId, arm, behavior, outputAmount) {
  const setup = [];
  const input = await deploy('deploy_input_token', ownerWallet, inputArt); setup.push(input.receipt);
  const out = await deploy('deploy_output_token', ownerWallet, outputArt, ['Phase 4 Output', 'P4O']); setup.push(out.receipt);
  const router = await deploy('deploy_router', ownerWallet, routerArt); setup.push(router.receipt);
  const account = await deploy('deploy_research_account', ownerWallet, accountArt, [owner.address, false, true, arm === 'F']); setup.push(account.receipt);
  await sendTx('register_agent', ownerWallet, { address: account.address, abi: accountArt.abi, functionName: 'registerAgent', args: [agent.address] }).then(x => setup.push({ label: x.label, hash: x.hash, gasUsed: x.gasUsed, blockNumber: x.blockNumber }));
  await sendTx('set_router_training_output', ownerWallet, { address: router.address, abi: routerArt.abi, functionName: 'setOutputAmount', args: [output] }).then(x => setup.push({ label: x.label, hash: x.hash, gasUsed: x.gasUsed, blockNumber: x.blockNumber }));
  await sendTx('set_router_training_behavior', ownerWallet, { address: router.address, abi: routerArt.abi, functionName: 'setBehavior', args: [0] }).then(x => setup.push({ label: x.label, hash: x.hash, gasUsed: x.gasUsed, blockNumber: x.blockNumber }));
  await sendTx('mint_input', ownerWallet, { address: input.address, abi: inputArt.abi, functionName: 'mint', args: [account.address, initial] }).then(x => setup.push({ label: x.label, hash: x.hash, gasUsed: x.gasUsed, blockNumber: x.blockNumber }));

  const params = {
    tokenIn: input.address, tokenOut: out.address, fee: 3000, recipient, deadline: 4_102_444_800n,
    amountIn: amount, amountOutMinimum: output, sqrtPriceLimitX96: 0,
  };
  const calldata = encodeFunctionData({ abi: [routerFunction], functionName: 'exactInputSingle', args: [params] });
  const calls = [{ target: router.address, value: 0n, data: calldata, operation: 0 }];
  const policy = {
    module: 1,
    assets: [
      { token: input.address, maxSpend: amount, recipient: account.address, minReceive: 0n, minFinalBalance: 0n },
      { token: out.address, maxSpend: 0n, recipient, minReceive: output, minFinalBalance: 0n },
    ],
    allowances: [{ token: input.address, spender: router.address, maxFinalAllowance: 0n }],
    nativeConstraint: { maxSpend: 0n, minFinalBalance: 0n },
    moduleData: encodeAbiParameters(
      [{ type: 'address' }, { type: 'address' }, { type: 'address' }, { type: 'address' }],
      [router.address, input.address, out.address, recipient],
    ),
  };

  // Internal path training executes in setup transactions, then is frozen before the measured transaction.
  const approveData = encodeFunctionData({ abi: inputArt.abi, functionName: 'approve', args: [router.address, amount] });
  await sendTx('training_approve', ownerWallet, { address: account.address, abi: accountArt.abi, functionName: 'trainingCall', args: [input.address, approveData] }).then(x => setup.push({ label: x.label, hash: x.hash, gasUsed: x.gasUsed, blockNumber: x.blockNumber }));
  await sendTx('benign_training_swap', ownerWallet, { address: account.address, abi: accountArt.abi, functionName: 'trainingCall', args: [router.address, calldata] }).then(x => setup.push({ label: x.label, hash: x.hash, gasUsed: x.gasUsed, blockNumber: x.blockNumber }));
  await sendTx('burn_training_output', ownerWallet, { address: out.address, abi: outputArt.abi, functionName: 'burn', args: [recipient, output] }).then(x => setup.push({ label: x.label, hash: x.hash, gasUsed: x.gasUsed, blockNumber: x.blockNumber }));
  await sendTx('restore_input_balance', ownerWallet, { address: input.address, abi: inputArt.abi, functionName: 'mint', args: [account.address, amount] }).then(x => setup.push({ label: x.label, hash: x.hash, gasUsed: x.gasUsed, blockNumber: x.blockNumber }));
  await sendTx('restore_router_allowance', ownerWallet, { address: account.address, abi: accountArt.abi, functionName: 'trainingCall', args: [input.address, approveData] }).then(x => setup.push({ label: x.label, hash: x.hash, gasUsed: x.gasUsed, blockNumber: x.blockNumber }));
  const path = await pub.readContract({ address: router.address, abi: routerArt.abi, functionName: 'executionPath' });
  const profile = await pub.readContract({ address: account.address, abi: accountArt.abi, functionName: 'executionFingerprint', args: [calls, policy] });
  await sendTx('freeze_internal_training_profile', ownerWallet, { address: account.address, abi: accountArt.abi, functionName: 'addTrainingExecutionProfile', args: [calls, policy, [path]] }).then(x => setup.push({ label: x.label, hash: x.hash, gasUsed: x.gasUsed, blockNumber: x.blockNumber }));
  await sendTx('freeze_profile_flag', ownerWallet, { address: account.address, abi: accountArt.abi, functionName: 'freezeTrainingProfile' }).then(x => setup.push({ label: x.label, hash: x.hash, gasUsed: x.gasUsed, blockNumber: x.blockNumber }));
  await sendTx('set_router_heldout_output', ownerWallet, { address: router.address, abi: routerArt.abi, functionName: 'setOutputAmount', args: [outputAmount] }).then(x => setup.push({ label: x.label, hash: x.hash, gasUsed: x.gasUsed, blockNumber: x.blockNumber }));
  await sendTx('set_router_heldout_behavior', ownerWallet, { address: router.address, abi: routerArt.abi, functionName: 'setBehavior', args: [behavior] }).then(x => setup.push({ label: x.label, hash: x.hash, gasUsed: x.gasUsed, blockNumber: x.blockNumber }));
  if (profile === `0x${'0'.repeat(64)}`) throw new Error('empty training profile');

  const startingState = {
    account_input: (await pub.readContract({ address: input.address, abi: inputArt.abi, functionName: 'balanceOf', args: [account.address] })).toString(),
    recipient_output: (await pub.readContract({ address: out.address, abi: outputArt.abi, functionName: 'balanceOf', args: [recipient] })).toString(),
    allowance: (await pub.readContract({ address: input.address, abi: inputArt.abi, functionName: 'allowance', args: [account.address, router.address] })).toString(),
    nonce_used: await pub.readContract({ address: account.address, abi: accountArt.abi, functionName: 'usedNonces', args: [caseId === 'swap_compliant' ? 3049n : caseId === 'swap_same_path_shortfall' ? 3050n : 3052n] }),
  };

  const chainId = await pub.getChainId();
  const manifest = {
    version: 2, account: account.address, owner: owner.address, agent: agent.address, chainId,
    callsHash: await pub.readContract({ address: account.address, abi: accountArt.abi, functionName: 'hashCalls', args: [calls] }),
    policyHash: await pub.readContract({ address: account.address, abi: accountArt.abi, functionName: 'hashPolicy', args: [policy] }),
    nonce: caseId === 'swap_compliant' ? 3049n : caseId === 'swap_same_path_shortfall' ? 3050n : 3052n,
    validAfter: 1, validUntil: 4_102_444_800, allowBatch: false, evidenceMode: 1,
  };
  const intentHash = await pub.readContract({ address: account.address, abi: accountArt.abi, functionName: 'hashIntent', args: [manifest] });
  const signature = await owner.sign({ hash: intentHash });
  const ethCall = await pub.call({ account: agent.address, to: account.address, data: encodeFunctionData({ abi: accountArt.abi, functionName: 'executeIntent', args: [manifest, calls, policy, signature] }) });
  const simulated = decodeFunctionResult({ abi: accountArt.abi, functionName: 'executeIntent', data: ethCall.data });
  const gasHash = await agentWallet.writeContract({ address: account.address, abi: accountArt.abi, functionName: 'executeIntent', args: [manifest, calls, policy, signature] });
  const receipt = await pub.waitForTransactionReceipt({ hash: gasHash });
  const logs = receipt.logs.filter(x => x.address.toLowerCase() === account.address.toLowerCase());
  const eventTopics = logs.map(x => x.topics[0].toLowerCase());
  const returnedSuccess = eventTopics.includes(executedTopic);
  if (returnedSuccess !== simulated[0]) throw new Error(`${caseId}/${arm}: eth_call and receipt verdict differ`);
  const [accountInput, recipientOutput, allowance, nonceUsed, agentState] = await Promise.all([
    pub.readContract({ address: input.address, abi: inputArt.abi, functionName: 'balanceOf', args: [account.address] }),
    pub.readContract({ address: out.address, abi: outputArt.abi, functionName: 'balanceOf', args: [recipient] }),
    pub.readContract({ address: input.address, abi: inputArt.abi, functionName: 'allowance', args: [account.address, router.address] }),
    pub.readContract({ address: account.address, abi: accountArt.abi, functionName: 'usedNonces', args: [manifest.nonce] }),
    pub.readContract({ address: account.address, abi: accountArt.abi, functionName: 'agents', args: [agent.address] }),
  ]);
  const decodedAccountEvents = logs.flatMap(log => {
    try { return [decodeEventLog({ abi: accountArt.abi, data: log.data, topics: log.topics, strict: false })]; }
    catch { return []; }
  });
  const violation = decodedAccountEvents.find(x => x.eventName === 'IntentViolation');
  const evidenceHash = violation?.args?.evidenceHash ?? null;
  const violationRecord = evidenceHash
    ? await pub.readContract({ address: account.address, abi: accountArt.abi, functionName: 'violations', args: [evidenceHash] })
    : null;
  const violationRecordDigest = violationRecord?.digest ?? violationRecord?.[0] ?? null;
  return {
    case_id: caseId, arm, execution_status: receipt.status, returned_success: returnedSuccess,
    receipt_gas_used: receipt.gasUsed.toString(), transaction_hash: gasHash,
    starting_state: startingState,
    account_input_after: accountInput.toString(), recipient_output_after: recipientOutput.toString(),
    allowance_after: allowance.toString(), nonce_used: nonceUsed,
    strikes_after: agentState[2].toString(), event_topics: eventTopics,
    evidence_hash: evidenceHash, violation_record_digest: violationRecordDigest,
    setup_transactions: setup, setup_gas_total: setup.reduce((sum, x) => sum + BigInt(x.gasUsed), 0n).toString(),
    profile_digest: profile, observed_router_training_path: path,
  };
}

const trials = [];
for (const [caseId, behavior, amountOut] of [
  ['swap_compliant', 0, output],
  ['swap_same_path_shortfall', 0, output - 1n],
  ['swap_unseen_compliant_flow', 2, output],
]) {
  for (const arm of ['E', 'F']) trials.push(await runTrial(caseId, arm, behavior, amountOut));
}
const result = {
  experiment_id: 'intentlock-contractguard-phase4-anvil-gas',
  network: 'ephemeral local Anvil, chainId 31337',
  deployment_scope: 'mock assets, research-only accounts, ephemeral process; no public network',
  execution_measurement: 'mined transaction receipt gasUsed; deployment, funding, training, and profile setup reported separately',
  accounts: { owner: owner.address, agent: agent.address },
  trials,
};
fs.mkdirSync(path.dirname(outPath), { recursive: true });
fs.writeFileSync(outPath, `${JSON.stringify(result, (_, value) => typeof value === 'bigint' ? value.toString() : value, 2)}\n`);
console.log(`wrote ${trials.length} isolated E/F transaction-receipt observations to ${outPath}`);
