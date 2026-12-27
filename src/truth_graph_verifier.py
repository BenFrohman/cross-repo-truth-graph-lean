#!/usr/bin/env python3
"""Cross-Repo Truth Graph Verifier.

Machine-checkable offline snapshot verifier, live Zenodo + GitHub API auditor,
and Mermaid provenance DAG exporter for Benjamin Stanley Frohman's public
Lean 4 and Zenodo research program.

Mirrors the pure Lean 4 formal specification in TruthGraph/Model.lean.
"""

from __future__ import annotations

import argparse
import datetime as dt
import json
import os
import re
import subprocess
import sys
import urllib.error
import urllib.request
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

HEX64_RE = re.compile(r"^[0-9a-f]{64}$")
HEX40_RE = re.compile(r"^[0-9a-f]{40}$")
VALID_EDGE_KINDS = {"continues", "cites", "reusesProtocol"}


# ---------------------------------------------------------------------------
# Node-level gates (exact 1-to-1 mirror of TruthGraph/Model.lean)
# ---------------------------------------------------------------------------

def check_signed(node: Dict[str, Any]) -> bool:
    return bool(node.get("commit_signed_verified") is True)


def check_ci(node: Dict[str, Any]) -> bool:
    return bool(
        node.get("ci_all_green") is True
        and int(node.get("ci_total_workflows", 0)) > 0
        and int(node.get("ci_green_workflows", 0)) == int(node.get("ci_total_workflows", 0))
    )


def check_zero_sorry(node: Dict[str, Any]) -> bool:
    return int(node.get("sorry_count", -1)) == 0


def check_std_axioms(node: Dict[str, Any]) -> bool:
    return bool(node.get("standard_axioms_only") is True)


def check_lean4checker(node: Dict[str, Any]) -> bool:
    return int(node.get("lean4checker_modules", 0)) > 0


def check_tex_lock(node: Dict[str, Any]) -> bool:
    locked = str(node.get("locked_tex_sha256", ""))
    live = str(node.get("live_tex_sha256", ""))
    return bool(HEX64_RE.match(locked) and locked == live)


def check_version_doi(node: Dict[str, Any]) -> bool:
    repo_doi = str(node.get("repo_version_doi", ""))
    zen_doi = str(node.get("zenodo_version_doi", ""))
    rec_id = int(node.get("zenodo_record_id", 0))
    expected = f"10.5281/zenodo.{rec_id}"
    return bool(rec_id > 0 and repo_doi == zen_doi and repo_doi == expected)


def check_concept_doi(node: Dict[str, Any]) -> bool:
    repo_cdoi = str(node.get("repo_concept_doi", ""))
    zen_cdoi = str(node.get("zenodo_concept_doi", ""))
    cid = int(node.get("zenodo_concept_id", 0))
    expected = f"10.5281/zenodo.{cid}"
    return bool(cid > 0 and repo_cdoi == zen_cdoi and repo_cdoi == expected)


def check_semantics_lock(node: Dict[str, Any]) -> bool:
    return int(node.get("semantics_lock_conjuncts", 0)) > 0


def verify_node(node: Dict[str, Any], *, skip: Optional[str] = None) -> bool:
    gates = [
        ("signed", check_signed),
        ("ci", check_ci),
        ("axiom_hygiene", lambda n: check_zero_sorry(n) and check_std_axioms(n)),
        ("lean4checker", check_lean4checker),
        ("tex_lock", check_tex_lock),
        ("version_doi", check_version_doi),
        ("concept_doi", check_concept_doi),
        ("semantics_lock", check_semantics_lock),
    ]
    for name, fn in gates:
        if name == skip:
            continue
        if not fn(node):
            return False
    return True


# ---------------------------------------------------------------------------
# Graph-level gates (exact mirror of TruthGraph/Model.lean)
# ---------------------------------------------------------------------------

def unique_node_ids(nodes: List[Dict[str, Any]]) -> bool:
    ids = [n.get("node_id") for n in nodes]
    return len(ids) == len(set(ids))


def unique_version_dois(nodes: List[Dict[str, Any]]) -> bool:
    dois = [n.get("zenodo_version_doi") for n in nodes]
    return len(dois) == len(set(dois))


def unique_concept_dois(nodes: List[Dict[str, Any]]) -> bool:
    cdois = [n.get("zenodo_concept_doi") for n in nodes]
    return len(cdois) == len(set(cdois))


def edges_referentially_valid(
    nodes: List[Dict[str, Any]], edges: List[Dict[str, Any]]
) -> bool:
    id_set = {n.get("node_id") for n in nodes}
    for e in edges:
        if e.get("kind") not in VALID_EDGE_KINDS:
            return False
        if e.get("src") not in id_set or e.get("dst") not in id_set:
            return False
    return True


