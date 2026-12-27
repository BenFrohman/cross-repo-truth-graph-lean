/-
  TruthGraph/DriftDetection.lean
  Drift-detection completeness across 8 drift classes (D1-D8) and
  strict gate necessity via 8 single-gate ablations (A1-A8) with
  constructive bypass witnesses.
-/
import TruthGraph.Invariants

namespace TruthGraph

-- ============================================================================
-- Helper: if any node fails verifyNode, verifyGraph returns false
-- ============================================================================

theorem verifyGraph_false_of_bad_node {g : TruthGraph} {n : RepoNode}
    (hn : n ∈ g.nodes) (hbad : verifyNode n = false) : verifyGraph g = false := by
  cases hg : verifyGraph g with
  | false => rfl
  | true  =>
    have hok := verifyGraph_node_valid hg hn
    rw [hbad] at hok
    exact absurd hok Bool.false_ne_true

-- ============================================================================
-- Part I: Drift-Detection Completeness (8 drift classes D1-D8)
-- ============================================================================

/-- D1: Lean-to-LaTeX prose hash drift is always rejected. -/
theorem drift_D1_tex_hash_rejected {g : TruthGraph} {n : RepoNode}
    (hn : n ∈ g.nodes) (hdrift : n.lockedTexHash ≠ n.liveTexHash) :
    verifyGraph g = false := by
  cases hg : verifyGraph g with
  | false => rfl
  | true  => exact absurd (verifyGraph_sound_tex_lock hg hn) hdrift

/-- D2: Repo-to-Zenodo Version DOI mismatch is always rejected. -/
theorem drift_D2_version_doi_rejected {g : TruthGraph} {n : RepoNode}
    (hn : n ∈ g.nodes) (hdrift : n.repoVersionDoi ≠ n.zenodoVersionDoi) :
    verifyGraph g = false := by
  cases hg : verifyGraph g with
  | false => rfl
  | true  => exact absurd (verifyGraph_sound_version_doi hg hn).2 hdrift

/-- D3: Unsigned or unverified commit is always rejected. -/
theorem drift_D3_unsigned_commit_rejected {g : TruthGraph} {n : RepoNode}
    (hn : n ∈ g.nodes) (hunsig : n.commitSigned = false) :
    verifyGraph g = false := by
  cases hg : verifyGraph g with
  | false => rfl
  | true  =>
    have hs := verifyGraph_sound_signed hg hn
    rw [hunsig] at hs
    exact absurd hs Bool.false_ne_true

/-- D4: Non-green CI is always rejected. -/
theorem drift_D4_red_ci_rejected {g : TruthGraph} {n : RepoNode}
    (hn : n ∈ g.nodes) (hred : n.ciGreen = false) :
    verifyGraph g = false := by
  cases hg : verifyGraph g with
  | false => rfl
  | true  =>
    have hc := verifyGraph_sound_ci hg hn
    rw [hred] at hc
    exact absurd hc Bool.false_ne_true

/-- D5: Presence of sorry or non-standard axiom is always rejected. -/
theorem drift_D5_sorry_or_axiom_rejected {g : TruthGraph} {n : RepoNode}
    (hn : n ∈ g.nodes) (hbad : 0 < n.sorryCount ∨ n.standardAxiomsOnly = false) :
    verifyGraph g = false := by
  cases hg : verifyGraph g with
  | false => rfl
  | true  =>
    rcases hbad with hs | ha
    · have h0 := verifyGraph_sound_zero_sorry hg hn
      omega
    · have hst := verifyGraph_sound_std_axioms hg hn
      rw [ha] at hst
      exact absurd hst Bool.false_ne_true

/-- D6: Missing external lean4checker kernel replay is always rejected. -/
theorem drift_D6_missing_lean4checker_rejected {g : TruthGraph} {n : RepoNode}
    (hn : n ∈ g.nodes) (hzero : n.lean4CheckerModules = 0) :
    verifyGraph g = false := by
  cases hg : verifyGraph g with
  | false => rfl
  | true  =>
    have hpos := verifyGraph_sound_lean4checker hg hn
    omega

/-- D7: Duplicate Version DOI collision across nodes is always rejected. -/
theorem drift_D7_duplicate_doi_rejected {g : TruthGraph}
    (hdup : ¬ (g.nodes.map RepoNode.zenodoVersionDoi).Nodup) :
    verifyGraph g = false := by
  cases hg : verifyGraph g with
  | false => rfl
  | true  => exact absurd (verifyGraph_unique_versionDois hg) hdup

/-- D8a: Cyclic or non-topological continuation edge is always rejected. -/
theorem drift_D8a_cyclic_continues_rejected {g : TruthGraph} {e : ProvenanceEdge}
    (he : e ∈ g.edges) (hk : e.kind = EdgeKind.continues) (hcyc : e.src ≤ e.dst) :
    verifyGraph g = false := by
  cases hg : verifyGraph g with
  | false => rfl
  | true  =>
    have hlt := verifyGraph_continues_strict_order hg he hk
    omega

/-- D8b: Dangling provenance edge is always rejected. -/
theorem drift_D8b_dangling_edge_rejected {g : TruthGraph} {e : ProvenanceEdge}
    (he : e ∈ g.edges)
    (hdangle : (¬ ∃ n ∈ g.nodes, n.nodeId = e.src) ∨ (¬ ∃ m ∈ g.nodes, m.nodeId = e.dst)) :
    verifyGraph g = false := by
  cases hg : verifyGraph g with
  | false => rfl
  | true  =>
    have ⟨hs, hd⟩ := verifyGraph_edges_valid hg he
    rcases hdangle with hns | hnd
    · exact absurd hs hns
    · exact absurd hd hnd

