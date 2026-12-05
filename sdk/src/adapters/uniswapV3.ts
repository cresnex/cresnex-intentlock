import { encodeAbiParameters, encodeFunctionData, parseAbi, parseAbiParameters, type Address } from "viem";
import { IntentLockError } from "../errors.js";
import { PolicyModule, type ExecutionCallV2, type PolicyV2 } from "../types.js";

export const exactInputSingleSelector = "0x414bf389" as const;
export const swapRouter02ExactInputSingleSelector = "0x04e45aaf" as const;

const routerAbi = parseAbi([
  "function exactInputSingle((address tokenIn,address tokenOut,uint24 fee,address recipient,uint256 deadline,uint256 amountIn,uint256 amountOutMinimum,uint160 sqrtPriceLimitX96) params) payable returns (uint256 amountOut)",
]);
const swapRouter02Abi = parseAbi([
  "function exactInputSingle((address tokenIn,address tokenOut,uint24 fee,address recipient,uint256 amountIn,uint256 amountOutMinimum,uint160 sqrtPriceLimitX96) params) payable returns (uint256 amountOut)",
]);

export type UniswapV3ExactInputSingleInput = Readonly<{
  account: Address;
  router: Address;
  tokenIn: Address;
  tokenOut: Address;
  recipient: Address;
  fee: number;
  deadline: bigint;
  amountIn: bigint;
  amountOutMinimum: bigint;
  sqrtPriceLimitX96?: bigint;
  maxAmountIn: bigint;
  minAmountOut: bigint;
  maxFinalAllowance?: bigint;
  routerVersion?: "swapRouter" | "swapRouter02";
}>;

export type UniswapV3ExactInputSingle = Readonly<{ call: ExecutionCallV2; policy: PolicyV2 }>;

const UINT24_MAX = (1 << 24) - 1;
const UINT160_MAX = (1n << 160n) - 1n;
const UINT256_MAX = (1n << 256n) - 1n;

function invalid(message: string): never {
  throw new IntentLockError("INVALID_INPUT", message);
}

export function createUniswapV3ExactInputSingle(input: UniswapV3ExactInputSingleInput): UniswapV3ExactInputSingle {
  const sqrtPriceLimitX96 = input.sqrtPriceLimitX96 ?? 0n;
  const maxFinalAllowance = input.maxFinalAllowance ?? 0n;
  if (input.tokenIn.toLowerCase() === input.tokenOut.toLowerCase()) invalid("Uniswap tokenIn and tokenOut must differ");
  if (!Number.isInteger(input.fee) || input.fee < 0 || input.fee > UINT24_MAX) invalid("Uniswap fee must fit uint24");
  if (input.deadline <= 0n || input.deadline > UINT256_MAX) invalid("Uniswap deadline must fit uint256 and be positive");
  if (input.amountIn <= 0n || input.amountIn > input.maxAmountIn || input.amountIn > UINT256_MAX) invalid("Uniswap amountIn exceeds maxAmountIn");
  if (input.amountOutMinimum < 0n || input.amountOutMinimum > UINT256_MAX || input.amountOutMinimum < input.minAmountOut) invalid("Uniswap amountOutMinimum is below minAmountOut");
  if (input.maxAmountIn <= 0n || input.maxAmountIn > UINT256_MAX || input.minAmountOut < 0n || input.minAmountOut > UINT256_MAX) invalid("Uniswap policy bounds are invalid");
  if (sqrtPriceLimitX96 < 0n || sqrtPriceLimitX96 > UINT160_MAX) invalid("Uniswap sqrtPriceLimitX96 must fit uint160");
  if (maxFinalAllowance < 0n || maxFinalAllowance > input.maxAmountIn || maxFinalAllowance > UINT256_MAX) invalid("Uniswap final allowance exceeds maxAmountIn");

  const params = {
    tokenIn: input.tokenIn,
    tokenOut: input.tokenOut,
    fee: input.fee,
    recipient: input.recipient,
    deadline: input.deadline,
    amountIn: input.amountIn,
    amountOutMinimum: input.amountOutMinimum,
    sqrtPriceLimitX96,
  } as const;
  const data = input.routerVersion === "swapRouter02"
    ? encodeFunctionData({
      abi: swapRouter02Abi,
      functionName: "exactInputSingle",
      args: [{
        tokenIn: input.tokenIn,
        tokenOut: input.tokenOut,
        fee: input.fee,
        recipient: input.recipient,
        amountIn: input.amountIn,
        amountOutMinimum: input.amountOutMinimum,
        sqrtPriceLimitX96,
      }],
    })
    : encodeFunctionData({ abi: routerAbi, functionName: "exactInputSingle", args: [params] });
  const call: ExecutionCallV2 = Object.freeze({
    target: input.router,
    value: 0n,
    data,
    operation: 0,
  });
  const policy: PolicyV2 = Object.freeze({
    module: PolicyModule.Swap,
    assets: Object.freeze([
      Object.freeze({ token: input.tokenIn, maxSpend: input.maxAmountIn, recipient: input.account, minReceive: 0n, minFinalBalance: 0n }),
      Object.freeze({ token: input.tokenOut, maxSpend: 0n, recipient: input.recipient, minReceive: input.minAmountOut, minFinalBalance: 0n }),
    ]),
    allowances: Object.freeze([
      Object.freeze({ token: input.tokenIn, spender: input.router, maxFinalAllowance }),
    ]),
    nativeConstraint: Object.freeze({ maxSpend: 0n, minFinalBalance: 0n }),
    moduleData: encodeAbiParameters(parseAbiParameters("address,address,address,address"), [
      input.router, input.tokenIn, input.tokenOut, input.recipient,
    ]),
  });
  return Object.freeze({ call, policy });
}
