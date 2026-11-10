"""Read-only eligibility overlay from independent conformance, not gas comparisons."""
from scope3_common import load, require
from scope3_baselines import validate_plan, common_projection
from scope3_abc_conformance import validate_conformance, load_line


def eligibility_overlay(plan, directory):
    validate_plan(plan)
    conformance = validate_conformance(plan, directory)
    rows = [load_line(line) for line in (directory / "observations.jsonl").read_text().splitlines()]
    by_arm_context = {}
    for r in rows:
        by_arm_context.setdefault((r["arm"], r["context_id"]), []).append(r)
    for values in by_arm_context.values():
        values.sort(key=lambda r: r["index"])
    result = []
    for pair in plan["pairs"]:
        row = {"pair_id": pair["id"], "context_id": pair["context_id"], "arms": pair["arms"],
               "design_eligibility": pair["status"], "reason": pair["reason"],
               "full_transaction_equivalent": False, "security_policy_equivalent": False,
               "performance_result": None, "comparative_collection_enabled": False,
               "primary_endpoint_eligible": False}
        if pair["status"] == "N/A":
            row["same_input_conformance"] = "N/A_UNSUPPORTED_OR_NON_EQUIVALENT"
        elif "D" in pair["arms"]:
            row["same_input_conformance"] = "PENDING_D_EXACT_PREPARED_INPUTS"
            row["remaining_reason"] = "prior V2 integration used other nonces/amounts/recipient; not pooled as current paired data"
        elif all((a, pair["context_id"]) in by_arm_context for a in pair["arms"]):
            a, b = [by_arm_context[(arm, pair["context_id"])] for arm in pair["arms"]]
            require(len(a) == len(b), "conformance sequence mismatch")
            require(common_projection(a[0]["pre"]) == common_projection(b[0]["pre"]), "starting financial projections differ")
            for left, right in zip(a, b):
                require(left["raw"]["provenance"]["inner_hash"] == right["raw"]["provenance"]["inner_hash"]
                        and left["classification"] == right["classification"], "non-equivalent observed action/classification")
                pa, pb = common_projection(left["post"]), common_projection(right["post"])
                # Fee debits were independently checked by validate_conformance;
                # retain raw values, omit only from the common post-effect view.
                pa["native"] = {k: v for k, v in pa["native"].items() if k != "agent"}
                pb["native"] = {k: v for k, v in pb["native"].items() if k != "agent"}
                require(pa == pb, "observed protected effects differ")
            row["same_input_conformance"] = "OBSERVED_COMMON_ACTION_C0_ONLY"
            row["evidence"] = [{"arm": a, "context_id": pair["context_id"]} for a in pair["arms"]]
        else:
            row["same_input_conformance"] = "PREPARED_INPUT_NOT_EXECUTED"
        result.append(row)
    counts = {status: sum(r["same_input_conformance"] == status for r in result) for status in sorted({r["same_input_conformance"] for r in result})}
    require(counts == {"N/A_UNSUPPORTED_OR_NON_EQUIVALENT": 104, "OBSERVED_COMMON_ACTION_C0_ONLY": 13,
                       "PENDING_D_EXACT_PREPARED_INPUTS": 36, "PREPARED_INPUT_NOT_EXECUTED": 39}, "eligibility overlay denominator mismatch")
    return {"origin": "READ_ONLY_INDEPENDENT_CONFORMANCE_ELIGIBILITY_NOT_COMPARATIVE_RESULTS", "plan_hash": plan["plan_hash"],
            "conformance": conformance, "counts": counts, "pairs": result,
            "equivalence_unit": "same inner action and explicitly declared financial-state projection",
            "not_asserted_equivalent": ["outer ABI", "authorization scope", "full code/storage/CREATE nonce", "block/state roots", "security guarantees"],
            "ready_for_measurement": False, "PEC_complete": None, "NE_whole_program_predicates": None,
            "comparative_collection_enabled": False, "scientific_endpoint_accepted": False}
