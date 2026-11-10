"""Paired cluster inference on offline fixtures; never a scientific claim gate."""
from collections import defaultdict
from fractions import Fraction
from functools import lru_cache
import hashlib
import json

from scope3_common import SYNTHETIC, digest, integer, manifest_check, require
from scope3_common import jaccard
from analyze_scope_phase2 import latency_summary


@lru_cache(maxsize=4)
def cluster_draws(seed, clusters, resamples):
    require(clusters > 1 and resamples > 0, "invalid bootstrap size")
    limit = 2**256 - (2**256 % clusters)
    counter, draws = 0, []
    while len(draws) < clusters * resamples:
        raw = hashlib.sha256(json.dumps([seed, str(counter)], separators=(",", ":")).encode()).digest()
        counter += 1
        value = int.from_bytes(raw, "big")
        if value < limit:
            draws.append(value % clusters)
    return tuple(tuple(draws[i:i + clusters]) for i in range(0, len(draws), clusters))


def quantile_exact(values, probability):
    require(values, "empty quantile")
    ordered = sorted(values)
    position = (len(ordered) - 1) * probability
    lower = position.numerator // position.denominator
    upper = min(lower + 1, len(ordered) - 1)
    return ordered[lower] + (ordered[upper] - ordered[lower]) * (position - lower)


def primary_analysis(manifest, rows, config):
    manifest_check(manifest)
    require(digest(config) == manifest["config_hash"], "post-hoc configuration change")
    require(config["bootstrap_resamples"] == 10000 and Fraction(config["lower_quantile"]) == Fraction(1, 20)
            and Fraction(config["reduction_target"]) == Fraction(1, 10), "predefined inference procedure changed")
    primary = {c["id"]: c for c in manifest["cases"] if c["cell"] == config["primary_cell"]}
    require(len(primary) == 200 and len({c["amount"] for c in primary.values()}) == 200, "200 distinct controlled primary contexts required")
    selected, excluded = {}, 0
    for row in rows:
        if row["phase"] == "WARMUP" or row["mode"] != "gas" or row["cell"] != config["primary_cell"]:
            excluded += 1
            continue
        case_id, arm = row["case_id"], row["arm"]
        require(case_id in primary and arm in ["v2", "scope"], "unknown primary row")
        require((case_id, arm) not in selected and row["repetition"] == 0, "duplicate primary observation")
        case = primary[case_id]
        require(row["manifest_hash"] == manifest["manifest_hash"] and row["semantics_hash"] == case["semantics_hash"], "analysis provenance mismatch")
        require(row["origin"] == SYNTHETIC, "this offline analyzer cannot certify new research measurements")
        require(row["reset_verified"] and row["security"]["verified"], "unresolved/security-failed primary row")
        require(row["metrics"]["PEC_complete"] is None and row["metrics"]["NE_whole_program_predicates"] is None, "uncertified full metric supplied")
        used = integer(row["observation"]["receipt"]["gasUsed"])
        require(used > 0 and row["observation"]["receipt"]["status"] == "success", "failed/invalid gas observation")
        selected[(case_id, arm)] = row
    require(len(selected) == 400, "missing paired contexts; denominator cannot shrink")
    blocks = defaultdict(lambda: [0, 0, 0])
    pairs = []
    for case_id, case in sorted(primary.items()):
        v, s = selected[(case_id, "v2")], selected[(case_id, "scope")]
        for field in ["packet_hash", "pre_hash", "post_semantics_hash"]:
            require(v[field] == s[field], f"paired {field} mismatch")
        require(v["block"] == s["block"] == case["block"], "cluster mismatch")
        vg, sg = integer(v["observation"]["receipt"]["gasUsed"]), integer(s["observation"]["receipt"]["gasUsed"])
        block = blocks[case["block"]]
        block[0] += vg
        block[1] += sg
        block[2] += 1
        pairs.append({"case_id": case_id, "block": case["block"], "v2_gas_fixture": vg, "scope_gas_fixture": sg})
    require(set(blocks) == set(range(20)) and {b[2] for b in blocks.values()} == {10}, "20 intact paired fixture clusters required")
    totals = [blocks[b] for b in range(20)]
    point = Fraction(sum(v - s for v, s, _ in totals), sum(v for v, _, _ in totals))
    draws = cluster_draws(config["stats_seed"], 20, config["bootstrap_resamples"])
    bootstrap = [Fraction(sum(totals[i][0] - totals[i][1] for i in sample), sum(totals[i][0] for i in sample)) for sample in draws]
    lower = quantile_exact(bootstrap, Fraction(config["lower_quantile"]))
    target = Fraction(config["reduction_target"])
    return {"origin": SYNTHETIC, "status": "STATISTICAL_PROCEDURE_TEST_ONLY_NOT_RESEARCH_RESULTS", "paired_contexts": 200,
            "structural_templates": 1, "fixture_clusters": 20, "pairs_per_cluster": 10,
            "point_reduction_fixture": float(point), "point_exact": str(point), "one_sided_95_lower_fixture": float(lower),
            "lower_exact": str(lower), "resamples": len(draws), "cluster_draws_hash": digest(draws),
            "statistical_threshold_test_met": point >= target and lower >= target,
            "scientific_endpoint_accepted": False,
            "claim_blockers": ["synthetic fixtures, not measured results", "SCOPE implementation/commit absent",
                               "independent full security-cohort gates not run", "measurement approval absent"],
            "PEC_complete": None, "NE_whole_program_predicates": None, "excluded_warmup_or_nonprimary_rows": excluded,
            "paired_rows": pairs}


