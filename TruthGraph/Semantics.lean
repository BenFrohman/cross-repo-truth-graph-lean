/-
  TruthGraph/Semantics.lean
  Semantics Lock (Truth Gate) binding the formal Lean 4 theorems to an
  independent, honest transcription of every formal claim in paper/main.tex.

  Locked paper file : paper/main.tex
  Locked paper SHA256: 00580ab49a3b6f6628e016b6281b70706c50df1c1c173667221e5776edccf878
-/
import TruthGraph.ProgramSnapshot

namespace TruthGraph


/-- Count provenance edges of a given kind. -/
def countEdgesOfKind (es : List ProvenanceEdge) (k : EdgeKind) : Nat :=
  (es.filter (fun e => e.kind == k)).length

/-- Per-node quantitative row recorded in Table 1 of paper/main.tex:
    (nodeId, Version DOI record, Concept DOI record, audited theorems,
     lean4checker modules, Semantics Lock conjuncts, Zenodo files). -/
def snapshotRow (n : RepoNode) : Nat × Nat × Nat × Nat × Nat × Nat × Nat :=
  (n.nodeId, n.zenodoVersionDoi, n.zenodoConceptDoi, n.auditedTheorems,
   n.lean4CheckerModules, n.semanticsConjuncts, n.zenodoFileCount)

def programSnapshotRows : List (Nat × Nat × Nat × Nat × Nat × Nat × Nat) :=
  [(1, 25687071, 22713135, 178, 103, 3, 31),
   (2, 25686806, 25686805, 13, 6, 6, 18),
   (3, 25687146, 25687145, 21, 7, 8, 18),
   (4, 25689151, 25689150, 31, 5, 5, 22),
   (5, 25689909, 25689908, 45, 6, 9, 34),
   (6, 25690887, 25690886, 48, 8, 14, 39),
   (7, 25691968, 25691967, 48, 6, 15, 37),
   (8, 25693126, 25693125, 60, 7, 20, 43),
   (9, 25694035, 25694034, 46, 8, 27, 42),
   (10, 25694872, 25694871, 54, 6, 25, 40),
   (11, 25696094, 25696093, 53, 8, 23, 52)]

/-- Formal Lean 4 theorem bundle established across TruthGraph.Model,
    TruthGraph.Invariants, TruthGraph.DriftDetection, and TruthGraph.ProgramSnapshot. -/
