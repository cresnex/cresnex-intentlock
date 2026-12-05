import { isAddress, type Address } from "viem";

export const BASE_SEPOLIA_CHAIN_ID = 84532;
export const LOCAL_FOUNDRY_CHAIN_ID = 31337;
export const UNISWAP_V3_DEFAULT_FEE = 3000;

export type MarketToken = Readonly<{ symbol: "WETH" | "USDC"; address?: Address; decimals: 18 | 6 }>;
export type UniswapV3MarketConfig = Readonly<{
  chainId: number;
  label: string;
  router?: Address;
  routerVersion: "swapRouter" | "swapRouter02";
  tokenIn: MarketToken;
  tokenOut: MarketToken;
  defaultFee: number;
}>;

export type LocalMarketAddresses = Readonly<{ router?: string; weth?: string; usdc?: string }>;

const asAddress = (value?: string): Address | undefined =>
  value && isAddress(value, { strict: true }) ? value : undefined;

const localAddresses: LocalMarketAddresses = {
  router: process.env.NEXT_PUBLIC_LOCAL_UNISWAP_V3_ROUTER,
  weth: process.env.NEXT_PUBLIC_LOCAL_WETH_ADDRESS,
  usdc: process.env.NEXT_PUBLIC_LOCAL_USDC_ADDRESS,
};

export function getUniswapV3MarketConfig(
  chainId: number,
  local: LocalMarketAddresses = localAddresses,
): UniswapV3MarketConfig | undefined {
  if (chainId === BASE_SEPOLIA_CHAIN_ID) {
    return {
      chainId,
      label: "Base Sepolia testnet",
      router: "0x94cC0AaC535CCDB3C01d6787D6413C739ae12bc4",
      routerVersion: "swapRouter02",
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
      routerVersion: "swapRouter",
      tokenIn: { symbol: "WETH", address: asAddress(local.weth), decimals: 18 },
      tokenOut: { symbol: "USDC", address: asAddress(local.usdc), decimals: 6 },
      defaultFee: UNISWAP_V3_DEFAULT_FEE,
    };
  }
  return undefined;
}
