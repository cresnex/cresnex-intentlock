#!/usr/bin/env python3
"""Render publication-oriented SVG count charts from preserved result JSON only."""
from __future__ import annotations

import json
from html import escape
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = Path(__file__).resolve().parent / "figures"
OUT.mkdir(exist_ok=True)
COLORS = ("#475569", "#2563eb", "#b45309")


def read(relative: str) -> dict:
    return json.loads((ROOT / relative).read_text())


def plot(filename: str, title: str, subtitle: str, arms: list[str], groups: list[tuple[str, int, list[int]]], caption: str) -> None:
    """Count bars, exact n/N labels, vector text and a common zero-to-denominator scale."""
    width, height = 1100, 590
    left, right, top, bottom = 100, 45, 110, 150
    plot_w, plot_h = width - left - right, height - top - bottom
    max_den = max(den for _, den, _ in groups)
    pieces = [
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" viewBox="0 0 {width} {height}" role="img" aria-label="{escape(title)}">',
        '<rect width="100%" height="100%" fill="white"/>',
        f'<text x="{left}" y="40" font-family="DejaVu Sans,Arial,sans-serif" font-size="23" font-weight="700" fill="#0f172a">{escape(title)}</text>',
        f'<text x="{left}" y="67" font-family="DejaVu Sans,Arial,sans-serif" font-size="14" fill="#334155">{escape(subtitle)}</text>',
    ]
    for tick in range(max_den + 1):
        if tick not in (0, max_den) and tick % max(1, max_den // 5):
            continue
        y = top + plot_h * (1 - tick / max_den)
        pieces.append(f'<line x1="{left}" y1="{y:.1f}" x2="{width-right}" y2="{y:.1f}" stroke="#e2e8f0" stroke-width="1"/>')
        pieces.append(f'<text x="{left-12}" y="{y+5:.1f}" text-anchor="end" font-family="DejaVu Sans,Arial,sans-serif" font-size="13" fill="#475569">{tick}</text>')
    for gi, (label, den, counts) in enumerate(groups):
        cx = left + plot_w * (gi + .5) / len(groups)
        gap, bar_w = 68, 48
        for ai, n in enumerate(counts):
            x = cx + (ai - (len(arms)-1)/2) * gap - bar_w/2
            bar_h = plot_h * n / max_den
            y = top + plot_h - bar_h
            pieces.append(f'<rect x="{x:.1f}" y="{y:.1f}" width="{bar_w}" height="{bar_h:.1f}" fill="{COLORS[ai]}"/>')
            pieces.append(f'<text x="{x+bar_w/2:.1f}" y="{max(top+16,y-9):.1f}" text-anchor="middle" font-family="DejaVu Sans,Arial,sans-serif" font-size="14" font-weight="700" fill="#0f172a">{n}/{den}</text>')
        pieces.append(f'<text x="{cx:.1f}" y="{top+plot_h+29}" text-anchor="middle" font-family="DejaVu Sans,Arial,sans-serif" font-size="14" fill="#0f172a">{escape(label)}</text>')
    legend_y = height - 93
    for ai, arm in enumerate(arms):
        x = left + 205 * ai
        pieces.append(f'<rect x="{x}" y="{legend_y}" width="18" height="18" fill="{COLORS[ai]}"/>')
        pieces.append(f'<text x="{x+27}" y="{legend_y+15}" font-family="DejaVu Sans,Arial,sans-serif" font-size="14" fill="#0f172a">{escape(arm)}</text>')
    pieces.append(f'<text x="{left}" y="{height-26}" font-family="DejaVu Sans,Arial,sans-serif" font-size="12" fill="#475569">{escape(caption)}</text>')
    pieces.append("</svg>")
    (OUT / filename).write_text("\n".join(pieces) + "\n")


matched = read("reports/matched-tou-ober-confirmatory/results.json")["metrics"]
arms = ["baseline", "adapted_tou", "ober"]
plot(
    "matched-comparison.svg", "Matched TOU–OBER: exact observed counts",
    "Frozen 12-scenario local fixture; denominators are distinct cases, not arm observations.",
    ["A · baseline", "B · adapted TOU", "C · OBER"],
    [
        ("Violations prevented", 4, [matched[a]["policy_violation_prevention"]["numerator"] for a in arms]),
        ("Controls rejected", 6, [matched[a]["false_positive_rate"]["numerator"] for a in arms]),
        ("Controls successful", 6, [matched[a]["compliant_success_rate"]["numerator"] for a in arms]),
    ],
    "Counts are descriptive; adapted TOU is not the Trace2Inv runtime. Source: matched results.json.",
)

confirm = read("reports/confirmatory-intentlock/audited-results.json")["metrics"]["arms"]
arms = ["ober_disabled", "ober_enabled"]
plot(
    "confirmatory-ober.svg", "Confirmatory OBER on/off: exact observed counts",
    "Frozen 23-case local workload; one invalid out-of-scope scenario is retained and excluded.",
    ["OBER off", "OBER on"],
    [
        ("Violations prevented", 10, [confirm[a]["in_scope_policy_violations_prevented"] for a in arms]),
        ("Controls rejected", 9, [confirm[a]["compliant_controls_rejected"] for a in arms]),
        ("Controls successful", 9, [confirm[a]["compliant_successes"] for a in arms]),
    ],
    "No pooling with the matched or ablation studies. Source: audited-results.json.",
)

ablation = read("reports/ober-outcome-ablation/results.json")["metrics"]["arms"]
arms = ["ober_disabled", "ober_enabled"]
plot(
    "ober-ablation.svg", "OBER outcome ablation: exact observed counts",
    "15 cumulative mock-token cases reused from the earlier adapted workload.",
    ["OBER disabled", "OBER enabled"],
    [
        ("Violations prevented", 10, [ablation[a]["policy_violations_blocked"] for a in arms]),
        ("Controls rejected", 5, [ablation[a]["false_positives"] for a in arms]),
        ("Controls successful", 5, [ablation[a]["compliant_successes"] for a in arms]),
    ],
    "Mechanism control; reused cases are not independent exploit samples. Source: results.json.",
)


def architecture() -> None:
    """Standalone vector rendition of the source-derived V2 call boundary."""
    boxes = [
        (35, 120, 175, 75, "Owner", "signs intent"),
        (35, 270, 175, 75, "Agent", "submits package"),
        (275, 190, 200, 100, "Outer account", "SIVA · nonce · EBAQ"),
        (545, 190, 200, 100, "Isolated self-call", "precheck · OBER"),
        (815, 190, 220, 100, "Target contracts", "token and protocol state"),
        (545, 35, 200, 75, "Immutable validator", "shape and call rules"),
        (275, 365, 200, 75, "Durable evidence", "record · strike · event"),
    ]
    a = ['<svg xmlns="http://www.w3.org/2000/svg" width="1070" height="510" viewBox="0 0 1070 510" role="img" aria-label="IntentLock V2 execution architecture">',
         '<rect width="1070" height="510" fill="white"/>',
         '<defs><marker id="arrow" markerWidth="10" markerHeight="8" refX="9" refY="4" orient="auto"><path d="M0 0 L10 4 L0 8 Z" fill="#475569"/></marker></defs>',
         '<text x="35" y="35" font-family="DejaVu Sans,Arial,sans-serif" font-size="23" font-weight="700" fill="#0f172a">IntentLock V2 execution and rollback boundary</text>',
         '<text x="35" y="62" font-family="DejaVu Sans,Arial,sans-serif" font-size="14" fill="#334155">Source-derived architecture; research implementation, not a formal verification diagram.</text>']
    for x,y,w,h,title,detail in boxes:
        a.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="8" fill="#f8fafc" stroke="#334155" stroke-width="1.5"/>')
        a.append(f'<text x="{x+14}" y="{y+31}" font-family="DejaVu Sans,Arial,sans-serif" font-size="16" font-weight="700" fill="#0f172a">{escape(title)}</text>')
        a.append(f'<text x="{x+14}" y="{y+54}" font-family="DejaVu Sans,Arial,sans-serif" font-size="12" fill="#334155">{escape(detail)}</text>')
    for x1,y1,x2,y2 in [(210,158,275,220),(210,307,275,260),(475,240,545,240),(745,240,815,240),(645,110,645,190),(375,290,375,365)]:
        a.append(f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="#475569" stroke-width="2" marker-end="url(#arrow)"/>')
    a += ['<text x="685" y="332" font-family="DejaVu Sans,Arial,sans-serif" font-size="13" fill="#334155">Policy violation reverts the isolated frame.</text>',
          '<text x="685" y="352" font-family="DejaVu Sans,Arial,sans-serif" font-size="13" fill="#334155">Outer nonce and evidence survive a caught revert.</text>',
          '<text x="35" y="480" font-family="DejaVu Sans,Arial,sans-serif" font-size="12" fill="#475569">Sources: CresnexIntentLockAccountV2.sol and Phase4PolicyValidator.sol.</text>',
          '</svg>']
    (OUT / 'architecture.svg').write_text('\n'.join(a)+'\n')


architecture()
