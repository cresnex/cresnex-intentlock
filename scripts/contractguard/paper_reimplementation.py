#!/usr/bin/env python3
"""Paper-guided ContractGuard indexing and trace-reference tools (research only).

This module implements the graph algorithms from Sections 4.3--4.4 of the
paper. It is not the authors' bytecode instrumentation or embedded detector.
"""
from __future__ import annotations

from collections import defaultdict, deque
from dataclasses import dataclass
import hashlib
import json
from pathlib import Path
from typing import Any, Hashable, Iterable

Node = Hashable
Edge = tuple[Node, Node]


def _topological(nodes: Iterable[Node], edges: Iterable[Edge]) -> list[Node]:
    nodes = list(dict.fromkeys(nodes))
    outgoing: dict[Node, list[Node]] = defaultdict(list)
    indegree = {n: 0 for n in nodes}
    for u, v in edges:
        if u not in indegree or v not in indegree:
            raise ValueError(f"edge endpoint missing from nodes: {(u, v)!r}")
        outgoing[u].append(v)
        indegree[v] += 1
    queue = deque(n for n in nodes if indegree[n] == 0)
    order: list[Node] = []
    while queue:
        u = queue.popleft()
        order.append(u)
        for v in outgoing[u]:
            indegree[v] -= 1
            if indegree[v] == 0:
                queue.append(v)
    if len(order) != len(nodes):
        raise ValueError("graph must be acyclic; transform loop backedges first")
    return order


@dataclass(frozen=True)
class PathIndex:
    entry: Node
    exits: frozenset[Node]
    num_paths: dict[Node, int]
    edge_value: dict[Edge, int]

    def index(self, path: Iterable[Node]) -> int:
        seq = list(path)
        if len(seq) < 2 or seq[0] != self.entry or seq[-1] not in self.exits:
            raise ValueError("path must run from entry to an exit")
        result = 0
        for edge in zip(seq, seq[1:]):
            try:
                result += self.edge_value[edge]
            except KeyError as exc:
                raise ValueError(f"path contains a non-CFG edge: {edge!r}") from exc
        if result >= self.num_paths[self.entry]:
            raise ValueError("path index outside the entry path range")
        return result


def index_acyclic_paths(nodes: Iterable[Node], edges: Iterable[Edge], entry: Node,
                        exits: Iterable[Node]) -> PathIndex:
    """Ball--Larus EPP numbering as shown in ContractGuard Algorithm 1."""
    nodes, edges, exits = list(dict.fromkeys(nodes)), list(edges), frozenset(exits)
    if entry not in nodes or not exits or not exits.issubset(nodes):
        raise ValueError("entry and exits must be graph vertices")
    topo = _topological(nodes, edges)
    outgoing: dict[Node, list[Node]] = defaultdict(list)
    for u, v in edges:
        outgoing[u].append(v)
    paths: dict[Node, int] = {}
    values: dict[Edge, int] = {}
    for u in reversed(topo):
        if u in exits:
            paths[u] = 1
            continue
        paths[u] = 0
        for v in outgoing[u]:
            values[(u, v)] = paths[u]
            paths[u] += paths[v]
        if paths[u] == 0:
            raise ValueError(f"vertex {u!r} cannot reach an exit")
    return PathIndex(entry, exits, paths, values)


@dataclass(frozen=True)
class ContextIndex:
    roots: frozenset[Node]
    function_contexts: dict[Node, int]
    call_value: dict[tuple[Node, Node, Hashable], int]
    return_value: dict[tuple[Node, Node, Hashable], int]

    def context_id(self, callsites: Iterable[tuple[Node, Node, Hashable]]) -> int:
        value = 0
        for callsite in callsites:
            try:
                value += self.call_value[callsite]
            except KeyError as exc:
                raise ValueError(f"unknown callsite {callsite!r}") from exc
        return value


