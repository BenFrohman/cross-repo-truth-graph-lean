# Security Policy

## Scope

This repository provides a pure Lean 4 (`v4.26.0`) formal verification core and an automated Python CI verifier for cross-repository provenance integrity across GitHub commits, LaTeX manuscripts, Lean 4 axiom certificates, and Zenodo archival records.

## Reporting a Vulnerability or Integrity Discrepancy

If you discover a soundness bug, a drift-detection bypass, a hash mismatch, or a security issue in the verifier or Lean 4 formalization:

1. Open a private security advisory on GitHub at [BenFrohman/cross-repo-truth-graph-lean/security/advisories](https://github.com/BenFrohman/cross-repo-truth-graph-lean/security/advisories).
2. Include the affected module or script, exact commit SHA, reproduction steps, and observed vs. expected output.

## Verification Standards

- All commits on `main` are GPG-signed by Benjamin Stanley Frohman.
- All Lean 4 proofs compile with zero `sorry`, zero `admit`, zero `native_decide`, and only the three standard axioms (`propext`, `Classical.choice`, `Quot.sound`).
- Every built module is independently replayed by `lean4checker`.
- No secrets, tokens, or credentials are stored in this repository; live verification uses only public read-only GitHub and Zenodo endpoints.
