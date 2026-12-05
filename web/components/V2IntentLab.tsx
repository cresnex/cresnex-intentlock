"use client";

import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import {
  decodeFunctionData,
  encodeAbiParameters,
  encodeFunctionData,
  isAddress,
  keccak256,
  parseAbi,
  parseAbiParameters,
  stringToHex,
  type Address,
  type Hex,
} from "viem";
import { useAccount, useChainId, usePublicClient, useSignTypedData, useWriteContract } from "wagmi";
import { accountV2Abi, accountV2Address } from "@/lib/contracts";
import {
  hashCallsV2,
  hashPolicyV2,
  intentTypesV2,
  parsePackageV2,
  PolicyModule,
  policyModuleNames,
  stringifyPackageV2,
  type AssetConstraint,
  type PolicyV2,
  type SignedIntentPackageV2,
} from "@/lib/intentV2";
import { canUseSignedPackage, signedPackageSnapshot } from "@/lib/v2SignedPackageState";

import { validateV2Draft } from "@/lib/v2DraftValidation";
import { parseUint256 } from "@/lib/intentV2";
import { getUniswapV3MarketConfig } from "@/lib/marketConfig";
import { createUniswapV3ExactInputSingle } from "../../sdk/dist/adapters/uniswapV3.js";

const zero = "0x0000000000000000000000000000000000000000" as Address;
const uniswapV3Abi = parseAbi([
  "function exactInputSingle((address tokenIn,address tokenOut,uint24 fee,address recipient,uint256 deadline,uint256 amountIn,uint256 amountOutMinimum,uint160 sqrtPriceLimitX96) params) payable returns (uint256 amountOut)",
]);
const swapRouter02Abi = parseAbi([
  "function exactInputSingle((address tokenIn,address tokenOut,uint24 fee,address recipient,uint256 amountIn,uint256 amountOutMinimum,uint160 sqrtPriceLimitX96) params) payable returns (uint256 amountOut)",
]);
const erc20ReadAbi = parseAbi([
  "function balanceOf(address account) view returns (uint256)",
  "function allowance(address owner,address spender) view returns (uint256)",
]);
const asAddress = (value: string) => isAddress(value) ? value : zero;
const asHex = (value: string) => /^0x([0-9a-fA-F]{2})*$/.test(value) ? value as Hex : "0x";
const asBytes4 = (value: string) => /^0x[0-9a-fA-F]{8}$/.test(value) ? value as Hex : "0x00000000";
const number = (value: string) => parseUint256(value, "Amount");
const id = (label: string, nonce: bigint) => keccak256(stringToHex(`${label}:${nonce}`));

const violationNames = [
  "None", "Maximum spend exceeded", "Minimum output not met", "Wrong recipient",
  "Allowance exceeded", "Unauthorized call", "Call order mismatch", "Protected asset loss",
  "NFT not received", "Payment period violation", "Administration value out of range",
  "Policy module failure", "Native spend exceeded",
];

function explainError(error: unknown): string {
  const message = error instanceof Error ? error.message : String(error);
  const known = [
    ["UnauthorizedAgent", "The connected wallet is not the signed, registered agent."],
    ["AgentQuarantined", "The signed agent is quarantined."],
    ["WrongChain", "The package is signed for a different chain."],
    ["NonceAlreadyUsed", "This nonce has already been consumed or cancelled."],
    ["IntentExpired", "The signed validity window has expired."],
    ["CallsHashMismatch", "The calls no longer match the owner-signed package."],
    ["PolicyHashMismatch", "The policy no longer matches the owner-signed package."],
    ["InvalidOwnerSignature", "The signature is not from the current account owner."],
    ["InvalidPolicy", "The policy shape is malformed or internally inconsistent."],
  ] as const;
  return known.find(([needle]) => message.includes(needle))?.[1] ?? message.split("\n")[0];
}

