/-
  TruthGraph/Model.lean
  Core data structures and executable verification predicates for the
  Cross-Repo Truth Graph formalization (pure Lean 4 v4.26.0).
-/

namespace TruthGraph

/-- Provenance edge classification across repositories. -/
inductive EdgeKind where
  | continues
  | cites
  | reusesProtocol
  deriving DecidableEq, Repr, BEq

/-- Formal verification metadata for a single repository node. -/
structure RepoNode where
  nodeId               : Nat
  commitSigned         : Bool
  ciGreen              : Bool
  sorryCount           : Nat
  standardAxiomsOnly   : Bool
  lean4CheckerModules  : Nat
  auditedTheorems      : Nat
  semanticsConjuncts   : Nat
  zenodoFileCount      : Nat
  lockedTexHash        : Nat
  liveTexHash          : Nat
  repoVersionDoi       : Nat
  zenodoVersionDoi     : Nat
  repoConceptDoi       : Nat
  zenodoConceptDoi     : Nat
  deriving DecidableEq, Repr

/-- Directed provenance edge between two repository nodes. -/
structure ProvenanceEdge where
  src  : Nat
  dst  : Nat
  kind : EdgeKind
  deriving DecidableEq, Repr

/-- Cross-repository truth graph. -/
structure TruthGraph where
  nodes : List RepoNode
  edges : List ProvenanceEdge
  deriving DecidableEq, Repr

-- ============================================================================
-- Per-node verification gates
-- ============================================================================

def checkSigned (n : RepoNode) : Bool :=
  n.commitSigned

def checkCi (n : RepoNode) : Bool :=
  n.ciGreen

def checkZeroSorry (n : RepoNode) : Bool :=
  n.sorryCount == 0

def checkStdAxioms (n : RepoNode) : Bool :=
  n.standardAxiomsOnly

def checkAxiomHygiene (n : RepoNode) : Bool :=
  checkZeroSorry n && checkStdAxioms n

def checkLean4Checker (n : RepoNode) : Bool :=
  0 < n.lean4CheckerModules

def checkTexLock (n : RepoNode) : Bool :=
  n.lockedTexHash == n.liveTexHash

def checkVersionDoi (n : RepoNode) : Bool :=
  0 < n.repoVersionDoi && n.repoVersionDoi == n.zenodoVersionDoi

def checkConceptDoi (n : RepoNode) : Bool :=
  0 < n.repoConceptDoi && n.repoConceptDoi == n.zenodoConceptDoi

def checkSemanticsLock (n : RepoNode) : Bool :=
  0 < n.semanticsConjuncts

def verifyNode (n : RepoNode) : Bool :=
  checkSigned n &&
  checkCi n &&
  checkAxiomHygiene n &&
  checkLean4Checker n &&
  checkTexLock n &&
  checkVersionDoi n &&
  checkConceptDoi n &&
  checkSemanticsLock n

-- ============================================================================
-- Global graph verification gates
-- ============================================================================

/-- Decidable pairwise distinctness of a list of natural numbers. -/
def allDistinct : List Nat → Bool
  | []      => true
  | x :: xs => !(xs.contains x) && allDistinct xs

def nodeExists (nodes : List RepoNode) (id : Nat) : Bool :=
  nodes.any (fun n => n.nodeId == id)

def allNodesValid (nodes : List RepoNode) : Bool :=
  nodes.all verifyNode

def uniqueNodeIds (nodes : List RepoNode) : Bool :=
  allDistinct (nodes.map RepoNode.nodeId)

def uniqueVersionDois (nodes : List RepoNode) : Bool :=
  allDistinct (nodes.map RepoNode.zenodoVersionDoi)

def uniqueConceptDois (nodes : List RepoNode) : Bool :=
  allDistinct (nodes.map RepoNode.zenodoConceptDoi)

def edgeEndpointsValid (nodes : List RepoNode) (e : ProvenanceEdge) : Bool :=
  nodeExists nodes e.src && nodeExists nodes e.dst

def edgesReferentiallyValid (nodes : List RepoNode) (edges : List ProvenanceEdge) : Bool :=
  edges.all (edgeEndpointsValid nodes)

/-- Strict topological rank order on continuation edges (dst < src), certifying DAG acyclicity. -/
def edgeAcyclicOk (e : ProvenanceEdge) : Bool :=
  match e.kind with
  | EdgeKind.continues => e.dst < e.src
  | _                  => true

def continuesAcyclic (edges : List ProvenanceEdge) : Bool :=
  edges.all edgeAcyclicOk

def verifyGraph (g : TruthGraph) : Bool :=
  allNodesValid g.nodes &&
  uniqueNodeIds g.nodes &&
  uniqueVersionDois g.nodes &&
  uniqueConceptDois g.nodes &&
  edgesReferentiallyValid g.nodes g.edges &&
  continuesAcyclic g.edges

-- ============================================================================
-- Program-wide aggregate metrics
-- ============================================================================

