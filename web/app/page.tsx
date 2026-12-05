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
    description: "Out-of-bounds swaps revert inner router effects while recording violation evidence and consuming the nonce.",
  },
];

const features = [
  ["01", "Sign intent", "Owner signs an EIP-712 execution intent."],
  ["02", "Validate swap", "Check router, tokens, recipient, and swap parameters."],
  ["03", "Verify outcomes", "Measure actual token balance changes."],
  ["04", "Contain violations", "Revert isolated execution effects and preserve security evidence."],
];

const proofs = [
  { status: "ALLOW", title: "Valid swap", detail: "Verified execution within signed bounds.", href: "/app#simulator", tone: "proof-allow" },
  { status: "BLOCK", title: "Policy violation", detail: "Out-of-bounds spend, minimum output, or recipient is stopped.", href: "/app#simulator", tone: "proof-block" },
  { status: "RECORDED", title: "Violation evidence", detail: "Persistent evidence hash and strike binding.", href: "/app#evidence", tone: "proof-info" },
  { status: "REJECTED", title: "Quarantined execution", detail: "Isolated router and token state rolls back cleanly.", href: "/app#evidence", tone: "proof-block" },
];

export default function Home() {
  return <main className="landing-shell">
    <nav><a className="brand" href="#top"><Image className="brand-logo" src="/brand/cresnex-intentlock-logo.png" width={38} height={38} priority alt="" /><span>Cresnex <b>IntentLock</b></span></a><div className="navlinks"><a href="#architecture">Architecture</a><a href="#status">Status</a><a href="#continuity">Continuity</a></div><div className="nav-actions"><ThemeToggle /><WalletButton /><Link className="primary link nav-launch" href="/app">Open app</Link></div></nav>

    <header className="hero landing-hero" id="top"><div className="hero-backdrop" aria-hidden="true" /><div className="hero-copy"><div className="eyebrow"><span className="live-dot" />01 · INTENTLOCK</div><h1>Give AI agents the freedom to trade. <span>Without giving them unlimited authority.</span></h1><p className="hero-subtitle">Deterministic execution guardrails for autonomous Uniswap V3 swaps.</p><p className="hero-positioning">IntentLock is an execution-security layer for autonomous DeFi agents. It transforms user-signed permissions into enforceable transaction constraints, validates Uniswap V3 swaps before execution, verifies actual token outcomes afterward, and contains policy violations.</p><div className="tagline-strip"><span>Signed intent</span><i>·</i><span>Policy enforcement</span><i>·</i><span>Verified execution</span></div><div className="hero-actions"><Link className="primary link emphasis-cta" href="/app">Open IntentLab →</Link><a className="secondary link" href="https://github.com/cresnex/cresnex-intentlock" target="_blank" rel="noreferrer">View GitHub &amp; PR #9 ↗</a></div></div></header>

    <section className="landing-section problem-section" id="problem"><div className="section-heading"><span className="kicker">02 · THE PROBLEM</span><h2>Authorization is not enough.</h2><p>An AI agent may receive permission to execute a swap, but that does not guarantee the actual execution respects the user&apos;s spending limits, recipient requirements, or minimum output.</p></div><article className="dashboard-card threat-card"><div className="threat-scenario"><span className="kicker">Unsafe swap scenario</span><h3>100 USDC authorized for the owner&apos;s wallet</h3><p>A prompt injection or rogue route changes the recipient to an attacker address or produces 90% slippage.</p></div><div className="threat-outcomes"><div className="threat-outcome threat-without"><span className="status-badge block">WITHOUT INTENTLOCK</span><strong>Path-only check passes</strong><p>The router call is valid, so the transaction executes and funds can be lost.</p></div><div className="threat-outcome threat-with"><span className="status-badge allow">WITH INTENTLOCK</span><strong>Signed constraints fail</strong><p>Recipient and minimum-output checks reject the call; measured output is also verified after execution. The isolated call reverts atomically, and the outer account records a violation strike and evidence hash.</p></div></div></article></section>

    <section className="landing-section solution-section"><div className="section-heading"><span className="kicker">03 · THE SOLUTION</span><h2>IntentLock enforces what the user actually authorized.</h2></div><div className="feature-grid">{features.map(([number, title, description]) => <article className="dashboard-card feature-card" key={number}><span className="pipeline-index">{number}</span><h3>{title}</h3><p>{description}</p></article>)}</div></section>

    <section className="landing-section" id="architecture"><div className="section-heading"><span className="kicker">04 · TECHNICAL ARCHITECTURE</span><h2>Four-step enforcement pipeline</h2><p>Signed intent in. Bounded execution out. Calldata is checked before the call; token deltas are checked before isolated execution can commit.</p></div><div className="pipeline">{pipeline.map(({ number, title, description }) => <article className="pipeline-card" key={number}><span className="pipeline-index">{number}</span><div><strong>{title}</strong><p>{description}</p></div></article>)}</div><div className="architecture-diagram" role="img" aria-label="Agent proposal flows through a signed intent, calldata validation, isolated Uniswap execution and balance verification. Valid results commit; violations roll back and record evidence."><div className="architecture-flow"><div className="architecture-node"><strong>Agent proposal</strong><small>Swap parameters</small></div><span className="architecture-arrow" aria-hidden="true">→</span><div className="architecture-node"><strong>Signed intent</strong><small>EIP-712 · nonce · validUntil</small></div><span className="architecture-arrow" aria-hidden="true">→</span><div className="architecture-node"><strong>Policy validation</strong><small>Router · tokens · recipient · bounds</small></div><span className="architecture-arrow" aria-hidden="true">→</span><div className="architecture-node"><strong>Isolated execution</strong><small>Uniswap V3 router call</small></div><span className="architecture-arrow" aria-hidden="true">→</span><div className="architecture-node enforcement-node"><strong>Outcome verification</strong><small>Actual token balance deltas</small></div></div><div className="architecture-outcomes"><span>ALLOW · Commit</span><span>BLOCK · Roll back · Record evidence</span></div></div></section>

    <section className="landing-section proof-section" id="proof"><div className="section-heading"><span className="kicker">05 · PROOF AND DEMONSTRATION</span><h2>See IntentLock in action.</h2><p>Open the local simulator or inspect the evidence view in the operational console.</p></div><div className="proof-grid">{proofs.map((proof) => <Link className={`dashboard-card proof-card ${proof.tone}`} href={proof.href} key={proof.title}><span className="proof-status">{proof.status}</span><h3>{proof.title}</h3><p>{proof.detail}</p><span className="proof-link">Open {proof.href.endsWith("simulator") ? "simulator" : "evidence"} →</span></Link>)}</div></section>

    <section className="landing-section continuity-section" id="continuity"><div className="section-heading"><span className="kicker">06 · CONTINUITY AND IMPLEMENTATION</span><h2>Pre-existing foundation. Focused new extension.</h2><p>The submission extends the existing account and intent system with a bounded Uniswap V3 integration.</p></div><div className="support-grid"><article className="dashboard-card continuity"><h3>Pre-existing Baseline (<code>10eb488</code> / <code>45756ab</code>)</h3><p><code>CresnexIntentLockAccount</code> (V1) and <code>CresnexIntentLockAccountV2</code> EIP-712 intent verification, single-use nonces, isolated execution, and supporting SDK, dashboard, CRE, subgraph, and x402 work.</p></article><article className="dashboard-card continuity"><h3>Added for Agentic Markets (<code>45756ab..aa7b66e</code>)</h3><p><code>Phase4PolicyValidator.sol</code> validates Uniswap V3 <code>exactInputSingle</code> calldata (lines 378–442). <code>CresnexIntentLockAccountV2.sol</code> enforces post-execution balance deltas (lines 819–842). The extension adds <code>MockUniswapV3Router</code>, 22 Foundry tests, the TypeScript SDK adapter, and V2IntentLab swap presets.</p></article></div><Link className="secondary link" href="/app">Explore the operational app</Link></section>

    <section className="landing-section status-section" id="status"><div className="section-heading"><span className="kicker">07 · RESEARCH STATUS</span><h2>Research prototype, clearly scoped.</h2></div><div className="status-strip"><span className="status-badge info">Base Sepolia preset · SwapRouter02</span><span className="status-badge allow">Local verification · Foundry mock router</span><span className="status-badge escalate">CRE integration · Tested, not deployed</span><span className="status-badge block">Not audited</span></div><p className="status-disclosure">Local Anvil demonstrations use MockUniswapV3Router. The Base Sepolia preset targets SwapRouter02 (0x04e45aaf); this page does not claim a live Base Sepolia swap.</p></section>

    <footer><a className="brand" href="#top"><Image className="brand-logo footer-logo" src="/brand/cresnex-intentlock-logo.png" width={36} height={36} alt="" /><span>Cresnex IntentLock</span></a><span>Research prototype · Testnet preset · Not audited</span><Link href="/app">Open app →</Link></footer>
  </main>;
}