def summarize_collectors(rows):
    groups = defaultdict(list)
    for row in rows:
        if row["phase"] == "MEASURED" and row["mode"] == "latency":
            groups[(row["case_id"], row["arm"])].append(row["observation"]["elapsed_ms"])
    return {"origin": SYNTHETIC, "EL_by_context_and_arm": {"/".join(k): latency_summary(v) for k, v in groups.items()},
            "warmups_excluded": sum(r["phase"] == "WARMUP" for r in rows),
            "PEC_complete": None, "NE_whole_program_predicates": None,
            "note": "Timing repetitions are not independent workload or security-case samples."}


def overlap_descriptors(manifest, bindings):
    """Input properties, not measurements: keep paper PO and group PO distinct."""
    bound = {b["case_id"]: b for b in bindings["cases"]}
    cells = defaultdict(list)
    for case in manifest["cases"]:
        record = bound[case["id"]]["PO_inter_policy_set"]
        require(record["unit"] == "whole_policy_explicit_conditions", "inter-policy set unit mismatch")
        cells[case["cell"]].append((case, record["atoms"]))
    result = {}
    for name, cases in cells.items():
        values = [jaccard(cases[i][1], cases[j][1]) for i in range(len(cases)) for j in range(i + 1, len(cases))]
        eligible = [v for v in values if v is not None]
        result[name] = {"PO_inter_policy": {"unit": "base_paper_whole_policy_instance_pairs", "unique_instances": len(cases),
                       "eligible_pairs": len(eligible), "excluded_pairs": len(values) - len(eligible),
                       "mean": sum(eligible) / len(eligible) if eligible else None},
                       "PO_within_policy": {"unit": "asset_constraint_group_pairs_within_signed_policy",
                       "means": sorted({c[0]["constraint_group_PO"]["mean"] for c in cases})}}
    return {"origin": "GENERATED_INPUT_PROPERTIES_NOT_MEASURED_RESULTS", "cells": result,
            "note": "Workload high/medium/low refers only to within-policy overlap; it does not assert the base-paper inter-policy value."}


def replay_saved_v2(profile_rows, latency_rows):
    """Read-only compatibility collector: existing six-cell smoke is not Phase 3 N=200."""
    require(len(profile_rows) == len(latency_rows) == 6, "saved smoke cardinality")
    late = {r["key"]: r for r in latency_rows}
    require(len(late) == 6, "duplicate saved latency key")
    results = []
    for row in profile_rows:
        require(row["key"] in late, "saved pair missing")
        other = late[row["key"]]
        require(row["dataset_role"] == other["dataset_role"] == "PHASE2_MICROBENCH", "saved provenance role")
        require(row["runtime"] == other["runtime"] and row["receipt"]["gasUsed"] == other["receipt"]["gasUsed"], "saved-mode runtime/gas mismatch")
        require(row["security"]["validation"]["status"] == other["security"]["validation"]["status"] == "VERIFIED", "saved outcome unresolved")
        require(other["trace"] is None and integer(other["executionTimeNs"]) > 0, "saved EL boundary")
        results.append({"key": row["key"], "saved_v2_transaction_gas": row["receipt"]["gasUsed"], "saved_v2_EL_ms": other["executionTimeMs"]})
    return {"origin": "SAVED_PHASE2_V2_ONLY", "rows": results, "scope_rows": 0, "phase3_context_pairs": 0,
            "primary_reduction": None, "PEC_complete": None, "NE_whole_program_predicates": None,
            "scientific_endpoint_accepted": False, "note": "Same V2 in two collection modes; never relabel as V2/SCOPE pairs."}