def index_calling_contexts(functions: Iterable[Node],
                           callsites: Iterable[tuple[Node, Node, Hashable]],
                           roots: Iterable[Node]) -> ContextIndex:
    """Algorithm 2 labels call/return sites on an acyclic call graph.

    A callsite is (caller, callee, unique_site_id); distinct sites between the
    same functions remain distinct edges. Recursive sites must first be
    replaced by explicit root-to-callee surrogate sites.
    """
    functions, callsites, roots = list(dict.fromkeys(functions)), list(callsites), frozenset(roots)
    if len(roots) != 1 or not roots.issubset(functions):
        raise ValueError("exactly one program-entry root function is required")
    edges = [(caller, callee) for caller, callee, _ in callsites]
    topo = _topological(functions, edges)
    incoming: dict[Node, int] = {f: (1 if f in roots else 0) for f in functions}
    next_offset: dict[Node, int] = {f: 0 for f in functions}
    call_value: dict[tuple[Node, Node, Hashable], int] = {}
    for caller in topo:
        for edge in (e for e in callsites if e[0] == caller):
            _, callee, _ = edge
            # Each callsite receives a disjoint interval of the callee's
            # context IDs. The interval width equals the caller's contexts.
            # Summing the labels along a call chain yields its unique ID.
            value = next_offset[callee]
            call_value[edge] = value
            next_offset[callee] += incoming[caller]
            incoming[callee] += incoming[caller]
    return ContextIndex(roots, incoming, call_value,
                        {site: -value for site, value in call_value.items()})


def split_recursive_calls(functions: Iterable[Node],
                          callsites: Iterable[tuple[Node, Node, Hashable]],
                          root: Node) -> tuple[list[tuple[Node, Node, Hashable]],
                                               list[tuple[Node, Node, Hashable]]]:
    """Replace DFS-recursive callsites by distinct root-to-callee surrogates."""
    functions, callsites = list(dict.fromkeys(functions)), list(callsites)
    if root not in functions:
        raise ValueError("program-entry root is not a function")
    outgoing: dict[Node, list[tuple[Node, Node, Hashable]]] = defaultdict(list)
    for site in callsites:
        outgoing[site[0]].append(site)
    color = {f: 0 for f in functions}
    recursive: list[tuple[Node, Node, Hashable]] = []
    def visit(u: Node) -> None:
        color[u] = 1
        for site in outgoing[u]:
            _, v, _ = site
            if color[v] == 1:
                recursive.append(site)
            elif color[v] == 0:
                visit(v)
        color[u] = 2
    visit(root)
    recursive_set = set(recursive)
    transformed = [site for site in callsites if site not in recursive_set]
    surrogates = [(root, callee, ("__recursive_surrogate__", site_id))
                  for _, callee, site_id in recursive]
    return transformed + surrogates, recursive


def split_cfg_backedges(nodes: Iterable[Node], edges: Iterable[Edge], entry: Node,
                        exit_node: Node) -> tuple[list[Node], list[Edge], list[Edge]]:
    """Replace DFS backedges by ContractGuard's entry/source and target/exit
    surrogate edges, yielding loop-insensitive acyclic path segments.
    """
    nodes, edges = list(dict.fromkeys(nodes)), list(dict.fromkeys(edges))
    outgoing: dict[Node, list[Node]] = defaultdict(list)
    for u, v in edges:
        outgoing[u].append(v)
    color: dict[Node, int] = {n: 0 for n in nodes}
    back: list[Edge] = []
    def visit(u: Node) -> None:
        color[u] = 1
        for v in outgoing[u]:
            if color[v] == 1:
                back.append((u, v))
            elif color[v] == 0:
                visit(v)
        color[u] = 2
    visit(entry)
    result = [e for e in edges if e not in set(back)]
    for source, target in back:
        result.extend([(entry, source), (target, exit_node)])
    # Duplicate edges distort EPP path counts; collapse them while preserving order.
    return nodes, list(dict.fromkeys(result)), back


