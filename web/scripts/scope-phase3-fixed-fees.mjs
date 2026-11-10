// Approval-scoped selected actions only. No RPC fee recommendation is consulted.
import { isDeepStrictEqual } from 'node:util';
import { parseTransaction, recoverTransactionAddress, keccak256 } from 'viem';
export const SELECTED_FEES = Object.freeze({ type: 'eip1559', maxFeePerGas: '2000000000', maxPriorityFeePerGas: '2000000000',
  gas: '8000000', chainId: 31337, accessList: [] });
const check = (ok, msg) => { if (!ok) throw new Error(msg); };
const eq = isDeepStrictEqual;
const lower = x => x?.toLowerCase();
export function validateFeeConfiguration(config) {
  check(config && Object.keys(config).sort().join() === Object.keys(SELECTED_FEES).sort().join()
    && config.type === 'eip1559' && config.maxFeePerGas === SELECTED_FEES.maxFeePerGas
    && config.maxPriorityFeePerGas === SELECTED_FEES.maxPriorityFeePerGas && config.gas === SELECTED_FEES.gas
    && config.chainId === 31337 && eq(config.accessList, []), 'frozen EIP-1559 fee configuration mismatch');
  return config;
}
export function effectivePrice(config, baseFee) {
  validateFeeConfiguration(config);
  check(typeof baseFee === 'bigint' && baseFee >= 0n && baseFee <= BigInt(config.maxFeePerGas), 'incompatible actual base fee');
  const cap = BigInt(config.maxFeePerGas), tip = BigInt(config.maxPriorityFeePerGas);
  return baseFee + (tip < cap-baseFee ? tip : cap-baseFee);
}
export function feeFields(tx, config) {
  validateFeeConfiguration(config);
  check(tx.type === config.type && tx.gas === BigInt(config.gas) && tx.chainId === config.chainId
    && tx.maxFeePerGas === BigInt(config.maxFeePerGas) && tx.maxPriorityFeePerGas === BigInt(config.maxPriorityFeePerGas)
    && eq(tx.accessList ?? [], []), 'actual signed/mined EIP-1559 fields mismatch');
  return { type: tx.type, gas: String(tx.gas), chainId: tx.chainId, maxFeePerGas: String(tx.maxFeePerGas),
    maxPriorityFeePerGas: String(tx.maxPriorityFeePerGas), accessList: tx.accessList ?? [], nonce: tx.nonce,
    to: lower(tx.to), data: tx.data ?? tx.input ?? '0x', value: String(tx.value ?? 0n) };
}
export function validateSignedFees(serialized, config, expected) {
  check(serialized.startsWith('0x02'), 'selected action must be type 2');
  const tx = parseTransaction(serialized);
  check(tx.gasPrice === undefined, 'legacy gasPrice forbidden in selected action');
  const fields = feeFields(tx,config);
  check(fields.nonce === expected.nonce && fields.to === lower(expected.to) && fields.data === expected.data
    && fields.value === '0', 'signed transaction inputs/nonce mismatch');
  return { serialized, transaction_hash: keccak256(serialized), fields };
}
export async function prepareFrozenEIP1559({ account, publicClient, transaction, config, expectedBaseFee, mark = () => {} }) {
  validateFeeConfiguration(config);
  const [nonce,parent,pending] = await Promise.all([publicClient.getTransactionCount({address:account.address,blockTag:'pending'}),
    publicClient.getBlock({blockTag:'latest'}),publicClient.getBlock({blockTag:'pending'})]);
  check(pending.number === parent.number+1n && pending.parentHash === parent.hash, 'fee preflight parent/block mismatch');
  check(pending.baseFeePerGas === BigInt(expectedBaseFee), 'frozen next-block base fee mismatch');
  effectivePrice(config,pending.baseFeePerGas);
  mark("signing_start");
  const serialized = await account.signTransaction({ type:'eip1559',chainId:config.chainId,nonce,gas:BigInt(config.gas),
    maxFeePerGas:BigInt(config.maxFeePerGas),maxPriorityFeePerGas:BigInt(config.maxPriorityFeePerGas),accessList:[],
    to:transaction.to,data:transaction.calldata,value:0n });
  mark("signing_end");
  const signed = validateSignedFees(serialized,config,{nonce,to:transaction.to,data:transaction.calldata});
  const signer = lower(await recoverTransactionAddress({serializedTransaction:serialized}));
  check(signer === lower(account.address), 'signed transaction sender mismatch');
  return { serialized, outerNonce:nonce, fee_preflight:{configuration:structuredClone(config),signed,signer,
    parent_hash:parent.hash,pending_number:String(pending.number),pending_base_fee_wei:String(pending.baseFeePerGas)} };
}
export function validateFeeObservation({ config, signed, transaction, receipt, block, expected }) {
  const submitted = validateSignedFees(signed.serialized,config,expected);
  check(eq(submitted,signed), 'signed fee evidence mismatch');
  const mined = feeFields(transaction,config);
  check(mined.nonce === expected.nonce && mined.to === lower(expected.to) && mined.data === expected.data
    && mined.value === '0' && lower(transaction.from) === lower(expected.from), 'mined selected transaction inputs mismatch');
  check(transaction.hash === signed.transaction_hash && receipt.transactionHash === signed.transaction_hash
    && transaction.blockHash === block.hash && receipt.blockHash === block.hash
    && transaction.blockNumber === block.number && receipt.blockNumber === block.number && receipt.type === 'eip1559', 'typed transaction/receipt block identity mismatch');
  check(block.baseFeePerGas === BigInt(expected.baseFeePerGas), 'mined base fee differs from freeze');
  const price = effectivePrice(config,block.baseFeePerGas);
  check(receipt.effectiveGasPrice === price && (transaction.gasPrice === undefined || transaction.gasPrice === price), 'actual effective transaction fee mismatch');
  return { mined_fields:mined, mined_from:lower(transaction.from), transaction_hash:transaction.hash,
    block:{number:String(block.number),hash:block.hash,parentHash:block.parentHash,baseFeePerGas:String(block.baseFeePerGas)},
    effective_gas_price_wei:String(price), realized_priority_fee_wei:String(price-block.baseFeePerGas), receipt_type:receipt.type };
}
// Revalidate normalized evidence without querying a provider, including signed bytes.
export function validateFeeEvidence(e,config,{transaction,receipt,preEnvironment,postEnvironment}) {
  validateFeeConfiguration(config);
  check(e && eq(e.configuration,config) && e.signer === transaction.from, 'missing/mismatched frozen fee evidence');
  const signed = validateSignedFees(e.signed.serialized,config,{nonce:transaction.nonce,to:transaction.to,data:transaction.data});
  check(eq(signed,e.signed) && signed.transaction_hash === receipt.transactionHash, 'submitted fee/receipt binding mismatch');
  const m=e.observed;
  check(m && eq(m.mined_fields,signed.fields) && m.mined_from === transaction.from && m.transaction_hash === receipt.transactionHash
    && m.block.hash === postEnvironment.hash && m.block.parentHash === preEnvironment.hash
    && m.block.number === String(postEnvironment.number) && m.block.baseFeePerGas === postEnvironment.baseFeePerGas
    && e.parent_hash === preEnvironment.hash && e.pending_number === String(postEnvironment.number)
    && e.pending_base_fee_wei === postEnvironment.baseFeePerGas && m.receipt_type === 'eip1559' && receipt.type === 'eip1559', 'incomplete/mismatched mined fee evidence');
  const price=effectivePrice(config,BigInt(postEnvironment.baseFeePerGas));
  check(m.effective_gas_price_wei === String(price) && String(receipt.effectiveGasPrice) === String(price)
    && m.realized_priority_fee_wei === String(price-BigInt(postEnvironment.baseFeePerGas)), 'receipt/base fee arithmetic mismatch');
  return true;
}