def formal_claim : Prop :=
  (∀ g n, verifyGraph g = true → n ∈ g.nodes → n.commitSigned = true) ∧
  (∀ g n, verifyGraph g = true → n ∈ g.nodes → n.ciGreen = true) ∧
  (∀ g n, verifyGraph g = true → n ∈ g.nodes → n.sorryCount = 0 ∧ n.standardAxiomsOnly = true) ∧
  (∀ g n, verifyGraph g = true → n ∈ g.nodes → 0 < n.lean4CheckerModules) ∧
  (∀ g n, verifyGraph g = true → n ∈ g.nodes → n.lockedTexHash = n.liveTexHash) ∧
  (∀ g n, verifyGraph g = true → n ∈ g.nodes →
    (0 < n.repoVersionDoi ∧ n.repoVersionDoi = n.zenodoVersionDoi) ∧
    (0 < n.repoConceptDoi ∧ n.repoConceptDoi = n.zenodoConceptDoi)) ∧
  (∀ g n, verifyGraph g = true → n ∈ g.nodes → 0 < n.semanticsConjuncts) ∧
  (∀ g, verifyGraph g = true →
    (g.nodes.map RepoNode.nodeId).Nodup ∧
    (g.nodes.map RepoNode.zenodoVersionDoi).Nodup ∧
    (g.nodes.map RepoNode.zenodoConceptDoi).Nodup) ∧
  (∀ g e, verifyGraph g = true → e ∈ g.edges →
    (∃ n ∈ g.nodes, n.nodeId = e.src) ∧ (∃ m ∈ g.nodes, m.nodeId = e.dst)) ∧
  (∀ g e, verifyGraph g = true → e ∈ g.edges → e.kind = EdgeKind.continues →
    e.dst < e.src ∧ e.src ≠ e.dst) ∧
  (verifyGraph ⟨[], []⟩ = true ∧
    (∀ g, verifyGraph g = true → verifyGraph ⟨g.nodes, []⟩ = true) ∧
    (∀ g e, verifyGraph g = true → nodeExists g.nodes e.src = true →
      nodeExists g.nodes e.dst = true → edgeAcyclicOk e = true →
      verifyGraph ⟨g.nodes, e :: g.edges⟩ = true) ∧
    (∀ g n, verifyGraph g = true → verifyNode n = true →
      n.nodeId ∉ g.nodes.map RepoNode.nodeId →
      n.zenodoVersionDoi ∉ g.nodes.map RepoNode.zenodoVersionDoi →
      n.zenodoConceptDoi ∉ g.nodes.map RepoNode.zenodoConceptDoi →
      verifyGraph ⟨n :: g.nodes, g.edges⟩ = true)) ∧
  (∀ g n, n ∈ g.nodes → n.lockedTexHash ≠ n.liveTexHash → verifyGraph g = false) ∧
  (∀ g n, n ∈ g.nodes → n.repoVersionDoi ≠ n.zenodoVersionDoi → verifyGraph g = false) ∧
  (∀ g n, n ∈ g.nodes → n.commitSigned = false → verifyGraph g = false) ∧
  (∀ g n, n ∈ g.nodes → n.ciGreen = false → verifyGraph g = false) ∧
  (∀ g n, n ∈ g.nodes → (0 < n.sorryCount ∨ n.standardAxiomsOnly = false) → verifyGraph g = false) ∧
  (∀ g n, n ∈ g.nodes → n.lean4CheckerModules = 0 → verifyGraph g = false) ∧
  (∀ g, ¬ (g.nodes.map RepoNode.zenodoVersionDoi).Nodup → verifyGraph g = false) ∧
  ((∀ g e, e ∈ g.edges → e.kind = EdgeKind.continues → e.src ≤ e.dst → verifyGraph g = false) ∧
   (∀ g e, e ∈ g.edges →
     ((¬ ∃ n ∈ g.nodes, n.nodeId = e.src) ∨ (¬ ∃ m ∈ g.nodes, m.nodeId = e.dst)) →
     verifyGraph g = false)) ∧
  ((verifyGraph witnessD1 = false ∧ verifyGraphAblated 1 witnessD1 = true) ∧
   (verifyGraph witnessD2 = false ∧ verifyGraphAblated 2 witnessD2 = true) ∧
   (verifyGraph witnessD3 = false ∧ verifyGraphAblated 3 witnessD3 = true) ∧
   (verifyGraph witnessD4 = false ∧ verifyGraphAblated 4 witnessD4 = true) ∧
   (verifyGraph witnessD5 = false ∧ verifyGraphAblated 5 witnessD5 = true) ∧
   (verifyGraph witnessD6 = false ∧ verifyGraphAblated 6 witnessD6 = true) ∧
   (verifyGraph witnessD7 = false ∧ verifyGraphAblated 7 witnessD7 = true) ∧
   (verifyGraph witnessD8 = false ∧ verifyGraphAblated 8 witnessD8 = true)) ∧
  (verifyGraph programGraph11 = true ∧ programGraph11.nodes.length = 11 ∧ programGraph11.edges.length = 18) ∧
  (totalTheorems programGraph11 = 597 ∧
   totalLean4CheckerModules programGraph11 = 170 ∧
   totalSemanticsConjuncts programGraph11 = 155 ∧
   totalZenodoFiles programGraph11 = 376) ∧
  (continuesAcyclic programGraph11.edges = true ∧
   ⟨3, 2, EdgeKind.continues⟩ ∈ programGraph11.edges) ∧
  (∀ n ∈ programGraph11.nodes,
    n.lockedTexHash = n.liveTexHash ∧
    n.repoVersionDoi = n.zenodoVersionDoi ∧
    n.commitSigned = true ∧
    n.ciGreen = true ∧
    n.sorryCount = 0 ∧
    n.standardAxiomsOnly = true ∧
    0 < n.lean4CheckerModules ∧
    0 < n.semanticsConjuncts) ∧
  (∀ g e₁ e₂, verifyGraph g = true → e₁ ∈ g.edges → e₂ ∈ g.edges →
    e₁.kind = EdgeKind.continues → e₂.kind = EdgeKind.continues →
    e₁.dst = e₂.src → e₂.dst = e₁.src → False) ∧
  (countEdgesOfKind programGraph11.edges EdgeKind.continues = 3 ∧
   countEdgesOfKind programGraph11.edges EdgeKind.cites = 3 ∧
   countEdgesOfKind programGraph11.edges EdgeKind.reusesProtocol = 12) ∧
  (programGraph11.nodes.map snapshotRow = programSnapshotRows)

