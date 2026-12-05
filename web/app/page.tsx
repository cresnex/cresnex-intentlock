import Image from "next/image";
import Link from "next/link";
import { ThemeToggle } from "@/components/ThemeToggle";
import { WalletButton } from "@/components/WalletButton";

const pipeline = [
  {
    number: "01",
    title: "Signed EIP-712 Intent",
    description: "Owner binds the account, target calls, policy limits, single-use nonce, and validUntil window.",
  },
  {
    number: "02",
    title: "Uniswap V3 Calldata Check",
    description: "Phase4PolicyValidator decodes classic SwapRouter (0x414bf389, 8-field) and Base Sepolia SwapRouter02 (0x04e45aaf, 7-field) exactInputSingle payloads.",
  },
  {
    number: "03",
    title: "Measured Balance Bounds",
    description: "CresnexIntentLockAccountV2 snapshots token balances around isolated execution and verifies actual spend and received output.",
  },
  {
    number: "04",
    title: "Fail-Closed Containment",
    description: "Out-of-bounds swaps revert inner router effects while recording PolicyViolation evidence and consuming the nonce.",
  },
];

export default function Home() {
  return <main className="landing-shell">
    <nav><a className="brand" href="#top"><Image className="brand-logo" src="/brand/cresnex-intentlock-logo.png" width={38} height={38} priority alt="" /><span>Cresnex <b>IntentLock</b></span></a><div className="navlinks"><a href="#architecture">Architecture</a><a href="#status">Status</a><a href="#continuity">Continuity</a></div><div className="nav-actions"><ThemeToggle /><WalletButton /><Link className="primary link nav-launch" href="/app">Open app</Link></div></nav>
    <header className="hero landing-hero" id="top"><div className="hero-backdrop" aria-hidden="true" /><div className="hero-copy"><div className="eyebrow"><span className="live-dot" />ETHGlobal Agentic Markets · Continuity Track · Uniswap V3</div><h1>Cresnex <span>IntentLock</span></h1><p>Deterministic onchain guardrails for autonomous Uniswap V3 swaps.</p><div className="hero-actions"><Link className="primary link emphasis-cta" href="/app">Open IntentLab →</Link><a className="secondary link" href="https://github.com/cresnex/cresnex-intentlock" target="_blank" rel="noreferrer">View GitHub &amp; PR #9 ↗</a></div></div></header>
    <section className="landing-section" id="architecture"><div className="section-heading"><span className="kicker">Four-step enforcement pipeline</span><h2>Signed intent in. Bounded execution out.</h2><p>IntentLock checks the signed call before execution and verifies token outcomes after the isolated router call.</p></div><div className="pipeline">{pipeline.map(({ number, title, description }) => <article className="pipeline-card" key={number}><span className="pipeline-index">{number}</span><div><strong>{title}</strong><p>{description}</p></div></article>)}</div></section>
    <section className="landing-section" id="status"><div className="section-heading"><span className="kicker">Demo scope</span><h2>Testnet and local verification</h2></div><article className="dashboard-card"><p className="status-disclosure">Research prototype · Not audited · Local Anvil demo uses MockUniswapV3Router; Base Sepolia preset targets SwapRouter02 (0x04e45aaf).</p></article></section>
    <section className="landing-section continuity-section" id="continuity"><div className="section-heading"><span className="kicker">Continuity Track boundary</span><h2>Pre-existing foundation, focused new extension</h2></div><div className="support-grid"><article className="dashboard-card continuity"><h3>Pre-existing Baseline (<code>10eb488</code> / <code>45756ab</code>)</h3><p><code>CresnexIntentLockAccount</code> (V1) and <code>CresnexIntentLockAccountV2</code> EIP-712 intent verification, single-use nonces, isolated execution, and supporting SDK, dashboard, CRE, subgraph, and x402 work.</p></article><article className="dashboard-card continuity"><h3>Added for Agentic Markets (<code>45756ab..aa7b66e</code>)</h3><p><code>Phase4PolicyValidator.sol</code> validates Uniswap V3 <code>exactInputSingle</code> calldata (lines 378–442). <code>CresnexIntentLockAccountV2.sol</code> enforces post-execution balance deltas (lines 819–842). The extension adds <code>MockUniswapV3Router</code>, 22 Foundry tests, the TypeScript SDK adapter, and V2IntentLab swap presets.</p></article></div><Link className="secondary link" href="/app">Explore the operational app</Link></section>
    <footer><a className="brand" href="#top"><Image className="brand-logo footer-logo" src="/brand/cresnex-intentlock-logo.png" width={36} height={36} alt="" /><span>Cresnex IntentLock</span></a><span>Research prototype · Testnet only · Not audited</span><Link href="/app">Open app →</Link></footer>
  </main>;
}
