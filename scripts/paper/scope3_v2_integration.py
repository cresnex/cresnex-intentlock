"""Read-only revalidation of V2 Anvil integration success using coordinator code.

No live collector, transport or research result is enabled by this reader.
"""
from scope3_common import digest, require
from scope3_harness import check_receipt, validate_benign

ORIGIN = "LOCAL_ANVIL_INTEGRATION_DIAGNOSTIC_NOT_RESEARCH"


def validate_integration_success(envelope):
    require(envelope["origin"] == ORIGIN, "integration diagnostic required")
    case, row, observation = envelope["case"], envelope["row"], envelope["observation"]
    require(case["semantics_hash"] == digest({k: v for k, v in case.items() if k != "semantics_hash"}), "case integrity")
    require(row["origin"] == ORIGIN and row["arm"] == "v2" and row["case_id"] == case["id"], "integration identity")
    require(row["security"]["kind"] == "LEGITIMATE_SUCCESS", "success bridge only")
    require(row["reset_verified"] is True and digest(row["reset"]) == digest(row["pre"]), "reset mismatch")
    require(row["PEC_complete"] is None and row["NE_whole_program_predicates"] is None, "uncertified primary metric")
    require(observation["transaction_hash"] == row["transaction_hash"], "receipt identity")
    require(digest(row["receipt"]) == digest({k: v for k, v in observation["receipt"].items() if k not in ["chainId", "timestamp"]}), "raw receipt mismatch")
    metrics = check_receipt(observation, row["packet_hash"], row["mode"], case["timestamp"])
    result = validate_benign(case, row["pre"], row["post"], observation)
    return {"origin": ORIGIN, "metrics": metrics, "security": result,
            "research_collection_enabled": False, "scientific_endpoint_accepted": False}