/-- Independent prose transcription of the claims stated in paper/main.tex
    (Abstract, Sections 2-6, Tables 1-2; file: paper/main.tex;
     sha256: 00580ab49a3b6f6628e016b6281b70706c50df1c1c173667221e5776edccf878):

    "Our formal core establishes per-node soundness, global DOI and node-ID
    uniqueness, referential integrity, strict continuation-edge DAG acyclicity,
    compositional monotonicity, drift-detection completeness across eight drift
    classes (D1-D8), and strict gate necessity via eight single-gate ablation
    witnesses (A1-A8). Instantiating the model on all 11 published repositories
    of our 2026 Lean 4 research program, Lean 4 machine-checks
    verifyGraph programGraph11 = true with zero drift across 11 repositories,
    18 provenance edges, 597 audited standard-axiom theorems, 170
    lean4checker-replayed modules, 155 Semantics Lock conjuncts, and 376 live
    Zenodo archival files."
-/
def paper_claim : Prop :=
  -- (1) Concrete 11-repository program snapshot verification and exact counts
  (programGraph11.nodes.length = 11 ∧ programGraph11.edges.length = 18 ∧
   verifyGraph programGraph11 = true) ∧
  -- (2) Concrete program-wide totals across the 11 published repositories
  (totalZenodoFiles programGraph11 = 376 ∧
   totalSemanticsConjuncts programGraph11 = 155 ∧
   totalLean4CheckerModules programGraph11 = 170 ∧
   totalTheorems programGraph11 = 597) ∧
  -- (3) Concrete program continuation acyclicity and BSD remediation lineage edge
  (⟨3, 2, EdgeKind.continues⟩ ∈ programGraph11.edges ∧
   continuesAcyclic programGraph11.edges = true) ∧
  -- (4) Concrete zero-drift guarantee on all 11 nodes of programGraph11
  (∀ n ∈ programGraph11.nodes,
    0 < n.semanticsConjuncts ∧
    0 < n.lean4CheckerModules ∧
    n.standardAxiomsOnly = true ∧
    n.sorryCount = 0 ∧
    n.ciGreen = true ∧
    n.commitSigned = true ∧
    n.repoVersionDoi = n.zenodoVersionDoi ∧
    n.lockedTexHash = n.liveTexHash) ∧
  -- (5) Strict gate necessity across all eight single-gate ablations (A1-A8)
  ((verifyGraphAblated 1 witnessD1 = true ∧ verifyGraph witnessD1 = false) ∧
   (verifyGraphAblated 2 witnessD2 = true ∧ verifyGraph witnessD2 = false) ∧
   (verifyGraphAblated 3 witnessD3 = true ∧ verifyGraph witnessD3 = false) ∧
   (verifyGraphAblated 4 witnessD4 = true ∧ verifyGraph witnessD4 = false) ∧
   (verifyGraphAblated 5 witnessD5 = true ∧ verifyGraph witnessD5 = false) ∧
   (verifyGraphAblated 6 witnessD6 = true ∧ verifyGraph witnessD6 = false) ∧
   (verifyGraphAblated 7 witnessD7 = true ∧ verifyGraph witnessD7 = false) ∧
   (verifyGraphAblated 8 witnessD8 = true ∧ verifyGraph witnessD8 = false)) ∧
  -- (6) Drift-detection completeness: D1 Lean-to-LaTeX hash drift
  (∀ g n, n ∈ g.nodes → n.liveTexHash ≠ n.lockedTexHash → verifyGraph g = false) ∧
  -- (7) Drift-detection completeness: D2 Version DOI drift
  (∀ g n, n ∈ g.nodes → n.zenodoVersionDoi ≠ n.repoVersionDoi → verifyGraph g = false) ∧
  -- (8) Drift-detection completeness: D3 unsigned commit
  (∀ g n, n ∈ g.nodes → n.commitSigned = false → verifyGraph g = false) ∧
  -- (9) Drift-detection completeness: D4 red CI
  (∀ g n, n ∈ g.nodes → n.ciGreen = false → verifyGraph g = false) ∧
  -- (10) Drift-detection completeness: D5 sorry or non-standard axiom
  (∀ g n, n ∈ g.nodes → (n.standardAxiomsOnly = false ∨ 0 < n.sorryCount) → verifyGraph g = false) ∧
  -- (11) Drift-detection completeness: D6 missing lean4checker replay
  (∀ g n, n ∈ g.nodes → n.lean4CheckerModules = 0 → verifyGraph g = false) ∧
  -- (12) Drift-detection completeness: D7 duplicate Version DOI collision
  (∀ g, ¬ (g.nodes.map RepoNode.zenodoVersionDoi).Nodup → verifyGraph g = false) ∧
  -- (13) Drift-detection completeness: D8a cyclic continues & D8b dangling edge
  ((∀ g e, e ∈ g.edges →
     ((¬ ∃ m ∈ g.nodes, m.nodeId = e.dst) ∨ (¬ ∃ n ∈ g.nodes, n.nodeId = e.src)) →
     verifyGraph g = false) ∧
   (∀ g e, e ∈ g.edges → e.kind = EdgeKind.continues → e.src ≤ e.dst → verifyGraph g = false)) ∧
  -- (14) Per-node soundness: signed commit
  (∀ g n, verifyGraph g = true → n ∈ g.nodes → n.commitSigned = true) ∧
  -- (15) Per-node soundness: green CI
  (∀ g n, verifyGraph g = true → n ∈ g.nodes → n.ciGreen = true) ∧
  -- (16) Per-node soundness: zero sorry and standard axioms only
  (∀ g n, verifyGraph g = true → n ∈ g.nodes → n.standardAxiomsOnly = true ∧ n.sorryCount = 0) ∧
  -- (17) Per-node soundness: positive lean4checker module replay
  (∀ g n, verifyGraph g = true → n ∈ g.nodes → 0 < n.lean4CheckerModules) ∧
  -- (18) Per-node soundness: locked-vs-live manuscript hash equality
  (∀ g n, verifyGraph g = true → n ∈ g.nodes → n.liveTexHash = n.lockedTexHash) ∧
  -- (19) Per-node soundness: positive matching Version and Concept DOIs
  (∀ g n, verifyGraph g = true → n ∈ g.nodes →
    (0 < n.repoConceptDoi ∧ n.repoConceptDoi = n.zenodoConceptDoi) ∧
    (0 < n.repoVersionDoi ∧ n.repoVersionDoi = n.zenodoVersionDoi)) ∧
  -- (20) Per-node soundness: positive Semantics Lock conjunct count
  (∀ g n, verifyGraph g = true → n ∈ g.nodes → 0 < n.semanticsConjuncts) ∧
  -- (21) Global uniqueness of Concept DOIs, Version DOIs, and Node IDs
  (∀ g, verifyGraph g = true →
    (g.nodes.map RepoNode.zenodoConceptDoi).Nodup ∧
    (g.nodes.map RepoNode.zenodoVersionDoi).Nodup ∧
    (g.nodes.map RepoNode.nodeId).Nodup) ∧
  -- (22) Referential integrity of all provenance edges
  (∀ g e, verifyGraph g = true → e ∈ g.edges →
    (∃ m ∈ g.nodes, m.nodeId = e.dst) ∧ (∃ n ∈ g.nodes, n.nodeId = e.src)) ∧
  -- (23) Strict continuation DAG ordering and absence of self-loops
  (∀ g e, verifyGraph g = true → e ∈ g.edges → e.kind = EdgeKind.continues →
    e.src ≠ e.dst ∧ e.dst < e.src) ∧
  -- (24) Compositional monotonicity (empty graph, drop edges, add node, add edge)
  ((∀ g n, verifyGraph g = true → verifyNode n = true →
      n.nodeId ∉ g.nodes.map RepoNode.nodeId →
      n.zenodoVersionDoi ∉ g.nodes.map RepoNode.zenodoVersionDoi →
      n.zenodoConceptDoi ∉ g.nodes.map RepoNode.zenodoConceptDoi →
      verifyGraph ⟨n :: g.nodes, g.edges⟩ = true) ∧
   (∀ g e, verifyGraph g = true → nodeExists g.nodes e.src = true →
      nodeExists g.nodes e.dst = true → edgeAcyclicOk e = true →
      verifyGraph ⟨g.nodes, e :: g.edges⟩ = true) ∧
   (∀ g, verifyGraph g = true → verifyGraph ⟨g.nodes, []⟩ = true) ∧
   verifyGraph ⟨[], []⟩ = true) ∧
  -- (25) Absence of 2-cycles among continues edges
  (∀ g e₁ e₂, verifyGraph g = true → e₁ ∈ g.edges → e₂ ∈ g.edges →
    e₁.kind = EdgeKind.continues → e₂.kind = EdgeKind.continues →
    e₁.dst = e₂.src → e₂.dst = e₁.src → False) ∧
  -- (26) Edge-kind breakdown: 3 continues, 3 cites, 12 reusesProtocol
  (countEdgesOfKind programGraph11.edges EdgeKind.continues = 3 ∧
   countEdgesOfKind programGraph11.edges EdgeKind.cites = 3 ∧
   countEdgesOfKind programGraph11.edges EdgeKind.reusesProtocol = 12) ∧
  -- (27) Exact per-repository Table 1 rows (DOI, theorems, lean4checker, conjuncts, files)
  (programGraph11.nodes.map snapshotRow = programSnapshotRows)

