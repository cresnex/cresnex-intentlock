import assert from 'node:assert/strict';
export const cases = [];
const test = (name, run) => cases.push({ name, run });
import { readFile } from 'node:fs/promises';
import { privateKeyToAccount } from 'viem/accounts';
import { encodeAbiParameters, decodeAbiParameters, parseAbiParameters, encodeFunctionData, parseAbi, encodeEventTopics, decodeFunctionData, recoverTypedDataAddress, hashTypedData, keccak256, toBytes } from 'viem';
import * as sdk from '../dist/index.js';

// Public, deterministic dummy keys for offline tests only. No user credentials are read.
const owner = privateKeyToAccount(`0x${'11'.repeat(32)}`);
const otherOwner = privateKeyToAccount(`0x${'22'.repeat(32)}`);
const ACCOUNT = '0x0000000000000000000000000000000000001111';
const TOKEN = '0x0000000000000000000000000000000000002222';
const RECIPIENT = '0x0000000000000000000000000000000000003333';
const AGENT = '0x0000000000000000000000000000000000004444';
const SPENDER = '0x0000000000000000000000000000000000005555';
const TOKEN_OUT = '0x0000000000000000000000000000000000006666';
const HASH = `0x${'ab'.repeat(32)}`;
const INNER = `0x${'cd'.repeat(32)}`;
const ZERO = `0x${'00'.repeat(32)}`;
const vectors = JSON.parse(await readFile(new URL('../../shared/test-vectors/eip712-vectors.json', import.meta.url), 'utf8'));
const chain = { id: 31337, name: 'Offline test', nativeCurrency: { name: 'Ether', symbol: 'ETH', decimals: 18 }, rpcUrls: { default: { http: ['http://127.0.0.1:0'] } } };
const transferAbi = parseAbi(['function transfer(address to,uint256 value) returns(bool)']);
const transferData = encodeFunctionData({ abi: transferAbi, functionName: 'transfer', args: [RECIPIENT, 100n] });
const uniswapSwap = (overrides = {}) => sdk.createUniswapV3ExactInputSingle({
  account: ACCOUNT, router: SPENDER, tokenIn: TOKEN, tokenOut: TOKEN_OUT, recipient: RECIPIENT,
  fee: 3000, deadline: 1700003600n, amountIn: 80n, amountOutMinimum: 40n,
  maxAmountIn: 100n, minAmountOut: 30n, ...overrides,
});
function input(overrides = {}) {
  return { account: ACCOUNT, owner: owner.address, agent: AGENT, chainId: 31337n, nonce: 42n, validAfter: 1700000000, validUntil: 1700003600,
    calls: [{ target: TOKEN, value: 0n, data: transferData, operation: 0 }],
    policy: { module: sdk.PolicyModule.Transfer, assets: [{ token: TOKEN, maxSpend: 100n, recipient: RECIPIENT, minReceive: 0n, minFinalBalance: 0n }], allowances: [], nativeConstraint: { maxSpend: 0n, minFinalBalance: 0n }, moduleData: encodeAbiParameters(parseAbiParameters('address,address,uint256,bool,address,bytes4'), [TOKEN, RECIPIENT, 100n, false, TOKEN, '0xa9059cbb']) }, ...overrides };
}
function wallet(account = owner.address, overrides = {}) {
  return { account, chain, getChainId: async () => 31337, signTypedData: async (params) => owner.signTypedData(params), writeContract: async () => HASH, ...overrides };
}
async function signed() { return sdk.signIntent(wallet(), sdk.createIntent(input())); }
function client(overrides = {}) { return { getChainId: async () => 31337, simulateContract: async () => ({ result: [true, ZERO] }), readContract: async () => [true, false, 0n], ...overrides }; }
const code = (expected) => (e) => e instanceof sdk.IntentLockError && e.code === expected;

