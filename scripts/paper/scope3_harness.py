"""Paired measurement coordinator and collectors, validated offline only.

There is deliberately no RPC transport or live collection CLI in this phase.
Adapters isolate measurement from pairing, reset and security validation.
"""
import copy
from collections import defaultdict

from scope3_common import SYNTHETIC, canonical, digest, integer, manifest_check, require


def initial_state(case, fixture):
    recipients = sorted({c["recipient"] for c in case["calls"]} | {a["recipient"] for a in case["assets"]})
    balances = {f"{token}|{holder}": case["initial_token_balance"] if holder == fixture["account"] else "0"
                for token in fixture["tokens"] for holder in [fixture["account"], *recipients]}
    return {"balances": balances, "allowances": {}, "native": {"account": "0", "owner": str(10**22), "agent": str(10**22)},
            "owner": fixture["owner"], "agent": fixture["agent"], "account": fixture["account"],
            "registered": True, "paused": False, "strikes": 0, "quarantined": False, "threshold": 3,
            "used_nonces": {case["nonce"]: False}, "agent_outer_nonce": 0, "owner_outer_nonce": 18,
            "block": {"number": 18, "timestamp": 1700000018, "hash": "SYNTHETIC_SETUP_BLOCK"}, "evidence": {}}


def expected_events(case, account):
    return [{"token": c["token"], "from": account, "to": c["recipient"], "amount": c["amount"]} for c in case["calls"]]


def check_receipt(observation, packet_hash, mode, timestamp):
    r = observation["receipt"]
    require(integer(r["gasUsed"]) > 0 and integer(r["effectiveGasPrice"]) >= 0, "invalid receipt gas/price")
    require(r["transactionHash"] == observation["transaction_hash"], "receipt identity mismatch")
    require(observation["packet_hash"] == packet_hash, "submitted packet mismatch")
    require(r["chainId"] == 31337 and r["timestamp"] == timestamp, "chain/timestamp mismatch")
    if mode == "latency":
        require(observation["trace"] is None, "tracing inside EL")
        ns = integer(observation["elapsed_ns"])
        require(ns > 0 and observation["polling_interval_ms"] == 4000, "invalid EL metadata")
        require(abs(ns / 1e6 - observation["elapsed_ms"]) < 1e-9, "EL units mismatch")
        require(observation["timer_boundary"] == "signed_submit_to_receipt", "EL boundary mismatch")
    else:
        require(observation["elapsed_ns"] is None and observation["elapsed_ms"] is None, "non-EL timing substituted")
        if mode == "profile":
            require(isinstance(observation["trace"], dict) and observation["trace"].get("structLogs"), "missing profile trace")
    return {"receipt_transaction_gas": r["gasUsed"],
            "total_transaction_fee_wei": str(integer(r["gasUsed"]) * integer(r["effectiveGasPrice"])),
            "PEC_complete": None, "NE_whole_program_predicates": None,
            "partial_policy_gas": observation.get("partial_policy_gas"),
            "external_validator_entries": observation.get("external_validator_entries"),
            "internal_helper_entries": observation.get("internal_helper_entries"),
            "source_comparisons": observation.get("source_comparisons")}


def validate_benign(case, pre, post, observation):
    require(observation["receipt"]["status"] == "success", "legitimate transaction failed")
    expected = copy.deepcopy(pre)
    for call in case["calls"]:
        source = f"{call['token']}|{pre['account']}"
        target = f"{call['token']}|{call['recipient']}"
        expected["balances"][source] = str(integer(expected["balances"][source]) - integer(call["amount"]))
        expected["balances"][target] = str(integer(expected["balances"][target]) + integer(call["amount"]))
    require(pre["used_nonces"][case["nonce"]] is False, "signed nonce already used")
    expected["used_nonces"][case["nonce"]] = True
    expected["agent_outer_nonce"] += 1
    fee = integer(observation["receipt"]["gasUsed"]) * integer(observation["receipt"]["effectiveGasPrice"])
    expected["native"]["agent"] = str(integer(pre["native"]["agent"]) - fee)
    require(expected["native"]["agent"][0] != "-", "insufficient synthetic gas balance")
    expected["block"] = post["block"]
    require(post["block"]["number"] == pre["block"]["number"] + 1
            and post["block"]["timestamp"] == case["timestamp"], "block progression mismatch")
    require(post == expected, "legitimate post-state/authorization/nonce/evidence mismatch")
    require(observation["events"]["intent_executed"] is True
            and observation["events"]["violation"] is None, "success event mismatch")
    require(observation["target_events"] == expected_events(case, pre["account"]), "target effect/order mismatch")
    # Gas-fee and block metadata differences are declared, not normalized away from readbacks.
    semantic = {k: post[k] for k in ["balances", "allowances", "used_nonces", "registered", "paused", "strikes", "quarantined", "threshold", "evidence"]}
    return {"verified": True, "semantic_post_hash": digest(semantic), "kind": "LEGITIMATE_COMPLETION"}


