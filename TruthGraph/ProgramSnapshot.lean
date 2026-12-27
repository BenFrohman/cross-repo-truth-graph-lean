/-
  TruthGraph/ProgramSnapshot.lean
  Machine-checked snapshot of Benjamin Stanley Frohman's 11 published Lean 4
  and Zenodo repositories (Target 0 + Challenges #1-#9, verified 2026-12-27).
-/
import TruthGraph.DriftDetection

namespace TruthGraph

def programNodes11 : List RepoNode := [
  -- Node 1: BenFrohman/p2q-regime2 v1.6.4 (Zenodo 25687071)
  { nodeId              := 1
  , commitSigned        := true
  , ciGreen             := true
  , sorryCount          := 0
  , standardAxiomsOnly  := true
  , lean4CheckerModules := 103
  , auditedTheorems     := 178
  , semanticsConjuncts  := 3
  , zenodoFileCount     := 31
  , lockedTexHash       := 0xf0f344edb27d4d0d
  , liveTexHash         := 0xf0f344edb27d4d0d
  , repoVersionDoi      := 25687071
  , zenodoVersionDoi    := 25687071
  , repoConceptDoi      := 22713135
  , zenodoConceptDoi    := 22713135 },
  -- Node 2: BenFrohman/openai-bsd-adversarial-audit v1.0.0 (Zenodo 25686806)
  { nodeId              := 2
  , commitSigned        := true
  , ciGreen             := true
  , sorryCount          := 0
  , standardAxiomsOnly  := true
  , lean4CheckerModules := 6
  , auditedTheorems     := 13
  , semanticsConjuncts  := 6
  , zenodoFileCount     := 18
  , lockedTexHash       := 0x19d61e578441dc29
  , liveTexHash         := 0x19d61e578441dc29
  , repoVersionDoi      := 25686806
  , zenodoVersionDoi    := 25686806
  , repoConceptDoi      := 25686805
  , zenodoConceptDoi    := 25686805 },
  -- Node 3: BenFrohman/bsd-hardened-formalization v1.0.0 (Zenodo 25687146)
  { nodeId              := 3
  , commitSigned        := true
  , ciGreen             := true
  , sorryCount          := 0
  , standardAxiomsOnly  := true
  , lean4CheckerModules := 7
  , auditedTheorems     := 21
  , semanticsConjuncts  := 8
  , zenodoFileCount     := 18
  , lockedTexHash       := 0x214e8a6eb63dd968
  , liveTexHash         := 0x214e8a6eb63dd968
  , repoVersionDoi      := 25687146
  , zenodoVersionDoi    := 25687146
  , repoConceptDoi      := 25687145
  , zenodoConceptDoi    := 25687145 },
  -- Node 4: BenFrohman/verified-softmax-kernel-lean v1.0.0 (Zenodo 25689151)
  { nodeId              := 4
  , commitSigned        := true
  , ciGreen             := true
  , sorryCount          := 0
  , standardAxiomsOnly  := true
  , lean4CheckerModules := 5
  , auditedTheorems     := 31
  , semanticsConjuncts  := 5
  , zenodoFileCount     := 22
  , lockedTexHash       := 0xdc4e98a6887bdb35
  , liveTexHash         := 0xdc4e98a6887bdb35
  , repoVersionDoi      := 25689151
  , zenodoVersionDoi    := 25689151
  , repoConceptDoi      := 25689150
  , zenodoConceptDoi    := 25689150 },
  -- Node 5: BenFrohman/cleanroom-ioannidis-ppv-audit v1.0.0 (Zenodo 25689909)
  { nodeId              := 5
  , commitSigned        := true
  , ciGreen             := true
  , sorryCount          := 0
  , standardAxiomsOnly  := true
  , lean4CheckerModules := 6
  , auditedTheorems     := 45
  , semanticsConjuncts  := 9
  , zenodoFileCount     := 34
  , lockedTexHash       := 0xa1521dfc8376a1dc
  , liveTexHash         := 0xa1521dfc8376a1dc
  , repoVersionDoi      := 25689909
  , zenodoVersionDoi    := 25689909
  , repoConceptDoi      := 25689908
  , zenodoConceptDoi    := 25689908 },
  -- Node 6: BenFrohman/verified-wasm-packet-filter-lean v1.0.0 (Zenodo 25690887)
  { nodeId              := 6
  , commitSigned        := true
  , ciGreen             := true
  , sorryCount          := 0
  , standardAxiomsOnly  := true
  , lean4CheckerModules := 8
  , auditedTheorems     := 48
  , semanticsConjuncts  := 14
  , zenodoFileCount     := 39
  , lockedTexHash       := 0x85346cff3b52aaea
  , liveTexHash         := 0x85346cff3b52aaea
  , repoVersionDoi      := 25690887
  , zenodoVersionDoi    := 25690887
  , repoConceptDoi      := 25690886
  , zenodoConceptDoi    := 25690886 },
  -- Node 7: BenFrohman/certified-pde-optimal-control-twin v1.0.0 (Zenodo 25691968)
  { nodeId              := 7
  , commitSigned        := true
  , ciGreen             := true
  , sorryCount          := 0
  , standardAxiomsOnly  := true
  , lean4CheckerModules := 6
  , auditedTheorems     := 48
  , semanticsConjuncts  := 15
  , zenodoFileCount     := 37
  , lockedTexHash       := 0xe10005f3da3effe8
  , liveTexHash         := 0xe10005f3da3effe8
  , repoVersionDoi      := 25691968
  , zenodoVersionDoi    := 25691968
  , repoConceptDoi      := 25691967
  , zenodoConceptDoi    := 25691967 },
  -- Node 8: BenFrohman/verified-ml-dsa-pq-audit-lean v1.0.0 (Zenodo 25693126)
  { nodeId              := 8
  , commitSigned        := true
  , ciGreen             := true
  , sorryCount          := 0
  , standardAxiomsOnly  := true
  , lean4CheckerModules := 7
  , auditedTheorems     := 60
  , semanticsConjuncts  := 20
  , zenodoFileCount     := 43
  , lockedTexHash       := 0x54d619931491b9d7
  , liveTexHash         := 0x54d619931491b9d7
  , repoVersionDoi      := 25693126
  , zenodoVersionDoi    := 25693126
  , repoConceptDoi      := 25693125
  , zenodoConceptDoi    := 25693125 },
  -- Node 9: BenFrohman/mathlib-spectral-localization-lean v1.0.0 (Zenodo 25694035)
  { nodeId              := 9
  , commitSigned        := true
  , ciGreen             := true
  , sorryCount          := 0
  , standardAxiomsOnly  := true
  , lean4CheckerModules := 8
  , auditedTheorems     := 46
  , semanticsConjuncts  := 27
  , zenodoFileCount     := 42
  , lockedTexHash       := 0x36f7821c0b1e1a15
  , liveTexHash         := 0x36f7821c0b1e1a15
  , repoVersionDoi      := 25694035
  , zenodoVersionDoi    := 25694035
  , repoConceptDoi      := 25694034
  , zenodoConceptDoi    := 25694034 },
  -- Node 10: BenFrohman/anti-reward-hacking-gauntlet-lean v1.0.0 (Zenodo 25694872)
  { nodeId              := 10
  , commitSigned        := true
  , ciGreen             := true
  , sorryCount          := 0
  , standardAxiomsOnly  := true
  , lean4CheckerModules := 6
  , auditedTheorems     := 54
  , semanticsConjuncts  := 25
  , zenodoFileCount     := 40
  , lockedTexHash       := 0x9f64df29911c1267
  , liveTexHash         := 0x9f64df29911c1267
  , repoVersionDoi      := 25694872
  , zenodoVersionDoi    := 25694872
  , repoConceptDoi      := 25694871
  , zenodoConceptDoi    := 25694871 },
  -- Node 11: BenFrohman/spec-to-ci-hardware-lean v1.0.0 (Zenodo 25696094)
  { nodeId              := 11
  , commitSigned        := true
  , ciGreen             := true
  , sorryCount          := 0
  , standardAxiomsOnly  := true
  , lean4CheckerModules := 8
  , auditedTheorems     := 53
  , semanticsConjuncts  := 23
  , zenodoFileCount     := 52
  , lockedTexHash       := 0x41f56dfc7f22b908
  , liveTexHash         := 0x41f56dfc7f22b908
  , repoVersionDoi      := 25696094
  , zenodoVersionDoi    := 25696094
  , repoConceptDoi      := 25696093
  , zenodoConceptDoi    := 25696093 }
]

def programEdges18 : List ProvenanceEdge := [
  ⟨3, 2, EdgeKind.continues⟩,
  ⟨10, 2, EdgeKind.continues⟩,
  ⟨11, 7, EdgeKind.continues⟩,
  ⟨3, 2, EdgeKind.cites⟩,
  ⟨10, 5, EdgeKind.cites⟩,
  ⟨11, 6, EdgeKind.cites⟩,
  ⟨2, 1, EdgeKind.reusesProtocol⟩,
  ⟨3, 1, EdgeKind.reusesProtocol⟩,
  ⟨4, 1, EdgeKind.reusesProtocol⟩,
  ⟨5, 1, EdgeKind.reusesProtocol⟩,
  ⟨6, 1, EdgeKind.reusesProtocol⟩,
  ⟨7, 1, EdgeKind.reusesProtocol⟩,
  ⟨8, 1, EdgeKind.reusesProtocol⟩,
  ⟨9, 1, EdgeKind.reusesProtocol⟩,
  ⟨10, 1, EdgeKind.reusesProtocol⟩,
  ⟨11, 1, EdgeKind.reusesProtocol⟩,
  ⟨8, 6, EdgeKind.reusesProtocol⟩,
  ⟨9, 4, EdgeKind.reusesProtocol⟩
]

def programGraph11 : TruthGraph :=
  ⟨programNodes11, programEdges18⟩

theorem programGraph11_node_count : programGraph11.nodes.length = 11 := rfl

theorem programGraph11_edge_count : programGraph11.edges.length = 18 := rfl

theorem programGraph11_verified : verifyGraph programGraph11 = true := by
  decide

theorem programGraph11_total_theorems : totalTheorems programGraph11 = 597 := rfl

theorem programGraph11_total_lean4checker : totalLean4CheckerModules programGraph11 = 170 := rfl

theorem programGraph11_total_semantics_conjuncts : totalSemanticsConjuncts programGraph11 = 155 := rfl

theorem programGraph11_total_zenodo_files : totalZenodoFiles programGraph11 = 376 := rfl

theorem programGraph11_all_continues_acyclic : continuesAcyclic programGraph11.edges = true := by
  decide

theorem programGraph11_bsd_continuation_present :
    ⟨3, 2, EdgeKind.continues⟩ ∈ programGraph11.edges := by
  decide

theorem programGraph11_zero_drift_all_nodes :
    ∀ n ∈ programGraph11.nodes,
      n.lockedTexHash = n.liveTexHash ∧
      n.repoVersionDoi = n.zenodoVersionDoi ∧
      n.commitSigned = true ∧
      n.ciGreen = true ∧
      n.sorryCount = 0 ∧
      n.standardAxiomsOnly = true ∧
      0 < n.lean4CheckerModules ∧
      0 < n.semanticsConjuncts := by
  intro n hn
  have hv := verifyGraph_node_valid programGraph11_verified hn
  have h := (verifyNode_iff n).mp hv
  exact ⟨h.2.2.2.2.2.1, h.2.2.2.2.2.2.2.1, h.1, h.2.1, h.2.2.1, h.2.2.2.1,
         h.2.2.2.2.1, h.2.2.2.2.2.2.2.2.2.2⟩

end TruthGraph
