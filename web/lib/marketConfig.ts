import { isAddress, type Address } from "viem";

export const BASE_SEPOLIA_CHAIN_ID = 84532;
export const LOCAL_FOUNDRY_CHAIN_ID = 31337;
export const UNISWAP_V3_DEFAULT_FEE = 3000;

export type MarketToken = Readonly<{ symbol: "WETH" | "USDC"; address?: Address; decimals: 18 | 6 }>;
export type UniswapV3MarketConfig = Readonly<{
  chainId: number;
  label: string;
  router?: Address;
  publishedRouter?: Address;
  routerNote: string;
  tokenIn: MarketToken;
  tokenOut: MarketToken;
  defaultFee: number;
}>;

export type LocalMarketAddresses = Readonly<{ router?: string; weth?: string; usdc?: string; baseSepoliaRouter?: string }>;

const asAddress = (value?: string): Address | undefined =>
  value && isAddress(value, { strict: true }) ? value : undefined;

const localAddresses: LocalMarketAddresses = {
  router: process.env.NEXT_PUBLIC_LOCAL_UNISWAP_V3_ROUTER,
  weth: process.env.NEXT_PUBLIC_LOCAL_WETH_ADDRESS,
  usdc: process.env.NEXT_PUBLIC_LOCAL_USDC_ADDRESS,
  baseSepoliaRouter: process.env.NEXT_PUBLIC_BASE_SEPOLIA_EXACT_INPUT_SINGLE_ROUTER,
};

export function getUniswapV3MarketConfig(
  chainId: number,
  local: LocalMarketAddresses = localAddresses,
): UniswapV3MarketConfig | undefined {
  if (chainId === BASE_SEPOLIA_CHAIN_ID) {
    return {
      chainId,
      label: "Base Sepolia testnet",
      router: asAddress(local.baseSepoliaRouter),
      publishedRouter: "0x94cC0AaC535CCDB3C01d6787D6413C739ae12bc4",
      routerNote: "The published SwapRouter02 uses a different exactInputSingle tuple. Set NEXT_PUBLIC_BASE_SEPOLIA_EXACT_INPUT_SINGLE_ROUTER to an eight-field router before signing.",
      tokenIn: { symbol: "WETH", address: "0x4200000000000000000000000000000000000006", decimals: 18 },
      tokenOut: { symbol: "USDC", address: "0x036CbD53842c5426634e7929541eC2318f3dCF7e", decimals: 6 },
      defaultFee: UNISWAP_V3_DEFAULT_FEE,
    };
  }
  if (chainId === LOCAL_FOUNDRY_CHAIN_ID) {
    return {
      chainId,
      label: "Local Foundry verification",
      router: asAddress(local.router),
      routerNote: "Configure the local eight-field exactInputSingle router and test tokens explicitly.",
      tokenIn: { symbol: "WETH", address: asAddress(local.weth), decimals: 18 },
      tokenOut: { symbol: "USDC", address: asAddress(local.usdc), decimals: 6 },
      defaultFee: UNISWAP_V3_DEFAULT_FEE,
    };
  }
  return undefined;
}