def validate_security(kind, nonce, pre, post, observation, expected_error=None, expected_code=None):
    """Explicit security collector contract; synthetic/saved evidence is not a live certificate."""
    require(pre["balances"] == post["balances"] and pre["allowances"] == post["allowances"], "harmful state survived")
    require(all(pre[k] == post[k] for k in ["owner", "agent", "account", "registered", "paused", "threshold"]), "security authorization configuration changed")
    events = observation["events"]
    if kind in ["POLICY_REJECTION", "ROLLBACK"]:
        require(observation["receipt"]["status"] == "success", "policy violation lost outer frame")
        require(pre["used_nonces"][nonce] is False and post["used_nonces"][nonce] is True, "policy nonce semantics")
        require(post["strikes"] == pre["strikes"] + 1 and post["threshold"] == pre["threshold"], "strike/threshold mismatch")
        require(post["quarantined"] == (post["strikes"] >= post["threshold"]), "quarantine transition mismatch")
        record = events["violation"]
        require(isinstance(record, dict) and record.get("evidence_hash"), "missing violation event")
        stored = post["evidence"].get(record["evidence_hash"])
        require(stored == record and stored.get("nonce") == nonce and stored.get("strikes") == post["strikes"], "stored violation mismatch")
        require(expected_code is not None and record.get("code") == expected_code, "scenario violation code mismatch")
        require(record.get("quarantined") == post["quarantined"] and record.get("agent") == pre["agent"], "evidence identity/containment mismatch")
        require(all(post["evidence"].get(k) == v for k, v in pre["evidence"].items()), "prior evidence erased")
        if kind == "ROLLBACK":
            proof = observation.get("rollback_proof") or {}
            logs = proof.get("structLogs", [])
            writes = [i for i, s in enumerate(logs) if s.get("op") == "SSTORE" and s.get("depth", 0) >= 2]
            reverts = [i for i, s in enumerate(logs) if s.get("op") == "REVERT" and s.get("depth") == 2]
            require(writes and reverts and min(writes) < max(reverts), "rollback was not exercised")
            require(proof.get("source_stage") == "_validateOutcomes" and proof.get("violation_code") == record.get("code"), "postcondition failure provenance missing")
        return {"verified": True, "kind": kind, "rollback_exercised": kind == "ROLLBACK"}
    if kind in ["AUTH_REJECTION", "QUARANTINE_DENIAL", "NONOWNER_RECOVERY"]:
        require(observation["receipt"]["status"] == "reverted", "security rejection receipt")
        require(pre["used_nonces"] == post["used_nonces"] and pre["evidence"] == post["evidence"], "rejection changed nonce/evidence")
        require(pre["strikes"] == post["strikes"] and pre["quarantined"] == post["quarantined"], "rejection changed containment")
        expected = "AgentQuarantinedError" if kind == "QUARANTINE_DENIAL" else "OwnableUnauthorizedAccount" if kind == "NONOWNER_RECOVERY" else expected_error
        require(expected, "missing preregistered error")
        require(observation.get("decoded_error") == expected, "scenario-specific error missing")
        if kind == "QUARANTINE_DENIAL":
            require(pre["quarantined"] is True, "not a quarantined attempt")
        if kind == "NONOWNER_RECOVERY":
            require(observation.get("caller") and observation["caller"] != pre["owner"], "not a non-owner recovery attempt")
        return {"verified": True, "kind": kind, "rollback_exercised": False}
    if kind == "ORDINARY_TARGET_FAILURE":
        require(observation["receipt"]["status"] == "success" and events.get("execution_failed") is True, "target failure provenance")
        require(pre["used_nonces"][nonce] is False and post["used_nonces"][nonce] is True and post["strikes"] == pre["strikes"]
                and post["evidence"] == pre["evidence"], "target failure nonce/strike rules")
        return {"verified": True, "kind": "RELIABILITY_CONTROL_NOT_ARR"}
    if kind in ["OWNER_UNQUARANTINE", "OWNER_RESET"]:
        expected = copy.deepcopy(pre)
        expected["quarantined" if kind == "OWNER_UNQUARANTINE" else "strikes"] = False if kind == "OWNER_UNQUARANTINE" else 0
        # Administrative fee/block/outer-nonce bookkeeping is outside this semantic view.
        keys = ["balances", "allowances", "used_nonces", "registered", "paused", "strikes", "quarantined", "threshold", "evidence"]
        require(observation.get("caller") == pre["owner"] and observation["receipt"]["status"] == "success", "owner recovery authorization")
        require(all(post[k] == expected[k] for k in keys), "owner recovery semantics changed")
        return {"verified": True, "kind": kind}
    raise ValueError("unsupported security kind; never assume acceptance")


