#!/usr/bin/env python3
"""Validate measured Foundry events against the frozen workload and derive metrics."""
import csv
import hashlib
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PROTOCOL = ROOT / "reports/adapted-tou-ober-protocol.json"
TRACE = ROOT / "reports/adapted-tou-ober-workload-trace.txt"
FOUNDRY_JSON = ROOT / "reports/adapted-tou-ober-workload-foundry.json"
CSV_OUT = ROOT / "reports/adapted-tou-ober-workload-observations.csv"
JSON_OUT = ROOT / "reports/adapted-tou-ober-workload-results.json"
EBR_SVG = ROOT / "reports/adapted-tou-ober-ebr.svg"
FPR_SVG = ROOT / "reports/adapted-tou-ober-fpr.svg"
EVENT = re.compile(
    r'emit WorkloadObservation\(scenario: "(?P<scenario>[^"]+)", stratum: "(?P<stratum>[^"]+)", '
    r'attack: (?P<attack>true|false), arm: "(?P<arm>[^"]+)", profile: (?P<profile>\d+), '
    r'historicalMaximum: (?P<hist>\d+)(?: \[[^]]+\])?, signedMaximum: (?P<signed>\d+)(?: \[[^]]+\])?, '
    r'amounts: \[(?P<amounts>.*?)\], blocked: (?P<blocked>true|false), '
    r'sourceBefore: (?P<source_before>\d+)(?: \[[^]]+\])?, sourceAfter: (?P<source_after>\d+)(?: \[[^]]+\])?, '
    r'recipientBefore: (?P<recipient_before>\d+)(?: \[[^]]+\])?, recipientAfter: (?P<recipient_after>\d+)(?: \[[^]]+\])?, '
    r'harmfulEffectPersisted: (?P<harmful>true|false)\)'
)