def enumerate_node_paths(nodes: Iterable[Node], edges: Iterable[Edge], entry: Node,
                         exits: Iterable[Node]) -> list[list[Node]]:
    outgoing: dict[Node, list[Node]] = defaultdict(list)
    for u, v in edges:
        outgoing[u].append(v)
    paths: list[list[Node]] = []
    def walk(node: Node, path: list[Node]) -> None:
        if node in exits:
            paths.append(path)
            return
        for nxt in outgoing[node]:
            walk(nxt, path + [nxt])
    walk(entry, [entry])
    return paths


def _int(value: Any) -> int:
    if isinstance(value, int):
        return value
    if isinstance(value, str):
        return int(value, 16) if value.startswith("0x") else int(value)
    raise ValueError(f"not an EVM integer: {value!r}")


def trace_path_segments(trace: dict[str, Any]) -> list[dict[str, Any]]:
    """Derive path signatures from geth/Anvil structLogs, never expected labels.

    Each active EVM frame yields PC-transition segments split by backward JUMP
    edges (the loop-insensitive segment boundary). Context is the observed
    inter-contract call-site stack, identified from actual depth transitions.
    This reference profile deliberately exposes its limits: internal Solidity
    calls compiled to JUMP are represented in the path, but are not reliably
    named as function calling contexts without the missing bytecode rewriter.
    """
    logs = trace.get("structLogs") or trace.get("result", {}).get("structLogs")
    if not isinstance(logs, list):
        raise ValueError("expected debug_traceTransaction structLogs")
    if not logs:
        return []
    segments: list[dict[str, Any]] = []
    by_depth: dict[int, list[tuple[int, str, int | None]]] = defaultdict(list)
    callsites: dict[int, list[int]] = defaultdict(list)
    previous: dict[int, dict[str, Any]] = {}
    current_depth = _int(logs[0].get("depth", 1))
    for row in logs:
        depth = _int(row.get("depth", 1))
        pc, op = _int(row["pc"]), str(row["op"]).upper()
        if depth > current_depth:
            parent = previous.get(current_depth, {})
            callsites[depth] = callsites[current_depth] + ([ _int(parent["pc"]) ] if parent else [])
        elif depth < current_depth:
            for d in list(callsites):
                if d > depth:
                    del callsites[d]
        context = tuple(callsites.get(depth, []))
        prior = by_depth[depth][-1] if by_depth[depth] else None
        next_pc = pc
        if prior:
            # A backwards PC transition ends the prior acyclic segment.
            if pc < prior[0]:
                pcs = [x[0] for x in by_depth[depth]]
                signature = {"context": context, "pcs": pcs}
                segments.append({"depth": depth, "context": context, "pcs": pcs,
                                 "path_id": hashlib.sha256(json.dumps(signature, sort_keys=True).encode()).hexdigest()})
                by_depth[depth] = []
        by_depth[depth].append((pc, op, next_pc))
        previous[depth] = row
        current_depth = depth
    for depth, items in by_depth.items():
        if items:
            pcs = [x[0] for x in items]
            context = tuple(callsites.get(depth, []))
            signature = {"context": context, "pcs": pcs}
            segments.append({"depth": depth, "context": context, "pcs": pcs,
                             "path_id": hashlib.sha256(json.dumps(signature, sort_keys=True).encode()).hexdigest()})
    return segments


def observe_trace(trace: dict[str, Any], safe_paths: set[str]) -> dict[str, Any]:
    segments = trace_path_segments(trace)
    unknown = [segment for segment in segments if segment["path_id"] not in safe_paths]
    return {"observed": True, "segments": segments, "unknown_path_ids": [s["path_id"] for s in unknown],
            "anomaly": bool(unknown), "enforced": False,
            "limitation": "offline trace analysis; no injected on-chain revert or rollback"}


def load_trace(path: str | Path) -> dict[str, Any]:
    return json.loads(Path(path).read_text())

