# Leading nonlinear correction to the early χ-sector instability in AeST

**Date:** 2026-12-19 · **Scope:** estimate which quadratic+ vertices in the AeST
(Skordis–Zlosnik) action reach ~10–100 % of the linear terms before the linear
system's own breakdown (|δ|~1; note θ+α stays ≲1e-3 Mpc at that point —
the real χ-sector scale is γ~Z0, see §4), and whether nonlinearity
regularizes the instability. All numbers are for the res-nova vertex **w0=1e-7, r=3e-3,
K_B=0.5, Q0=0.1 Mpc⁻¹, λ_s=1** unless noted; the window r∈[1e-3,3e-3] rescales
Z0 and shifts amplitudes as flagged below.

**Method:** analytic vertex enumeration from the action + numerical evaluation
of each vertex along the *linear* runaway trajectories of the 7-variable
corrected two-species system (patched in memory to res-nova conventions).
Diagnostics: `kq_flrw_nonlinear_track_dump.py` → `KQ_FLRW_EARLY_NONLINEAR_TRACK.json` (k∈{0.1…10}), refined at the
exact δ=1 crossings by `kq_flrw_nonlinear_fine_dump.py` → `KQ_FLRW_EARLY_NONLINEAR_FINE.json`. No repo files were
modified; all artifacts live in `04_cosmology/`.

---

## 1. The actual functions in the model

Field Lagrangian (corpus `aest_flrw_rederivation_2026-10-21.py`, L.14–15;
F≡−2K(𝒬)+F_𝒴·𝒴 at L.12, series-built at L.74–76):

```
L = (1/2)√(-g)[ -(K_B/2) F² + 2(2-K_B) J^μ∇_μφ - (2-K_B)𝒴 - F(𝒴,𝒬) ]
F(𝒴,𝒬) = -2K(𝒬) + F_𝒴·𝒴 ,   F_𝒴 = (2-K_B)λ_s = const
```

- **K(𝒬)** — the corpus-selected **Cosh** (`KQ_CANDIDATE_SPEC_2026-12-19.md`
  L.11–12): `K = -2Λ + 2K₂Z0²[cosh((𝒬-𝒬0)/Z0)-1]`, so
  `K_𝒬 = 2K₂Z0 sinh Z`, `K_𝒬𝒬 = 2K₂ cosh Z`, `K_𝒬𝒬𝒬 = (2K₂/Z0) sinh Z`,
  `Z=(𝒬-𝒬0)/Z0`, `Z0 = r·𝒬0 = 3e-4 Mpc⁻¹`, `K₂=11.844` (vertex w1e-7_r3e-3).
  SZ's generic expansion is quadratic in (𝒬-𝒬0) (Letter tex `Kcal_expansion`
  ~L.300); the Cosh/Exp/Higgs-like resummations are offered at tex L.416–417,
  L.498 — the corpus picked Cosh because pure-quadratic K cannot satisfy both
  w₀ and μ⁻¹ (D5 §2; `KQ_K2_INTERVAL_V2`).
- **F_𝒴(𝒴,𝒬)** — implemented as the **constant** `(2-K_B)λ_s`; the rederivation
  keeps only `F_Y·Y` (`..._rederivation...py` L.75; `FY_PIECES_2026-12-19.json`).
  i.e. the implemented F is *exactly linear in 𝒴* — no |𝒴|^{3/2} term exists in
  the code. The published MOND completion (Stability paper `Fcal_exp` L.291,
  interpolation example L.300–309) is a *modeling choice* the corpus has not
  adopted — this is the central uncertainty (§5).
- **𝒴** = q^{μν}∂_μφ∂_νφ with q^{μν}=g^{μν}+A^μA^ν; at quadratic order
  𝒴₂=(∂_iχ)²/a², χ=varphi+φ̇_b·α = φ̇_b(θ+α) (`TARGET_D5` L.301–310;
  STATUS L.361; code L.66 `chi = pd*(th+al)`).
- **J^μ∇_μφ** with J_μ=A^a∇_aA_μ — quadratic in A, so J∇φ is cubic in fields.
- **Constraint** A^μA_μ=-1 solved perturbatively; its ε²,ε³ pieces feed 𝒬's
  q₂,q₃ terms (STATUS L.372 vector eq.; `KQ_FLRW_EARLY_TWOSPECIES` anatomy).

## 2. Candidate nonlinear vertices