test('Uniswap V3 adapter encodes exactInputSingle and binds the V2 swap policy', () => {
  const { call, policy } = uniswapSwap();
  assert.equal(call.target, SPENDER);
  assert.equal(call.data.slice(0, 10), sdk.exactInputSingleSelector);
  const [tokenIn, tokenOut, fee, recipient, deadline, amountIn, amountOutMinimum, sqrtPriceLimitX96] =
    decodeAbiParameters(parseAbiParameters('address,address,uint24,address,uint256,uint256,uint256,uint160'), `0x${call.data.slice(10)}`);
  assert.deepEqual([tokenIn, tokenOut, fee, recipient, deadline, amountIn, amountOutMinimum, sqrtPriceLimitX96],
    [TOKEN, TOKEN_OUT, 3000, RECIPIENT, 1700003600n, 80n, 40n, 0n]);
  assert.equal(policy.module, sdk.PolicyModule.Swap);
  assert.deepEqual(policy.assets, [
    { token: TOKEN, maxSpend: 100n, recipient: ACCOUNT, minReceive: 0n, minFinalBalance: 0n },
    { token: TOKEN_OUT, maxSpend: 0n, recipient: RECIPIENT, minReceive: 30n, minFinalBalance: 0n },
  ]);
  assert.deepEqual(policy.allowances, [{ token: TOKEN, spender: SPENDER, maxFinalAllowance: 0n }]);
  assert.deepEqual(decodeAbiParameters(parseAbiParameters('address,address,address,address'), policy.moduleData),
    [SPENDER, TOKEN, TOKEN_OUT, RECIPIENT]);
});

test('Uniswap V3 adapter rejects bounds that do not cover calldata', () => {
  assert.throws(() => uniswapSwap({ maxAmountIn: 79n }), code('INVALID_INPUT'));
  assert.throws(() => uniswapSwap({ minAmountOut: 41n }), code('INVALID_INPUT'));
  assert.throws(() => uniswapSwap({ tokenOut: TOKEN }), code('INVALID_INPUT'));
});

test('Uniswap V3 adapter encodes SwapRouter02 without an inner deadline', () => {
  const { call, policy } = uniswapSwap({ routerVersion: 'swapRouter02' });
  assert.equal(call.data.slice(0, 10), sdk.swapRouter02ExactInputSingleSelector);
  const [tokenIn, tokenOut, fee, recipient, amountIn, amountOutMinimum, sqrtPriceLimitX96] =
    decodeAbiParameters(parseAbiParameters('address,address,uint24,address,uint256,uint256,uint160'), `0x${call.data.slice(10)}`);
  assert.deepEqual([tokenIn, tokenOut, fee, recipient, amountIn, amountOutMinimum, sqrtPriceLimitX96],
    [TOKEN, TOKEN_OUT, 3000, RECIPIENT, 80n, 40n, 0n]);
  assert.equal(call.data.length, 2 + 8 + 7 * 64);
  assert.equal(policy.assets[0].maxSpend, 100n);
  assert.equal(policy.assets[1].minReceive, 30n);
});

function event(value, name, values = {}) {
  const digest = sdk.hashIntent(value.manifest);
  const topics = encodeEventTopics({ abi: sdk.intentLockAbi, eventName: name, args: { intentDigest: digest, agent: value.manifest.agent, ...(name === 'IntentViolation' ? {} : { callsHash: value.manifest.callsHash }), ...values } });
  const data = name === 'IntentViolation' ? encodeAbiParameters(parseAbiParameters('uint8,uint8,bytes32,uint256,bool'), [2, value.policy.module, HASH, 3n, true]) : name === 'ExecutionFailed' ? encodeAbiParameters(parseAbiParameters('bytes32'), [HASH]) : '0x';
  return { address: value.manifest.account, topics, data };
}

