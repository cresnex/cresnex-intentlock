import assert from "node:assert/strict";
import test from "node:test";
import {
  BASE_SEPOLIA_CHAIN_ID,
  LOCAL_FOUNDRY_CHAIN_ID,
  UNISWAP_V3_DEFAULT_FEE,
  getUniswapV3MarketConfig,
} from "./marketConfig.ts";

test("Base Sepolia uses the documented Uniswap V3 router and token pair", () => {
  const config = getUniswapV3MarketConfig(BASE_SEPOLIA_CHAIN_ID);
  assert.equal(config?.label, "Base Sepolia testnet");
  assert.equal(config?.router, undefined);
  assert.equal(config?.publishedRouter?.toLowerCase(), "0x94cc0aac535ccdb3c01d6787d6413c739ae12bc4");
  assert.match(config?.routerNote ?? "", /different exactInputSingle tuple/);
  assert.equal(config?.tokenIn.address?.toLowerCase(), "0x4200000000000000000000000000000000000006");
  assert.equal(config?.tokenOut.address?.toLowerCase(), "0x036cbd53842c5426634e7929541ec2318f3dcf7e");
  assert.equal(config?.defaultFee, UNISWAP_V3_DEFAULT_FEE);
});

test("Base Sepolia accepts only an explicitly configured eight-field router", () => {
  const config = getUniswapV3MarketConfig(BASE_SEPOLIA_CHAIN_ID, {
    baseSepoliaRouter: "0x0000000000000000000000000000000000000004",
  });
  assert.equal(config?.router, "0x0000000000000000000000000000000000000004");
});

test("local Foundry requires explicit router and token addresses", () => {
  const empty = getUniswapV3MarketConfig(LOCAL_FOUNDRY_CHAIN_ID, {});
  assert.equal(empty?.router, undefined);
  assert.equal(empty?.tokenIn.address, undefined);
  assert.equal(empty?.tokenOut.address, undefined);

  const configured = getUniswapV3MarketConfig(LOCAL_FOUNDRY_CHAIN_ID, {
    router: "0x0000000000000000000000000000000000000001",
    weth: "0x0000000000000000000000000000000000000002",
    usdc: "0x0000000000000000000000000000000000000003",
  });
  assert.equal(configured?.router, "0x0000000000000000000000000000000000000001");
  assert.equal(configured?.tokenIn.address, "0x0000000000000000000000000000000000000002");
  assert.equal(configured?.tokenOut.address, "0x0000000000000000000000000000000000000003");
  assert.equal(configured?.label, "Local Foundry verification");
});

test("unsupported chains do not fall back to a production router", () => {
  assert.equal(getUniswapV3MarketConfig(1), undefined);
});
