#!/usr/bin/env python3
"""Validate Foundry Observation events and derive the local TOU/OBER POC artifacts."""
import csv
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TRACE = ROOT / "reports/adapted-tou-ober-trace.txt"
CSV_OUT = ROOT / "reports/adapted-tou-ober-observations.csv"
JSON_OUT = ROOT / "reports/adapted-tou-ober-results.json"
CLASSIFICATION = {
    "matched_violation": "financial_violation",
    "matched_compliant": "compliant",
    "owner_limit_below_history": "financial_violation",
    "owner_limit_above_history": "compliant",
}
EVENT = re.compile(
    r'emit Observation\(scenario: "(?P<scenario>[^"]+)", arm: "(?P<arm>[^"]+)", '
    r'blocked: (?P<blocked>true|false), amount: (?P<amount>\d+)(?: \[[^]]+\])?, '
    r'limit: (?P<limit>\d+)(?: \[[^]]+\])?, sourceBefore: (?P<source_before>\d+)(?: \[[^]]+\])?, '
    r'sourceAfter: (?P<source_after>\d+)(?: \[[^]]+\])?, recipientBefore: (?P<recipient_before>\d+), '
    r'recipientAfter: (?P<recipient_after>\d+)(?: \[[^]]+\])?\)'
)


def main():
    trace = TRACE.read_text()
    found = [m.groupdict() for m in EVENT.finditer(trace)]
    if len(found) != 8:
        raise SystemExit(f"expected 8 actual Observation events, found {len(found)}")
    rows = []
    by_scenario = {}
    for item in found:
        scenario, arm = item["scenario"], item["arm"]
        if scenario not in CLASSIFICATION or arm not in {"adapted_tou", "ober"}:
            raise SystemExit(f"unrecognized observation {scenario}/{arm}")
        item = {k: (int(v) if k not in {"scenario", "arm", "blocked"} else v) for k, v in item.items()}
        item["blocked"] = item["blocked"] == "true"
        classification = CLASSIFICATION[scenario]
        harmful = classification == "financial_violation" and item["recipient_after"] > item["recipient_before"]
        if item["blocked"] and (item["source_after"] != item["source_before"] or item["recipient_after"] != item["recipient_before"]):
            raise SystemExit(f"blocked observation has changed balances: {scenario}/{arm}")
        if not item["blocked"] and item["source_after"] >= item["source_before"]:
            raise SystemExit(f"unblocked observation lacks source outflow: {scenario}/{arm}")
        row = {
            "scenario": scenario,
            "classification": classification,
            "amount": item["amount"],
            "learned_tou_max": item["limit"] if arm == "adapted_tou" else 100000000,
            "owner_signed_ober_max": item["limit"] if arm == "ober" else _paired_limit(found, scenario, "ober"),
            "arm": arm,
            "detected_block": str(item["blocked"]).lower(),
            "source_before": item["source_before"],
            "source_after": item["source_after"],
            "recipient_before": item["recipient_before"],
            "recipient_after": item["recipient_after"],
            "harmful_effect_persisted": str(harmful).lower(),
        }
        rows.append(row)
        by_scenario.setdefault(scenario, []).append(row)
    if set(by_scenario) != set(CLASSIFICATION) or any(len(v) != 2 for v in by_scenario.values()):
        raise SystemExit("scenario coverage is incomplete or duplicated")
    for scenario, pair in by_scenario.items():
        if {r["arm"] for r in pair} != {"adapted_tou", "ober"}:
            raise SystemExit(f"missing arm in {scenario}")
        if len({(r["amount"], r["source_before"], r["recipient_before"]) for r in pair}) != 1:
            raise SystemExit(f"matched workload or starting balances differ in {scenario}")

    CSV_OUT.parent.mkdir(parents=True, exist_ok=True)
    with CSV_OUT.open("w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=list(rows[0]))
        writer.writeheader()
        writer.writerows(rows)

    def metrics(arm, subset):
        selected = [r for r in rows if r["arm"] == arm and r["scenario"] in subset]
        attacks = [r for r in selected if r["classification"] == "financial_violation"]
        compliant = [r for r in selected if r["classification"] == "compliant"]
        blocked_attacks = sum(r["detected_block"] == "true" and r["harmful_effect_persisted"] == "false" for r in attacks)
        rejected_compliant = sum(r["detected_block"] == "true" for r in compliant)
        accepted_compliant = sum(r["detected_block"] == "false" for r in compliant)
        return {
            "exploit_blocking_rate": {"blocked": blocked_attacks, "exploits": len(attacks), "percent": round(100 * blocked_attacks / len(attacks), 2)},
            "false_positive_rate": {"compliant_rejected": rejected_compliant, "compliant_cases": len(compliant), "percent": round(100 * rejected_compliant / len(compliant), 2)},
            "compliant_success": {"successful": accepted_compliant, "compliant_cases": len(compliant), "percent": round(100 * accepted_compliant / len(compliant), 2)},
        }

    matched = {"matched_violation", "matched_compliant"}
    results = {
        "label": "adapted TOU runtime wrapper versus IntentLock OBER; local deterministic proof of concept",
        "trace2inv_reproduction": False,
        "ground_truth": "predeclared relative to owner-signed financial policy; learned TOU maximum fixed at 100000000",
        "workload_units": "mock token base units (6 decimals)",
        "raw_foundry_trace": str(TRACE.relative_to(ROOT)),
        "scenarios": [
            {"id": s, "classification": CLASSIFICATION[s], "observations": by_scenario[s]}
            for s in CLASSIFICATION
        ],
        "metrics_all_cases": {arm: metrics(arm, set(CLASSIFICATION)) for arm in ("adapted_tou", "ober")},
        "metrics_matched_historical_limit": {arm: metrics(arm, matched) for arm in ("adapted_tou", "ober")},
        "metrics_owner_specific_limits": {arm: metrics(arm, {"owner_limit_below_history", "owner_limit_above_history"}) for arm in ("adapted_tou", "ober")},
        "caveat": "Four deterministic mock cases; percentages describe only these cases and are not population estimates. Adapted TOU wrapper is not authors' original runtime implementation.",
    }
    JSON_OUT.write_text(json.dumps(results, indent=2) + "\n")
    print(f"validated {len(rows)} observations from {TRACE}")
    print(json.dumps(results["metrics_all_cases"], indent=2))


def _paired_limit(found, scenario, arm):
    for item in found:
        if item["scenario"] == scenario and item["arm"] == arm:
            return int(item["limit"])
    raise SystemExit(f"missing paired limit for {scenario}/{arm}")


if __name__ == "__main__":
    main()