theorem intended_correspondence : formal_claim ↔ paper_claim := by
  constructor
  · intro h
    rcases h with
      ⟨h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, h11,
       h12, h13, h14, h15, h16, h17, h18, h19, h20,
       h21, h22, h23, h24, h25, h26, h27⟩
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_,
            ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
    · exact ⟨h21.2.1, h21.2.2, h21.1⟩
    · exact ⟨h22.2.2.2, h22.2.2.1, h22.2.1, h22.1⟩
    · exact ⟨h23.2, h23.1⟩
    · intro n hn
      have hz := h24 n hn
      exact ⟨hz.2.2.2.2.2.2.2, hz.2.2.2.2.2.2.1, hz.2.2.2.2.2.1, hz.2.2.2.2.1,
             hz.2.2.2.1, hz.2.2.1, hz.2.1, hz.1⟩
    · exact ⟨⟨h20.1.2, h20.1.1⟩, ⟨h20.2.1.2, h20.2.1.1⟩,
             ⟨h20.2.2.1.2, h20.2.2.1.1⟩, ⟨h20.2.2.2.1.2, h20.2.2.2.1.1⟩,
             ⟨h20.2.2.2.2.1.2, h20.2.2.2.2.1.1⟩, ⟨h20.2.2.2.2.2.1.2, h20.2.2.2.2.2.1.1⟩,
             ⟨h20.2.2.2.2.2.2.1.2, h20.2.2.2.2.2.2.1.1⟩, ⟨h20.2.2.2.2.2.2.2.2, h20.2.2.2.2.2.2.2.1⟩⟩
    · intro g n hn hne; exact h12 g n hn (Ne.symm hne)
    · intro g n hn hne; exact h13 g n hn (Ne.symm hne)
    · exact h14
    · exact h15
    · intro g n hn hbad; exact h16 g n hn (Or.symm hbad)
    · exact h17
    · exact h18
    · refine ⟨?_, h19.1⟩
      intro g e he hd; exact h19.2 g e he (Or.symm hd)
    · exact h1
    · exact h2
    · intro g n hg hn; exact And.symm (h3 g n hg hn)
    · exact h4
    · intro g n hg hn; exact (h5 g n hg hn).symm
    · intro g n hg hn; exact And.symm (h6 g n hg hn)
    · exact h7
    · intro g hg
      have hu := h8 g hg
      exact ⟨hu.2.2, hu.2.1, hu.1⟩
    · intro g e hg he; exact And.symm (h9 g e hg he)
    · intro g e hg he hk; exact And.symm (h10 g e hg he hk)
    · exact ⟨h11.2.2.2, h11.2.2.1, h11.2.1, h11.1⟩
    · exact h25
    · exact h26
    · exact h27
  · intro p
    rcases p with
      ⟨p1, p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13,
       p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24,
       p25, p26, p27⟩
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_,
            ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
    · exact p14
    · exact p15
    · intro g n hg hn; exact And.symm (p16 g n hg hn)
    · exact p17
    · intro g n hg hn; exact (p18 g n hg hn).symm
    · intro g n hg hn; exact And.symm (p19 g n hg hn)
    · exact p20
    · intro g hg
      have hu := p21 g hg
      exact ⟨hu.2.2, hu.2.1, hu.1⟩
    · intro g e hg he; exact And.symm (p22 g e hg he)
    · intro g e hg he hk; exact And.symm (p23 g e hg he hk)
    · exact ⟨p24.2.2.2, p24.2.2.1, p24.2.1, p24.1⟩
    · intro g n hn hne; exact p6 g n hn (Ne.symm hne)
    · intro g n hn hne; exact p7 g n hn (Ne.symm hne)
    · exact p8
    · exact p9
    · intro g n hn hbad; exact p10 g n hn (Or.symm hbad)
    · exact p11
    · exact p12
    · refine ⟨p13.2, ?_⟩
      intro g e he hd; exact p13.1 g e he (Or.symm hd)
    · exact ⟨⟨p5.1.2, p5.1.1⟩, ⟨p5.2.1.2, p5.2.1.1⟩,
             ⟨p5.2.2.1.2, p5.2.2.1.1⟩, ⟨p5.2.2.2.1.2, p5.2.2.2.1.1⟩,
             ⟨p5.2.2.2.2.1.2, p5.2.2.2.2.1.1⟩, ⟨p5.2.2.2.2.2.1.2, p5.2.2.2.2.2.1.1⟩,
             ⟨p5.2.2.2.2.2.2.1.2, p5.2.2.2.2.2.2.1.1⟩, ⟨p5.2.2.2.2.2.2.2.2, p5.2.2.2.2.2.2.2.1⟩⟩
    · exact ⟨p1.2.2, p1.1, p1.2.1⟩
    · exact ⟨p2.2.2.2, p2.2.2.1, p2.2.1, p2.1⟩
    · exact ⟨p3.2, p3.1⟩
    · intro n hn
      have hz := p4 n hn
      exact ⟨hz.2.2.2.2.2.2.2, hz.2.2.2.2.2.2.1, hz.2.2.2.2.2.1, hz.2.2.2.2.1,
             hz.2.2.2.1, hz.2.2.1, hz.2.1, hz.1⟩
    · exact p25
    · exact p26
    · exact p27