class SyntheticAdapter:
    """Hand-set unit-test receipts, NOT a SCOPE gas model or real implementation."""
    origin = SYNTHETIC

    def __init__(self, scope_numerator=4, scope_denominator=5):
        self.ratio = (scope_numerator, scope_denominator)
        self.state = None
        self.snapshots = {}
        self.counter = 0

    def setup(self, case, fixture, arm):
        self.state = initial_state(case, fixture)

    def read_state(self):
        return copy.deepcopy(self.state)

    def snapshot(self):
        self.counter += 1
        self.snapshots[self.counter] = self.read_state()
        return self.counter

    def restore(self, snapshot):
        self.state = self.snapshots.pop(snapshot)
        return True

    def measure(self, case, arm, mode, binding, repetition):
        require(mode != "profile", "synthetic adapter does not fabricate trace profiles; use saved trace collectors")
        base = 200000 + 100 * (case["block"] + case["case"])
        used = base if arm == "v2" else base * self.ratio[0] // self.ratio[1]
        transaction_hash = "0x" + digest([case["id"], arm, mode, repetition, SYNTHETIC])
        observation = {"origin": SYNTHETIC, "packet_hash": binding["packet_hash"], "transaction_hash": transaction_hash,
            "receipt": {"transactionHash": transaction_hash, "status": "success", "gasUsed": str(used),
                        "effectiveGasPrice": "1000000000", "chainId": 31337, "timestamp": case["timestamp"]},
            "elapsed_ns": "2000000" if mode == "latency" else None, "elapsed_ms": 2.0 if mode == "latency" else None,
            "polling_interval_ms": 4000, "timer_boundary": "signed_submit_to_receipt", "trace": None,
            "events": {"intent_executed": True, "violation": None}, "target_events": expected_events(case, self.state["account"])}
        for call in case["calls"]:
            a, b = f"{call['token']}|{self.state['account']}", f"{call['token']}|{call['recipient']}"
            self.state["balances"][a] = str(integer(self.state["balances"][a]) - integer(call["amount"]))
            self.state["balances"][b] = str(integer(self.state["balances"][b]) + integer(call["amount"]))
        self.state["used_nonces"][case["nonce"]] = True
        self.state["agent_outer_nonce"] += 1
        self.state["native"]["agent"] = str(integer(self.state["native"]["agent"]) - used * 10**9)
        self.state["block"] = {"number": 19, "timestamp": case["timestamp"], "hash": transaction_hash}
        return observation