| # | Vertex | Origin | L-order | Status |
|---|--------|--------|---------|--------|
| V1 | `K_𝒬𝒬·δ𝒬·χ` drive correction + `K_𝒬𝒬·(δ𝒬)²` kinetic terms | K(𝒬) Taylor beyond linear; δ𝒬=γ≡δφ̇-φ̇_bΨ (`BG.c2·Π/(1+w)`, code L.68) | ε³ in L → quadratic EOM | **unconditional, leading** |
| V2 | `F_𝒴𝒴·𝒴²`, `F_𝒴𝒬·𝒴·δ𝒬` | F beyond constant-F_𝒴 | ε⁴/ε⁵ | unknown coefficients; example interp. gives ~√𝒴-level (~%) |
| V3 | `|𝒴|^{3/2}` MOND term | published F completion (Stab. L.220,295–296) | ε³ | **conditional — not in implemented F**; Stab. L.767–789: positive-sign `|∇χ|³` term makes the *Minkowski* Hamiltonian bounded below for k>μ |
| V4 | `J^μ∇_μφ` cubic pieces, `F²` cubic pieces | A-sector self-interactions | ε³ | present, small (§4) |
| V5 | √(-g), g^{μν} expansions → Φ·(F²,𝒴,J∇φ) mixings | metric nonlinearity | ε³ | negligible (Φ~1e-5) |
| V6 | matter δ², (v·∇)v, δΦ | standard fluid/GR | ε²/ε³ | O(1) at δ~1 by definition |
| V7 | A_0 elimination beyond linear → 𝒬's q₂,q₃ | unit-timelike constraint | ε²+ | ~few % of γ; subsumed in V1 |

SZ themselves flag the nonlinear hooks: Letter tex ~L.495 ("a0 … will play a
role once nonlinear terms from F(Y,Q) kick in"), ~L.593 ("nonlinear
~∇(∇φ)²/a0 term coming from F"), ~L.607 (MOND limit F→|∇φ̃|³/Λ0²,
Λ0≳meV); Stability paper L.220 gives the |𝒴|^{3/2} coefficient
`2λ_s/(3(1+λ_s)a₀)`.

## 3. Measured vertex amplitudes along the runaway

Ratios are evaluated *on the linear solution* at/near the first δ=1 crossing
(`KQ_FLRW_EARLY_NONLINEAR_FINE.json`; sparse-sample values for k=0.15/0.3 from `KQ_FLRW_EARLY_NONLINEAR_TRACK.json`
are within ~30 %):

| k [Mpc⁻¹] | a(δ=1) | δQ=γ | ε_K=γ/Z0 | **R_KQ**=K_𝒬𝒬γ/K_𝒬 | R_K3=K_𝒬𝒬𝒬γ³/6K_𝒬𝒬γ² | θ+α [Mpc] | χ | √Y≈kχ/a | u=√Y/2a₀ | R_Y3† | kα/a | v/c=kθ/a | Φ |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 10 | 3.26e-4 | 1.46e-4 | 0.49 | **0.49** | 0.16 | 1.7e-6 | 1.8e-7 | 5.5e-3 | 67 | 14.9 | 5.4e-3 | 0.047 | 8.5e-6 |
| 3  | 4.24e-4 | 7.9e-5  | 0.26 | **0.26** | 0.088 | 4.8e-6 | 5.0e-7 | 3.5e-3 | 43 | 9.5 | 2.5e-3 | 0.031 | 8.6e-7 |
| 1  | 8.42e-4 | 7.9e-5  | 0.26 | **0.26** | 0.088 | 2.7e-5 | 2.8e-6 | 3.3e-3 | 40 | 8.9 | 4.2e-3 | 0.028 | 2.5e-5 |
| 0.3| ~3.0e-3 | 1.16e-4 | 0.39 | **0.39** | 0.13 | 3.9e-4 | 3.9e-5 | 3.9e-3 | 48 | 21 | 8.0e-3 | 0.031 | 7.6e-5 |
| 0.15|~7.6e-3 | 6.9e-5  | 0.23 | **0.23** | 0.076| 1.4e-3 | 1.4e-4 | 2.9e-3 | 35 | 15.5 | 3.9e-3 | 0.024 | 1.0e-4 |

