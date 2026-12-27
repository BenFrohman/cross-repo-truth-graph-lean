/-
  TruthGraph/Invariants.lean
  Soundness, global uniqueness, referential integrity, DAG acyclicity,
  and compositional monotonicity theorems for Cross-Repo Truth Graphs.
-/
import TruthGraph.Model

namespace TruthGraph

-- ============================================================================
-- Per-node soundness theorems implied by verifyGraph g = true
-- ============================================================================

theorem verifyGraph_node_valid {g : TruthGraph} (hg : verifyGraph g = true)
    {n : RepoNode} (hn : n ∈ g.nodes) : verifyNode n = true := by
  have h := (verifyGraph_iff g).mp hg
  exact List.all_eq_true.mp h.1 n hn

theorem verifyGraph_sound_signed {g : TruthGraph} (hg : verifyGraph g = true)
    {n : RepoNode} (hn : n ∈ g.nodes) : n.commitSigned = true :=
  ((verifyNode_iff n).mp (verifyGraph_node_valid hg hn)).1

theorem verifyGraph_sound_ci {g : TruthGraph} (hg : verifyGraph g = true)
    {n : RepoNode} (hn : n ∈ g.nodes) : n.ciGreen = true :=
  ((verifyNode_iff n).mp (verifyGraph_node_valid hg hn)).2.1

theorem verifyGraph_sound_zero_sorry {g : TruthGraph} (hg : verifyGraph g = true)
    {n : RepoNode} (hn : n ∈ g.nodes) : n.sorryCount = 0 :=
  ((verifyNode_iff n).mp (verifyGraph_node_valid hg hn)).2.2.1

theorem verifyGraph_sound_std_axioms {g : TruthGraph} (hg : verifyGraph g = true)
    {n : RepoNode} (hn : n ∈ g.nodes) : n.standardAxiomsOnly = true :=
  ((verifyNode_iff n).mp (verifyGraph_node_valid hg hn)).2.2.2.1

theorem verifyGraph_sound_lean4checker {g : TruthGraph} (hg : verifyGraph g = true)
    {n : RepoNode} (hn : n ∈ g.nodes) : 0 < n.lean4CheckerModules :=
  ((verifyNode_iff n).mp (verifyGraph_node_valid hg hn)).2.2.2.2.1

theorem verifyGraph_sound_tex_lock {g : TruthGraph} (hg : verifyGraph g = true)
    {n : RepoNode} (hn : n ∈ g.nodes) : n.lockedTexHash = n.liveTexHash :=
  ((verifyNode_iff n).mp (verifyGraph_node_valid hg hn)).2.2.2.2.2.1

theorem verifyGraph_sound_version_doi {g : TruthGraph} (hg : verifyGraph g = true)
    {n : RepoNode} (hn : n ∈ g.nodes) :
    0 < n.repoVersionDoi ∧ n.repoVersionDoi = n.zenodoVersionDoi :=
  let h := ((verifyNode_iff n).mp (verifyGraph_node_valid hg hn)).2.2.2.2.2.2
  ⟨h.1, h.2.1⟩

theorem verifyGraph_sound_concept_doi {g : TruthGraph} (hg : verifyGraph g = true)
    {n : RepoNode} (hn : n ∈ g.nodes) :
    0 < n.repoConceptDoi ∧ n.repoConceptDoi = n.zenodoConceptDoi :=
  let h := ((verifyNode_iff n).mp (verifyGraph_node_valid hg hn)).2.2.2.2.2.2.2.2
  ⟨h.1, h.2.1⟩

theorem verifyGraph_sound_semantics_lock {g : TruthGraph} (hg : verifyGraph g = true)
    {n : RepoNode} (hn : n ∈ g.nodes) : 0 < n.semanticsConjuncts :=
  ((verifyNode_iff n).mp (verifyGraph_node_valid hg hn)).2.2.2.2.2.2.2.2.2.2

-- ============================================================================
-- Global uniqueness, referential integrity, and DAG acyclicity
-- ============================================================================

theorem verifyGraph_unique_nodeIds {g : TruthGraph} (hg : verifyGraph g = true) :
    (g.nodes.map RepoNode.nodeId).Nodup :=
  allDistinct_nodup ((verifyGraph_iff g).mp hg).2.1

theorem verifyGraph_unique_versionDois {g : TruthGraph} (hg : verifyGraph g = true) :
    (g.nodes.map RepoNode.zenodoVersionDoi).Nodup :=
  allDistinct_nodup ((verifyGraph_iff g).mp hg).2.2.1

theorem verifyGraph_unique_conceptDois {g : TruthGraph} (hg : verifyGraph g = true) :
    (g.nodes.map RepoNode.zenodoConceptDoi).Nodup :=
  allDistinct_nodup ((verifyGraph_iff g).mp hg).2.2.2.1