test('shared EIP-712 V2 golden vectors match every canonical SDK stage', () => {
  const typeStrings = {
    call: 'ExecutionCall(address target,uint256 value,bytes data,uint8 operation)',
    intent: 'IntentManifest(uint16 version,address account,address owner,address agent,uint256 chainId,bytes32 callsHash,bytes32 policyHash,uint256 nonce,uint48 validAfter,uint48 validUntil,bool allowBatch,uint8 evidenceMode)',
    domain: 'EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)',
  };
  const domainTypeHash = keccak256(toBytes(typeStrings.domain));
  const domainHash = (version, chainId, account) => keccak256(encodeAbiParameters(
    parseAbiParameters('bytes32,bytes32,bytes32,uint256,address'),
    [domainTypeHash, keccak256(toBytes('Cresnex IntentLock')), keccak256(toBytes(String(version))), BigInt(chainId), account],
  ));
  const callHash = (call) => keccak256(encodeAbiParameters(
    parseAbiParameters('bytes32,address,uint256,bytes32,uint8'),
    [keccak256(toBytes(typeStrings.call)), call.target, BigInt(call.value), keccak256(call.data), call.operation],
  ));
  for (const id of ['single', 'multi', 'boundary']) {
    const vector = vectors.v2[id];
    const calls = vector.calls.map((call) => ({ ...call, value: BigInt(call.value) }));
    const policy = { ...vector.policy, nativeConstraint: { maxSpend: BigInt(vector.policy.nativeConstraint.maxSpend), minFinalBalance: BigInt(vector.policy.nativeConstraint.minFinalBalance) } };
    const manifest = { ...vector.manifest, chainId: BigInt(vector.manifest.chainId), nonce: BigInt(vector.manifest.nonce), validAfter: Number(vector.manifest.validAfter), validUntil: Number(vector.manifest.validUntil) };
    assert.deepEqual(calls.map(callHash), vector.expected.callStructHashes, `${id} call struct hashes`);
    assert.equal(sdk.hashCallsV2(calls), vector.expected.callsHash, `${id} ordered calls hash`);
    assert.equal(sdk.hashPolicyV2(policy), vector.expected.policyHash, `${id} policy hash`);
    const structHash = keccak256(encodeAbiParameters(
      parseAbiParameters('bytes32,uint16,address,address,address,uint256,bytes32,bytes32,uint256,uint48,uint48,bool,uint8'),
      [keccak256(toBytes(typeStrings.intent)), manifest.version, manifest.account, manifest.owner,
        manifest.agent, manifest.chainId, manifest.callsHash, manifest.policyHash,
        manifest.nonce, BigInt(manifest.validAfter), BigInt(manifest.validUntil), manifest.allowBatch,
        manifest.evidenceMode],
    ));
    assert.equal(structHash, vector.expected.intentStructHash, `${id} intent struct hash`);
    assert.equal(domainHash(2, manifest.chainId, manifest.account), vector.expected.domainSeparator, `${id} domain separator`);
    assert.equal(sdk.hashIntent(manifest), vector.expected.digest, `${id} final digest`);
  }
  assert.equal(sdk.hashCallsV2([]), vectors.v2.negative.emptyCallsHash, 'empty array encoding is defined even though execution rejects zero calls');
  const reversed = [...vectors.v2.multi.calls].reverse().map((call) => ({ ...call, value: BigInt(call.value) }));
  assert.equal(sdk.hashCallsV2(reversed), vectors.v2.negative.reorderedCallsHash);
  assert.notEqual(sdk.hashCallsV2(reversed), vectors.v2.multi.expected.callsHash);
  const reorderedManifest = { ...vectors.v2.multi.manifest, chainId: BigInt(vectors.v2.multi.manifest.chainId), nonce: BigInt(vectors.v2.multi.manifest.nonce), validAfter: Number(vectors.v2.multi.manifest.validAfter), validUntil: Number(vectors.v2.multi.manifest.validUntil), callsHash: sdk.hashCallsV2(reversed) };
  assert.equal(sdk.hashIntent(reorderedManifest), vectors.v2.negative.reorderedDigest);
  const base = vectors.v2.single;
  const baseManifest = { ...base.manifest, chainId: BigInt(base.manifest.chainId), nonce: BigInt(base.manifest.nonce), validAfter: Number(base.manifest.validAfter), validUntil: Number(base.manifest.validUntil) };
  assert.equal(domainHash(2, baseManifest.chainId + 1n, baseManifest.account), vectors.v2.negative.differentChainDomainSeparator);
  assert.equal(domainHash(2, baseManifest.chainId, '0x000000000000000000000000000000000000a009'), vectors.v2.negative.differentAccountDomainSeparator);
  const baseDigest = sdk.hashIntent(baseManifest);
  const wrongVersionDigest = hashTypedData({ ...sdk.intentTypedData(baseManifest), domain: { ...sdk.intentTypedData(baseManifest).domain, version: '1' } });
  assert.equal(wrongVersionDigest, vectors.v2.negative.wrongVersionDigest);
  assert.notEqual(baseDigest, hashTypedData({ ...sdk.intentTypedData(baseManifest), domain: { ...sdk.intentTypedData(baseManifest).domain, chainId: baseManifest.chainId + 1n } }));
  assert.notEqual(baseDigest, hashTypedData({ ...sdk.intentTypedData(baseManifest), domain: { ...sdk.intentTypedData(baseManifest).domain, verifyingContract: '0x000000000000000000000000000000000000a009' } }));
  assert.notEqual(vectors.v1.single.expected.digest, vectors.v2.single.expected.digest, 'V1 and V2 domains and struct schemas remain distinct');
  assert.deepEqual(vectors.v3.single, vectors.v2.single.expected, 'V3 inherits the V2 EIP-712 schema');
});