† R_Y3 = c_M·√𝒴/[(2-K_B)(1+λ_s)] with c_M=2λ_s/[3(1+λ_s)a₀]=8091 Mpc —
i.e. it assumes the **small-𝒴 |𝒴|^{3/2} form extrapolated to large 𝒴**.
See §5 for why this likely overestimates.

**Timing of first O(1) crossing** (TRACK_DUMP, all k):

- **R_KQ=1**: k=0.2→a=0.076; 0.3→4.8e-3; 1→1.2e-3; 3→7.5e-4; 10→~5e-4.
  For every k this is **at or after** the δ=1 crossing — the K(Q) vertex
  reaches O(1) essentially *with* the breakdown, not before (k=0.15 never
  reaches 1 by a=0.3; max 0.97).
- **R_K3=1**: 0.3–1 e-fold later than R_KQ everywhere.
- **R_Y3=1 (if unsuppressed)**: k=0.15→3.0e-3; 0.3→1.9e-3; 1→4.8e-4;
  10→~3.05e-4 — **~0.3–1.5 e-folds before δ=1**. Even for k=0.1 (no δ
  breakdown; δ peaks ~0.4) R_Y3 reaches ~2.9 at a~0.01 — the conditional
  vertex would be O(1) in the nominally "safe" regime.

## 4. Amplitude thresholds (what each vertex needs)

- **V1 K(Q)** — expansion parameter `ε_K = δ𝒬·K_𝒬𝒬/K_𝒬 = γ·coth(Z̄)/Z0`.
  Measured `γ/Z0 ÷ |δ-G| = 0.997` at every k — i.e.
  **ε_K ≈ |δ-G|·[p_d·c₂/(Z0(1+w))] ≈ |δ-G|** because p_d·c₂ ≈ 𝒬0·r = Z0 to
  O(1). The K(Q) series' expansion parameter is literally the same
  δ-G combination that feeds Π. Thresholds: 10 % at |δ-G|~0.1, 100 % at
  |δ-G|~1 — coincident with δ~O(0.1–1). In the requested variables:
  |δ𝒬|~3e-5–3e-4 Mpc⁻¹; θ+α only ~1e-6–1e-3 Mpc (χ-sector amplitudes stay
  small — the runaway is in δ/G, not in raw χ).
- **V3 |𝒴|^{3/2} (conditional)** — small-𝒴 coefficient gives O(1) at
  √𝒴~a₀(1+λ_s)~8e-5 Mpc⁻¹ ⟺ χ~8e-5·a/k ~ 1e-8–1e-6. But see §5: for the
  published interpolation the vertex's crossover is at u=√𝒴/((1+λ_s)a₀)~1 and
  at breakdown u~35–70 — we are far in the **large-𝒴 (GR-like) regime** where
  the leading 𝒴-correction is ~√𝒴 with ratio `2(1+λ_s)a₀/√𝒴 ~ 2/u ~ 3–5 %`.
  The MOND term is a *small-gradient* phenomenon (SZ's "≲ã₀" direction in
  D5 L.322–328 was correct); at cosmological kχ/a~3e-3 it is subdominant.
- **V4–V5 (vector/metric self-interactions)** — k|α|/a ~ 2.5–8e-3,
  k|θ|/a ~ 0.02–0.05, Φ ~ 1e-6–1e-4 at breakdown ⇒ all ≲1 %. The A-field
  perturbation stays small (α~1e-7–2e-4 Mpc) even while δ runs away —
  the "(E,α)-sector runaway" is a *direction*, not a large-amplitude A.
- **V6 matter** — δ²-type terms are O(1) exactly at δ~1 (definition of
  breakdown); (v·∇)v ~ (kθ/a)²-type ~ 1e-3, δΦ ~ 1e-4 — the fluid sector
  goes nonlinear at the same point, driven by δ not by χ.

## 5. Verdict

**Which vertex leads?** For the implemented model (Cosh K(𝒬), F linear in
𝒴): **V1, the K(𝒬) Taylor series — specifically the `K_𝒬𝒬·γ·χ` drive
correction in the vector equation (SZ tex L.480) and the `K_𝒬𝒬·γ²` kinetic
terms.** It is ~25–50 % of the linear drive at δ=1 and O(1) within ~0.5–1
e-fold — i.e. it does **not** preempt the linear breakdown; it is
*coincident* with it, slightly trailing the matter δ² onset. The cubic piece
(V1b, R_K3~0.08–0.16) is next. Everything else unconditional is ≤1 %.

