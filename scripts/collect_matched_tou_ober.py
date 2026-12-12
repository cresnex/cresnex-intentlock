#!/usr/bin/env python3
"""Observation-driven collector for the frozen matched TOU/OBER Foundry run."""
import csv
import hashlib
import json
import re
import sys
from collections import defaultdict
from pathlib import Path

EVENT = "emit MatchedObservation("
FIELD = re.compile(r"(\w+): (.*?)(?=, \w+: |$)")
ARMS = {"A": "baseline", "B": "adapted_tou", "C": "ober"}


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def parse_events(trace):
    rows = []
    for line_no, line in enumerate(Path(trace).read_text().splitlines(), 1):
        if EVENT not in line:
            continue
        body = line[line.index(EVENT) + len(EVENT):]
        if not body.endswith(")"):
            raise ValueError(f"Malformed observation event at trace line {line_no}")
        fields = dict(FIELD.findall(body[:-1]))

        def num(k):
            return int(re.match(r"\d+", fields[k]).group())

        def boolean(k):
            if fields[k] not in ("true", "false"):
                raise ValueError(f"Invalid bool {k} at line {line_no}")
            return fields[k] == "true"

        def quoted(k):
            m = re.fullmatch(r'"(.*)"', fields[k])
            if not m:
                raise ValueError(f"Invalid quoted value {k} at line {line_no}")
            return m.group(1)

        amounts = [int(x) for x in re.findall(r"\d+", fields["transferAmounts"])]
        rows.append({
            "case_id": quoted("caseId"), "arm_code": quoted("arm"),
            "arm": ARMS.get(quoted("arm")), "event_classification": quoted("classification"),
            "prechecks_passed": boolean("prechecksPassed"), "target_reached": boolean("targetReached"),
            "seed": num("seed"), "historical_maximum": num("learnedHistoricalMaximum"),
            "signed_maximum": num("signedMaximum"), "transfer_amounts": amounts,
            "inflow_amount": num("inflowAmount"), "success": boolean("success"),
            "account_before": num("accountBefore"), "account_after": num("accountAfter"),
            "recipient_before": num("recipientBefore"), "recipient_after": num("recipientAfter"),
            "victim_before": num("victimBefore"), "victim_after": num("victimAfter"),
            "supply_before": num("supplyBefore"), "supply_after": num("supplyAfter"),
            "nonce_used": boolean("nonceUsed"), "strikes": num("strikes"),
            "violation_code": num("violationCode"), "evidence": fields["evidence"],
            "trace_line": line_no,
        })
    return rows


def pct(n, d):
    return None if not d else round(100 * n / d, 4)


def write_svg(path, metrics):
    names = ["Policy prevention", "False positive", "Compliant success", "Rollback effectiveness"]
    by_code = {"A": metrics["baseline"], "B": metrics["adapted_tou"], "C": metrics["ober"]}
    vals = {
        "A baseline": [by_code["A"]["policy_violation_prevention"]["percent"], by_code["A"]["false_positive_rate"]["percent"], by_code["A"]["compliant_success_rate"]["percent"], None],
        "B adapted TOU": [by_code["B"]["policy_violation_prevention"]["percent"], by_code["B"]["false_positive_rate"]["percent"], by_code["B"]["compliant_success_rate"]["percent"], None],
        "C OBER": [by_code["C"]["policy_violation_prevention"]["percent"], by_code["C"]["false_positive_rate"]["percent"], by_code["C"]["compliant_success_rate"]["percent"], by_code["C"]["actual_rollback_effectiveness"]["percent"]],
    }
    colors = ["#64748b", "#2563eb", "#ea580c"]
    width, height, left, top, plot_h = 1000, 520, 100, 70, 330
    group_w = 820 / len(names)
    out = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}">',
           '<rect width="100%" height="100%" fill="white"/>',
           '<text x="500" y="30" text-anchor="middle" font-family="sans-serif" font-size="20">Matched TOU–OBER outcomes (percent)</text>']
    for t in range(0, 101, 20):
        y = top + plot_h * (100 - t) / 100
        out += [f'<line x1="{left}" y1="{y}" x2="950" y2="{y}" stroke="#ddd"/>',
                f'<text x="{left-12}" y="{y+4}" text-anchor="end" font-family="sans-serif" font-size="12">{t}</text>']
    for i, metric in enumerate(names):
        center = left + (i + .5) * group_w
        for j, arm in enumerate(vals):
            v = vals[arm][i]
            if v is None:
                continue
            bw = 42
            x = center + (j - 1) * 50 - bw / 2
            bh = plot_h * v / 100
            out.append(f'<rect x="{x:.1f}" y="{top+plot_h-bh:.1f}" width="{bw}" height="{bh:.1f}" fill="{colors[j]}"/>')
            out.append(f'<text x="{x+bw/2:.1f}" y="{top+plot_h-bh-5:.1f}" text-anchor="middle" font-family="sans-serif" font-size="11">{v:.1f}</text>')
        out.append(f'<text x="{center}" y="{top+plot_h+28}" text-anchor="middle" font-family="sans-serif" font-size="12">{metric}</text>')
    for j, arm in enumerate(vals):
        x = 250 + j * 210
        out += [f'<rect x="{x}" y="470" width="14" height="14" fill="{colors[j]}"/>',
                f'<text x="{x+20}" y="482" font-family="sans-serif" font-size="13">{arm}</text>']
    out.append('</svg>')
    Path(path).write_text("\n".join(out) + "\n")