class PairedHarness:
    def __init__(self, manifest, bindings, adapter, journal=None):
        self.manifest = manifest_check(manifest)
        require(adapter.origin == SYNTHETIC, "live collection is not implemented or authorized")
        require(bindings["origin"] in ["GENERATED_UNEXECUTED_SIGNED_INPUTS", "SYNTHETIC_PACKET_FIXTURES"]
                and bindings["workload_hash"] == manifest["manifest_hash"], "binding/workload mismatch")
        if "content_hash" in bindings:
            require(bindings["content_hash"] == digest({k: v for k, v in bindings.items() if k != "content_hash"}), "binding content integrity mismatch")
        self.bindings = {b["case_id"]: b for b in bindings["cases"]}
        require(len(self.bindings) == len(bindings["cases"]), "duplicate binding")
        self.adapter, self.journal = adapter, journal

    def run(self, cell, mode="gas", repetitions=None, include_warmups=True):
        repetitions = repetitions if repetitions is not None else 30 if mode == "latency" else 1
        require(mode in ["gas", "latency", "profile"] and repetitions > 0, "invalid schedule request")
        require(mode == "latency" or repetitions == 1, "gas/profile repetitions must not inflate case N")
        rows = []
        cases = [c for c in self.manifest["cases"] if c["cell"] == cell and (mode == "gas" or c["latency_profile_selected"])]
        require(cases, "unknown cell")
        ranking = {(b["cell"], b["block"]): i for i, b in enumerate(self.manifest["block_order"])}
        cases.sort(key=lambda c: (ranking[(cell, c["block"])], c["case_order_key"]))
        schedule = []
        for block in sorted({c["block"] for c in cases}, key=lambda b: ranking[(cell, b)]):
            if include_warmups:
                schedule.extend((w, "WARMUP", 1) for w in self.manifest.get("warmups", [])
                                if w["cell"] == cell and w["block"] == block and w["warmup_mode"] == mode)
            schedule.extend((c, "MEASURED", repetitions) for c in cases if c["block"] == block)
        for case, phase, repeat_count in schedule:
            binding = self.bindings[case["id"]]
            require(binding["semantics_hash"] == case["semantics_hash"] and binding["packet_hash"] == digest(binding["packet"]), "packet semantics/integrity mismatch")
            pair_pre = pair_post = None
            for repetition in range(repeat_count):
                order = list(reversed(case["arm_order"])) if mode == "latency" and repetition % 2 else case["arm_order"]
                for arm in order:
                    self.adapter.setup(case, self.manifest["fixture"], arm)
                    pre = self.adapter.read_state()
                    if pair_pre is None:
                        pair_pre = digest(pre)
                    require(digest(pre) == pair_pre, "starting states not equivalent")
                    snapshot = self.adapter.snapshot()
                    observation = None
                    try:
                        observation = self.adapter.measure(case, arm, mode, binding, repetition)
                        require(observation["origin"] == SYNTHETIC, "unexpected measurement origin")
                        post = self.adapter.read_state()
                        metrics = check_receipt(observation, binding["packet_hash"], mode, case["timestamp"])
                        security = validate_benign(case, pre, post, observation)
                        if pair_post is None:
                            pair_post = security["semantic_post_hash"]
                        require(pair_post == security["semantic_post_hash"], "paired semantic outcomes differ")
                        row = {"origin": SYNTHETIC, "case_id": case["id"], "cell": cell, "block": case["block"], "arm": arm,
                               "mode": mode, "phase": phase, "repetition": repetition, "semantics_hash": case["semantics_hash"],
                               "packet_hash": binding["packet_hash"], "manifest_hash": self.manifest["manifest_hash"],
                               "pre_hash": digest(pre), "post_semantics_hash": security["semantic_post_hash"],
                               "observation": observation, "metrics": metrics, "security": security}
                    except Exception as error:
                        if self.journal:
                            self.journal({"status": "FAILED_NOT_RETRIED", "case_id": case["id"], "arm": arm, "observation": observation,
                                          "pre": pre, "post": self.adapter.read_state(), "error": str(error)})
                        raise
                    finally:
                        restored = self.adapter.restore(snapshot) is True
                        reset_readback = self.adapter.read_state()
                        reset_ok = restored and digest(reset_readback) == digest(pre)
                        if not reset_ok and self.journal:
                            self.journal({"status": "RESET_FAILED_NOT_RETRIED", "case_id": case["id"], "arm": arm, "observation": observation})
                        require(reset_ok, "reset/state verification failed")
                    row["reset_verified"] = True
                    row["state_readbacks"] = {"pre": pre, "post": post, "reset": reset_readback}
                    if self.journal:
                        self.journal(row)
                    rows.append(row)
        return rows
