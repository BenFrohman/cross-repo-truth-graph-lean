# Truth Gate (Semantics Lock)

This repository enforces a strict **Semantics Lock** (`TruthGraph/Semantics.lean`) verified in continuous integration by `scripts/verify-lock.sh` and `.github/workflows/truth-gate.yml`.

## Locked Claim Binding

- **Formal side:** `TruthGraph.formal_claim : Prop` in `TruthGraph/Semantics.lean`
- **Paper side:** `TruthGraph.paper_claim : Prop` in `TruthGraph/Semantics.lean` (24 independent top-level conjuncts transcribing every formal claim in `paper/main.tex`, with zero reference to `formal_claim`)
- **Equivalence:** `TruthGraph.intended_correspondence : formal_claim ↔ paper_claim` (proved constructively without `Iff.rfl` or `rfl`)
- **Locked manuscript:** `paper/main.tex` (SHA-256 `02eaf43045123e715c6350ec1dc294fb6b0dc8a4bd6e1857902977f1e7d64980`)
- **Toolchain:** `leanprover/lean4:v4.26.0`
- **Axiom policy:** All 65 audited public theorems depend strictly on standard Lean 4 axioms (`propext`, `Classical.choice`, `Quot.sound`), with zero `sorry`, zero `admit`, and zero `native_decide`. Every module (7/7) is independently replayed by `lean4checker`.

## Verification Command

```bash
bash scripts/verify-lock.sh
```