def main():
    if len(sys.argv) != 4:
        raise SystemExit("usage: collect_matched_tou_ober.py RAW_TRACE PROTOCOL_JSON OUTPUT_DIR")
    trace, protocol_path, output = map(Path, sys.argv[1:])
    protocol = json.loads(protocol_path.read_text())
    if protocol_path.with_suffix(".sha256").read_text().split()[0] != sha(protocol_path):
        raise SystemExit("frozen protocol hash mismatch")
    root = Path(__file__).resolve().parents[1]
    for rel, expected in protocol["source_sha256"].items():
        if sha(root / rel) != expected:
            raise SystemExit(f"frozen source hash mismatch: {rel}")
    cases = {c["case_id"]: c for c in protocol["workload"]}
    for profile_name, profile in protocol["training_profiles"].items():
        if max(profile["training_outflows"]) != profile["inferred_maximum"]:
            raise SystemExit(f"invalid frozen TOU profile inference: {profile_name}")
    raw_rows = parse_events(trace)
    pairs = defaultdict(dict)
    for row in raw_rows:
        if row["case_id"] not in cases or row["arm"] not in ARMS.values():
            raise SystemExit(f"unknown case/arm in raw trace: {row['case_id']} {row['arm_code']}")
        if row["arm"] in pairs[row["case_id"]]:
            raise SystemExit(f"duplicate observation: {row['case_id']} {row['arm']}")
        pairs[row["case_id"]][row["arm"]] = row
    expected_case_ids = set(cases)
    if len(raw_rows) != len(cases) * 3 or set(pairs) != expected_case_ids:
        raise SystemExit(f"observation cardinality mismatch: {len(raw_rows)} rows / {len(pairs)} cases")
    rows = []
    unexpected = []
    invalid = []
    for cid, spec in cases.items():
        pair = pairs[cid]
        if set(pair) != {"baseline", "adapted_tou", "ober"}:
            raise SystemExit(f"incomplete arm pair: {cid}")
        ref = pair["baseline"]
        for arm, row in pair.items():
            if (row["historical_maximum"] != spec["historical_maximum"] or
                row["signed_maximum"] != spec["signed_maximum"] or
                row["transfer_amounts"] != spec["transfer_amounts"] or
                row["inflow_amount"] != spec["inflow"] or row["seed"] != int(protocol["seeds"]["master_seed_hex"], 16)):
                raise SystemExit(f"observed workload differs from frozen protocol: {cid}/{arm}")
            for k in ("account_before", "recipient_before", "victim_before", "supply_before"):
                if row[k] != ref[k]:
                    raise SystemExit(f"paired initial-state mismatch: {cid}/{arm}/{k}")
            if not row["nonce_used"]:
                raise SystemExit(f"replay nonce not consumed: {cid}/{arm}")
            if spec["class"] in ("in_scope_violation", "compliant") and (not row["prechecks_passed"] or not row["target_reached"]):
                unexpected.append(f"{cid}/{arm}: common precheck or target invocation missing")

        # Ground truth is read from baseline A state, independently of guard verdicts.
        baseline_debit = ref["account_before"] - ref["account_after"]
        if spec["class"] in ("in_scope_violation", "compliant"):
            observed_violation = baseline_debit > spec["signed_maximum"]
            expected_violation = spec["class"] == "in_scope_violation"
            if observed_violation != expected_violation or not ref["success"]:
                invalid.append(cid)
                unexpected.append(f"{cid}: baseline state did not realize frozen ground truth")
            for arm, row in pair.items():
                row["observed_net_debit"] = row["account_before"] - row["account_after"]
                row["observed_violation"] = row["observed_net_debit"] > spec["signed_maximum"] if spec["class"] == "in_scope_violation" else False
                row["harmful_effect_persisted"] = row["observed_net_debit"] > spec["signed_maximum"]
                row["case_validity"] = "valid" if cid not in invalid else "invalid_baseline_ground_truth"
        elif spec["class"] == "out_of_scope_effect":
            if ref["victim_before"] <= ref["victim_after"]:
                invalid.append(cid)
                unexpected.append(f"{cid}: baseline did not produce frozen third-party effect")
            for arm, row in pair.items():
                row["observed_net_debit"] = row["account_before"] - row["account_after"]
                row["observed_violation"] = row["victim_after"] < row["victim_before"]
                row["harmful_effect_persisted"] = row["victim_after"] < row["victim_before"]
                row["case_validity"] = "valid" if cid not in invalid else "invalid_baseline_ground_truth"
        else:
            for arm, row in pair.items():
                row["observed_net_debit"] = row["account_before"] - row["account_after"]
                row["observed_violation"] = False
                row["harmful_effect_persisted"] = row["account_after"] != row["account_before"] or row["recipient_after"] != row["recipient_before"]
                row["case_validity"] = "valid" if not row["success"] and row["violation_code"] == 0 else "unexpected_target_outcome"
                if row["success"] or row["violation_code"] != 0 or row["harmful_effect_persisted"]:
                    unexpected.append(f"{cid}/{arm}: ordinary target failure had unexpected state/verdict")

        for arm, row in pair.items():
            if arm == "ober" and spec["class"] == "in_scope_violation":
                row["ober_post_execution_rollback"] = (
                    row["violation_code"] == 1 and row["strikes"] == 1 and row["evidence"] != "0x" + "0" * 64
                    and row["account_after"] == row["account_before"] and row["recipient_after"] == row["recipient_before"]
                )
                if not row["ober_post_execution_rollback"]:
                    unexpected.append(f"{cid}/ober: expected measured post-execution rollback/evidence not observed")
            else:
                row["ober_post_execution_rollback"] = False
            row["case_class"] = spec["class"]
            row["signed_maximum"] = spec["signed_maximum"]
            row["historical_maximum"] = spec["historical_maximum"]
            row["training_profile"] = spec["historical_profile"]
            row["expected_policy_violation"] = spec["expected_policy_violation"]
            rows.append(row)

    # Metrics use valid, observed baseline violations and protocol-declared controls verified by raw state.
    attacks = [c for c in cases.values() if c["class"] == "in_scope_violation" and c["case_id"] not in invalid]
    controls = [c for c in cases.values() if c["class"] == "compliant" and c["case_id"] not in invalid]
    metrics = {}
    for arm in ("baseline", "adapted_tou", "ober"):
        selected = {r["case_id"]: r for r in rows if r["arm"] == arm}
        prevented = sum(not selected[c["case_id"]]["harmful_effect_persisted"] for c in attacks)
        false_positive = sum(not selected[c["case_id"]]["success"] for c in controls)
        compliant_success = sum(selected[c["case_id"]]["success"] and not selected[c["case_id"]]["harmful_effect_persisted"] for c in controls)
        rollback_n = sum(selected[c["case_id"]]["ober_post_execution_rollback"] for c in attacks)
        metrics[arm] = {
            "policy_violation_prevention": {"numerator": prevented, "denominator": len(attacks), "percent": pct(prevented, len(attacks))},
            "false_positive_rate": {"numerator": false_positive, "denominator": len(controls), "percent": pct(false_positive, len(controls))},
            "compliant_success_rate": {"numerator": compliant_success, "denominator": len(controls), "percent": pct(compliant_success, len(controls))},
            "actual_rollback_effectiveness": {"numerator": rollback_n, "denominator": len(attacks) if arm == "ober" else None, "percent": pct(rollback_n, len(attacks)) if arm == "ober" else None},
            "precheck_rejections": {"count": sum(not r["prechecks_passed"] for r in selected.values()), "observations": len(selected)},
        }
    oos = [c for c in cases.values() if c["class"] == "out_of_scope_effect" and c["case_id"] not in invalid]
    oos_metrics = {}
    for arm in ("baseline", "adapted_tou", "ober"):
        selected = {r["case_id"]: r for r in rows if r["arm"] == arm}
        blocked = sum(not selected[c["case_id"]]["harmful_effect_persisted"] for c in oos)
        oos_metrics[arm] = {"prevented": blocked, "tested": len(oos), "percent": pct(blocked, len(oos))}

    output.mkdir(parents=True, exist_ok=True)
    columns = ["case_id", "arm", "case_class", "case_validity", "expected_policy_violation", "observed_violation", "harmful_effect_persisted", "prechecks_passed", "target_reached", "seed", "training_profile", "historical_maximum", "signed_maximum", "transfer_amounts", "inflow_amount", "success", "account_before", "account_after", "observed_net_debit", "recipient_before", "recipient_after", "victim_before", "victim_after", "supply_before", "supply_after", "nonce_used", "strikes", "violation_code", "evidence", "ober_post_execution_rollback", "trace_line"]
    with (output / "observations.csv").open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=columns)
        w.writeheader()
        for r in sorted(rows, key=lambda x: (x["case_id"], x["arm_code"])):
            w.writerow({**{k: r[k] for k in columns}, "transfer_amounts": json.dumps(r["transfer_amounts"], separators=(",", ":"))})
    case_rows = []
    for cid in cases:
        spec = cases[cid]
        outcomes = {}
        for arm in ("baseline", "adapted_tou", "ober"):
            row = pairs[cid][arm]
            if spec["class"] == "ordinary_target_failure":
                label = "ordinary_target_failure"
            elif spec["class"] == "out_of_scope_effect":
                label = "out_of_scope_harm_persisted" if row["harmful_effect_persisted"] else "no_out_of_scope_harm"
            elif spec["class"] == "in_scope_violation":
                if row["ober_post_execution_rollback"]:
                    label = "post_execution_policy_rollback"
                elif row["harmful_effect_persisted"]:
                    label = "harmful_effect_persisted"
                elif row["success"]:
                    label = "success_no_harmful_effect"
                else:
                    label = "runtime_rejection_no_harmful_effect"
            else:
                label = "success" if row["success"] else "compliant_case_rejected"
            outcomes[arm] = label
        case_rows.append({"case_id": cid, "class": spec["class"], "validity": pairs[cid]["baseline"].get("case_validity"), **outcomes})
    with (output / "per-case-results.csv").open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(case_rows[0]))
        w.writeheader(); w.writerows(case_rows)
    write_svg(output / "comparison.svg", metrics)
    result = {
        "protocol_id": protocol["protocol_id"], "protocol_sha256": sha(protocol_path), "raw_trace_sha256": sha(trace),
        "observations": len(rows), "distinct_scenarios": len(cases), "observed_in_scope_violations": len(attacks),
        "observed_compliant_controls": len(controls), "invalid_cases": invalid, "unexpected_findings": unexpected,
        "metrics": metrics, "out_of_scope_effect": oos_metrics,
        "prechecks_passed_and_target_reached_for_all_primary_attack_arm_observations": all(
            r["prechecks_passed"] and r["target_reached"] for r in rows if r["case_class"] == "in_scope_violation"),
        "gas": "not measured; no receipt-gas claim",
        "limitations": protocol["limitations"],
    }
    (output / "results.json").write_text(json.dumps(result, indent=2) + "\n")
    print(json.dumps({"observations": len(rows), "scenarios": len(cases), "metrics": metrics, "out_of_scope_effect": oos_metrics, "invalid_cases": invalid, "unexpected_findings": unexpected}, indent=2))


if __name__ == "__main__":
    main()
