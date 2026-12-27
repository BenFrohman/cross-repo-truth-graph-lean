# Truth Gate (Semantics Lock)

This repository enforces a strict **Semantics Lock** (`TruthGraph/Semantics.lean`) verified in continuous integration by `scripts/verify-lock.sh` and `.github/workflows/truth-gate.yml`.

## Locked Claim Binding

- **Formal side:** `TruthGraph.formal_claim : Prop` in `TruthGraph/Semantics.lean`
- **Paper side:** `TruthGraph.paper_claim : Prop` in `TruthGraph/Semantics.lean` (27 independent top-level conjuncts transcribing every formal claim in `paper/main.tex`, with zero reference to `formal_claim`)
- **Equivalence:** `TruthGraph.intended_correspondence : formal_claim ↔ paper_claim` (proved constructively without `Iff.rfl` or `rfl`)
- **Locked manuscript:** `paper/main.tex` (SHA-256 `00580ab49a3b6f6628e016b6281b70706c50df1c1c173667221e5776edccf878`)
- **Toolchain:** `leanprover/lean4:v4.26.0`
- **Axiom policy:** All 65 audited public theorems depend strictly on standard Lean 4 axioms (`propext`, `Classical.choice`, `Quot.sound`), with zero `sorry`, zero `admit`, and zero `native_decide`. Every module (7/7) is independently replayed by `lean4checker`.

## Verification Command

```bash
bash scripts/verify-lock.sh
```
