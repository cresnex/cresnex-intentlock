"""Read-only bridge: independently check offline V2 adapter success fixtures.

No collection command or transport. Existing paired coordinator remains closed.
"""
from scope3_common import digest, require
from scope3_harness import check_receipt, validate_benign

ORIGIN = "SYNTHETIC_ADAPTER_FIXTURE_NOT_MEASURED"


def validate_v2_fixture(envelope):
    require(envelope["origin"] == ORIGIN, "offline adapter fixture required")
    case, row, observation = envelope["case"], envelope["row"], envelope["observation"]
    require(case["semantics_hash"] == digest({k: v for k, v in case.items() if k != "semantics_hash"}), "case integrity")
    require(row["origin"] == ORIGIN and row["arm"] == "v2" and row["case_id"] == case["id"], "fixture identity")
    require(row["security"]["kind"] == "LEGITIMATE_SUCCESS", "success fixture bridge only")
    require(row["reset_verified"] is True and digest(row["pre"]) == digest(row["reset"]), "fixture reset mismatch")
    require(row["PEC_complete"] is None and row["NE_whole_program_predicates"] is None, "uncertified primary metric")
    require(observation["transaction_hash"] == row["transaction_hash"], "transaction identity")
    require(digest(row["receipt"]) == digest({k: v for k, v in observation["receipt"].items() if k not in ["chainId", "timestamp"]}), "raw receipt mismatch")
    metrics = check_receipt(observation, row["packet_hash"], row["mode"], case["timestamp"])
    security = validate_benign(case, row["pre"], row["post"], observation)
    return {"origin": ORIGIN, "security": security, "metrics": metrics,
            "scientific_endpoint_accepted": False, "live_collection_enabled": False}
