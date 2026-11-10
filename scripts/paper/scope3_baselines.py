"""Offline-only A/B/C/D paired orchestration and explicit security invariants.

Reuses Phase 3 receipt/integrity helpers. Accepts synthetic adapters only; never
creates a process, transport, public client or research collection command.
"""
import copy
from itertools import combinations

from scope3_common import ROOT, SYNTHETIC, digest, load, require, integer
from scope3_harness import check_receipt

BASE = ROOT / "docs/research/scope-baseline-preparation"
ARMS = ["A", "B", "C", "D"]
PLAN_ORIGIN = "GENERATED_UNEXECUTED_ABCD_PLAN"


def expected_rule(action, arm):
    rules = load(BASE / "outcome-rules.json")
    row = rules["actions"][action][arm]
    return dict(zip(rules["fields"], row)) if row else None


def pair_rule(context, arms):
    a, b = [context["arms"][arm] for arm in arms]
    if any(x["status"] == "N/A" for x in [a, b]):
        return "N/A"
    if [(s["inner_hash"], s["nonce"]) for s in a["steps"]] != [(s["inner_hash"], s["nonce"]) for s in b["steps"]]:
        return "N/A"
    fields = ["kind", "receipt", "intent_nonce", "balances"]
    projection = lambda x: [[s["expected"][k] for k in fields] for s in x["steps"]]
    return "PLANNED_CONDITIONAL_ACTION_PAIR" if projection(a) == projection(b) else "N/A"