theorem formal_claim_holds : formal_claim := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_,
          ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · exact fun _ _ hg hn => verifyGraph_sound_signed hg hn
  · exact fun _ _ hg hn => verifyGraph_sound_ci hg hn
  · exact fun _ _ hg hn => ⟨verifyGraph_sound_zero_sorry hg hn, verifyGraph_sound_std_axioms hg hn⟩
  · exact fun _ _ hg hn => verifyGraph_sound_lean4checker hg hn
  · exact fun _ _ hg hn => verifyGraph_sound_tex_lock hg hn
  · exact fun _ _ hg hn => ⟨verifyGraph_sound_version_doi hg hn, verifyGraph_sound_concept_doi hg hn⟩
  · exact fun _ _ hg hn => verifyGraph_sound_semantics_lock hg hn
  · exact fun _ hg => ⟨verifyGraph_unique_nodeIds hg, verifyGraph_unique_versionDois hg, verifyGraph_unique_conceptDois hg⟩
  · exact fun _ _ hg he => verifyGraph_edges_valid hg he
  · exact fun _ _ hg he hk => ⟨verifyGraph_continues_strict_order hg he hk, verifyGraph_no_continues_self_loop hg he hk⟩
  · exact ⟨verifyGraph_empty,
           fun _ hg => verifyGraph_drop_edges hg,
           fun _ _ hg hs hd ha => verifyGraph_add_edge hg hs hd ha,
           fun _ _ hg hn hi hv hc => verifyGraph_add_node hg hn hi hv hc⟩
  · exact fun _ _ hn hd => drift_D1_tex_hash_rejected hn hd
  · exact fun _ _ hn hd => drift_D2_version_doi_rejected hn hd
  · exact fun _ _ hn hu => drift_D3_unsigned_commit_rejected hn hu
  · exact fun _ _ hn hr => drift_D4_red_ci_rejected hn hr
  · exact fun _ _ hn hb => drift_D5_sorry_or_axiom_rejected hn hb
  · exact fun _ _ hn hz => drift_D6_missing_lean4checker_rejected hn hz
  · exact fun _ hd => drift_D7_duplicate_doi_rejected hd
  · exact ⟨fun _ _ he hk hc => drift_D8a_cyclic_continues_rejected he hk hc,
           fun _ _ he hd => drift_D8b_dangling_edge_rejected he hd⟩
  · exact all_eight_gates_strictly_necessary
  · exact ⟨programGraph11_verified, programGraph11_node_count, programGraph11_edge_count⟩
  · exact ⟨programGraph11_total_theorems, programGraph11_total_lean4checker,
           programGraph11_total_semantics_conjuncts, programGraph11_total_zenodo_files⟩
  · exact ⟨programGraph11_all_continues_acyclic, programGraph11_bsd_continuation_present⟩
  · exact programGraph11_zero_drift_all_nodes
  · exact fun _ _ _ hg h1 h2 hk1 hk2 h12 h21 =>
      verifyGraph_no_continues_2cycle hg h1 h2 hk1 hk2 h12 h21
  · exact ⟨by decide, by decide, by decide⟩
  · rfl

theorem paper_claim_holds : paper_claim :=
  intended_correspondence.mp formal_claim_holds

end TruthGraph
