-- Independent kernel (lean4lean) stage: imports the library root and the axiom audit so one
-- --fresh replay covers every project module, including the root module TruthGraph, whose name
-- is a prefix of its submodules and which no other module imports.
import TruthGraph
import TruthGraph.VerifyAxioms
