/-
  TruthGraph/VerifyAxioms.lean
  Axiom audit printing #print axioms for all 64 public theorems across
  Model, Invariants, DriftDetection, ProgramSnapshot, and Semantics.
-/
import TruthGraph.Semantics

-- TruthGraph.Model (12 theorems)
#print axioms TruthGraph.allDistinct_nil
#print axioms TruthGraph.allDistinct_cons
#print axioms TruthGraph.allDistinct_head_not_mem
#print axioms TruthGraph.allDistinct_tail
#print axioms TruthGraph.allDistinct_cons_of_not_mem
#print axioms TruthGraph.allDistinct_nodup
#print axioms TruthGraph.nodup_allDistinct
#print axioms TruthGraph.allDistinct_iff_nodup
#print axioms TruthGraph.nodeExists_iff
#print axioms TruthGraph.nodeExists_cons_of_exists
#print axioms TruthGraph.verifyNode_iff
#print axioms TruthGraph.verifyGraph_iff

-- TruthGraph.Invariants (20 theorems)
#print axioms TruthGraph.verifyGraph_node_valid
#print axioms TruthGraph.verifyGraph_sound_signed
#print axioms TruthGraph.verifyGraph_sound_ci
#print axioms TruthGraph.verifyGraph_sound_zero_sorry
#print axioms TruthGraph.verifyGraph_sound_std_axioms
#print axioms TruthGraph.verifyGraph_sound_lean4checker
#print axioms TruthGraph.verifyGraph_sound_tex_lock
#print axioms TruthGraph.verifyGraph_sound_version_doi
#print axioms TruthGraph.verifyGraph_sound_concept_doi
#print axioms TruthGraph.verifyGraph_sound_semantics_lock
#print axioms TruthGraph.verifyGraph_unique_nodeIds
#print axioms TruthGraph.verifyGraph_unique_versionDois
#print axioms TruthGraph.verifyGraph_unique_conceptDois
#print axioms TruthGraph.verifyGraph_edges_valid
#print axioms TruthGraph.verifyGraph_continues_strict_order
#print axioms TruthGraph.verifyGraph_no_continues_self_loop
#print axioms TruthGraph.verifyGraph_no_continues_2cycle
#print axioms TruthGraph.verifyGraph_empty
#print axioms TruthGraph.verifyGraph_drop_edges
#print axioms TruthGraph.verifyGraph_add_edge
#print axioms TruthGraph.verifyGraph_add_node

-- TruthGraph.DriftDetection (19 theorems)
#print axioms TruthGraph.verifyGraph_false_of_bad_node
#print axioms TruthGraph.drift_D1_tex_hash_rejected
#print axioms TruthGraph.drift_D2_version_doi_rejected
#print axioms TruthGraph.drift_D3_unsigned_commit_rejected
#print axioms TruthGraph.drift_D4_red_ci_rejected
#print axioms TruthGraph.drift_D5_sorry_or_axiom_rejected
#print axioms TruthGraph.drift_D6_missing_lean4checker_rejected
#print axioms TruthGraph.drift_D7_duplicate_doi_rejected
#print axioms TruthGraph.drift_D8a_cyclic_continues_rejected
#print axioms TruthGraph.drift_D8b_dangling_edge_rejected
#print axioms TruthGraph.gate_A1_tex_lock_necessary
#print axioms TruthGraph.gate_A2_version_doi_necessary
#print axioms TruthGraph.gate_A3_signed_necessary
#print axioms TruthGraph.gate_A4_ci_necessary
#print axioms TruthGraph.gate_A5_axiom_hygiene_necessary
#print axioms TruthGraph.gate_A6_lean4checker_necessary
#print axioms TruthGraph.gate_A7_unique_doi_necessary
#print axioms TruthGraph.gate_A8_edge_acyclicity_necessary
#print axioms TruthGraph.all_eight_gates_strictly_necessary

-- TruthGraph.ProgramSnapshot (10 theorems)
#print axioms TruthGraph.programGraph11_node_count
#print axioms TruthGraph.programGraph11_edge_count
#print axioms TruthGraph.programGraph11_verified
#print axioms TruthGraph.programGraph11_total_theorems
#print axioms TruthGraph.programGraph11_total_lean4checker
#print axioms TruthGraph.programGraph11_total_semantics_conjuncts
#print axioms TruthGraph.programGraph11_total_zenodo_files
#print axioms TruthGraph.programGraph11_all_continues_acyclic
#print axioms TruthGraph.programGraph11_bsd_continuation_present
#print axioms TruthGraph.programGraph11_zero_drift_all_nodes

-- TruthGraph.Semantics (3 theorems)
#print axioms TruthGraph.intended_correspondence
#print axioms TruthGraph.formal_claim_holds
#print axioms TruthGraph.paper_claim_holds