test('createIntent constructs protocol-v2 immutable snapshots', () => {
  const raw = input(); const value = sdk.createIntent(raw); raw.calls[0].data = '0x'; raw.policy.assets[0].maxSpend = 999n;
  assert.equal(value.manifest.version, 2); assert.equal(value.manifest.evidenceMode, 1);
  assert.equal(value.calls[0].data, transferData); assert.equal(value.policy.assets[0].maxSpend, 100n);
  for (const obj of [value, value.manifest, value.calls, value.calls[0], value.policy, value.policy.assets, value.policy.assets[0], value.policy.nativeConstraint]) assert.ok(Object.isFrozen(obj));
});
test('unsigned uint256 extrema accepted without precision loss', () => { assert.equal(sdk.createIntent(input({ nonce: (1n << 256n)-1n })).manifest.nonce, (1n << 256n)-1n); });
test('negative and overflowing unsigned amounts rejected', () => {
  assert.throws(() => sdk.createIntent(input({ nonce: -1n })), code('INVALID_INPUT'));
  assert.throws(() => sdk.createIntent(input({ nonce: 1n << 256n })), code('INVALID_INPUT'));
  const raw=input();raw.calls[0].value=-1n;assert.throws(() => sdk.createIntent(raw), code('INVALID_INPUT'));
});
test('number amounts and unsafe RPC chain IDs rejected', () => {
  assert.throws(() => sdk.createIntent(input({ nonce: Number.MAX_SAFE_INTEGER+1 })), code('INVALID_INPUT'));
  assert.throws(() => sdk.createIntent(input({ chainId: BigInt(Number.MAX_SAFE_INTEGER)+1n })), code('INVALID_INPUT'));
});
test('uint48 endpoint and invalid windows checked without clock assumptions', () => {
  assert.equal(sdk.createIntent(input({ validAfter: 2**48-2, validUntil: 2**48-1 })).manifest.validUntil, 2**48-1);
  for (const x of [{ validAfter: 10, validUntil: 10 },{ validUntil: 2**48 },{ validAfter: 1.5 },{ validUntil: '1700003600' }]) assert.throws(() => sdk.createIntent(input(x)), code('INVALID_INPUT'));
});
test('zero/self targets, malformed hex and unsupported operation rejected', () => {
  for (const change of [{ target: `0x${'00'.repeat(20)}` },{ target: ACCOUNT },{ data: '0x1' },{ operation: 1 }]) { const raw=input();Object.assign(raw.calls[0],change);assert.throws(() => sdk.createIntent(raw),code('INVALID_INPUT')); }
});
test('batch permission and contract array bounds enforced', () => {
  assert.throws(() => sdk.createIntent(input({ calls: [] })),code('INVALID_INPUT'));
  const raw=input();raw.calls.push({...raw.calls[0]});raw.allowBatch=false;assert.throws(() => sdk.createIntent(raw),code('INVALID_INPUT'));
  delete raw.allowBatch;assert.equal(sdk.createIntent(raw).manifest.allowBatch,true);
  raw.calls=Array.from({length:17},()=>({...raw.calls[0]}));assert.throws(() => sdk.createIntent(raw),code('INVALID_INPUT'));
  const assets=input();assets.policy.assets=Array.from({length:9},()=>({...assets.policy.assets[0]}));assert.throws(() => sdk.createIntent(assets),code('INVALID_INPUT'));
});
test('module IDs, exact module-data sizes and zero recipients checked', () => {
  for(const change of [{module:12},{module:'0'},{module:0.5},{moduleData:'0x'}]) {const raw=input();Object.assign(raw.policy,change);assert.throws(()=>sdk.createIntent(raw),code('INVALID_INPUT'));}
  const raw=input();raw.policy.assets[0].recipient=`0x${'00'.repeat(20)}`;assert.throws(()=>sdk.createIntent(raw),code('INVALID_INPUT'));
});
test('native transfer with empty asset list is representable', () => {
  const raw=input();raw.calls=[{target:RECIPIENT,value:1n,data:'0x',operation:0}];raw.policy.assets=[];raw.policy.nativeConstraint={maxSpend:1n,minFinalBalance:0n};raw.policy.moduleData=encodeAbiParameters(parseAbiParameters('address,address,uint256,bool,address,bytes4'),[`0x${'00'.repeat(20)}`,RECIPIENT,1n,true,RECIPIENT,'0x00000000']);assert.equal(sdk.createIntent(raw).policy.assets.length,0);
});
test('owner signature recovers correct EIP712 owner', async () => {
  const value=await signed();assert.equal((await recoverTypedDataAddress({...sdk.intentTypedData(value.manifest),signature:value.ownerSignature})).toLowerCase(),owner.address.toLowerCase());
});
test('owner wallet and actual network must match before signing', async () => {
  let touched=false; const noSign=async()=>{touched=true;return '0x';};
  await assert.rejects(sdk.signIntent(wallet(AGENT,{signTypedData:noSign}),sdk.createIntent(input())),code('WRONG_SIGNER'));
  await assert.rejects(sdk.signIntent(wallet(owner.address,{getChainId:async()=>1,signTypedData:noSign}),sdk.createIntent(input())),code('WRONG_CHAIN'));assert.equal(touched,false);
});
test('wallet pretending to sign as owner cannot return another key signature', async()=>{
  await assert.rejects(sdk.signIntent(wallet(owner.address,{signTypedData:(params)=>otherOwner.signTypedData(params)}),sdk.createIntent(input())),code('INVALID_SIGNATURE'));
});
test('input mutation during asynchronous signing does not change captured intent',async()=>{
  const mutable=structuredClone(sdk.createIntent(input()));let release;const gate=new Promise(r=>{release=r;});
  const pending=sdk.signIntent(wallet(owner.address,{getChainId:async()=>{await gate;return 31337;}}),mutable);mutable.calls[0].data='0x';release();const value=await pending;assert.equal(value.calls[0].data,transferData);
});
test('canonical signed JSON roundtrip preserves large integers and signature',async()=>{
  const value=await signed();assert.deepEqual(sdk.parseSignedIntent(sdk.serializeIntent(value)),value);
});
test('JSON booleans are not coerced from strings',async()=>{
  const raw=JSON.parse(sdk.serializeIntent(await signed()));raw.manifest.allowBatch='false';assert.throws(()=>sdk.parseSignedIntent(JSON.stringify(raw)),code('INVALID_INPUT'));
});
test('JSON unsafe numbers and noncanonical decimal integers rejected',async()=>{
  for(const nonce of [42,Number.MAX_SAFE_INTEGER+1,'042','-1','1.5']){const raw=JSON.parse(sdk.serializeIntent(await signed()));raw.manifest.nonce=nonce;assert.throws(()=>sdk.parseSignedIntent(JSON.stringify(raw)),code('INVALID_INPUT'));}
});
test('signed calls and policy tampering rejected before any RPC',async()=>{
  const value=structuredClone(await signed());value.calls[0].data='0x';let called=false;
  await assert.rejects(sdk.simulateIntent(client({getChainId:async()=>{called=true;return 31337;}}),value),code('HASH_MISMATCH'));assert.equal(called,false);
  const p=structuredClone(await signed());p.policy.assets[0].maxSpend++;assert.throws(()=>sdk.serializeIntent(p),code('HASH_MISMATCH'));
});
test('schema/version/evidence modes cannot be silently rewritten',async()=>{
  for(const edit of ['schema','version','mode']){const value=structuredClone(await signed());if(edit==='schema')value.schemaVersion=1;else if(edit==='version')value.manifest.version=1;else value.manifest.evidenceMode=0;assert.throws(()=>sdk.serializeIntent(value),code('INVALID_INPUT'));}
});
test('high-s and invalid-v signatures rejected even if ECDSA recovery is possible',async()=>{
  const value=await signed();const n=0xfffffffffffffffffffffffffffffffebaaedce6af48a03bbfd25e8cd0364141n;const s=BigInt(`0x${value.ownerSignature.slice(66,130)}`);const high=`0x${value.ownerSignature.slice(2,66)}${(n-s).toString(16).padStart(64,'0')}${value.ownerSignature.endsWith('1b')?'1c':'1b'}`;
  assert.throws(()=>sdk.serializeIntent({...value,ownerSignature:high}),code('INVALID_SIGNATURE'));
  assert.throws(()=>sdk.serializeIntent({...value,ownerSignature:`${value.ownerSignature.slice(0,130)}00`}),code('INVALID_SIGNATURE'));
});
test('simulation uses the bound agent and exact contract arguments',async()=>{
  const value=await signed();let received;const result=await sdk.simulateIntent(client({simulateContract:async(p)=>{received=p;return {result:[true,ZERO]};}}),value);
  assert.equal(result.outcome,'would-execute');assert.equal(result.advisory,true);assert.equal(received.account.toLowerCase(),AGENT.toLowerCase());assert.deepEqual(received.args,[value.manifest,value.calls,value.policy,value.ownerSignature]);assert.equal(received.value,undefined);
});
test('false simulation is contained failure without guessing its violation class',async()=>{
  assert.deepEqual(await sdk.simulateIntent(client({simulateContract:async()=>({result:[false,HASH]})}),await signed()),{outcome:'contained-failure',success:false,evidenceHash:HASH,advisory:true});
});
test('simulation rejects wrong network and wraps actual RPC reverts',async()=>{
  const value=await signed();await assert.rejects(sdk.simulateIntent(client({getChainId:async()=>1}),value),code('WRONG_CHAIN'));
  await assert.rejects(sdk.simulateIntent(client({simulateContract:async()=>{throw new Error('NonceAlreadyUsed');}}),value),code('SIMULATION_FAILED'));
});
test('execute requires agent account and a configured matching chain',async()=>{
  const value=await signed();await assert.rejects(sdk.executeIntent(client(),wallet(),value),code('WRONG_SIGNER'));
  await assert.rejects(sdk.executeIntent(client(),wallet(AGENT,{chain:undefined}),value),code('WRONG_CHAIN'));
});
test('execute performs fresh simulation and returns only a submission hash',async()=>{
  const value=await signed();let simulations=0;let writes=0;let received;
  const result=await sdk.executeIntent(client({simulateContract:async()=>{simulations++;return {result:[true,ZERO]};}}),wallet(AGENT,{writeContract:async(p)=>{writes++;received=p;return HASH;}}),value);
  assert.equal(result,HASH);assert.equal(simulations,1);assert.equal(writes,1);assert.equal(received.chain.id,31337);assert.deepEqual(received.args,[value.manifest,value.calls,value.policy,value.ownerSignature]);
});
test('predicted containment is not submitted without explicit boolean opt-in',async()=>{
  const value=await signed();let writes=0;const w=wallet(AGENT,{writeContract:async()=>{writes++;return HASH;}});const c=client({simulateContract:async()=>({result:[false,HASH]})});
  await assert.rejects(sdk.executeIntent(c,w,value),code('PREDICTED_FAILURE'));assert.equal(writes,0);
  await assert.rejects(sdk.executeIntent(c,w,value,{allowPredictedFailure:'true'}),code('INVALID_INPUT'));
  assert.equal(await sdk.executeIntent(c,w,value,{allowPredictedFailure:true}),HASH);assert.equal(writes,1);
});
test('wallet chain change during simulation blocks submission',async()=>{
  const value=await signed();let calls=0;let writes=0;const w=wallet(AGENT,{getChainId:async()=>++calls===1?31337:1,writeContract:async()=>{writes++;return HASH;}});
  await assert.rejects(sdk.executeIntent(client(),w,value),code('WRONG_CHAIN'));assert.equal(writes,0);
});
test('fresh simulation RPC failure prevents writes; transport errors remain distinct',async()=>{
  const value=await signed();let writes=0;const w=wallet(AGENT,{writeContract:async()=>{writes++;throw new Error('send failed');}});
  await assert.rejects(sdk.executeIntent(client({simulateContract:async()=>{throw new Error('quarantined');}}),w,value),code('SIMULATION_FAILED'));assert.equal(writes,0);
  await assert.rejects(sdk.executeIntent(client(),w,value),code('SUBMISSION_FAILED'));assert.equal(writes,1);
});
test('agent status preserves bigint strikes',async()=>{
  const c=client({readContract:async(p)=>{assert.equal(p.functionName,'agents');return [true,true,3n];}});assert.deepEqual(await sdk.getAgentStatus(c,ACCOUNT,AGENT),{registered:true,quarantined:true,strikes:3n});
});
test('stored evidence keeps outer key distinct from inner evidence',async()=>{
  const result=await sdk.getEvidence(client({readContract:async()=>[HASH,AGENT,2,0,HASH,INNER,3n,true,123n,1700000000]}),ACCOUNT,HASH);
  assert.equal(result.kind,'stored-policy-violation');assert.equal(result.key,HASH);assert.equal(result.record.innerEvidenceHash,INNER);assert.notEqual(result.key,result.record.innerEvidenceHash);
});
test('ordinary or nonexistent evidence does not fabricate a stored policy violation',async()=>{
  const result=await sdk.getEvidence(client({readContract:async()=>[ZERO,`0x${'00'.repeat(20)}`,0,0,ZERO,ZERO,0n,false,0n,0]}),ACCOUNT,HASH);assert.deepEqual(result,{kind:'not-stored',key:HASH});
});
test('read failures have meaningful SDK error codes',async()=>{
  const c=client({readContract:async()=>{throw new Error('RPC unavailable');}});await assert.rejects(sdk.getAgentStatus(c,ACCOUNT,AGENT),code('READ_FAILED'));await assert.rejects(sdk.getEvidence(c,ACCOUNT,HASH),code('READ_FAILED'));
});
test('receipt success is classified by IntentExecuted event',async()=>{
  const value=await signed();assert.equal(sdk.decodeExecutionReceipt({status:'success',logs:[event(value,'IntentExecuted')]},value).kind,'executed');
});
test('successful outer receipt can mean a policy violation and quarantine',async()=>{
  const value=await signed();const result=sdk.decodeExecutionReceipt({status:'success',logs:[event(value,'IntentViolation')]},value);assert.equal(result.kind,'policy-violation');assert.equal(result.quarantined,true);assert.equal(result.strikeCount,3n);
});
test('successful outer receipt can mean ordinary target failure',async()=>{
  const value=await signed();const result=sdk.decodeExecutionReceipt({status:'success',logs:[event(value,'ExecutionFailed')]},value);assert.equal(result.kind,'execution-failed');assert.equal(result.evidenceHash,HASH);
});
test('receipt parsing rejects wrong emitter, wrong digest, missing or duplicate outcome',async()=>{
  const value=await signed();const good=event(value,'IntentExecuted');
  for(const logs of [[],[{...good,address:TOKEN}],[event(value,'IntentExecuted',{intentDigest:INNER})],[good,good]]) assert.throws(()=>sdk.decodeExecutionReceipt({status:'success',logs},value),code('UNEXPECTED_RECEIPT'));
});
test('receipt parsing binds the agent and calls hash',async()=>{
  const value=await signed();for(const args of [{agent:SPENDER},{callsHash:INNER}])assert.throws(()=>sdk.decodeExecutionReceipt({status:'success',logs:[event(value,'IntentExecuted',args)]},value),code('UNEXPECTED_RECEIPT'));
});
test('top-level reverted receipt is not confused with contained failure',async()=>{
  const value=await signed();assert.deepEqual(sdk.decodeExecutionReceipt({status:'reverted',logs:[]},value),{kind:'transaction-reverted'});assert.throws(()=>sdk.decodeExecutionReceipt({status:undefined,logs:[]},value),code('UNEXPECTED_RECEIPT'));
});
test('SDK hashes and signature agree with an actual Solidity execution vector',async()=>{
  const vector=JSON.parse(await readFile(new URL('./solidity-vector.json',import.meta.url),'utf8'));
  const decoded=decodeFunctionData({abi:sdk.intentLockAbi,data:vector.execute_calldata});assert.equal(decoded.functionName,'executeIntent');
  const [manifest,calls,policy,ownerSignature]=decoded.args;
  const value={schemaVersion:2,manifest,calls,policy,ownerSignature};
  assert.equal(sdk.hashCallsV2(calls),vector.calls_hash);assert.equal(sdk.hashPolicyV2(policy),vector.policy_hash);assert.equal(sdk.hashIntent(manifest),vector.intent_digest);
  const parsed=sdk.parseSignedIntent(sdk.serializeIntent(value));assert.equal(parsed.manifest.callsHash,vector.calls_hash);
  assert.equal((await recoverTypedDataAddress({...sdk.intentTypedData(manifest),signature:ownerSignature})).toLowerCase(),manifest.owner.toLowerCase());
});