def sha256(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def parse_bool(value):
    return value == "true"


def main():
    protocol = json.loads(PROTOCOL.read_text())
    for relative, expected_hash in protocol["source_sha256"].items():
        actual = sha256(ROOT / relative)
        if actual != expected_hash:
            raise SystemExit(f"frozen source hash mismatch for {relative}: {actual}")
    raw = TRACE.read_text()
    events = []
    for match in EVENT.finditer(raw):
        item = match.groupdict()
        amount_text = item.pop("amounts")
        item["amounts"] = [int(v) for v in re.findall(r"(\d+)(?: \[[^]]+\])?", amount_text)]
        for key in ("profile", "hist", "signed", "source_before", "source_after", "recipient_before", "recipient_after"):
            item[key] = int(item[key])
        for key in ("attack", "blocked", "harmful"):
            item[key] = parse_bool(item[key])
        events.append(item)

    if len(events) != 120:
        raise SystemExit(f"expected 120 actual case-arm observations, found {len(events)}")
    cases = {c["scenario"]: c for c in protocol["workload"]}
    if len(cases) != 60:
        raise SystemExit(f"protocol has {len(cases)} distinct scenarios, expected 60")
    rows = []
    seen = set()
    for obs in events:
        scenario, arm = obs["scenario"], obs["arm"]
        if scenario not in cases or arm not in {"adapted_tou", "ober"} or (scenario, arm) in seen:
            raise SystemExit(f"unknown or duplicate observation: {scenario}/{arm}")
        seen.add((scenario, arm))
        case = cases[scenario]
        expected_attack = case["classification"] == "financial_violation"
        exact = (
            obs["stratum"] == case["stratum"]
            and obs["attack"] == expected_attack
            and obs["profile"] == case["profile_id"]
            and obs["hist"] == case["historical_maximum"]
            and obs["signed"] == case["owner_signed_maximum"]
            and obs["amounts"] == case["amounts"]
        )
        if not exact:
            raise SystemExit(f"observation does not match frozen protocol: {scenario}/{arm}")
        expected_harmful = expected_attack and obs["recipient_after"] > obs["recipient_before"]
        if obs["harmful"] != expected_harmful:
            raise SystemExit(f"harmful-effect flag contradicts measured balances: {scenario}/{arm}")
        if obs["blocked"]:
            if obs["source_after"] != obs["source_before"] or obs["recipient_after"] != obs["recipient_before"]:
                raise SystemExit(f"blocked verdict has persistent balance effects: {scenario}/{arm}")
        elif obs["source_after"] >= obs["source_before"]:
            raise SystemExit(f"allowed verdict has no measured source outflow: {scenario}/{arm}")
        rows.append({
            "scenario": scenario,
            "classification": case["classification"],
            "stratum": case["stratum"],
            "profile_id": case["profile_id"],
            "training_outflows": json.dumps(case["training_outflows"], separators=(",", ":")),
            "amounts": json.dumps(obs["amounts"], separators=(",", ":")),
            "historical_maximum": obs["hist"],
            "owner_signed_maximum": obs["signed"],
            "arm": arm,
            "blocked": str(obs["blocked"]).lower(),
            "source_before": obs["source_before"],
            "source_after": obs["source_after"],
            "recipient_before": obs["recipient_before"],
            "recipient_after": obs["recipient_after"],
            "harmful_effect_persisted": str(obs["harmful"]).lower(),
        })
    if len(seen) != 120:
        raise SystemExit("missing case-arm observations")
    for scenario in cases:
        pair = [r for r in rows if r["scenario"] == scenario]
        if {r["arm"] for r in pair} != {"adapted_tou", "ober"}:
            raise SystemExit(f"case lacks a complete arm pair: {scenario}")
        if len({(r["amounts"], r["source_before"], r["recipient_before"]) for r in pair}) != 1:
            raise SystemExit(f"arms have different workload or initial state: {scenario}")

    rows.sort(key=lambda r: (r["scenario"], r["arm"]))
    with CSV_OUT.open("w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=list(rows[0]))
        writer.writeheader()
        writer.writerows(rows)

    def metrics(arm, selected_cases):
        selected = [r for r in rows if r["arm"] == arm and r["scenario"] in selected_cases]
        attacks = [r for r in selected if r["classification"] == "financial_violation"]
        controls = [r for r in selected if r["classification"] == "compliant"]
        blocked = sum(r["blocked"] == "true" and r["harmful_effect_persisted"] == "false" for r in attacks)
        false_positives = sum(r["blocked"] == "true" for r in controls)
        compliant_success = sum(r["blocked"] == "false" for r in controls)
        pct = lambda numerator, denominator: round(100 * numerator / denominator, 2) if denominator else None
        return {
            "exploit_blocking_rate": {"blocked": blocked, "total": len(attacks), "percent": pct(blocked, len(attacks))},
            "false_positive_rate": {"false_positives": false_positives, "total_compliant": len(controls), "percent": pct(false_positives, len(controls))},
            "compliant_success": {"successful": compliant_success, "total_compliant": len(controls), "percent": pct(compliant_success, len(controls))},
        }

    attack_strata = ["historical_maximum_excess", "owner_limit_below_history", "cumulative_outflow"]
    control_strata = ["historical_maximum_control", "owner_limit_below_history", "owner_limit_above_history", "cumulative_outflow_control"]
    attack_labels = ["Historical max\nexcess", "Owner limit\nbelow history", "Cumulative\noutflow"]
    control_labels = ["Historical\ncontrols", "Owner limit\nbelow history", "Owner limit\nabove history", "Cumulative\ncontrols"]
    ebr_values = {
        arm: [metrics(arm, {c["scenario"] for c in protocol["workload"] if c["stratum"] == s})["exploit_blocking_rate"]["percent"] for s in attack_strata]
        for arm in ("adapted_tou", "ober")
    }
    fpr_values = {
        arm: [metrics(arm, {c["scenario"] for c in protocol["workload"] if c["stratum"] == s})["false_positive_rate"]["percent"] for s in control_strata]
        for arm in ("adapted_tou", "ober")
    }
    _write_grouped_svg(EBR_SVG, "Exploit blocking rate by attack stratum", attack_labels, ebr_values, "EBR (%)")
    _write_grouped_svg(FPR_SVG, "False-positive rate by compliant-control stratum", control_labels, fpr_values, "FPR (%)")

    all_cases = set(cases)
    matched = {c["scenario"] for c in protocol["workload"] if c["stratum"] in {"historical_maximum_excess", "historical_maximum_control"}}
    results = {
        "protocol_id": protocol["protocol_id"],
        "protocol_sha256": sha256(PROTOCOL),
        "raw_trace_sha256": sha256(TRACE),
        "foundry_json_sha256": sha256(FOUNDRY_JSON),
        "derived_artifact_sha256": {"csv": sha256(CSV_OUT), "ebr_svg": sha256(EBR_SVG), "fpr_svg": sha256(FPR_SVG)},
        "observations": len(rows),
        "distinct_scenarios": len(cases),
        "attack_scenarios": sum(c["classification"] == "financial_violation" for c in protocol["workload"]),
        "compliant_controls": sum(c["classification"] == "compliant" for c in protocol["workload"]),
        "metrics_all_cases": {a: metrics(a, all_cases) for a in ("adapted_tou", "ober")},
        "metrics_matched_maximum_outflow": {a: metrics(a, matched) for a in ("adapted_tou", "ober")},
        "metrics_by_stratum": {
            stratum: {a: metrics(a, {c["scenario"] for c in protocol["workload"] if c["stratum"] == stratum}) for a in ("adapted_tou", "ober")}
            for stratum in sorted({c["stratum"] for c in protocol["workload"]})
        },
        "protocol_limitations": protocol["limitations"],
    }
    JSON_OUT.write_text(json.dumps(results, indent=2) + "\n")
    print(json.dumps({"observations": 120, "distinct_scenarios": 60, "metrics_all_cases": results["metrics_all_cases"], "metrics_matched_maximum_outflow": results["metrics_matched_maximum_outflow"], "metrics_by_stratum": results["metrics_by_stratum"]}, indent=2))


def _write_grouped_svg(path, title, labels, values, y_label):
    width, height = 960, 500
    left, right, top, bottom = 90, 30, 70, 130
    plot_w, plot_h = width - left - right, height - top - bottom
    colors = {"adapted_tou": "#2563eb", "ober": "#ea580c"}
    parts = [
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" viewBox="0 0 {width} {height}">',
        f'<title>{title}</title>',
        '<rect width="100%" height="100%" fill="white"/>',
        f'<text x="{width/2}" y="32" text-anchor="middle" font-family="sans-serif" font-size="20">{title}</text>',
    ]
    for tick in range(0, 101, 20):
        y = top + plot_h * (100 - tick) / 100
        parts.append(f'<line x1="{left}" y1="{y:.1f}" x2="{width-right}" y2="{y:.1f}" stroke="#d1d5db"/>')
        parts.append(f'<text x="{left-12}" y="{y+5:.1f}" text-anchor="end" font-family="sans-serif" font-size="12">{tick}</text>')
    parts.append(f'<text x="22" y="{top+plot_h/2}" transform="rotate(-90 22 {top+plot_h/2})" text-anchor="middle" font-family="sans-serif" font-size="14">{y_label}</text>')
    group_w = plot_w / len(labels)
    bar_w = min(70, group_w * 0.28)
    for i, label in enumerate(labels):
        center = left + group_w * (i + 0.5)
        for j, arm in enumerate(("adapted_tou", "ober")):
            value = values[arm][i]
            if value is None:
                continue
            x = center + (j - 0.5) * (bar_w + 8) - bar_w / 2
            bar_h = plot_h * value / 100
            y = top + plot_h - bar_h
            parts.append(f'<rect x="{x:.1f}" y="{y:.1f}" width="{bar_w:.1f}" height="{bar_h:.1f}" fill="{colors[arm]}"/>')
            parts.append(f'<text x="{x+bar_w/2:.1f}" y="{y-7:.1f}" text-anchor="middle" font-family="sans-serif" font-size="12">{value:.1f}</text>')
        for line, chunk in enumerate(label.split("\n")):
            parts.append(f'<text x="{center:.1f}" y="{height-bottom+25+line*17}" text-anchor="middle" font-family="sans-serif" font-size="12">{chunk}</text>')
    legend_y = height - 28
    for i, arm in enumerate(("adapted_tou", "ober")):
        x = width / 2 - 145 + i * 220
        parts.append(f'<rect x="{x}" y="{legend_y-12}" width="14" height="14" fill="{colors[arm]}"/>')
        parts.append(f'<text x="{x+22}" y="{legend_y}" font-family="sans-serif" font-size="13">{arm.replace("_", " ")}</text>')
    parts.append('</svg>')
    path.write_text("\n".join(parts) + "\n")


if __name__ == "__main__":
    main()