export function V2IntentLab() {
  const { address: wallet } = useAccount();
  const chainId = useChainId();
  const client = usePublicClient();
  const signer = useSignTypedData();
  const writer = useWriteContract();
  const fileRef = useRef<HTMLInputElement>(null);
  const [module, setModule] = useState<PolicyModule>(PolicyModule.Transfer);
  const [agent, setAgent] = useState("");
  const [callTarget, setCallTarget] = useState("");
  const [primary, setPrimary] = useState("");
  const [secondary, setSecondary] = useState("");
  const [auxiliary, setAuxiliary] = useState("");
  const [recipient, setRecipient] = useState("");
  const [calldata, setCalldata] = useState("0x");
  const [secondTarget, setSecondTarget] = useState("");
  const [secondCalldata, setSecondCalldata] = useState("0x");
  const [maximum, setMaximum] = useState("0");
  const [minimum, setMinimum] = useState("0");
  const [tokenId, setTokenId] = useState("0");
  const [nftStandard, setNftStandard] = useState<1 | 2>(1);
  const [selector, setSelector] = useState("0x00000000");
  const [uniswapPreset, setUniswapPreset] = useState(false);
  const [swapAmountIn, setSwapAmountIn] = useState("500000000000000");
  const [swapAmountOutMinimum, setSwapAmountOutMinimum] = useState("1000");
  const [swapFee, setSwapFee] = useState("3000");
  const [swapDeadline, setSwapDeadline] = useState("");
  const [swapScenario, setSwapScenario] = useState<"compliant" | "excessive-input" | "wrong-recipient">("compliant");
  const [packageValue, setPackageValue] = useState<SignedIntentPackageV2 | null>(null);
  const [signatureStale, setSignatureStale] = useState(false);
  const [status, setStatus] = useState("");
  const [nonce, setNonce] = useState(() => BigInt(Date.now()));

  const draft = useMemo(() => {
    try {
    validateV2Draft({ module, callTarget, primary, secondary, auxiliary, recipient, calldata, secondTarget, secondCalldata, maximum, minimum, tokenId, selector, chainId, agent });
    const account = accountV2Address ?? zero;
    const receiver = asAddress(recipient);
    const target = asAddress(callTarget);
    const token = asAddress(primary);
    const other = asAddress(secondary);
    const aux = asAddress(auxiliary);
    const max = number(maximum);
    const min = number(minimum);
    const asset = (
      assetToken: Address,
      maxSpend: bigint,
      assetRecipient: Address,
      minReceive: bigint,
    ): AssetConstraint => ({ token: assetToken, maxSpend, recipient: assetRecipient, minReceive, minFinalBalance: 0n });
    let assets: AssetConstraint[] = [];
    let allowances: PolicyV2["allowances"] = [];
    let moduleData: Hex = "0x";
    let generatedCallData = asHex(calldata);

    if (module === PolicyModule.Swap && uniswapPreset) {
      const routerVersion = getUniswapV3MarketConfig(chainId)?.routerVersion ?? "swapRouter";
      const generated = createUniswapV3ExactInputSingle({
        account,
        router: target,
        tokenIn: token,
        tokenOut: other,
        recipient: receiver,
        fee: Number(swapFee),
        deadline: number(swapDeadline),
        amountIn: number(swapAmountIn),
        amountOutMinimum: number(swapAmountOutMinimum),
        maxAmountIn: max,
        minAmountOut: min,
        routerVersion,
      });
      assets = [...generated.policy.assets];
      allowances = [...generated.policy.allowances];
      moduleData = generated.policy.moduleData;
      generatedCallData = generated.call.data;
      if (swapScenario !== "compliant") {
        const abi = routerVersion === "swapRouter02" ? swapRouter02Abi : uniswapV3Abi;
        const decoded = decodeFunctionData({ abi, data: generatedCallData });
        const [params] = decoded.args;
        const invalidParams = swapScenario === "excessive-input"
          ? { ...params, amountIn: max + 1n }
          : { ...params, recipient: receiver.toLowerCase() === account.toLowerCase() ? (wallet ?? zero) : account };
        generatedCallData = encodeFunctionData({ abi, functionName: "exactInputSingle", args: [invalidParams] });
      }
    } else if (module === PolicyModule.Transfer) {
      assets = [asset(token, max, receiver, 0n)];
      moduleData = encodeAbiParameters(
        parseAbiParameters("address,address,uint256,bool,address,bytes4"),
        [token, receiver, max, false, token, "0xa9059cbb"],
      );
    } else if (module === PolicyModule.Swap) {
      assets = [asset(token, max, account, 0n), asset(other, 0n, receiver, min)];
      allowances = [{ token, spender: target, maxFinalAllowance: 0n }];
      moduleData = encodeAbiParameters(parseAbiParameters("address,address,address,address"), [target, token, other, receiver]);
    } else if (module === PolicyModule.Approval) {
      allowances = [{ token, spender: other, maxFinalAllowance: min }];
      moduleData = encodeAbiParameters(parseAbiParameters("address,address,uint256,bool"), [token, other, max, false]);
    } else if (module === PolicyModule.DeFiDeposit) {
      assets = [asset(token, max, account, 0n), asset(target, 0n, receiver, min)];
      allowances = [{ token, spender: target, maxFinalAllowance: 0n }];
      moduleData = encodeAbiParameters(
        parseAbiParameters("address,address,address,uint256,uint256,uint256"),
        [target, token, receiver, max, min, 0n],
      );
    } else if (module === PolicyModule.DeFiWithdrawal) {
      assets = [asset(target, max, account, 0n), asset(token, 0n, receiver, min)];
      moduleData = encodeAbiParameters(
        parseAbiParameters("address,address,address,uint256,uint256"),
        [target, token, receiver, max, min],
      );
    } else if (module === PolicyModule.YieldRebalance) {
      const vaults = [target, aux];
      assets = [asset(token, max, account, 0n), asset(target, max, account, 0n), asset(aux, max, account, 0n)];
      moduleData = encodeAbiParameters(
        parseAbiParameters("address,address,bytes32,uint256,uint256"),
        [
          token,
          other,
          keccak256(encodeAbiParameters(parseAbiParameters("uint256,address[]"), [2n, vaults])),
          max,
          min,
        ],
      );
    } else if (module === PolicyModule.TreasuryPayment) {
      assets = [asset(token, max, receiver, 0n)];
      moduleData = encodeAbiParameters(
        parseAbiParameters("address,address,uint256,bytes32,bytes32,uint48,uint256"),
        [token, receiver, max, id("treasury", nonce), id("budget", nonce), 86400, max],
      );
    } else if (module === PolicyModule.Payroll) {
      assets = [asset(token, max, receiver, 0n)];
      const now = Math.floor(Date.now() / 1000);
      moduleData = encodeAbiParameters(
        parseAbiParameters("address,address,uint256,bytes32,uint256,uint48,uint48"),
        [token, receiver, max, id("payroll", nonce), nonce, now, now + 3600],
      );
    } else if (module === PolicyModule.Subscription) {
      assets = [asset(token, max, receiver, 0n)];
      const now = Math.floor(Date.now() / 1000);
      moduleData = encodeAbiParameters(
        parseAbiParameters("bytes32,address,address,uint256,uint48,uint48,uint48,uint32"),
        [id("subscription", nonce), token, receiver, max, 3600, now, now + 86400, 24],
      );
    } else if (module === PolicyModule.NftPurchase) {
      assets = [asset(other, max, account, 0n)];
      allowances = [{ token: other, spender: target, maxFinalAllowance: 0n }];
      const nftId = number(tokenId);
      moduleData = encodeAbiParameters(
        parseAbiParameters("address,address,uint256,bytes32,address,uint256,address,uint256,uint8,address,uint256,bool"),
        [target, token, nftId, keccak256(encodeAbiParameters(parseAbiParameters("uint256"), [nftId])), other, max, receiver, min || 1n, nftStandard, target, 0n, true],
      );
    } else if (module === PolicyModule.Administration) {
      moduleData = encodeAbiParameters(
        parseAbiParameters("address,bytes4,uint256,uint256,address,bytes32,uint48"),
        [target, asBytes4(selector), min, max, other, id("role", nonce), 0],
      );
    } else if (token !== zero) {
      assets = [asset(token, max, receiver, min)];
    }

    const calls = [{
      target,
      value: 0n,
      data: generatedCallData,
      operation: 0 as const,
    }];
    if (module === PolicyModule.Batch && isAddress(secondTarget)) {
      calls.push({ target: secondTarget, value: 0n, data: asHex(secondCalldata), operation: 0 });
    }
    const policy: PolicyV2 = {
      module,
      assets,
      allowances,
      nativeConstraint: { maxSpend: 0n, minFinalBalance: 0n },
      moduleData,
    };
    return { calls, policy, error: null };
    } catch (error) {
      return { calls: [], policy: { module, assets: [], allowances: [], nativeConstraint: { maxSpend: 0n, minFinalBalance: 0n }, moduleData: "0x" as Hex }, error: error instanceof Error ? error.message : "Invalid draft" };
    }
  }, [
    module, uniswapPreset, swapAmountIn, swapAmountOutMinimum, swapFee, swapDeadline, swapScenario,
    callTarget, primary, secondary, auxiliary, recipient, calldata, secondTarget, secondCalldata,
    maximum, minimum, tokenId, nftStandard, selector, nonce, chainId, agent, wallet,
  ]);

  const invalidateSignedPackage = useCallback(() => {
    if (!packageValue) return;
    setPackageValue(null);
    setSignatureStale(true);
    setStatus("SIGNATURE STALE — RE-SIGN REQUIRED");
  }, [packageValue]);

  // Owner, chain, and configured account are signed manifest fields even though
  // they are provided by the wallet/configuration rather than a text input.
  useEffect(() => {
    if (!packageValue) return;
    if (
      !wallet || !accountV2Address
      || packageValue.manifest.owner.toLowerCase() !== wallet.toLowerCase()
      || packageValue.manifest.account.toLowerCase() !== accountV2Address.toLowerCase()
      || packageValue.manifest.chainId !== BigInt(chainId)
    ) {
      setPackageValue(null);
      setSignatureStale(true);
      setStatus("SIGNATURE STALE — RE-SIGN REQUIRED");
    }
  }, [chainId, packageValue, wallet]);

  const packageUsable = canUseSignedPackage(packageValue, signatureStale);
  const signedSnapshot = packageValue ? signedPackageSnapshot(packageValue) : null;

  async function sign() {
    if (!wallet || !accountV2Address || !isAddress(agent) || draft.error) { setStatus(draft.error ?? "Connect an owner wallet and configure the account"); return; }
    const now = Math.floor(Date.now() / 1000);
    let validUntil = now + 3600;
    if (module === PolicyModule.Swap && uniswapPreset
      && getUniswapV3MarketConfig(chainId)?.routerVersion === "swapRouter02") {
      const deadline = number(swapDeadline);
      if (deadline <= BigInt(now) || deadline > (1n << 48n) - 1n) {
        setStatus("SwapRouter02 deadline must be in the future and fit the signed uint48 validity window.");
        return;
      }
      validUntil = Number(deadline);
    }
    const manifest = {
      version: 2 as const,
      account: accountV2Address,
      owner: wallet,
      agent,
      chainId: BigInt(chainId),
      callsHash: hashCallsV2(draft.calls),
      policyHash: hashPolicyV2(draft.policy),
      nonce,
      validAfter: now,
      validUntil,
      allowBatch: draft.calls.length > 1,
      evidenceMode: 1 as const,
    };
    try {
      const ownerSignature = await signer.signTypedDataAsync({
        domain: { name: "Cresnex IntentLock", version: "2", chainId, verifyingContract: accountV2Address },
        types: intentTypesV2,
        primaryType: "IntentManifest",
        message: manifest,
      });
      const result: SignedIntentPackageV2 = {
        schemaVersion: 2,
        moduleName: policyModuleNames[module],
        manifest,
        calls: draft.calls,
        policy: draft.policy,
        ownerSignature,
      };
      setPackageValue(result);
      setSignatureStale(false);
      setStatus("Owner signature created. Simulate before submission.");
    } catch (error) {
      setStatus(explainError(error));
    }
  }

  async function simulate() {
    if (!packageValue || !packageUsable || !client || !accountV2Address) {
      setStatus("SIGNATURE STALE — RE-SIGN REQUIRED");
      return;
    }
    try {
      if (packageValue.policy.module === PolicyModule.Swap && packageValue.calls.length === 1) {
        const call = packageValue.calls[0];
        const inputAsset = packageValue.policy.assets.find((asset) => asset.maxSpend > 0n);
        const isRouter02 = call.data.startsWith("0x04e45aaf");
        const isClassicRouter = call.data.startsWith("0x414bf389");
        if (inputAsset && (isRouter02 || isClassicRouter)) {
          const abi = isRouter02 ? swapRouter02Abi : uniswapV3Abi;
          const decoded = decodeFunctionData({ abi, data: call.data });
          const amountIn = decoded.args[0].amountIn;
          const allowance = packageValue.policy.allowances.find(
            (item) => item.token.toLowerCase() === inputAsset.token.toLowerCase()
              && item.spender.toLowerCase() === call.target.toLowerCase(),
          );
          const [balance, routerAllowance] = await Promise.all([
            client.readContract({ address: inputAsset.token, abi: erc20ReadAbi, functionName: "balanceOf", args: [accountV2Address] }),
            client.readContract({ address: inputAsset.token, abi: erc20ReadAbi, functionName: "allowance", args: [accountV2Address, call.target] }),
          ]);
          const blockers: string[] = [];
          if (balance < amountIn) blockers.push(`V2 account balance is ${balance} base units; swap requires ${amountIn}. Fund the account with the input token.`);
          if (routerAllowance < amountIn) blockers.push(`SwapRouter allowance is ${routerAllowance} base units; swap requires ${amountIn}. Approve only the exact input amount before swapping.`);
          if (blockers.length) {
            setStatus(`Swap preflight blocked: ${blockers.join(" ")}`);
            return;
          }
          if (allowance && allowance.maxFinalAllowance === 0n && routerAllowance !== amountIn) {
            setStatus("Swap preflight blocked: the signed policy requires router allowance to be zero after execution. Approve exactly amountIn so the swap consumes it fully.");
            return;
          }
        }
      }
      const [onchainCallsHash, onchainPolicyHash] = await Promise.all([
        client.readContract({
          address: accountV2Address,
          abi: accountV2Abi,
          functionName: "hashCalls",
          args: [packageValue.calls],
        }),
        client.readContract({
          address: accountV2Address,
          abi: accountV2Abi,
          functionName: "hashPolicy",
          args: [packageValue.policy],
        }),
      ]);
      if (onchainCallsHash !== packageValue.manifest.callsHash || onchainPolicyHash !== packageValue.manifest.policyHash) {
        throw new Error("Local SDK hashes disagree with the configured contract");
      }
      const result = await client.simulateContract({
        account: packageValue.manifest.agent,
        address: accountV2Address,
        abi: accountV2Abi,
        functionName: "executeIntent",
        args: [packageValue.manifest, packageValue.calls, packageValue.policy, packageValue.ownerSignature],
      });
      const predicted = result.result as readonly [boolean, Hex];
      setStatus(predicted[0]
        ? "Contract hashes match the SDK. Simulation predicts a committed execution."
        : `Contract hashes match the SDK. Simulation predicts containment or target failure: ${predicted[1]}`);
    } catch (error) {
      setStatus(`Simulation blocked: ${explainError(error)}`);
    }
  }

  function execute() {
    if (!packageValue || !packageUsable || !accountV2Address) {
      setStatus("SIGNATURE STALE — RE-SIGN REQUIRED");
      return;
    }
    writer.writeContract({
      address: accountV2Address,
      abi: accountV2Abi,
      functionName: "executeIntent",
      args: [packageValue.manifest, packageValue.calls, packageValue.policy, packageValue.ownerSignature],
    });
  }

  function download() {
    if (!packageValue) return;
    const blob = new Blob([stringifyPackageV2(packageValue)], { type: "application/json" });
    const link = document.createElement("a");
    link.href = URL.createObjectURL(blob);
    link.download = `cresnex-intent-v2-${packageValue.manifest.nonce}.json`;
    link.click();
    URL.revokeObjectURL(link.href);
  }

  function loadUniswapPreset() {
    const market = getUniswapV3MarketConfig(chainId);
    invalidateSignedPackage();
    setModule(PolicyModule.Swap);
    setUniswapPreset(true);
    setCallTarget(market?.router ?? "");
    setPrimary(market?.tokenIn.address ?? "");
    setSecondary(market?.tokenOut.address ?? "");
    setRecipient(wallet ?? "");
    setMaximum("1000000000000000");
    setMinimum("1000");
    setSwapAmountIn("500000000000000");
    setSwapAmountOutMinimum("1000");
    setSwapFee(String(market?.defaultFee ?? 3000));
    setSwapDeadline(String(Math.floor(Date.now() / 1000) + 900));
    setSwapScenario("compliant");
    setCalldata("0x");
    setStatus(market?.router
      ? `${market.label} Uniswap V3 preset loaded. Verify the router and token addresses before signing.`
      : `${market?.label ?? "Unsupported network"}: configure the local router and token addresses.`);
  }

  async function importFile(file?: File) {
    if (!file) return;
    try {
      setPackageValue(parsePackageV2(await file.text()));
      setSignatureStale(false);
      setStatus("Package imported and hashes verified locally.");
    } catch (error) {
      setPackageValue(null);
      setSignatureStale(true);
      setStatus(`Import rejected: ${explainError(error)}`);
    }
  }

  const configured = Boolean(accountV2Address);
  const marketConfig = getUniswapV3MarketConfig(chainId);
  const canSign = configured && wallet && !draft.error;
  const canExecute = Boolean(
    packageUsable && packageValue && wallet?.toLowerCase() === packageValue.manifest.agent.toLowerCase(),
  );

  return (
    <section className="panel builder" id="v2-builder">
      <div className="panel-number">V2 / POLICY SDK</div>
      <div className="eyebrow">Phase 5 research lab</div>
      <h2>Build, verify, and simulate v2</h2>
      <p className="muted">Every package binds complete calls and policy bytes. Imported JSON is rejected if either canonical hash differs.</p>
      {!configured && <p className="error-note">Connect a verified V2 deployment before signing or submitting packages. See the deployment setup panel above for the required public configuration.</p>}
      <div className="policy">
        <span>Market verification network <strong>{marketConfig?.label ?? `Unsupported chain ${chainId}`}</strong></span>
        <span>Router format <strong>{marketConfig?.routerVersion === "swapRouter02" ? "SwapRouter02 · 0x04e45aaf · outer intent deadline" : "SwapRouter · 0x414bf389 · tuple deadline"}</strong></span>
        <span>Exact call target <strong>{marketConfig?.router ?? "Configure a local router"}</strong></span>
        <span>Token pair <strong>{marketConfig?.tokenIn.address ?? "WETH address required"} → {marketConfig?.tokenOut.address ?? "USDC address required"}</strong></span>
      </div>
      <div className="control-row">
        <button onClick={loadUniswapPreset}>Load Uniswap V3 Exact-Input Swap preset</button>
      </div>
      <div className="form-grid">
        <label>Policy module<select value={module} onChange={(event) => { invalidateSignedPackage(); setUniswapPreset(false); setModule(Number(event.target.value) as PolicyModule); }}>
          {policyModuleNames.map((name, index) => <option key={name} value={index}>{index} · {name}</option>)}
        </select></label>
        <label>Signed agent<input value={agent} onChange={(event) => { invalidateSignedPackage(); setAgent(event.target.value); }} placeholder="0x…" /></label>
        <label>Exact call target<input value={callTarget} onChange={(event) => { invalidateSignedPackage(); setCallTarget(event.target.value); }} placeholder="router, vault, marketplace, admin…" /></label>
        <label>Primary asset / collection<input value={primary} onChange={(event) => { invalidateSignedPackage(); setPrimary(event.target.value); }} placeholder="0x…" /></label>
        <label>Secondary asset / oracle / approved address<input value={secondary} onChange={(event) => { invalidateSignedPackage(); setSecondary(event.target.value); }} placeholder="0x…" /></label>
        <label>Auxiliary vault / spender<input value={auxiliary} onChange={(event) => { invalidateSignedPackage(); setAuxiliary(event.target.value); }} placeholder="0x…" /></label>
        <label>Recipient / beneficiary<input value={recipient} onChange={(event) => { invalidateSignedPackage(); setRecipient(event.target.value); }} placeholder="0x…" /></label>
        <label>Maximum<input value={maximum} onChange={(event) => { invalidateSignedPackage(); setMaximum(event.target.value); }} inputMode="numeric" /></label>
        <label>Minimum / exact boolean<input value={minimum} onChange={(event) => { invalidateSignedPackage(); setMinimum(event.target.value); }} inputMode="numeric" /></label>
        {module === PolicyModule.Swap && uniswapPreset && <>
          <label>Uniswap amountIn (token base units)<input value={swapAmountIn} onChange={(event) => { invalidateSignedPackage(); setSwapAmountIn(event.target.value); }} inputMode="numeric" /></label>
          <label>Calldata amountOutMinimum (token base units)<input value={swapAmountOutMinimum} onChange={(event) => { invalidateSignedPackage(); setSwapAmountOutMinimum(event.target.value); }} inputMode="numeric" /></label>
          <label>Fee tier<select value={swapFee} onChange={(event) => { invalidateSignedPackage(); setSwapFee(event.target.value); }}>
            <option value="500">500 · 0.05%</option><option value="3000">3000 · 0.3%</option><option value="10000">10000 · 1%</option>
          </select></label>
          <label>Swap deadline (Unix seconds)<input value={swapDeadline} onChange={(event) => { invalidateSignedPackage(); setSwapDeadline(event.target.value); }} inputMode="numeric" /></label>
          <label>Verification scenario<select value={swapScenario} onChange={(event) => { invalidateSignedPackage(); setSwapScenario(event.target.value as typeof swapScenario); }}>
            <option value="compliant">Compliant swap</option>
            <option value="excessive-input">Out of bounds · amountIn exceeds policy</option>
            <option value="wrong-recipient">Mismatch · recipient differs from policy</option>
          </select></label>
        </>}
        {module === PolicyModule.NftPurchase && <>
          <label>Token ID<input value={tokenId} onChange={(event) => { invalidateSignedPackage(); setTokenId(event.target.value); }} /></label>
          <label>NFT standard<select value={nftStandard} onChange={(event) => { invalidateSignedPackage(); setNftStandard(Number(event.target.value) as 1 | 2); }}>
            <option value={1}>ERC-721</option><option value={2}>ERC-1155</option>
          </select></label>
        </>}
        {module === PolicyModule.Administration && <label>Admin selector<input value={selector} onChange={(event) => { invalidateSignedPackage(); setSelector(event.target.value); }} placeholder="0x…" /></label>}
        <label className="wide">Complete calldata<input value={module === PolicyModule.Swap && uniswapPreset ? draft.calls[0]?.data ?? "0x" : calldata} readOnly={module === PolicyModule.Swap && uniswapPreset} onChange={(event) => { invalidateSignedPackage(); setCalldata(event.target.value); }} /></label>
        {module === PolicyModule.Batch && <>
          <label>Second target<input value={secondTarget} onChange={(event) => { invalidateSignedPackage(); setSecondTarget(event.target.value); }} /></label>
          <label>Second calldata<input value={secondCalldata} onChange={(event) => { invalidateSignedPackage(); setSecondCalldata(event.target.value); }} /></label>
        </>}
      </div>
      <div className="policy">
        <span>{signedSnapshot ? "Signed calls hash" : "Draft calls hash"} <strong>{(signedSnapshot?.callsHash ?? hashCallsV2(draft.calls)).slice(0, 12)}…</strong></span>
        <span>{signedSnapshot ? "Signed policy hash" : "Draft policy hash"} <strong>{(signedSnapshot?.policyHash ?? hashPolicyV2(draft.policy)).slice(0, 12)}…</strong></span>
        <span>{signedSnapshot ? "Signed module" : "Draft module"} <strong>{signedSnapshot?.moduleName ?? policyModuleNames[module]}</strong></span>
      </div>
      {uniswapPreset && module === PolicyModule.Swap && <div className="policy">
        <span>{packageValue ? "Signed max input" : "Draft max input"} <strong>{maximum}</strong></span>
        <span>{packageValue ? "Signed minimum output" : "Draft minimum output"} <strong>{minimum}</strong></span>
        <span>{packageValue ? "Signed fee tier" : "Draft fee tier"} <strong>{swapFee}</strong></span>
        <span>{packageValue ? "Signed deadline" : "Draft deadline"} <strong>{swapDeadline}</strong></span>
        <span>{packageValue ? "Signed recipient" : "Draft recipient"} <strong>{recipient || "Not set"}</strong></span>
        <span>{packageValue ? "Signed router" : "Draft router"} <strong>{callTarget || "Not set"}</strong></span>
      </div>}
      <div className="control-row">
        <button onClick={() => { const wasSigned = Boolean(packageValue); invalidateSignedPackage(); setNonce(BigInt(Date.now())); setStatus(wasSigned ? "SIGNATURE STALE — RE-SIGN REQUIRED. Fresh draft nonce created." : "Fresh draft nonce created."); }}>New draft nonce</button>
        <button className="primary" disabled={!canSign || signer.isPending} onClick={sign}>Sign v2 package</button>
        <button disabled={!packageUsable} onClick={simulate}>Simulate</button>
        <button disabled={!canExecute || writer.isPending} onClick={execute}>Submit as agent</button>
        <button disabled={!packageValue} onClick={download}>Export JSON</button>
        <button onClick={() => fileRef.current?.click()}>Import JSON</button>
        <input ref={fileRef} hidden type="file" accept="application/json" onChange={(event) => importFile(event.target.files?.[0])} />
      </div>
      {draft.error && !packageValue && <p className="error-note">Draft: {draft.error}</p>}
      {signatureStale && <p className="error-note">SIGNATURE STALE — RE-SIGN REQUIRED</p>}
      {signedSnapshot && <div className="hash success"><span>SIGNED PACKAGE READY · {signedSnapshot.moduleName}</span><code>Agent {signedSnapshot.agent} · Nonce {signedSnapshot.nonce.toString()} · Calls {signedSnapshot.callsHash} · Policy {signedSnapshot.policyHash} · Target {signedSnapshot.callTarget} · Value {signedSnapshot.callValue.toString()} · Calldata {signedSnapshot.calldata} · Recipient {signedSnapshot.recipient ?? "not applicable"} · Valid {signedSnapshot.validAfter}–{signedSnapshot.validUntil}</code></div>}
      {(status || writer.error) && <p className={status.includes("blocked") || status.includes("rejected") || status.includes("containment") || status.includes("STALE") || writer.error ? "error-note" : "success-note"}>
        {writer.error ? explainError(writer.error) : status}
      </p>}
      <p className="demo-note">Violation codes are decoded as: {violationNames.slice(1).join(" · ")}. Simulation cannot predict state changes between simulation and mining.</p>
    </section>
  );
}