def continues_acyclic(edges: List[Dict[str, Any]]) -> bool:
    """Topological rank check mirroring Lean's continuesAcyclic (dst < src for continues)."""
    for e in edges:
        if e.get("kind") == "continues":
            if not (int(e["dst"]) < int(e["src"])):
                return False
    return True


def verify_graph(
    graph: Dict[str, Any], *, skip_gate: Optional[str] = None
) -> Tuple[bool, List[str]]:
    """Verify full cross-repo truth graph. Returns (passed, list_of_errors)."""
    errors: List[str] = []
    nodes = graph.get("nodes", [])
    edges = graph.get("edges", [])

    if not isinstance(nodes, list) or not isinstance(edges, list):
        return False, ["nodes and edges must be lists"]

    for n in nodes:
        nid = n.get("node_id", "?")
        key = n.get("key", "?")
        if skip_gate != "signed" and not check_signed(n):
            errors.append(f"node {nid} ({key}): D3 unsigned or unverified commit")
        if skip_gate != "ci" and not check_ci(n):
            errors.append(f"node {nid} ({key}): D4 non-green CI")
        if skip_gate != "axiom_hygiene" and not (check_zero_sorry(n) and check_std_axioms(n)):
            errors.append(f"node {nid} ({key}): D5 sorry or non-standard axiom")
        if skip_gate != "lean4checker" and not check_lean4checker(n):
            errors.append(f"node {nid} ({key}): D6 missing lean4checker replay")
        if skip_gate != "tex_lock" and not check_tex_lock(n):
            errors.append(f"node {nid} ({key}): D1 main.tex SHA-256 lock mismatch")
        if skip_gate != "version_doi" and not check_version_doi(n):
            errors.append(f"node {nid} ({key}): D2 version DOI mismatch")
        if skip_gate != "concept_doi" and not check_concept_doi(n):
            errors.append(f"node {nid} ({key}): concept DOI mismatch")
        if skip_gate != "semantics_lock" and not check_semantics_lock(n):
            errors.append(f"node {nid} ({key}): empty Semantics Lock")
        sha = str(n.get("commit_sha", ""))
        if not HEX40_RE.match(sha):
            errors.append(f"node {nid} ({key}): malformed 40-hex commit SHA")

    if not unique_node_ids(nodes):
        errors.append("global: duplicate node_id detected")
    if skip_gate != "unique_doi" and not unique_version_dois(nodes):
        errors.append("global: D7 duplicate Version DOI collision across repositories")
    if not unique_concept_dois(nodes):
        errors.append("global: duplicate Concept DOI collision across repositories")
    if skip_gate != "edge_acyclicity":
        if not edges_referentially_valid(nodes, edges):
            errors.append("global: D8 dangling edge or invalid edge kind")
        if not continues_acyclic(edges):
            errors.append("global: D8 cyclic or non-topological continues edge")

    return (len(errors) == 0), errors


# ---------------------------------------------------------------------------
# Mermaid DAG export
# ---------------------------------------------------------------------------

def render_mermaid(graph: Dict[str, Any]) -> str:
    lines = [
        "graph LR",
        "  %% Cross-Repo Truth Graph — Benjamin Stanley Frohman (ORCID 0009-0006-7068-3718)",
    ]
    for n in graph["nodes"]:
        nid = n["node_id"]
        label = (
            f"N{nid}: {n['key']}<br/>"
            f"v{n['version']} | {n['audited_theorems']} thms | {n['lean4checker_modules']} l4c<br/>"
            f"DOI {n['zenodo_record_id']}"
        )
        lines.append(f'  N{nid}["{label}"]')
    for e in graph["edges"]:
        src = e["src"]
        dst = e["dst"]
        kind = e["kind"]
        arrow = "==>" if kind == "continues" else ("-.->" if kind == "reusesProtocol" else "-->")
        lines.append(f"  N{src} {arrow}|{kind}| N{dst}")
    return "\n".join(lines) + "\n"


# ---------------------------------------------------------------------------
# Live public Zenodo + GitHub verification
# ---------------------------------------------------------------------------

def _get_github_token() -> Optional[str]:
    tok = os.environ.get("GITHUB_TOKEN") or os.environ.get("GH_TOKEN")
    if tok:
        return tok.strip()
    try:
        out = subprocess.check_output(["gh", "auth", "token"], text=True, stderr=subprocess.DEVNULL)
        return out.strip() or None
    except Exception:
        return None


def _http_get_json(url: str, headers: Optional[Dict[str, str]] = None) -> Tuple[int, Any]:
    req_headers = {"User-Agent": "cross-repo-truth-graph-verifier/1.0"}
    if headers:
        req_headers.update(headers)
    req = urllib.request.Request(url, headers=req_headers)
    try:
        with urllib.request.urlopen(req, timeout=30) as resp:
            return resp.status, json.loads(resp.read().decode("utf-8"))
    except urllib.error.HTTPError as exc:
        return exc.code, {"error": str(exc)}


