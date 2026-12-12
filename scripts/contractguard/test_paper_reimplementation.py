import sys
import json
from pathlib import Path
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parent))

from paper_reimplementation import (
    enumerate_node_paths,
    index_acyclic_paths,
    index_calling_contexts,
    observe_trace,
    split_recursive_calls,
    split_cfg_backedges,
    trace_path_segments,
)


class EppExhaustiveTests(unittest.TestCase):
    def test_all_small_forward_dags_have_unique_contiguous_path_ids(self):
        checked = 0
        for n in range(2, 5):
            possible = [(u, v) for u in range(n) for v in range(u + 1, n)]
            for mask in range(1 << len(possible)):
                edges = [edge for bit, edge in enumerate(possible) if mask & (1 << bit)]
                paths = enumerate_node_paths(range(n), edges, 0, [n - 1])
                if not paths:
                    continue
                # Algorithm inputs require every vertex to reach an exit.
                if any(not enumerate_node_paths(range(n), edges, v, [n - 1]) for v in range(n)):
                    continue
                profile = index_acyclic_paths(range(n), edges, 0, [n - 1])
                ids = [profile.index(path) for path in paths]
                self.assertEqual(len(ids), len(set(ids)), (n, edges, paths, ids))
                self.assertEqual(sorted(ids), list(range(profile.num_paths[0])))
                checked += 1
        self.assertGreater(checked, 20)

    def test_paper_loop_surrogates_make_loop_insensitive_segments(self):
        nodes, edges, back = split_cfg_backedges(
            ["entry", "body", "loop", "exit"],
            [("entry", "body"), ("body", "loop"), ("loop", "body"), ("loop", "exit")],
            "entry", "exit")
        self.assertEqual(back, [("loop", "body")])
        profile = index_acyclic_paths(nodes, edges, "entry", ["exit"])
        paths = enumerate_node_paths(nodes, edges, "entry", ["exit"])
        self.assertEqual(len(paths), 3)
        self.assertEqual(len({profile.index(path) for path in paths}), 3)


class ContextTests(unittest.TestCase):
    def test_all_small_call_dags_have_unique_context_ids(self):
        checked = 0
        for n in range(2, 5):
            possible = [(u, v) for u in range(n) for v in range(u + 1, n)]
            for mask in range(1 << len(possible)):
                calls = [(u, v, f"{u}-{v}") for bit, (u, v) in enumerate(possible)
                         if mask & (1 << bit)]
                profile = index_calling_contexts(range(n), calls, [0])
                by_from = {}
                for edge in calls:
                    by_from.setdefault(edge[0], []).append(edge)
                paths = {0: [()]}
                for node in range(n):
                    paths.setdefault(node, [])
                    for edge in by_from.get(node, []):
                        paths.setdefault(edge[1], [])
                        paths[edge[1]].extend(path + (edge,) for path in paths[node])
                for node in range(n):
                    ids = [profile.context_id(path) for path in paths[node]]
                    self.assertEqual(len(ids), profile.function_contexts[node], (calls, node, ids))
                    self.assertEqual(len(ids), len(set(ids)), (calls, node, ids))
                    self.assertEqual(sorted(ids), list(range(len(ids))))
                checked += 1
        self.assertGreater(checked, 60)

    def test_callsite_contexts_distinguish_diamond_and_parallel_sites(self):
        calls = [("root", "left", "r-l"), ("root", "right", "r-r"),
                 ("left", "shared", "l-s-1"), ("left", "shared", "l-s-2"),
                 ("right", "shared", "r-s")]
        profile = index_calling_contexts(["root", "left", "right", "shared"], calls, ["root"])
        ids = [profile.context_id([("root", "left", "r-l"), ("left", "shared", site)])
               for site in ("l-s-1", "l-s-2")]
        ids += [profile.context_id([("root", "right", "r-r"), ("right", "shared", "r-s")])]
        self.assertEqual(profile.function_contexts["shared"], 3)
        self.assertEqual(sorted(ids), [0, 1, 2])

    def test_recursive_call_is_represented_by_entry_surrogate(self):
        calls, recursive = split_recursive_calls(
            ["root", "f"], [("root", "f", "entry"), ("f", "f", "recursive")], "root")
        self.assertEqual(recursive, [("f", "f", "recursive")])
        profile = index_calling_contexts(["root", "f"], calls, ["root"])
        self.assertEqual(profile.function_contexts["f"], 2)
        surrogate = ("root", "f", ("__recursive_surrogate__", "recursive"))
        self.assertNotEqual(profile.call_value[("root", "f", "entry")], profile.call_value[surrogate])


class TraceReferenceTests(unittest.TestCase):
    def test_observes_from_structlogs_and_reports_without_enforcement(self):
        trace = {"structLogs": [
            {"pc": 0, "op": "PUSH1", "depth": 1, "stack": []},
            {"pc": 2, "op": "JUMPI", "depth": 1, "stack": []},
            {"pc": 4, "op": "STOP", "depth": 1, "stack": []},
        ]}
        observed = observe_trace(trace, set())
        self.assertTrue(observed["observed"])
        self.assertTrue(observed["anomaly"])
        self.assertFalse(observed["enforced"])
        self.assertEqual(len(observed["segments"]), 1)

    def test_actual_anvil_training_and_heldout_traces(self):
        root = Path(__file__).resolve().parents[2]
        fixtures = root / "reports/contractguard-reimplementation/anvil-traces"
        benign = json.loads((fixtures / "benign-training-structlogs.json").read_text())
        heldout = json.loads((fixtures / "heldout-branch-structlogs.json").read_text())
        safe = {segment["path_id"] for segment in trace_path_segments(benign)}
        self.assertFalse(observe_trace(benign, safe)["anomaly"])
        self.assertTrue(observe_trace(heldout, safe)["anomaly"])


if __name__ == "__main__":
    unittest.main(verbosity=2)
