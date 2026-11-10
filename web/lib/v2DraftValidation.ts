import { isAddress } from "viem";
import { parseUint256, PolicyModule } from "./intentV2.ts";
export type DraftFields = { module: number; callTarget: string; primary: string; secondary: string; auxiliary: string; recipient: string; calldata: string; secondTarget: string; secondCalldata: string; maximum: string; minimum: string; tokenId: string; selector: string; chainId: number; agent: string };
export function validateV2Draft(input: DraftFields): void {
  const address = (value: string, field: string) => {
    if (!isAddress(value, { strict: true }) || /^0x0{40}$/i.test(value)) throw new Error(`${field} must be a valid nonzero address`);
  };
  const hex = (value: string, field: string) => {
    if (!/^0x(?:[a-fA-F0-9]{2})*$/.test(value)) throw new Error(`${field} must contain complete hex bytes`);
  };
  if (!Number.isInteger(input.module) || input.module < 0 || input.module > 11) throw new Error("Unknown policy module");
  if (!Number.isSafeInteger(input.chainId) || input.chainId <= 0) throw new Error("Chain ID must be a positive safe integer");
  address(input.agent, "Agent"); address(input.callTarget, "Call target"); hex(input.calldata, "Calldata");
  parseUint256(input.maximum, "Maximum"); parseUint256(input.minimum, "Minimum");
  if (input.module !== PolicyModule.Administration && (input.module !== PolicyModule.Batch || input.primary !== "")) address(input.primary, "Primary token");
  if ([PolicyModule.Swap, PolicyModule.Approval, PolicyModule.YieldRebalance, PolicyModule.NftPurchase].includes(input.module as 1 | 2 | 6 | 10)) address(input.secondary, "Secondary address");
  if (input.module === PolicyModule.Administration && input.secondary !== "") address(input.secondary, "Approved address");
  if (input.module === PolicyModule.YieldRebalance) address(input.auxiliary, "Destination vault");
  if (![PolicyModule.Approval, PolicyModule.YieldRebalance, PolicyModule.Administration].includes(input.module as 2 | 6 | 11)) address(input.recipient, "Recipient");
  if (input.module === PolicyModule.NftPurchase) parseUint256(input.tokenId, "Token ID");
  if (input.module === PolicyModule.Administration && !/^0x[0-9a-fA-F]{8}$/.test(input.selector)) throw new Error("Selector must contain exactly four bytes");
  if (input.module === PolicyModule.Batch && input.secondTarget !== "") { address(input.secondTarget, "Second target"); hex(input.secondCalldata, "Second calldata"); }
}