def verify_live(graph: Dict[str, Any]) -> Dict[str, Any]:
    gh_token = _get_github_token()
    gh_headers = {"Accept": "application/vnd.github+json"}
    if gh_token:
        gh_headers["Authorization"] = f"Bearer {gh_token}"

    results = []
    all_ok = True
    for n in graph["nodes"]:
        rec_id = n["zenodo_record_id"]
        repo = n["repo"]
        sha = n["commit_sha"]

        z_status, z_data = _http_get_json(f"https://zenodo.org/api/records/{rec_id}")
        g_status, g_data = _http_get_json(
            f"https://api.github.com/repos/{repo}/commits/{sha}", headers=gh_headers
        )

        z_ok = (
            z_status == 200
            and z_data.get("doi") == n["zenodo_version_doi"]
            and z_data.get("conceptdoi") == n["zenodo_concept_doi"]
            and len(z_data.get("files", [])) == n["zenodo_file_count"]
            and z_data.get("metadata", {}).get("title") == n["zenodo_title"]
        )
        g_sig = (
            g_status == 200
            and g_data.get("sha") == sha
            and bool(g_data.get("commit", {}).get("verification", {}).get("verified") is True)
        )
        node_ok = bool(z_ok and g_sig)
        if not node_ok:
            all_ok = False

        results.append(
            {
                "node_id": n["node_id"],
                "key": n["key"],
                "repo": repo,
                "commit_sha": sha,
                "github_http": g_status,
                "github_signature_verified": g_sig,
                "zenodo_record_id": rec_id,
                "zenodo_http": z_status,
                "zenodo_doi_match": z_data.get("doi") == n["zenodo_version_doi"] if z_status == 200 else False,
                "zenodo_concept_doi_match": z_data.get("conceptdoi") == n["zenodo_concept_doi"] if z_status == 200 else False,
                "zenodo_file_count_match": len(z_data.get("files", [])) == n["zenodo_file_count"] if z_status == 200 else False,
                "zenodo_title_match": z_data.get("metadata", {}).get("title") == n["zenodo_title"] if z_status == 200 else False,
                "live_passed": node_ok,
            }
        )

    return {
        "schema_version": 1,
        "audited_utc": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "repositories_checked": len(results),
        "repositories_passed": sum(1 for r in results if r["live_passed"]),
        "all_passed": all_ok,
        "results": results,
    }


def main(argv: Optional[List[str]] = None) -> int:
    parser = argparse.ArgumentParser(description="Cross-Repo Truth Graph Verifier")
    parser.add_argument("--verify-snapshot", type=Path, help="Verify offline truth graph JSON snapshot")
    parser.add_argument("--verify-live", type=Path, help="Verify snapshot live against Zenodo and GitHub APIs")
    parser.add_argument("--write-receipt", type=Path, help="Write live audit receipt JSON to path")
    parser.add_argument("--export-mermaid", type=Path, help="Export Mermaid DAG from snapshot JSON")
    parser.add_argument("--output", type=Path, help="Output file path for --export-mermaid")
    args = parser.parse_args(argv)

    if args.export_mermaid:
        graph = json.loads(args.export_mermaid.read_text(encoding="utf-8"))
        mmd = render_mermaid(graph)
        if args.output:
            args.output.write_text(mmd, encoding="utf-8")
            print(f"[OK] Wrote Mermaid graph to {args.output}")
        else:
            print(mmd)
        return 0

    if args.verify_snapshot:
        graph = json.loads(args.verify_snapshot.read_text(encoding="utf-8"))
        ok, errs = verify_graph(graph)
        if not ok:
            for e in errs:
                print(f"[FAIL] {e}", file=sys.stderr)
            return 1
        nodes = graph["nodes"]
        print(
            f"[PASS] Verified {len(nodes)} repositories, {len(graph['edges'])} edges, "
            f"{sum(n['audited_theorems'] for n in nodes)} theorems, "
            f"{sum(n['lean4checker_modules'] for n in nodes)} lean4checker modules, "
            f"{sum(n['zenodo_file_count'] for n in nodes)} Zenodo files (zero drift)."
        )
        return 0

    if args.verify_live:
        graph = json.loads(args.verify_live.read_text(encoding="utf-8"))
        ok, errs = verify_graph(graph)
        if not ok:
            for e in errs:
                print(f"[FAIL] snapshot: {e}", file=sys.stderr)
            return 1
        receipt = verify_live(graph)
        if args.write_receipt:
            args.write_receipt.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
        print(
            f"[{'PASS' if receipt['all_passed'] else 'FAIL'}] Live audit: "
            f"{receipt['repositories_passed']}/{receipt['repositories_checked']} repositories passed."
        )
        return 0 if receipt["all_passed"] else 1

    parser.print_help()
    return 2


if __name__ == "__main__":
    raise SystemExit(main())
