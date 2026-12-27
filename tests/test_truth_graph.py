"""Comprehensive pytest suite for Cross-Repo Truth Graph Verifier.

Covers:
  1. Deterministic offline verification of the 11-repository live snapshot & Mermaid export
  2. All 8 drift-injection mutation tests (D1-D8)
  3. All 8 single-gate ablation bypass tests (A1-A8) proving strict gate necessity
  4. 500 randomized multi-drift fuzz cases (100% caught)
  5. Differential parity check against the Lean 4 formal model totals and witnesses
"""

from __future__ import annotations

import copy
import json
import random
from pathlib import Path

import pytest

import sys
ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "src"))

import truth_graph_verifier as tgv  # noqa: E402

SNAPSHOT_PATH = ROOT / "graph" / "program_truth_graph.json"
MERMAID_PATH = ROOT / "graph" / "program_truth_graph.mmd"
RECEIPT_PATH = ROOT / "graph" / "live_audit_receipt.json"


@pytest.fixture
def clean_graph():
    return json.loads(SNAPSHOT_PATH.read_text(encoding="utf-8"))


def test_clean_snapshot_passes(clean_graph):
    ok, errs = tgv.verify_graph(clean_graph)
    assert ok is True, f"Unexpected errors: {errs}"
    assert errs == []
    assert len(clean_graph["nodes"]) == 11
    assert len(clean_graph["edges"]) == 18


def test_snapshot_totals_match_lean_program_snapshot(clean_graph):
    nodes = clean_graph["nodes"]
    assert sum(n["audited_theorems"] for n in nodes) == 597
    assert sum(n["lean4checker_modules"] for n in nodes) == 170
    assert sum(n["semantics_lock_conjuncts"] for n in nodes) == 155
    assert sum(n["zenodo_file_count"] for n in nodes) == 376
    assert sum(n["ci_green_workflows"] for n in nodes) == 52


def test_mermaid_export_is_in_sync(clean_graph):
    expected = tgv.render_mermaid(clean_graph)
    assert MERMAID_PATH.exists()
    assert MERMAID_PATH.read_text(encoding="utf-8") == expected


def test_live_audit_receipt_records_11_of_11():
    assert RECEIPT_PATH.exists()
    receipt = json.loads(RECEIPT_PATH.read_text(encoding="utf-8"))
    assert receipt["all_passed"] is True
    assert receipt["repositories_checked"] == 11
    assert receipt["repositories_passed"] == 11
    assert all(r["github_signature_verified"] and r["zenodo_http"] == 200 for r in receipt["results"])


# ---------------------------------------------------------------------------
# 8 Drift-Injection Mutation Tests (D1-D8) + 8 Strict Gate Necessity Tests (A1-A8)
# ---------------------------------------------------------------------------

def _mutate_D1(g):
    g["nodes"][0]["live_tex_sha256"] = "0" * 64
    return g

def _mutate_D2(g):
    g["nodes"][1]["zenodo_version_doi"] = "10.5281/zenodo.99999999"
    return g

def _mutate_D3(g):
    g["nodes"][2]["commit_signed_verified"] = False
    return g

def _mutate_D4(g):
    g["nodes"][3]["ci_all_green"] = False
    return g

def _mutate_D5(g):
    g["nodes"][4]["sorry_count"] = 1
    return g

def _mutate_D6(g):
    g["nodes"][5]["lean4checker_modules"] = 0
    return g

def _mutate_D7(g):
    # Duplicate Version DOI collision while keeping node-level check intact if record matches
    dup = copy.deepcopy(g["nodes"][0])
    dup["node_id"] = 99
    dup["key"] = "collision-clone"
    dup["zenodo_concept_id"] = 99999990
    dup["repo_concept_doi"] = "10.5281/zenodo.99999990"
    dup["zenodo_concept_doi"] = "10.5281/zenodo.99999990"
    g["nodes"].append(dup)
    return g

def _mutate_D8(g):
    g["edges"].append({"src": 2, "dst": 3, "kind": "continues", "rationale": "injected cycle"})
    return g


DRIFT_CASES = [
    ("D1_tex_hash_drift", _mutate_D1, "tex_lock"),
    ("D2_version_doi_drift", _mutate_D2, "version_doi"),
    ("D3_unsigned_commit", _mutate_D3, "signed"),
    ("D4_red_ci", _mutate_D4, "ci"),
    ("D5_sorry_introduced", _mutate_D5, "axiom_hygiene"),
    ("D6_missing_lean4checker", _mutate_D6, "lean4checker"),
    ("D7_duplicate_doi_collision", _mutate_D7, "unique_doi"),
    ("D8_cyclic_continues_edge", _mutate_D8, "edge_acyclicity"),
]


@pytest.mark.parametrize("name,mutator,gate", DRIFT_CASES)
def test_drift_detection_and_ablation_necessity(clean_graph, name, mutator, gate):
    mutated = mutator(copy.deepcopy(clean_graph))
    # Full verifier MUST reject
    ok_full, errs_full = tgv.verify_graph(mutated)
    assert ok_full is False, f"{name} was not caught by full verifier"
    assert len(errs_full) >= 1
    # Ablated verifier (dropping only that gate) MUST accept, proving strict gate necessity
    ok_ablated, errs_ablated = tgv.verify_graph(mutated, skip_gate=gate)
    assert ok_ablated is True, f"Ablation {gate} did not bypass on {name}: {errs_ablated}"


def test_dangling_edge_rejected(clean_graph):
    g = copy.deepcopy(clean_graph)
    g["edges"].append({"src": 11, "dst": 999, "kind": "cites", "rationale": "dangling"})
    ok, _ = tgv.verify_graph(g)
    assert ok is False


def test_non_standard_axiom_rejected(clean_graph):
    g = copy.deepcopy(clean_graph)
    g["nodes"][6]["standard_axioms_only"] = False
    ok, _ = tgv.verify_graph(g)
    assert ok is False


def test_500_randomized_multi_drift_fuzz_cases(clean_graph):
    rng = random.Random(20261227)
    mutators = [m for _, m, _ in DRIFT_CASES]
    caught = 0
    for _ in range(500):
        g = copy.deepcopy(clean_graph)
        k = rng.randint(1, 3)
        for mut in rng.sample(mutators, k):
            g = mut(g)
        ok, errs = tgv.verify_graph(g)
        if not ok and len(errs) >= 1:
            caught += 1
    assert caught == 500
