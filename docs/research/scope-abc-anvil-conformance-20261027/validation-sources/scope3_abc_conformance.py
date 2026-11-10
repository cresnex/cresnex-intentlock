"""Read-only validation of actual A/B/C conformance; never enables collection."""
from collections import defaultdict
from scope3_common import load, require, digest
from scope3_baselines import validate_plan, _validate_transition

ORIGIN = "LOCAL_ANVIL_INTEGRATION_DIAGNOSTIC_NOT_RESEARCH"


def validate_conformance(plan, directory):
    validate_plan(plan)
    complete = load(directory / "complete.json")
    require(complete["status"] == "PASS" and complete["comparative_collection_enabled"] is False
            and complete["diagnostic_transactions"] == 17 and complete["na_arm_cohort_slots"] == 10, "conformance incomplete")
    rows = [load_line(line) for line in (directory / "observations.jsonl").read_text().splitlines()]
    grouped = defaultdict(list)
    contexts = {c["id"]: c for c in plan["contexts"] if c["context"] == 0}
    seen = set()
    for row in rows:
        arm, identity, index = row["arm"], row["context_id"], row["index"]
        require(arm in ["A", "B", "C"] and identity in contexts and row["origin"] == ORIGIN, "unapproved observation")
        require((arm, identity, index) not in seen, "duplicate conformance observation")
        seen.add((arm, identity, index))
        context, fixture = contexts[identity], plan["fixtures"][arm]
        require(context["arms"][arm]["status"] != "N/A", "unsupported cohort executed")
        require(type(index) is int and 0 <= index < len(context["arms"][arm]["steps"]), "invalid conformance step")
        require(row["plan_hash"] == plan["plan_hash"] and row["fixture_hash"] == fixture["fixture_hash"], "conformance provenance")
        result = _validate_transition(context, arm, index, fixture, row["pre"], row["post"], row["raw"], ORIGIN)
        step = context["arms"][arm]["steps"][index]
        require(row["authorization"] == {"on_chain_digest": step["authorization_digest"],
                "recovered_signer": fixture["agent"] if step["action"] == "bad_signature" else fixture["owner"],
                "owner": fixture["owner"], "agent_registration": None}, "authorization evidence mismatch")
        require(row["raw"]["stored_violation"] is None and row["raw"]["rollback_proof"] is None, "unsupported evidence fabricated")
        require(row["pre"]["contract_creation_nonce"] == row["post"]["contract_creation_nonce"] == 1
                and len(row["pre"]["raw_storage"]) == len(row["post"]["raw_storage"]) == 16, "storage/CREATE nonce mismatch")
        require(row["classification"] == result["kind"], "classification mismatch")
        require(row["pre"]["raw_storage"] == row["post"]["raw_storage"], "unexpected root storage effects")
        grouped[(arm, identity)].append(row)
    required = {(arm, c["id"], i) for c in contexts.values() for arm in ["A", "B", "C"]
                if c["arms"][arm]["status"] != "N/A" for i in range(len(c["arms"][arm]["steps"]))}
    require(seen == required and len(seen) == 17, "missing/incomplete conformance denominator")
    na = [load_line(line) for line in (directory / "na-slots.jsonl").read_text().splitlines()]
    expected_na = {(arm, c["id"]) for c in contexts.values() for arm in ["A", "B", "C"] if c["arms"][arm]["status"] == "N/A"}
    require(len(na) == len(expected_na) == 10 and {(x["arm"], x["context_id"]) for x in na} == expected_na
            and all(x["status"] == "N/A" and x["observations"] is None and x["reason"] for x in na), "N/A ledger mismatch")
    resets = [load_line(line) for line in (directory / "resets.jsonl").read_text().splitlines()]
    require(len(resets) == len(grouped) == 14, "reset denominator mismatch")
    reset_map = {(r["arm"], r["context_id"]): r for r in resets}
    require(len(reset_map) == 14, "duplicate reset")
    for key, sequence in grouped.items():
        sequence.sort(key=lambda x: x["index"])
        baseline = load(directory / key[0] / "verified-initial-state.json")
        require(sequence[0]["pre"] == baseline, "not a verified initial state")
        for previous, current in zip(sequence, sequence[1:]):
            require(previous["post"] == current["pre"], "sequential state continuity mismatch")
        r = reset_map[key]
        require(r["verified"] is True and r["pre"] == r["reset"] == baseline, "reset mismatch")
    return {"origin": ORIGIN, "status": "PASS", "actual_observations": 17, "verified_cohort_resets": 14,
            "per_baseline": {a: sum(r["arm"] == a for r in rows) for a in ["A", "B", "C"]},
            "PEC_complete": None, "NE_whole_program_predicates": None,
            "comparative_collection_enabled": False, "scientific_endpoint_accepted": False}


def load_line(line):
    from analyze_scope_baseline import decode
    return decode(line)