theorem verifyGraph_edges_valid {g : TruthGraph} (hg : verifyGraph g = true)
    {e : ProvenanceEdge} (he : e ∈ g.edges) :
    (∃ n ∈ g.nodes, n.nodeId = e.src) ∧ (∃ m ∈ g.nodes, m.nodeId = e.dst) := by
  have hv := ((verifyGraph_iff g).mp hg).2.2.2.2.1
  have h1 := List.all_eq_true.mp hv e he
  simp only [edgeEndpointsValid, Bool.and_eq_true] at h1
  exact ⟨nodeExists_iff.mp h1.1, nodeExists_iff.mp h1.2⟩

theorem verifyGraph_continues_strict_order {g : TruthGraph} (hg : verifyGraph g = true)
    {e : ProvenanceEdge} (he : e ∈ g.edges) (hk : e.kind = EdgeKind.continues) :
    e.dst < e.src := by
  have ha := ((verifyGraph_iff g).mp hg).2.2.2.2.2
  have h1 := List.all_eq_true.mp ha e he
  simp only [edgeAcyclicOk, hk, decide_eq_true_eq] at h1
  exact h1

theorem verifyGraph_no_continues_self_loop {g : TruthGraph} (hg : verifyGraph g = true)
    {e : ProvenanceEdge} (he : e ∈ g.edges) (hk : e.kind = EdgeKind.continues) :
    e.src ≠ e.dst := by
  have hlt := verifyGraph_continues_strict_order hg he hk
  omega

theorem verifyGraph_no_continues_2cycle {g : TruthGraph} (hg : verifyGraph g = true)
    {e₁ e₂ : ProvenanceEdge} (h₁ : e₁ ∈ g.edges) (h₂ : e₂ ∈ g.edges)
    (hk₁ : e₁.kind = EdgeKind.continues) (hk₂ : e₂.kind = EdgeKind.continues)
    (h12 : e₁.dst = e₂.src) (h21 : e₂.dst = e₁.src) : False := by
  have hlt₁ := verifyGraph_continues_strict_order hg h₁ hk₁
  have hlt₂ := verifyGraph_continues_strict_order hg h₂ hk₂
  omega

-- ============================================================================
-- Compositional monotonicity theorems
-- ============================================================================

theorem verifyGraph_empty : verifyGraph ⟨[], []⟩ = true := rfl

theorem verifyGraph_drop_edges {g : TruthGraph} (hg : verifyGraph g = true) :
    verifyGraph ⟨g.nodes, []⟩ = true := by
  have h := (verifyGraph_iff g).mp hg
  rw [verifyGraph_iff]
  exact ⟨h.1, h.2.1, h.2.2.1, h.2.2.2.1, rfl, rfl⟩

theorem verifyGraph_add_edge {g : TruthGraph} (hg : verifyGraph g = true)
    {e : ProvenanceEdge}
    (hsrc : nodeExists g.nodes e.src = true)
    (hdst : nodeExists g.nodes e.dst = true)
    (hacyc : edgeAcyclicOk e = true) :
    verifyGraph ⟨g.nodes, e :: g.edges⟩ = true := by
  have h := (verifyGraph_iff g).mp hg
  rw [verifyGraph_iff]
  refine ⟨h.1, h.2.1, h.2.2.1, h.2.2.2.1, ?_, ?_⟩
  · simp only [edgesReferentiallyValid, List.all_cons, edgeEndpointsValid, hsrc, hdst, Bool.and_self, Bool.true_and]
    exact h.2.2.2.2.1
  · simp only [continuesAcyclic, List.all_cons, hacyc, Bool.true_and]
    exact h.2.2.2.2.2

theorem verifyGraph_add_node {g : TruthGraph} (hg : verifyGraph g = true)
    {n : RepoNode} (hn : verifyNode n = true)
    (hid : n.nodeId ∉ g.nodes.map RepoNode.nodeId)
    (hvdoi : n.zenodoVersionDoi ∉ g.nodes.map RepoNode.zenodoVersionDoi)
    (hcdoi : n.zenodoConceptDoi ∉ g.nodes.map RepoNode.zenodoConceptDoi) :
    verifyGraph ⟨n :: g.nodes, g.edges⟩ = true := by
  have h := (verifyGraph_iff g).mp hg
  rw [verifyGraph_iff]
  refine ⟨?_, ?_, ?_, ?_, ?_, h.2.2.2.2.2⟩
  · simp only [allNodesValid, List.all_cons, hn, Bool.true_and]
    exact h.1
  · exact allDistinct_cons_of_not_mem hid h.2.1
  · exact allDistinct_cons_of_not_mem hvdoi h.2.2.1
  · exact allDistinct_cons_of_not_mem hcdoi h.2.2.2.1
  · rw [edgesReferentiallyValid, List.all_eq_true]
    intro e he
    have hev := List.all_eq_true.mp h.2.2.2.2.1 e he
    simp only [edgeEndpointsValid, Bool.and_eq_true] at hev ⊢
    exact ⟨nodeExists_cons_of_exists hev.1, nodeExists_cons_of_exists hev.2⟩

end TruthGraph