def totalTheorems (g : TruthGraph) : Nat :=
  g.nodes.foldl (fun acc n => acc + n.auditedTheorems) 0

def totalLean4CheckerModules (g : TruthGraph) : Nat :=
  g.nodes.foldl (fun acc n => acc + n.lean4CheckerModules) 0

def totalSemanticsConjuncts (g : TruthGraph) : Nat :=
  g.nodes.foldl (fun acc n => acc + n.semanticsConjuncts) 0

def totalZenodoFiles (g : TruthGraph) : Nat :=
  g.nodes.foldl (fun acc n => acc + n.zenodoFileCount) 0

-- ============================================================================
-- Foundational lemmas on helper predicates
-- ============================================================================

theorem allDistinct_nil : allDistinct [] = true := rfl

theorem allDistinct_cons {x : Nat} {xs : List Nat} :
    allDistinct (x :: xs) = (!(xs.contains x) && allDistinct xs) := rfl

theorem allDistinct_head_not_mem {x : Nat} {xs : List Nat}
    (h : allDistinct (x :: xs) = true) : x ∉ xs := by
  simp only [allDistinct, Bool.and_eq_true, Bool.not_eq_true'] at h
  intro hmem
  have hc : xs.contains x = true := List.contains_iff_mem.mpr hmem
  rw [hc] at h
  exact Bool.false_ne_true h.1.symm

theorem allDistinct_tail {x : Nat} {xs : List Nat}
    (h : allDistinct (x :: xs) = true) : allDistinct xs = true := by
  simp only [allDistinct, Bool.and_eq_true] at h
  exact h.2

theorem allDistinct_cons_of_not_mem {x : Nat} {xs : List Nat}
    (hnot : x ∉ xs) (hxs : allDistinct xs = true) : allDistinct (x :: xs) = true := by
  simp only [allDistinct, Bool.and_eq_true, Bool.not_eq_true']
  refine ⟨?_, hxs⟩
  cases hc : xs.contains x with
  | false => rfl
  | true  => exact absurd (List.contains_iff_mem.mp hc) hnot

theorem allDistinct_nodup {xs : List Nat} (h : allDistinct xs = true) : xs.Nodup := by
  induction xs with
  | nil => exact List.nodup_nil
  | cons x tl ih =>
    exact List.nodup_cons.mpr ⟨allDistinct_head_not_mem h, ih (allDistinct_tail h)⟩

theorem nodup_allDistinct {xs : List Nat} (h : xs.Nodup) : allDistinct xs = true := by
  induction xs with
  | nil => rfl
  | cons x tl ih =>
    have ⟨hnot, htl⟩ := List.nodup_cons.mp h
    exact allDistinct_cons_of_not_mem hnot (ih htl)

theorem allDistinct_iff_nodup (xs : List Nat) : allDistinct xs = true ↔ xs.Nodup :=
  ⟨allDistinct_nodup, nodup_allDistinct⟩

theorem nodeExists_iff {nodes : List RepoNode} {id : Nat} :
    nodeExists nodes id = true ↔ ∃ n ∈ nodes, n.nodeId = id := by
  simp [nodeExists, List.any_eq_true]

theorem nodeExists_cons_of_exists {n : RepoNode} {nodes : List RepoNode} {id : Nat}
    (h : nodeExists nodes id = true) : nodeExists (n :: nodes) id = true := by
  rw [nodeExists_iff] at h ⊢
  rcases h with ⟨m, hm, hid⟩
  exact ⟨m, List.mem_cons_of_mem n hm, hid⟩

theorem verifyNode_iff (n : RepoNode) :
    verifyNode n = true ↔
      n.commitSigned = true ∧
      n.ciGreen = true ∧
      n.sorryCount = 0 ∧
      n.standardAxiomsOnly = true ∧
      0 < n.lean4CheckerModules ∧
      n.lockedTexHash = n.liveTexHash ∧
      0 < n.repoVersionDoi ∧
      n.repoVersionDoi = n.zenodoVersionDoi ∧
      0 < n.repoConceptDoi ∧
      n.repoConceptDoi = n.zenodoConceptDoi ∧
      0 < n.semanticsConjuncts := by
  simp [verifyNode, checkSigned, checkCi, checkAxiomHygiene, checkZeroSorry,
        checkStdAxioms, checkLean4Checker, checkTexLock, checkVersionDoi,
        checkConceptDoi, checkSemanticsLock, Bool.and_eq_true, beq_iff_eq,
        decide_eq_true_eq, and_assoc]

theorem verifyGraph_iff (g : TruthGraph) :
    verifyGraph g = true ↔
      allNodesValid g.nodes = true ∧
      uniqueNodeIds g.nodes = true ∧
      uniqueVersionDois g.nodes = true ∧
      uniqueConceptDois g.nodes = true ∧
      edgesReferentiallyValid g.nodes g.edges = true ∧
      continuesAcyclic g.edges = true := by
  simp [verifyGraph, Bool.and_eq_true, and_assoc]

end TruthGraph
