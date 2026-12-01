# Evidence Ledger: Paper 2 (Discrete Mathematics & QEC)

| Claim ID | Proposition / Claim | Epistemic Label | Verification Artifact / Source | Status |
|---|---|---|---|---|
| P2-C1 | Subshift transfer matrix primitivity $M^2 > 0$ and Perron-Frobenius eigenvalue $\lambda_{\max} \approx 17.556672$ | `[C]` | Executable: `verify_combined_code.py` | NUMERICALLY VERIFIED |
| P2-C2 | Exact secular polynomial root $P(\frac{13+\sqrt{489}}{2}) = 0$ for $P(\lambda) = \lambda^2 - 13\lambda - 80$ | `[P]` | Lean 4 proof: `PillarII_SecularRootQEC.lean` (`secular_root_exact`) | MACHINE-CHECKED |
| P2-C3 | $\mathbb{Z}_{22} \cong \mathbb{F}_2 \times \mathbb{F}_{11}$ CRT idempotents $e_1 = 11, e_2 = 12$ | `[P]` | Lean 4 proof: `PillarII_SecularRootQEC.lean` (`crt_idempotents_z22`) | MACHINE-CHECKED |
| P2-C4 | Vanishing of Dixmier trace on finite dimensions $\mathbb{C}^{22}$ and restriction to infinite Cuntz-Krieger algebra $\mathcal{O}_A$ | `[D]` | Analytical operator-theoretic derivation; Connes (1994) | FORMALLY GROUNDED |
| P2-C5 | Composite $[[7, 1, 3]]_{22}$ CSS code construction and syndrome decoding via Steane $[[7, 1, 3]]_2$ | `[C]` | Executable: `verify_combined_code.py` | VERIFIED |
| P2-C6 | Non-existence of $[[6, 1, 3]]_2$ CSS code | `[D]` | Quantum Hamming & CSS linear programming bounds | ANALYTICALLY DERIVED |