def validate_plan(plan):
    config, definitions, rules = [load(BASE / n) for n in ["config.json", "security-cohorts.json", "outcome-rules.json"]]
    require(plan["origin"] == PLAN_ORIGIN and plan["measurement_authorized"] is False
            and plan["live_collection_supported"] is False and plan["primary_endpoint_eligible"] is False, "offline secondary plan required")
    require(plan["plan_hash"] == digest({k: v for k, v in plan.items() if k != "plan_hash"}), "plan integrity mismatch")
    primary = load(ROOT / "docs/research/scope-phase3/offline-config.json")
    require(primary["measurement_authorized"] is False and primary["live_collection_supported"] is False
            and primary["candidate_commit"] is None and config["candidate_commit"] is None
            and config["measurement_authorized"] is False and config["live_collection_supported"] is False, "primary collection must remain disabled")
    require(plan["config_hash"] == digest(config) and plan["definitions_hash"] == digest(definitions)
            and plan["outcome_rules_hash"] == digest(rules), "configuration/rules provenance mismatch")
    require(plan["parent_v2_protocol_hash"] == digest(load(ROOT / "docs/research/scope-phase3/offline-config.json")), "primary protocol changed")
    require(plan["source_pilot_hash"] == digest(load(ROOT / "paper-artifacts/reproducibility/pilot-scenarios.json")), "pilot provenance mismatch")
    require(plan["PEC_complete"] is None and plan["NE_whole_program_predicates"] is None, "uncertified metric")
    count = plan["contexts_per_cohort"]
    require(count in [2, 4] and len(plan["contexts"]) == count * len(definitions["cohorts"]), "context denominator mismatch")
    require(set(plan["fixtures"]) == set(ARMS), "baseline set mismatch")
    for arm, fixture in plan["fixtures"].items():
        require(fixture["fixture_hash"] == digest({k: v for k, v in fixture.items() if k != "fixture_hash"}), "fixture integrity")
        require(fixture["arm"] == arm and fixture["chain"] == {"id": 31337, "host": "127.0.0.1", "hardfork": "cancun", "fork": None}, "unsafe chain")
        require(fixture["owner_outer_nonce"] == 18 and fixture["agent_outer_nonce"] == 0
                and fixture["initial_block"] == {"number": 18, "timestamp": 1700000018}, "non-equivalent fixture recipe")
        require(all(fixture[k] == plan["fixtures"]["D"][k] for k in ["account", "owner", "agent", "tokens", "native", "initial_token_balance"]), "non-equivalent declared financial fixture")
    contexts = {c["id"]: c for c in plan["contexts"]}
    expected_contexts = {f"{d['id']}/c{i}" for d in definitions["cohorts"] for i in range(count)}
    require(set(contexts) == expected_contexts and len(contexts) == len(plan["contexts"]), "missing/duplicate contexts")
    seen_nonces = set()
    for context in contexts.values():
        require(context["context_hash"] == digest({k: v for k, v in context.items() if k != "context_hash"}), "context integrity")
        definition = next(d for d in definitions["cohorts"] if d["id"] == context["cohort"])
        require(context["definition_hash"] == digest(definition) and set(context["arms"]) == set(ARMS), "cohort provenance")
        require(context["input_hash"] == digest({"inputs": context["inputs"], "initial": {
            "token_balance": plan["fixtures"]["D"]["initial_token_balance"], "native": plan["fixtures"]["D"]["native"],
            "block": plan["fixtures"]["D"]["initial_block"], "owner_nonce": 18, "agent_nonce": 0}}), "scenario input hash mismatch")
        require([x["action"] for x in context["inputs"]] == definition["steps"], "cohort sequence mismatch")
        for input_row in context["inputs"]:
            if input_row["action"] != "exact_replay":
                require(input_row["nonce"] not in seen_nonces, "nonce collision")
                seen_nonces.add(input_row["nonce"])
        for arm, cell in context["arms"].items():
            unsupported = context["cohort"] in definitions["unsupported"][arm]
            require((cell["status"] == "N/A") == unsupported, "unsupported baseline relabelled")
            if unsupported:
                require(cell["steps"] is None and cell.get("reason"), "N/A requires reason and no fabricated observations")
                continue
            require(len(cell["steps"]) == len(definition["steps"]), "missing cohort steps")
            for i, step in enumerate(cell["steps"]):
                require(step["action"] == definition["steps"][i] and step["nonce"] == context["inputs"][i]["nonce"], "step identity mismatch")
                require(all(step["expected"][k] == v for k, v in expected_rule(step["action"], arm).items()), "expected outcome changed")
                require(step["packet_hash"] == digest(step["packet"]) and step["inner_hash"] == digest(step["inner"]), "packet integrity")
                require(step["packet"]["from"].lower() == plan["fixtures"][arm]["agent"] and step["packet"]["to"] == plan["fixtures"][arm]["account"], "deployment binding mismatch")
                require(len(step["inner"]) == 1, "unsupported target template")
                call, effect = step["inner"][0], step["effect"]
                require(effect["amount"] == step["amount"] == context["inputs"][i]["amount"]
                        and effect["token"] == plan["fixtures"][arm]["tokens"][0], "scenario effect parameters changed")
                data = call["data"]
                require(call["value"] == "0" and call["operation"] == 0 and call["target"] == effect["token"]
                        and data.startswith("0xa9059cbb") and len(data) == 138
                        and data[10:34] == "0" * 24 and "0x" + data[34:74] == effect["recipient"]
                        and int(data[74:], 16) == integer(effect["amount"]), "decoded target effect mismatch")
                if step["action"] == "exact_replay":
                    require(step["packet"] == cell["steps"][0]["packet"], "replay packet changed")
    expected_pairs = {f"{c}/{a}{b}" for c in contexts for a, b in combinations(ARMS, 2)}
    require({p["id"] for p in plan["pairs"]} == expected_pairs and len(plan["pairs"]) == len(expected_pairs), "missing/duplicate pair slots")
    for pair in plan["pairs"]:
        context = contexts[pair["context_id"]]
        require(pair["context_hash"] == context["context_hash"] and pair["input_hash"] == context["input_hash"], "pair input provenance")
        require(pair["status"] == pair_rule(context, pair["arms"]), "pair equivalence changed")
        require(sorted(pair["order"]) == pair["arms"], "invalid paired order")
        if pair["status"] != "N/A":
            require(pair["full_transaction_equivalent"] is False and pair["security_policy_equivalent"] is False
                    and pair["primary_endpoint_eligible"] is False, "unsupported equivalence claim")
    observed = {"contexts": len(contexts), "pairs": len(expected_pairs),
                "conditional_pairs": sum(p["status"] != "N/A" for p in plan["pairs"]), "na_pairs": sum(p["status"] == "N/A" for p in plan["pairs"])}
    require(plan["expected_denominators"] == observed, "plan denominator mismatch")
    for definition in definitions["cohorts"]:
        for a, b in combinations(ARMS, 2):
            selected = [p for p in plan["pairs"] if contexts[p["context_id"]]["cohort"] == definition["id"] and p["arms"] == [a, b]]
            require(sum(p["order"][0] == a for p in selected) == count // 2, "unbalanced paired order")
    return plan


def common_projection(state):
    """Declared financial/action equivalence only; code/authorization differ."""
    return {k: state[k] for k in ["account", "owner", "agent", "balances", "allowances", "used_nonces", "native",
                                "agent_outer_nonce", "owner_outer_nonce", "chain"]} | {
        "block": {k: state["block"][k] for k in ["number", "timestamp"]}}


def validate_step(context, arm, index, fixture, pre, post, observation):
    return _validate_transition(context, arm, index, fixture, pre, post, observation, SYNTHETIC)


def _validate_transition(context, arm, index, fixture, pre, post, observation, expected_origin):
    """Shared read-only validator. Public offline execution retains its guard."""
    step = context["arms"][arm]["steps"][index]
    rule = expected_rule(step["action"], arm)
    require(isinstance(observation, dict) and observation.get("origin") == expected_origin, "missing or incorrect observation origin")
    require(observation.get("PEC_complete") is None and observation.get("NE_whole_program_predicates") is None, "uncertified metrics supplied")
    require(observation["provenance"] == {"plan_context_hash": context["context_hash"], "fixture_hash": fixture["fixture_hash"],
                                         "baseline": arm, "packet_hash": step["packet_hash"], "inner_hash": step["inner_hash"]}, "observation provenance mismatch")
    for state in [pre, post]:
        require(state["codeHashes"] == fixture["runtimeHashes"] and state["chain"] == fixture["chain"], "chain/code mismatch")
        require(state["account"] == fixture["account"] and state["owner"] == fixture["owner"] and state["agent"] == fixture["agent"], "authorization identity mismatch")
    metrics = check_receipt(observation, step["packet_hash"], "gas", step["timestamp"])
    receipt = observation["receipt"]
    require(receipt["status"] == rule["receipt"], "unexpected outer receipt")
    require(observation["transaction"] == {"from": fixture["agent"], "to": fixture["account"], "data": step["packet"]["data"],
                                          "nonce": pre["agent_outer_nonce"], "value": "0", "chainId": 31337}, "transaction identity mismatch")
    nonce = step["nonce"]
    require(pre["used_nonces"][nonce] is (step["action"] == "exact_replay"), "stale or missing prerequisite nonce")
    expected = copy.deepcopy(pre)
    expected["agent_outer_nonce"] += 1
    fee = integer(receipt["gasUsed"]) * integer(receipt["effectiveGasPrice"])
    expected["native"]["agent"] = str(integer(pre["native"]["agent"]) - fee)
    require(not expected["native"]["agent"].startswith("-"), "insufficient native fixture balance")
    expected["block"] = post["block"]
    require(post["block"]["number"] == pre["block"]["number"] + 1 and post["block"]["timestamp"] == step["timestamp"], "block progression mismatch")
    require(integer(receipt["blockNumber"]) == post["block"]["number"] and receipt["blockHash"] == post["block"]["hash"], "receipt block mismatch")
    if rule["intent_nonce"] == "consume":
        expected["used_nonces"][nonce] = True
    if rule["balances"] == "exact_transfer":
        effect = step["effect"]
        source, target = f"{effect['token']}|{fixture['account']}", f"{effect['token']}|{effect['recipient']}"
        amount = integer(effect["amount"])
        require(integer(pre["balances"][source]) >= amount, "invalid transfer fixture")
        expected["balances"][source] = str(integer(pre["balances"][source]) - amount)
        expected["balances"][target] = str(integer(pre["balances"][target]) + amount)
        require(observation["target_events"] == [{"token": effect["token"], "from": fixture["account"], "to": effect["recipient"], "amount": effect["amount"]}], "target effect evidence mismatch")
    else:
        require(observation["target_events"] == [], "rejected inner effects survived")
    if rule["error"]:
        require(observation["error_name"] == rule["error"] and observation["revert_data"] == step["expected_error_data"], "scenario-specific error evidence missing")
    else:
        require(observation["error_name"] is None and observation["revert_data"] is None, "unexpected revert evidence")
    if arm != "D":
        require(pre["containment"] is None and post["containment"] is None and pre["evidence"] is None
                and post["evidence"] is None and observation["account_events"] == [], "unsupported baseline evidence fabricated")
    else:
        require(pre["containment"]["registered"] is True and pre["containment"]["threshold"] == 3, "invalid D authorization state")
        if step["action"] == "quarantined_attempt":
            require(pre["containment"]["quarantined"] is True, "quarantine denial prerequisite missing")
        if rule["kind"] == "POLICY_VIOLATION":
            c = expected["containment"]
            c["strikes"] += 1; c["quarantined"] = c["strikes"] >= c["threshold"]
            event = observation["account_events"]
            require(len(event) == 1 and event[0]["name"] == "IntentViolation", "missing violation event")
            event = event[0]
            record = observation["stored_violation"]
            require(record is not None and record["intentDigest"] == step["authorization_digest"] and record["agent"] == fixture["agent"]
                    and record["callsHash"] == step["calls_hash"] and record["code"] == rule["violation_code"] and record["module"] == 0
                    and record["strikeCount"] == c["strikes"] and record["quarantined"] == c["quarantined"]
                    and record["blockNumber"] == post["block"]["number"] and record["timestamp"] == step["timestamp"], "stored violation mismatch")
            require(event == {"name": "IntentViolation", "evidenceHash": event["evidenceHash"],
                              **{k: record[k] for k in ["intentDigest", "agent", "code", "module", "strikeCount", "quarantined"]}}, "event/storage disagreement")
            require(event["evidenceHash"] not in pre["evidence"], "evidence overwritten")
            expected["evidence"][event["evidenceHash"]] = record
            if rule["violation_code"] == 2:
                proof = observation["rollback_proof"]
                require(proof and proof["code_hashes"] == fixture["runtimeHashes"], "missing bound rollback trace")
                steps = proof["structLogs"]
                writes = [i for i, x in enumerate(steps) if x["op"] == "SSTORE" and x["depth"] >= 3]
                reverts = [i for i, x in enumerate(steps) if x["op"] == "REVERT" and x["depth"] == 2]
                require(any(w < r for w in writes for r in reverts), "rollback not exercised")
        else:
            event = "IntentExecuted" if rule["balances"] == "exact_transfer" else "ExecutionFailed" if rule["kind"] == "ORDINARY_TARGET_FAILURE" else None
            require(observation["account_events"] == ([{"name": event, "intentDigest": step["authorization_digest"], "agent": fixture["agent"], "callsHash": step["calls_hash"]}] if event else []), "outcome classification mismatch")
    require(post == expected, "protected state/nonce/evidence/containment mismatch")
    return {"verified": True, "kind": rule["kind"], "metrics": metrics, "population_rate": None,
            "rollback_path_checked": arm == "D" and rule["violation_code"] == 2}


class BaselineCoordinator:
    def __init__(self, plan, adapter_factory, journal=lambda row: None):
        self.plan = copy.deepcopy(validate_plan(plan))
        self.factory = adapter_factory
        self.journal = lambda row: journal(copy.deepcopy(row))
        self.contexts = {c["id"]: c for c in plan["contexts"]}

    def run_arm(self, context, arm, required_projection=None):
        try:
            return self._run_arm(context, arm, required_projection)
        except Exception as error:
            self.journal({"status": "ARM_ABORTED_NOT_RETRIED", "context_id": context.get("id"), "arm": arm,
                          "plan_hash": self.plan["plan_hash"], "error": str(error)})
            raise

    def _run_arm(self, context, arm, required_projection=None):
        require(context == self.contexts.get(context["id"]), "unregistered or changed context")
        cell, fixture = context["arms"][arm], self.plan["fixtures"][arm]
        if cell["status"] == "N/A":
            return {"status": "N/A", "reason": cell["reason"], "observations": None, "arm": arm,
                    "context_id": context["id"], "plan_hash": self.plan["plan_hash"], "fixture_hash": fixture["fixture_hash"]}
        adapter = self.factory(arm)
        require(adapter.origin == SYNTHETIC, "live research collection disabled")
        adapter.setup(context, arm, fixture)
        pre = adapter.read_state()
        require(all(pre[k] == fixture[k] for k in ["account", "owner", "agent"]), "initial authorization identity mismatch")
        require(pre["codeHashes"] == fixture["runtimeHashes"] and pre["chain"] == fixture["chain"], "initial chain/code mismatch")
        require(pre["agent_outer_nonce"] == 0 and pre["owner_outer_nonce"] == 18 and pre["block"]["number"] == 18
                and pre["block"]["timestamp"] == 1700000018
                and pre["used_nonces"] == {s["nonce"]: False for s in context["inputs"]}, "initial fixture state mismatch")
        require(pre["native"] == fixture["native"] and all(v == "0" for v in pre["allowances"].values()), "initial native/allowance mismatch")
        require(all(v == (fixture["initial_token_balance"] if k.endswith("|" + fixture["account"]) else "0") for k, v in pre["balances"].items()), "initial token balances mismatch")
        holders = {fixture["account"], fixture["owner"], fixture["agent"]} | {s["effect"]["recipient"] for s in cell["steps"]}
        require(set(pre["balances"]) == {f"{t}|{h}" for t in fixture["tokens"] for h in holders}
                and set(pre["allowances"]) == {f"{t}|{h}" for t in fixture["tokens"] for h in holders if h != fixture["account"]}, "incomplete protected-state footprint")
        require(pre["containment"] == ({"registered": True, "strikes": 0, "quarantined": False, "threshold": 3} if arm == "D" else None)
                and pre["evidence"] == ({} if arm == "D" else None), "initial security state mismatch")
        if required_projection is not None:
            require(common_projection(pre) == required_projection, "non-equivalent baseline starting projection")
        snapshot, observations, failure = adapter.snapshot(), [], None
        try:
            for i, step in enumerate(cell["steps"]):
                before = adapter.read_state()
                raw = adapter.execute(context, i)
                after = adapter.read_state()
                pending = {"status": "OBSERVED_PENDING_VALIDATION", "origin": SYNTHETIC, "context_id": context["id"], "arm": arm,
                           "step": i, "plan_hash": self.plan["plan_hash"], "pre": before, "post": after, "raw": raw}
                self.journal(pending)
                checked = validate_step(context, arm, i, fixture, before, after, raw)
                observations.append({**pending, "status": "FIXTURE_VALIDATED", "validation": checked})
        except Exception as error:
            failure = error
            self.journal({"status": "INCOMPLETE_OR_FAILED_NOT_RETRIED", "context_id": context["id"], "arm": arm,
                          "observed_steps": len(observations), "error": str(error)})
        try:
            require(adapter.restore(snapshot) is True and adapter.read_state() == pre, "reset readback mismatch")
        except Exception as reset_error:
            self.journal({"status": "RESET_FAILED_NOT_RETRIED", "context_id": context["id"], "arm": arm, "error": str(reset_error)})
            raise RuntimeError(f"{failure or 'trial finished'}; reset failed: {reset_error}") from reset_error
        if failure:
            raise failure
        require(len(observations) == len(cell["steps"]), "missing observations cannot shrink denominator")
        result = {"origin": SYNTHETIC, "status": "FIXTURE_VALIDATED", "arm": arm, "context_id": context["id"],
                  "pre": pre, "post": observations[-1]["post"], "reset": adapter.read_state(), "reset_verified": True,
                  "fixture_hash": fixture["fixture_hash"], "plan_hash": self.plan["plan_hash"], "observations": observations}
        self.journal(result)
        return result

    def run_pair(self, pair):
        require(pair in self.plan["pairs"], "unregistered pair")
        if pair["status"] == "N/A":
            return {"pair_id": pair["id"], "status": "N/A", "reason": pair["reason"], "observations": None,
                    "plan_hash": self.plan["plan_hash"], "context_id": pair["context_id"], "input_hash": pair["input_hash"]}
        context = self.contexts[pair["context_id"]]
        results, projection = {}, None
        for arm in pair["order"]:
            results[arm] = self.run_arm(context, arm, projection)
            projection = common_projection(results[arm]["pre"])
        a, b = [results[arm] for arm in pair["arms"]]
        require(common_projection(a["pre"]) == common_projection(b["pre"]), "non-equivalent baseline starting projection")
        # Fee differences are retained in raw state and independently checked;
        # exclude agent's fee debit only from the declared post-effect comparison.
        post_a, post_b = [common_projection(x["post"]) for x in [a, b]]
        post_a["native"] = {k: v for k, v in post_a["native"].items() if k != "agent"}
        post_b["native"] = {k: v for k, v in post_b["native"].items() if k != "agent"}
        require(post_a == post_b, "paired protected outcomes differ")
        return {"origin": SYNTHETIC, "pair_id": pair["id"], "status": "FIXTURE_VALIDATED_CONDITIONAL_ACTION_PAIR", "order": pair["order"],
                "arms": results, "plan_hash": self.plan["plan_hash"], "context_id": pair["context_id"], "input_hash": pair["input_hash"],
                "equivalence_unit": "same inner action and declared financial-state projection",
                "not_asserted_equivalent": ["full ABI", "authorization scope", "code/storage/contract CREATE nonce", "security capability", "block/state hashes"],
                "primary_endpoint_eligible": False, "security_policy_equivalent": False, "scientific_endpoint_accepted": False}

    def run_pairs(self):
        result = []
        for pair in self.plan["pairs"]:
            try:
                row = self.run_pair(pair)
            except Exception as error:
                self.journal({"pair_id": pair["id"], "status": "INCOMPLETE_OR_FAILED_NOT_RETRIED", "error": str(error)})
                raise
            result.append(row)
            self.journal(row)
        require(len(result) == self.plan["expected_denominators"]["pairs"], "incomplete paired ledger")
        return result

    def run_cohorts(self):
        return [self.run_arm(context, arm) for context in self.plan["contexts"] for arm in ARMS]


def summarize_pair_ledger(plan, rows):
    validate_plan(plan)
    expected = {p["id"]: p for p in plan["pairs"]}
    seen, valid, na, failed = set(), 0, 0, 0
    for row in rows:
        identity = row["pair_id"]
        require(identity in expected and identity not in seen, "unknown/duplicate pair observation")
        if row["status"] != "INCOMPLETE_OR_FAILED_NOT_RETRIED":
            require(row["plan_hash"] == plan["plan_hash"] and row["input_hash"] == expected[identity]["input_hash"], "pair ledger provenance")
        seen.add(identity)
        if row["status"] == "N/A":
            require(expected[identity]["status"] == "N/A" and row["observations"] is None, "post-hoc N/A exclusion")
            na += 1
        elif row["status"] == "INCOMPLETE_OR_FAILED_NOT_RETRIED":
            failed += 1
        else:
            require(expected[identity]["status"] != "N/A" and row["status"] == "FIXTURE_VALIDATED_CONDITIONAL_ACTION_PAIR", "unsupported pair result")
            require(set(row["arms"]) == set(expected[identity]["arms"]), "missing pair arm")
            for arm, observed in row["arms"].items():
                context = next(c for c in plan["contexts"] if c["id"] == expected[identity]["context_id"])
                require(observed["reset_verified"] and observed["reset"] == observed["pre"]
                        and observed["plan_hash"] == plan["plan_hash"] and observed["fixture_hash"] == plan["fixtures"][arm]["fixture_hash"]
                        and len(observed["observations"]) == len(context["arms"][arm]["steps"]), "incomplete pair observations")
                previous = observed["pre"]
                for i, step in enumerate(observed["observations"]):
                    require(step["pre"] == previous, "broken sequential state")
                    validate_step(context, arm, i, plan["fixtures"][arm], step["pre"], step["post"], step["raw"])
                    previous = step["post"]
                require(previous == observed["post"], "final state mismatch")
            valid += 1
    return {"origin": SYNTHETIC, "planned_slots": len(expected), "planned_conditional_pairs": plan["expected_denominators"]["conditional_pairs"],
            "observed_slots": len(seen), "fixture_validated_pairs": valid, "na_pairs": na, "failed_or_incomplete": failed,
            "missing_ids": sorted(set(expected) - seen), "complete": len(seen) == len(expected) and failed == 0,
            "PEC_complete": None, "NE_whole_program_predicates": None, "scientific_endpoint_accepted": False}