test('network lookup errors are reported without signing or submitting',async()=>{
  await assert.rejects(sdk.signIntent(wallet(owner.address,{getChainId:async()=>{throw new Error('offline');}}),sdk.createIntent(input())),code('READ_FAILED'));
});
test('simulation refuses a success result with inconsistent failure evidence',async()=>{
  await assert.rejects(sdk.simulateIntent(client({simulateContract:async()=>({result:[true,HASH]})}),await signed()),code('SIMULATION_FAILED'));
});
test('receipt violation module must match the signed policy',async()=>{
  const value=await signed();const log=event(value,'IntentViolation');log.data=encodeAbiParameters(parseAbiParameters('uint8,uint8,bytes32,uint256,bool'),[2,1,HASH,3n,true]);
  assert.throws(()=>sdk.decodeExecutionReceipt({status:'success',logs:[log]},value),code('UNEXPECTED_RECEIPT'));
});

test('manifest nonce, domain, agent, owner and validity changes invalidate owner authorization',async()=>{
  const original=await signed();
  const mutations=[{nonce:43n},{account:SPENDER},{agent:SPENDER},{owner:otherOwner.address},{chainId:31338n},{validUntil:original.manifest.validUntil+1},{allowBatch:true}];
  for(const mutation of mutations){let called=false;const value=structuredClone(original);Object.assign(value.manifest,mutation);await assert.rejects(sdk.simulateIntent(client({getChainId:async()=>{called=true;return 31337;}}),value),code('INVALID_SIGNATURE'));assert.equal(called,false);}
});

test('reordered signed batch calls are rejected without simulation',async()=>{
  const raw=input();raw.calls.push({...raw.calls[0],data:encodeFunctionData({abi:transferAbi,functionName:'transfer',args:[RECIPIENT,1n]})});raw.policy.module=sdk.PolicyModule.Batch;raw.policy.moduleData='0x';
  const value=structuredClone(await sdk.signIntent(wallet(),sdk.createIntent(raw)));value.calls.reverse();let called=false;
  await assert.rejects(sdk.simulateIntent(client({simulateContract:async()=>{called=true;return {result:[true,ZERO]};}}),value),code('HASH_MISMATCH'));assert.equal(called,false);
});