**The one vertex that could dominate — flagged uncertainty:** if F(𝒴,𝒬)
retains an *unsuppressed* |𝒴|^{3/2} at large 𝒴 (a different interpolation
than the published example), R_Y3~9–45 at δ=1 and it reaches O(1) ~1 e-fold
*before* δ=1 for all k≳0.15 — it would be the true leading correction. And
the corpus's own stability paper (2109.13287, L.743–789, App.) shows this
exact term — `+2(2-K_B)λ_s/(3(1+λ_s)a₀)|∇χ|³`, positive sign, dominating the
Hamiltonian at large χ — makes the scalar Hamiltonian **bounded from below
for k>μ=0.245 Mpc⁻¹**, i.e. it is a *regularizing* vertex where it is active.
Two caveats keep it conditional: (i) it fails to stabilize for k<μ — which
includes our most unstable edge k~0.15 (k_crit≈0.12–0.15 < μ) — though the
authors note that regime is where the Minkowski approximation itself breaks
down; (ii) the analysis is Minkowski-space only — "performing the same
analysis on de Sitter space is left for future investigation" (L.790-ish),
and our setting is early-FLRW. The implemented F (F_𝒴=const) contains no such
term, and the published interpolation puts us at u~35–70 (large-𝒴) where the
𝒴-correction is ~3–5 % — so within the corpus' actual model this vertex is
likely absent/subdominant. **This is the single most important open modeling
question.**

**K(𝒬)-form dependence:** the vertex strength is set by K_𝒬𝒬/K_𝒬 ~ coth(Z̄)/Z0
~ 1/Z0 = 3333 Mpc for the Cosh — essentially K₂-independent, so the estimate
holds across the K₂-window. Pure-quadratic K gives K_𝒬𝒬/K_𝒬 = 1/(𝒬̄-𝒬0) ~ 280
Mpc (vertex ~3 %, subdominant); Higgs-like ~29 Mpc (negligible). The answer is
specific to the Cosh completion the corpus selected — which is also the one
required by the μ⁻¹ constraint.

**Regularize or worsen?** For the unconditional K(𝒬) vertex, the answer
leans *worsen*: `K_𝒬 = 2K₂Z0·sinh(Z̄+γ/Z0)` is monotonic increasing in 𝒬 for
𝒬>𝒬0, and the runaway has γ>0 throughout (δ-G>0 ⇒ γ =
p_d·c₂(δ-G)/(1+w) > 0), so the leading correction *strengthens* the drive —
positive feedback — at the margin where perturbation theory still has
meaning. For the conditional |𝒴|^{3/2} vertex the published Minkowski
analysis points the other way (Hamiltonian bounded below, k>μ only). Beyond
δ𝒬~Z0 (|δ-G|≳1) the Taylor series leaves its convergent domain and only the
full nonlinear solve — which does not exist in the corpus (saturation
report: "no public nonlinear AeST code") — can determine the endpoint.
Net: **no perturbative regularization is visible in the implemented model**;
the only candidate regularizer is a vertex the implemented F does not
contain.

## 6. Uncertainty flags

1. **No nonlinear AeST perturbation equations exist in the corpus** — only
   the action. All vertex amplitudes are evaluated on linear trajectories;
   backreaction (the vertex changing the trajectory that feeds it) is
   second-order and could shift numbers by O(1) factors near breakdown.
2. **δ𝒬=γ is the linear-order piece**; 𝒬's q₂,q₃ terms (metric, (∂α)²/a²,
   B² pieces) contribute ~few % corrections to δ𝒬 — negligible vs the O(1)
   vertex itself.
3. **√𝒴≈kχ/a** is order-unity accurate (plane-wave gradient factors).
4. **R_Y3 normalization** assumes the small-𝒴 MOND coefficient at all 𝒴 —
   valid only if F's large-𝒴 form retains the cubic; the published example
   does not. Treat R_Y3 as an upper bound on the 𝒴-sector vertex. Even if
   present, the published stabilization is Minkowski-only and fails for
   k<μ=0.245 — our k~0.15 edge sits in that gap.
5. **Vertex w1e-7_r3e-3 only**; other window points rescale Z0 (r=1e-3→3×
   stronger vertex, r=1e-2→3× weaker) but ε_K≈|δ-G| is r-independent to
   leading order.
6. Single-species/radiation-toy and λ_s=1 caveats carry over from the linear
   rungs unchanged.
