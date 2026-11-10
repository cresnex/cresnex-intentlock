"""Hand-authored, offline A/B/C/D state fixtures. Not an EVM or gas estimator."""
import copy
from scope3_common import SYNTHETIC, digest


class SyntheticBaselineAdapter:
    origin = SYNTHETIC

    def __init__(self, arm, fault=None):
        self.arm, self.fault = arm, fault
        self.snapshots = {}

    def setup(self, context, arm, fixture):
        self.fixture = fixture
        recipients = {s["effect"]["recipient"] for s in context["arms"][arm]["steps"]}
        holders = {fixture["account"], fixture["owner"], fixture["agent"]} | recipients
        self.state = {"account": fixture["account"], "owner": fixture["owner"], "agent": fixture["agent"],
                      "balances": {f"{t}|{h}": fixture["initial_token_balance"] if h == fixture["account"] else "0" for t in fixture["tokens"] for h in sorted(holders)},
                      "allowances": {f"{t}|{h}": "0" for t in fixture["tokens"] for h in sorted(holders) if h != fixture["account"]},
                      "native": copy.deepcopy(fixture["native"]), "used_nonces": {x["nonce"]: False for x in context["inputs"]},
                      "agent_outer_nonce": 0, "owner_outer_nonce": 18,
                      "chain": copy.deepcopy(fixture["chain"]), "codeHashes": copy.deepcopy(fixture["runtimeHashes"]),
                      "block": {**fixture["initial_block"], "hash": "0x" + digest([arm, "synthetic setup block"])},
                      "containment": {"registered": True, "strikes": 0, "quarantined": False, "threshold": 3} if arm == "D" else None,
                      "evidence": {} if arm == "D" else None}
        if self.fault == "initial_code":
            self.state["codeHashes"][fixture["account"]] = "0x" + "00" * 32
        if self.fault == "initial_balance":
            self.state["balances"][f"{fixture['tokens'][0]}|{fixture['account']}"] = "1"
        if self.fault == "initial_owner":
            self.state["owner"] = fixture["agent"]

    def read_state(self):
        return copy.deepcopy(self.state)

    def snapshot(self):
        self.snapshots["fixture-snapshot"] = self.read_state()
        return "fixture-snapshot"

    def restore(self, snapshot):
        if self.fault == "reset":
            return False
        self.state = self.snapshots.pop(snapshot)
        return True

    def execute(self, context, index):
        if self.fault == "missing":
            return None
        f, s, arm = self.fixture, self.state, self.arm
        step = context["arms"][arm]["steps"][index]
        action = step["action"]
        policy = arm == "D" and action in ["overspend", "insufficient_receive"]
        reverted = action in ["bad_signature", "exact_replay", "quarantined_attempt"] or (
            arm != "D" and action == "insufficient_token_balance") or (arm in ["B", "C"] and action == "overspend")
        consume = not reverted
        transfer = action == "authorized_transfer" or (arm == "A" and action == "overspend") or (
            arm != "D" and action == "insufficient_receive")
        gas = 100000 + 10000 * "ABCD".index(arm) + index * 101
        tx_hash = "0x" + digest([context["id"], arm, index, "synthetic transaction, not signed/broadcast"])
        nonce_before = s["agent_outer_nonce"]
        s["agent_outer_nonce"] += 1
        s["native"]["agent"] = str(int(s["native"]["agent"]) - gas * 10**9)
        s["block"] = {"number": s["block"]["number"] + 1, "timestamp": step["timestamp"], "hash": "0x" + digest([arm, tx_hash, "synthetic block"])}
        if consume:
            s["used_nonces"][step["nonce"]] = True
        targets = []
        if transfer:
            e = step["effect"]
            a, b = f"{e['token']}|{f['account']}", f"{e['token']}|{e['recipient']}"
            s["balances"][a] = str(int(s["balances"][a]) - int(e["amount"]))
            s["balances"][b] = str(int(s["balances"][b]) + int(e["amount"]))
            targets = [{"token": e["token"], "from": f["account"], "to": e["recipient"], "amount": e["amount"]}]
        events, stored, proof = [], None, None
        if policy:
            c = s["containment"]
            c["strikes"] += 1; c["quarantined"] = c["strikes"] >= 3
            code = 1 if action == "overspend" else 2
            key = "0x" + digest([context["id"], index, "synthetic evidence key"])
            stored = {"intentDigest": step["authorization_digest"], "agent": f["agent"], "code": code, "module": 0,
                      "callsHash": step["calls_hash"], "innerEvidenceHash": "0x" + "11" * 32,
                      "strikeCount": c["strikes"], "quarantined": c["quarantined"],
                      "blockNumber": s["block"]["number"], "timestamp": step["timestamp"]}
            events = [{"name": "IntentViolation", "evidenceHash": key,
                       **{k: stored[k] for k in ["intentDigest", "agent", "code", "module", "strikeCount", "quarantined"]}}]
            s["evidence"][key] = copy.deepcopy(stored)
            if code == 2:
                proof = {"code_hashes": copy.deepcopy(f["runtimeHashes"]), "structLogs": [{"op": "SSTORE", "depth": 3}, {"op": "REVERT", "depth": 2}]}
        elif arm == "D" and not reverted:
            events = [{"name": "IntentExecuted" if transfer else "ExecutionFailed", "intentDigest": step["authorization_digest"],
                       "agent": f["agent"], "callsHash": step["calls_hash"]}]
        error = None
        if action == "bad_signature":
            error = "InvalidOwnerSignature" if arm == "D" else "InvalidAuthorization"
        elif action == "exact_replay":
            error = "NonceAlreadyUsed" if arm == "D" else "InvalidAuthorization"
        elif action == "quarantined_attempt":
            error = "AgentQuarantinedError"
        elif action == "overspend" and arm in ["B", "C"]:
            error = "SpendExceeded" if arm == "B" else "PathRejected"
        elif action == "insufficient_token_balance" and arm != "D":
            error = "ERC20InsufficientBalance" if arm == "B" else "ExecutionFailed"
        raw = {"origin": SYNTHETIC, "packet_hash": step["packet_hash"], "transaction_hash": tx_hash,
               "transaction": {"from": f["agent"], "to": f["account"], "data": step["packet"]["data"], "nonce": nonce_before, "value": "0", "chainId": 31337},
               "receipt": {"transactionHash": tx_hash, "status": "reverted" if reverted else "success", "gasUsed": str(gas),
                           "effectiveGasPrice": "1000000000", "chainId": 31337, "timestamp": step["timestamp"],
                           "blockNumber": s["block"]["number"], "blockHash": s["block"]["hash"], "logs": []},
               "elapsed_ns": None, "elapsed_ms": None, "trace": None,
               "account_events": events, "target_events": targets, "stored_violation": stored,
               "rollback_proof": proof, "error_name": error, "revert_data": step["expected_error_data"] if error else None,
               "provenance": {"plan_context_hash": context["context_hash"], "fixture_hash": f["fixture_hash"], "baseline": arm,
                              "packet_hash": step["packet_hash"], "inner_hash": step["inner_hash"]},
               "PEC_complete": None, "NE_whole_program_predicates": None}
        if self.fault == "leak_balance":
            s["balances"][next(iter(s["balances"]))] = "99"
        if self.fault == "leak_allowance":
            s["allowances"][next(iter(s["allowances"]))] = "99"
        if self.fault == "evidence" and policy:
            s["evidence"] = {}
        if self.fault == "no_rollback" and proof:
            raw["rollback_proof"]["structLogs"] = [{"op": "REVERT", "depth": 2}]
        if self.fault == "receipt":
            raw["receipt"]["status"] = "reverted" if not reverted else "success"
        if self.fault == "chain":
            raw["receipt"]["chainId"] = 1
        if self.fault == "nonce":
            s["used_nonces"][step["nonce"]] = not s["used_nonces"][step["nonce"]]
        if self.fault == "code":
            s["codeHashes"][f["account"]] = "0x" + "00" * 32
        if self.fault == "metric":
            raw["PEC_complete"] = "100"
        if self.fault == "provenance":
            raw["provenance"]["fixture_hash"] = "wrong"
        if self.fault == "prior_evidence" and policy and index > 0:
            old_key = next(k for k in s["evidence"] if k != events[0]["evidenceHash"])
            del s["evidence"][old_key]
        return raw