-- ============================================================================
-- Part II: Strict Gate Necessity (8 Single-Gate Ablations A1-A8)
-- ============================================================================

def verifyNodeWithout (drop : Nat) (n : RepoNode) : Bool :=
  (drop == 3 || checkSigned n) &&
  (drop == 4 || checkCi n) &&
  (drop == 5 || checkAxiomHygiene n) &&
  (drop == 6 || checkLean4Checker n) &&
  (drop == 1 || checkTexLock n) &&
  (drop == 2 || checkVersionDoi n) &&
  checkConceptDoi n &&
  checkSemanticsLock n

def verifyGraphAblated (drop : Nat) (g : TruthGraph) : Bool :=
  g.nodes.all (verifyNodeWithout drop) &&
  uniqueNodeIds g.nodes &&
  (drop == 7 || uniqueVersionDois g.nodes) &&
  uniqueConceptDois g.nodes &&
  (drop == 8 || edgesReferentiallyValid g.nodes g.edges) &&
  (drop == 8 || continuesAcyclic g.edges)

/-- Baseline clean node for constructing minimal drift witnesses. -/
def baseCleanNode : RepoNode :=
  { nodeId              := 1
  , commitSigned        := true
  , ciGreen             := true
  , sorryCount          := 0
  , standardAxiomsOnly  := true
  , lean4CheckerModules := 6
  , auditedTheorems     := 50
  , semanticsConjuncts  := 20
  , zenodoFileCount     := 35
  , lockedTexHash       := 0xabcdef01
  , liveTexHash         := 0xabcdef01
  , repoVersionDoi      := 25690001
  , zenodoVersionDoi    := 25690001
  , repoConceptDoi      := 25690000
  , zenodoConceptDoi    := 25690000 }

def baseCleanNode2 : RepoNode :=
  { baseCleanNode with
    nodeId           := 2
  , repoVersionDoi   := 25690003
  , zenodoVersionDoi := 25690003
  , repoConceptDoi   := 25690002
  , zenodoConceptDoi := 25690002 }

def witnessD1 : TruthGraph := ⟨[{ baseCleanNode with liveTexHash := 0x00000000 }], []⟩
def witnessD2 : TruthGraph := ⟨[{ baseCleanNode with zenodoVersionDoi := 99999999 }], []⟩
def witnessD3 : TruthGraph := ⟨[{ baseCleanNode with commitSigned := false }], []⟩
def witnessD4 : TruthGraph := ⟨[{ baseCleanNode with ciGreen := false }], []⟩
def witnessD5 : TruthGraph := ⟨[{ baseCleanNode with sorryCount := 1 }], []⟩
def witnessD6 : TruthGraph := ⟨[{ baseCleanNode with lean4CheckerModules := 0 }], []⟩
def witnessD7 : TruthGraph :=
  ⟨[baseCleanNode, { baseCleanNode2 with repoVersionDoi := 25690001, zenodoVersionDoi := 25690001 }], []⟩
def witnessD8 : TruthGraph :=
  ⟨[baseCleanNode, baseCleanNode2], [⟨1, 2, EdgeKind.continues⟩]⟩

theorem gate_A1_tex_lock_necessary :
    verifyGraph witnessD1 = false ∧ verifyGraphAblated 1 witnessD1 = true := by
  decide

theorem gate_A2_version_doi_necessary :
    verifyGraph witnessD2 = false ∧ verifyGraphAblated 2 witnessD2 = true := by
  decide

theorem gate_A3_signed_necessary :
    verifyGraph witnessD3 = false ∧ verifyGraphAblated 3 witnessD3 = true := by
  decide

theorem gate_A4_ci_necessary :
    verifyGraph witnessD4 = false ∧ verifyGraphAblated 4 witnessD4 = true := by
  decide

theorem gate_A5_axiom_hygiene_necessary :
    verifyGraph witnessD5 = false ∧ verifyGraphAblated 5 witnessD5 = true := by
  decide

theorem gate_A6_lean4checker_necessary :
    verifyGraph witnessD6 = false ∧ verifyGraphAblated 6 witnessD6 = true := by
  decide

theorem gate_A7_unique_doi_necessary :
    verifyGraph witnessD7 = false ∧ verifyGraphAblated 7 witnessD7 = true := by
  decide

theorem gate_A8_edge_acyclicity_necessary :
    verifyGraph witnessD8 = false ∧ verifyGraphAblated 8 witnessD8 = true := by
  decide

theorem all_eight_gates_strictly_necessary :
    (verifyGraph witnessD1 = false ∧ verifyGraphAblated 1 witnessD1 = true) ∧
    (verifyGraph witnessD2 = false ∧ verifyGraphAblated 2 witnessD2 = true) ∧
    (verifyGraph witnessD3 = false ∧ verifyGraphAblated 3 witnessD3 = true) ∧
    (verifyGraph witnessD4 = false ∧ verifyGraphAblated 4 witnessD4 = true) ∧
    (verifyGraph witnessD5 = false ∧ verifyGraphAblated 5 witnessD5 = true) ∧
    (verifyGraph witnessD6 = false ∧ verifyGraphAblated 6 witnessD6 = true) ∧
    (verifyGraph witnessD7 = false ∧ verifyGraphAblated 7 witnessD7 = true) ∧
    (verifyGraph witnessD8 = false ∧ verifyGraphAblated 8 witnessD8 = true) :=
  ⟨gate_A1_tex_lock_necessary, gate_A2_version_doi_necessary,
   gate_A3_signed_necessary, gate_A4_ci_necessary,
   gate_A5_axiom_hygiene_necessary, gate_A6_lean4checker_necessary,
   gate_A7_unique_doi_necessary, gate_A8_edge_acyclicity_necessary⟩

end TruthGraph
