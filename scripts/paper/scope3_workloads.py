"""Deterministic 18-cell workload definitions. Never submits transactions."""
from collections import defaultdict

from scope3_common import CONFIG, ROOT, GENERATED, load, digest, hash_stream, group_overlap, require


def atoms(asset):
    return [[asset["token"], "accountSpend", "<=", asset["maxSpend"]],
            [asset["token"], asset["recipient"], "recipientGain", ">=", asset["minReceive"]],
            [asset["token"], "accountFinalBalance", ">=", asset["minFinalBalance"]]]


def generate(fixture, config=None):
    config = config or load(CONFIG)
    require(not config["measurement_authorized"] and config["candidate_commit"] is None, "offline configuration required")
    matrix = load(ROOT / config["base_matrix"])
    require(fixture["origin"] == "PREDICTED_FIXTURE_NOT_DEPLOYED", "fixture provenance")
    tokens = fixture["tokens"]
    require(len(tokens) == 8 and len(set(tokens)) == 8, "eight distinct fixture tokens required")
    cases, block_order, recipients, nonces = [], [], set(), set()
    seed = config["master_seed"]
    H = lambda tag, cell, b=0, c=0, j=0: hash_stream(seed, tag, cell, b, c, j)
    forbidden = {fixture[k].lower() for k in ["owner", "agent", "account"]} | {t.lower() for t in tokens} | {"0x" + "00" * 20}
    for cell_index, cell in enumerate(matrix["cells"]):
        name, k = cell["cell_id"], cell["asset_constraint_groups"]
        # Material amounts are distinct across all 200 primary contexts, not just nonces.
        amount_pool = sorted(range(1, config["amount_pool"] + 1), key=lambda a: (H("amount-pool", name, 0, 0, a), a))[:200]
        require(len(amount_pool) == 200, "amount pool too small")
        selected_blocks = sorted(range(20), key=lambda b: (H("latency-block", name, b), b))[:10]
        for block in range(20):
            ranked = sorted(range(10), key=lambda c: (H("pair-order", name, block, c), c))
            order_by_case = {case: ["v2", "scope"] if i < 5 else ["scope", "v2"] for i, case in enumerate(ranked)}
            block_order.append((H("block-order", name, block).hex(), name, block))
            for index in range(10):
                amount = amount_pool[block * 10 + index] * 10**6
                aggregate = amount * cell["call_count"]
                count = k if cell["overlap_stratum"] == "low" else 1
                recipient_set = ["0x" + H("recipient", name, block, index, j)[-20:].hex() for j in range(count)]
                require(len(set(recipient_set)) == count, "recipient collision")
                require(not (set(recipient_set) & (forbidden | recipients)), "reserved/repeated recipient")
                recipients.update(recipient_set)
                nonce = 1 + int.from_bytes(H("nonce", name, block, index), "big") % (2**128 - 1)
                require(nonce not in nonces, "nonce collision")
                nonces.add(nonce)
                assets = []
                for j in range(k):
                    token = tokens[j] if cell["overlap_stratum"] == "low" else tokens[0]
                    recipient = recipient_set[j] if count > 1 else recipient_set[0]
                    cap = (2 + j) * aggregate if cell["overlap_stratum"] == "medium" else 2 * aggregate
                    assets.append({"token": token, "recipient": recipient, "maxSpend": str(cap), "minReceive": "0", "minFinalBalance": "0"})
                overlap = group_overlap([atoms(a) for a in assets])
                require(overlap["mean"] == cell["expected_pairwise_jaccard"], "overlap construction mismatch")
                calls = [{"token": tokens[0], "recipient": recipient_set[0], "amount": str(amount), "value": "0", "operation": 0}
                         for _ in range(cell["call_count"])]
                case = {"id": f"{name}/b{block:02}/c{index:02}", "cell": name, "block": block, "case": index,
                        "module": cell["module"], "k": k, "amount": str(amount), "nonce": str(nonce),
                        "timestamp": 1700001000 + 60 * (200 * cell_index + 10 * block + index),
                        "module_maximum": str(max(int(a["maxSpend"]) for a in assets)), "assets": assets, "calls": calls,
                        "nativeConstraint": {"maxSpend": "0", "minFinalBalance": "0"}, "allowances": [],
                        "constraint_group_PO": overlap, "arm_order": order_by_case[index],
                        "case_order_key": H("case-order", name, block, index).hex(),
                        "latency_profile_selected": block in selected_blocks and index == int.from_bytes(H("latency-case", name, block), "big") % 10,
                        "expected_role": "LEGITIMATE", "structural_template": f"{cell['module']}-standard-erc20",
                        "initial_token_balance": "1000000000000", "fixture_id": fixture["fixture_hash"]}
                case["semantics_hash"] = digest(case)
                cases.append(case)
    counts = defaultdict(int)
    for case in cases:
        counts[case["cell"]] += 1
    require(len(cases) == 3600 and set(counts.values()) == {200}, "matrix cardinality")
    primary = [c for c in cases if c["cell"] == config["primary_cell"]]
    require(len({c["amount"] for c in primary}) == 200, "primary amounts not distinct")
    warmups = []
    for c in cases:
        modes = (["gas"] if c["case"] == 0 else []) + (["latency"] if c["latency_profile_selected"] else [])
        for mode in modes:
            for n in range(5):
                tag = f"warmup-{'main' if mode == 'gas' else 'el'}-{n}"
                item = {k: v for k, v in c.items() if k != "semantics_hash"}
                nonce = 1 + int.from_bytes(H(tag, c["cell"], c["block"], c["case"]), "big") % (2**128 - 1)
                require(nonce not in nonces, "warmup nonce collision")
                nonces.add(nonce)
                item.update(id=f"{c['id']}/{tag}", nonce=str(nonce), warmup_mode=mode, warmup_index=n)
                item["semantics_hash"] = digest(item)
                warmups.append(item)
    require(len(warmups) == 2700, "warmup definition count")
    result = {"origin": GENERATED, "protocol_id": config["protocol_id"], "config_hash": digest(config),
              "matrix_hash": digest(matrix), "fixture": fixture, "cases": cases,
              "warmups": warmups,
              "block_order": [{"cell": name, "block": block} for _, name, block in sorted(block_order)],
              "primary_cell": config["primary_cell"], "candidate_commit": None,
              "security_plan": security_plan()}
    result["manifest_hash"] = digest(result)
    return result


def security_plan():
    # These are declarations for future adapters, never observed security results.
    rollback = [{"id": f"rollback/b{b:02}/{kind}", "fixture_block": b, "kind": "ROLLBACK",
                 "failure": kind, "requires_adapter": True}
                for b in range(20) for kind in ["excessive_actual_pull", "insufficient_output", "residual_allowance"]]
    steps = ["violation-1", "violation-2", "violation-3", "quarantined-denial", "nonowner-unquarantine",
             "nonowner-reset", "owner-unquarantine", "owner-reset", "post-recovery-success"]
    sequences = [{"id": f"quarantine/b{b:02}/{kind}", "fixture_block": b, "family": kind,
                  "steps": steps, "reset_between_steps": False, "requires_adapter": True}
                 for b in range(20) for kind in ["pre_call_violation", "postcondition_violation"]]
    return {"origin": GENERATED, "frozen_corpus_path": "paper-artifacts/corpus/scenario-manifest.json",
            "definitions": 1000, "legitimate": 200, "arr_attacks": 776, "reliability_controls": 24,
            "rollback": rollback, "quarantine_sequences": sequences}
