# Cross-Repo Truth Graph (`cross-repo-truth-graph-lean`)

[![Lean 4 CI](https://github.com/BenFrohman/cross-repo-truth-graph-lean/actions/workflows/lean-ci.yml/badge.svg)](https://github.com/BenFrohman/cross-repo-truth-graph-lean/actions/workflows/lean-ci.yml)
[![Truth Gate](https://github.com/BenFrohman/cross-repo-truth-graph-lean/actions/workflows/truth-gate.yml/badge.svg)](https://github.com/BenFrohman/cross-repo-truth-graph-lean/actions/workflows/truth-gate.yml)
[![Truth Graph CI](https://github.com/BenFrohman/cross-repo-truth-graph-lean/actions/workflows/python-ci.yml/badge.svg)](https://github.com/BenFrohman/cross-repo-truth-graph-lean/actions/workflows/python-ci.yml)
[![Citation check](https://github.com/BenFrohman/cross-repo-truth-graph-lean/actions/workflows/citation-check.yml/badge.svg)](https://github.com/BenFrohman/cross-repo-truth-graph-lean/actions/workflows/citation-check.yml)
[![License: Apache-2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](LICENSE)
[![ORCID](https://img.shields.io/badge/ORCID-0009--0006--7068--3718-A6CE39.svg)](https://orcid.org/0009-0006-7068-3718)
[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25696981.svg)](https://doi.org/10.5281/zenodo.25696981)

**Machine-checked zero-drift verification across a multi-repository Lean 4 and Zenodo research program.**

Author: **Benjamin Stanley Frohman** ([ORCID 0009-0006-7068-3718](https://orcid.org/0009-0006-7068-3718))
**Zenodo Archive:** [10.5281/zenodo.25696981](https://doi.org/10.5281/zenodo.25696981) (Version 1.0.0) · Concept DOI: [10.5281/zenodo.25696980](https://doi.org/10.5281/zenodo.25696980) · Record: [https://zenodo.org/records/25696981](https://zenodo.org/records/25696981)
Toolchain: `leanprover/lean4:v4.26.0` (pure Lean 4, zero Mathlib dependency)
Locked Paper: `paper/main.tex` (SHA-256 `00580ab49a3b6f6628e016b6281b70706c50df1c1c173667221e5776edccf878`)

---

## Overview

`cross-repo-truth-graph-lean` pairs a **pure Lean 4 formal verification core** (`TruthGraph/`) with an **automated Python CI verifier** (`src/truth_graph_verifier.py`) that cross-checks theorems, GPG-signed GitHub commit SHAs, external `lean4checker` kernel replays, locked `main.tex` SHA-256 digests, and live Zenodo Version/Concept DOIs across all 11 published repositories in Benjamin Stanley Frohman's 2026 Lean 4 research program.

| Component | Artifact | Verification Scope |
| :--- | :--- | :--- |
| **Pure Lean 4 Core** | `TruthGraph/` (7 modules) | **65 audited theorems**, zero `sorry`/`admit`/`native_decide`, standard axioms only, **7/7 `lean4checker`** replay |
| **Semantics Lock** | `TruthGraph/Semantics.lean` | **27-conjunct** independent `paper_claim` bound to `formal_claim` via non-trivial `intended_correspondence` |
| **Drift Taxonomy** | `TruthGraph/DriftDetection.lean` | Completeness across **8 drift classes (D1–D8)** and strict gate necessity via **8 single-gate ablations (A1–A8)** |
| **Live Program Graph** | `graph/program_truth_graph.json` | **11 repositories**, **18 edges**, **597 theorems**, **170 `lean4checker` modules**, **155 conjuncts**, **376 Zenodo files** |
| **Automated Verifier** | `src/truth_graph_verifier.py` | Offline snapshot check, Mermaid DAG export, and **11/11 live GitHub + Zenodo API audit** (`graph/live_audit_receipt.json`) |
| **Test & Fuzz Suite** | `tests/test_truth_graph.py` | **15/15 `pytest`** checks including D1–D8 mutations, A1–A8 ablations, and **500/500 randomized multi-drift fuzz cases** |

---

## Verified 11-Repository Program Snapshot (`programGraph11`)

| # | Repository | Version | Zenodo Record | Signed SHA | Thms | L4C | Conj | Files |
| ---: | :--- | :---: | :---: | :---: | ---: | ---: | ---: | ---: |
| 1 | [`BenFrohman/p2q-regime2`](https://github.com/BenFrohman/p2q-regime2) | v1.6.4 | [`25687071`](https://zenodo.org/records/25687071) | `2efaae9c` | 178 | 103 | 3 | 31 |
| 2 | [`BenFrohman/openai-bsd-adversarial-audit`](https://github.com/BenFrohman/openai-bsd-adversarial-audit) | v1.0.0 | [`25686806`](https://zenodo.org/records/25686806) | `8b874063` | 13 | 6 | 6 | 18 |
| 3 | [`BenFrohman/bsd-hardened-formalization`](https://github.com/BenFrohman/bsd-hardened-formalization) | v1.0.0 | [`25687146`](https://zenodo.org/records/25687146) | `e98f7f73` | 21 | 7 | 8 | 18 |
| 4 | [`BenFrohman/verified-softmax-kernel-lean`](https://github.com/BenFrohman/verified-softmax-kernel-lean) | v1.0.0 | [`25689151`](https://zenodo.org/records/25689151) | `c73ae00e` | 31 | 5 | 5 | 22 |
| 5 | [`BenFrohman/cleanroom-ioannidis-ppv-audit`](https://github.com/BenFrohman/cleanroom-ioannidis-ppv-audit) | v1.0.0 | [`25689909`](https://zenodo.org/records/25689909) | `a7edce46` | 45 | 6 | 9 | 34 |
| 6 | [`BenFrohman/verified-wasm-packet-filter-lean`](https://github.com/BenFrohman/verified-wasm-packet-filter-lean) | v1.0.0 | [`25690887`](https://zenodo.org/records/25690887) | `7bdf1d5f` | 48 | 8 | 14 | 39 |
| 7 | [`BenFrohman/certified-pde-optimal-control-twin`](https://github.com/BenFrohman/certified-pde-optimal-control-twin) | v1.0.0 | [`25691968`](https://zenodo.org/records/25691968) | `80c683ef` | 48 | 6 | 15 | 37 |
| 8 | [`BenFrohman/verified-ml-dsa-pq-audit-lean`](https://github.com/BenFrohman/verified-ml-dsa-pq-audit-lean) | v1.0.0 | [`25693126`](https://zenodo.org/records/25693126) | `a33559a8` | 60 | 7 | 20 | 43 |
| 9 | [`BenFrohman/mathlib-spectral-localization-lean`](https://github.com/BenFrohman/mathlib-spectral-localization-lean) | v1.0.0 | [`25694035`](https://zenodo.org/records/25694035) | `b9ca187b` | 46 | 8 | 27 | 42 |
| 10 | [`BenFrohman/anti-reward-hacking-gauntlet-lean`](https://github.com/BenFrohman/anti-reward-hacking-gauntlet-lean) | v1.0.0 | [`25694872`](https://zenodo.org/records/25694872) | `deda0988` | 54 | 6 | 25 | 40 |
| 11 | [`BenFrohman/spec-to-ci-hardware-lean`](https://github.com/BenFrohman/spec-to-ci-hardware-lean) | v1.0.0 | [`25696094`](https://zenodo.org/records/25696094) | `b0070fcb` | 53 | 8 | 23 | 52 |
| **All** | **11 published repositories (18 provenance edges)** | — | **11 live HTTP 200** | **11/11 GPG** | **597** | **170** | **155** | **376** |

---

## Quick Verification

```bash
# 1. Build pure Lean 4 core, audit all 65 theorems, and run 7/7 lean4checker replay
lake build
lake env lean TruthGraph/VerifyAxioms.lean
lake exe lean4checker TruthGraph TruthGraph.Model TruthGraph.Invariants \
  TruthGraph.DriftDetection TruthGraph.ProgramSnapshot TruthGraph.Semantics TruthGraph.VerifyAxioms

# 2. Run Truth Gate (Semantics Lock + source hygiene + zero-hit wording gate)
bash scripts/verify-lock.sh

# 3. Verify offline 11-repo truth graph snapshot and run pytest (including 500 fuzz cases)
python3 src/truth_graph_verifier.py --verify-snapshot graph/program_truth_graph.json
pytest -v

# 4. Run live public Zenodo + GitHub signature audit (requires network access)
python3 src/truth_graph_verifier.py --verify-live graph/program_truth_graph.json

# 5. Validate citation metadata and manuscript bibliography
cffconvert --validate
python3 scripts/citation_check.py --check
```

---

## Citation

If you use this formalization, verifier, or provenance graph, please cite [`CITATION.cff`](CITATION.cff) or use the BibTeX entry below (Zenodo Version DOI: [`10.5281/zenodo.25696981`](https://doi.org/10.5281/zenodo.25696981); Concept DOI: `10.5281/zenodo.25696980`):

```bibtex
@software{frohman2026truthgraph,
  author  = {Frohman, Benjamin Stanley},
  title   = {{Cross-Repo Truth Graph: Machine-Checked Zero-Drift Verification Across a Multi-Repository Lean 4 and Zenodo Research Program}},
  year    = {2026},
  version = {1.0.0},
  license = {Apache-2.0},
  url     = {https://github.com/BenFrohman/cross-repo-truth-graph-lean},
  doi     = {10.5281/zenodo.25696981}
}
```

## License

Licensed under the [Apache License, Version 2.0](LICENSE). See [NOTICE](NOTICE) and [AUTHORS.md](AUTHORS.md).
