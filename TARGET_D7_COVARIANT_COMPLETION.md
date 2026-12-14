# TARGET D7: Covariant Completion

**Status:** D7_REWRITTEN_TO_AeST (2026-09-12). The action is now Skordis–Złośnik AeST
(arXiv:2007.00082 eq. 5), matching `TARGET_D9` §1. The previous generalized-Einstein-aether
action (free function of the *vector* kinetic scalar `K` + disformal matter coupling) is
retracted **[X]**, and with it the cosmological-screening chain that rested on it.
A new, sharper obstruction is derived in §4: the `x/(1+x)` interpolation tail leaves a
**constant anomalous acceleration ≈ a₀** if it is used in the solar system. That extension
is not the live law. In the high-acceleration regime the law is Newtonian gravity and GR
(`OUTSIDE_GALAXIES.md`). On the low-acceleration outer disk `μ_std` is an axiom (`FRONT.md`).
**Last updated:** 2026-10-31 (§4 domain)
**Author:** R.W. Yett / Sovereign Architecture Group
**Tags:** `[P]` proved · `[D]` derived here · `[C]` cited · `[O]` open · `[X]` killed

---

## 0. What changed and why

`TARGET_D3` §7.1 established that D7 §2 (as written through 2026-09-12) and `TARGET_D9` §1
stated **two different theories** sharing a section number:

| | old D7 §2 | D9 §1 (= AeST) |
|---|---|---|
| free function of | `K = c₁(∇_μA_ν)(∇^μA^ν)+c₂(∇·A)²+c₃(∇_μA_ν)(∇^νA^μ)` — the **vector** | `Y` — a **scalar** gradient |
| matter coupling | disformal `g̃ = e^{2φ}g + σ²A_μA_ν` | minimal, to `g_μν` |
| class | generalized Einstein-aether (Zlosnik–Ferreira–Starkman, astro-ph/0607411) | AeST / RelMOND (Skordis–Złośnik, PRL 127 161302) |

D9 is load-bearing — `μ(x)=x/(1+x)` and `c_T=c` are both derived there — so **D9's action is
ground truth and this document is corrected to it**, per the repo's settled-decisions rule.
Everything in the old §3–§6 that was computed from `K` on an FLRW background is void, because
in AeST `Y ≡ 0` on FLRW identically. Those retractions are recorded in place, not deleted.

---

## 1. The AeST action (verbatim from the source) [C]

Skordis & Złośnik, *New Relativistic Theory for Modified Newtonian Dynamics*,
PRL **127**, 161302 (2021), arXiv:2007.00082, eq. (5):

$$S=\int d^4x\,\frac{\sqrt{-g}}{16\pi\tilde G}\Big[R-\tfrac{K_B}{2}F^{\mu\nu}F_{\mu\nu}
+2(2-K_B)\,J^{\mu}\nabla_{\mu}\phi-(2-K_B)\,\mathcal{Y}-\mathcal{F}(\mathcal{Y},\mathcal{Q})
-\lambda\big(A^{\mu}A_{\mu}+1\big)\Big]+S_m[g]$$

with

- $F_{\mu\nu}=2\nabla_{[\mu}A_{\nu]}$, $J_{\mu}=A^{\alpha}\nabla_{\alpha}A_{\mu}$;
- $q_{\mu\nu}=g_{\mu\nu}+A_{\mu}A_{\nu}$ (three-metric orthogonal to $A^\mu$);
- $\mathcal{Y}=q^{\mu\nu}\nabla_{\mu}\phi\nabla_{\nu}\phi$, $\mathcal{Q}=A^{\mu}\nabla_{\mu}\phi$;
- $\lambda$ enforcing $A^{\mu}A_{\mu}=-1$;
- **matter minimally coupled to $g_{\mu\nu}$ — no disformal metric anywhere in the theory.**

Retrieved 2026-09-12 from `https://ar5iv.labs.arxiv.org/html/2007.00082`; the aether kinetic
term enters **only** through $F_{\mu\nu}F^{\mu\nu}$, which is the structural reason for §6.

**Three retractions follow immediately [X]:**

1. The old §2 action (free function of $\mathcal{K}$, disformal $\tilde g$) is not this theory.
2. The couplings $c_1,c_2,c_3$ do not exist in AeST. The vector sector carries the single
   parameter $K_B$. Every statement in this corpus of the form "depends on $c_1,c_2,c_3$"
   (old §6.2, old §7 condition 3, `TARGET_D3` §7.7 as phrased) must be re-indexed onto
   $(K_B,\mathcal{K}_2,\mathcal{Q}_0,\lambda_s)$.
3. $\sigma=a_0/c^2$ was never an expansion parameter of either theory (see `TARGET_D3` §7.1).

### 1.1 Sector split

- **Cosmology** is governed by $\mathcal{Q}$, not $\mathcal{Y}$: on FLRW, $A_\mu=(-N,0,0,0)$
  and $\phi=\bar\phi(t)$, so $\mathcal{Y}=0$ **identically** and
  $\mathcal{K}(\bar{\mathcal{Q}})\equiv-\tfrac12\mathcal{F}(0,\bar{\mathcal{Q}})$ is a
  shift-symmetric $k$-essence ("gravitational Higgs phase") with a minimum at
  $\mathcal{Q}_0\neq0$, giving dust + Λ. [C]
- **Galaxies** are governed by $\mathcal{Y}$ through
  $\mathcal{J}(\mathcal{Y})\equiv\mathcal{F}(\mathcal{Y},\mathcal{Q}_0)/(2-K_B)$. The solar
  system is not this sector. See `OUTSIDE_GALAXIES.md`. [C]

The two free functions are slices of one $\mathcal{F}(\mathcal{Y},\mathcal{Q})$ but are
**observationally independent**: $\mathcal{J}$ does nothing on the FLRW background, and
$\mathcal{K}$ does nothing in the quasistatic limit beyond the mass term $\mu^2\Phi^2$.

---

## 2. Quasistatic reduction and the corrected normalisation [D]

> **BRANCH SYNCHRONIZATION NOTICE (2026-11-17):**
> 1. **Live scalar-channel branch (`μ_std`):** As recorded in the top header of `TARGET_D9_SKORDIS_ZLOSNIK_EMBEDDING.md` and formalized in `05_lean_formalization/SZStdEmbedding.lean`, the live scalar-channel constitutive potential replaces $\mathcal{F}_{\rm dual}$ below with $F_{\rm std}(u) = \tfrac12\big[u\sqrt{1+u^2} - \operatorname{arsinh} u\big]$:
>    $$\mathcal{J}_{\rm std}(\mathcal{Y}) = 2\lambda_s\,\tilde a_0^{\,2}\,F_{\rm std}\!\big(\sqrt{\mathcal{Y}}/\tilde a_0\big), \qquad \mathcal{J}'_{\rm std}(\mathcal{Y}) = \lambda_s\,\mu_{\rm std}(\tilde x) = \lambda_s\,\frac{\tilde x}{\sqrt{1+\tilde x^2}}, \qquad \tilde x \equiv \frac{|\vec\nabla\varphi|}{\tilde a_0},\quad \tilde a_0 = (1+\lambda_s)a_0.$$
> 2. **Finite-$\lambda_s$ total-law branch (`[O]` model choice):** Because $\Phi = \hat\Phi + \varphi$ is a two-channel sum, setting $\mathcal{J}' = \lambda_s\mu_{\rm std}(\tilde x)$ reproduces the total RAR $x\mu_{\rm std}(x)=y$ only as $\lambda_s\to 0$. The parametric scalar function whose *total* spherical acceleration obeys $x\mu_{\rm std}(x)=y$ at finite $\lambda_s < (27+12\sqrt{6})/5 \approx 11.2788$ is $\mathcal{J}'_{\rm tot}(\mathcal{Y}(x)) = \eta\mu_{\rm std}(x)/(1-\eta\mu_{\rm std}(x))$ with $\eta = \lambda_s/(1+\lambda_s)$, derived in `AEST_TOTAL_SCALAR_CORRESPONDENCE_2026-10-14.md` and `05_lean_formalization/AeSTTotalScalarCorrespondence.lean`.
> 3. **Historical $\mathcal{F}_{\rm dual}$ derivation below:** Subsections §2.1–§2.2 retain the $\mathcal{F}_{\rm dual}(u) = \tfrac12 u^2 - u + \ln(1+u)$ algebra because it fixes the factor-of-2 convention ($\mu_\varphi = \mathcal{J}'$, not $2\mathcal{J}'$) and the tracking scale $\tilde a_0 = (1+\lambda_s)a_0$, and feeds directly into the §4 solar-system exclusion of $\mu_{\rm dual}(x) = x/(1+x)$ **[X]**.

SZ's eq. (6): with $g_{00}=-1-2\Psi$, $g_{ij}=(1-2\Phi)\gamma_{ij}$, $A^0=1-\Psi$, $A^i=0$,
$\phi=\bar\phi+\varphi$, $\mathcal{Q}=(1-\Psi)\mathcal{Q}_0$, the action reduces to eq. (2)
after $\Phi=\hat\Phi+\varphi$ and $\tilde G=(1-\tfrac{K_B}{2})\hat G$:

$$S=\int d^4x\left\{\frac{1}{8\pi\hat G}\Big[|\vec\nabla\hat\Phi|^2+\mathcal{J}(\mathcal{Y})\Big]+\Phi\rho\right\},
\qquad \mathcal{Y}=|\vec\nabla\varphi|^2$$

Varying:

$$\nabla^2\hat\Phi=4\pi\hat G\rho,\qquad
\vec\nabla\!\cdot\!\big[\mathcal{J}'(\mathcal{Y})\,\vec\nabla\varphi\big]=4\pi\hat G\rho$$

**Matter feels $\Phi=\hat\Phi+\varphi$ — the dual channel is literal**: a Newtonian channel
$\hat\Phi$ and a MOND channel $\varphi$, added at the level of the potential.

### 2.1 The factor of 2 in D9 §2 is a convention, and it is not free [D]

With the prefactor $1/(8\pi\hat G)$ above, the AQUAL function is
$$\mu_\varphi=\mathcal{J}'(\mathcal{Y})\quad\text{— not }2\mathcal{J}'.$$
`TARGET_D9` §2 writes the variation with $2\mathcal{J}'$ while §1 writes the prefactor
$a_0^2/8\pi G$; those two are inconsistent by a factor 2. The *shape* $x/(1+x)$ is unaffected;
what the factor fixes is the **tracking slope** $\lambda_s$ and hence $G_N/\hat G$. Adopt:

$$\boxed{\;\mathcal{J}(\mathcal{Y})=2\lambda_s\,\tilde a_0^{\,2}\,\mathcal{F}_{\rm dual}\!\big(\sqrt{\mathcal{Y}}/\tilde a_0\big),
\qquad \mathcal{F}_{\rm dual}(u)=\tfrac12u^2-u+\ln(1+u)\;}$$

$$\Rightarrow\quad \mathcal{J}'(\mathcal{Y})=\lambda_s\,\frac{\tilde x}{1+\tilde x},
\qquad \tilde x\equiv\frac{|\vec\nabla\varphi|}{\tilde a_0}$$

Reproduce:
```
python3 - <<'EOF'
import sympy as sp
Y,a,l,u=sp.symbols('Y at lam u',positive=True)
F=u**2/2-u+sp.log(1+u)
print(sp.simplify(sp.diff(F,u)))                                   # u^2/(1+u)
J=2*l*a**2*F.subs(u,sp.sqrt(Y)/a)
print(sp.simplify(sp.diff(J,Y)))                                   # lam*sqrt(Y)/(sqrt(Y)+at)
EOF
```

**So $\mathcal{F}_{\rm dual}$ survives the rewrite intact, as a function of the scalar
$\mathcal{Y}$ rather than the vector $\mathcal{K}$.** No reinterpretation of its functional
form is required — $\mathcal{F}_{\rm dual}(\sqrt{\mathcal{Y}}/\tilde a_0)$ *is* D9's
$\mathcal{J}$ up to the two normalisation constants $(\lambda_s,\tilde a_0)$. **[D]**

### 2.2 Both normalisations are fixed, and they are not independent [D]

SZ require $\mathcal{J}\to\frac{2\lambda_s}{3(1+\lambda_s)a_0}\mathcal{Y}^{3/2}$ as
$\vec\nabla\varphi\to0$ (this is where $a_0$ enters), and $\mathcal{J}\to\lambda_s\mathcal{Y}$
at large $\mathcal{Y}$ (tracking), with $G_N=(1+1/\lambda_s)\hat G$.

Matching the small- and large-$\tilde x$ limits of $\mathcal{J}'=\lambda_s\tilde x/(1+\tilde x)$
against those two requirements forces

$$\tilde a_0=(1+\lambda_s)\,a_0 .$$

**The scale appearing inside the free function is not the phenomenological $a_0$** — it is
larger by the tracking factor. A one-parameter family $\lambda_s\in(0,\infty)$ of AeST
theories carries $\mathcal{F}_{\rm dual}$; $\lambda_s$ is *not* fixed by the MOND limit. **[O]**

---

## 3. Cosmology: the old §3 is void [X]

**Retracted 2026-09-12.** The previous §3 set
$\mathcal{K}_0=3H^2(c_1+3c_2+c_3)\equiv\alpha H^2$ and $x_0=\sqrt{\alpha}\,H_0c/a_0\approx5.67$.
In AeST, $\mathcal{Y}=0$ on FLRW **identically** (§1.1), so there is no background value of the
free function's argument at all, and $x_0\approx5.67$ does not exist. $\alpha$ was built from
couplings the theory does not contain.

What replaces it [C]: the background is $\mathcal{K}(\mathcal{Q})=-\tfrac12\mathcal{F}(0,\mathcal{Q})$
with $\mathcal{K}=-2\Lambda+\mathcal{K}_2(\mathcal{Q}-\mathcal{Q}_0)^2+\dots$, giving
$\bar\rho=\bar\rho_0/a^3+\dots$ (dust) plus a free CC — degenerate with ΛCDM at background
level, as the old §3.1 said, but **for a different reason**: shift-symmetric $k$-essence in the
Higgs phase, not "the free function evaluated on the Newtonian branch".

$\mathcal{F}_{\rm dual}$ **says nothing about cosmology.** It is the $\mathcal{Y}$-slice.
Choosing $\mathcal{K}(\mathcal{Q})$ is a separate, still-unmade modelling decision. **[O]**

### 3.1 Two AeST cosmology constraints this corpus had never carried [C]

From SZ's own text:
1. $\mu^{-1}=\Big[\sqrt{\tfrac{2\mathcal{K}_2}{2-K_B}}\,\mathcal{Q}_0\Big]^{-1}\gtrsim1\,$Mpc,
   or the quasistatic solution turns oscillatory inside galaxies.
2. That bound implies $w_0\gtrsim10^{-8}$, against $w\lesssim0.02$ at $a\sim10^{-4}$ from
   Kopp et al. / Ilić et al. SZ state the Higgs phase therefore "cannot be extended too long
   in the past" and higher terms in $\mathcal{K}$ are needed (their Cosh / Exp examples).

### 3.2 The calculated cosmology is the null seam

The unmade choice of $\mathcal{K}(\mathcal{Q})$ is not the cosmology this corpus has calculated.
The calculated object is the radiation cosmology through a null seam (`SEAM.md`, block 4 of
`FRONT.md`; mode receipt `Chyren/state/cpt_mode_equation.json`, Hood BLK-936). From that
receipt, $|\beta|^2=\exp(-\pi k^2/\gamma)$ and the direct yield is
$I=1/(8\pi^{3/2})$, recorded as `0.02244839026564582`. $\gamma$ is unfixed, either $m C$ or
$y\, m C$. The mass expression is symbolic. No numerical mass is a result. The half-angle
integral near `0.01276` in the same receipt is a different assumption. It is not $I$.

This yield does not select $\mu_{\rm std}$. It does not identify the produced particle with
a neutrino. It does not move the boundary in `OUTSIDE_GALAXIES.md`. The species that may
enter the open $g_\star$ are the imported Weyl multiplets, gauge bosons, and Higgs of
`IMPORTED_STANDARD_MODEL.md`. The receipt does not evaluate $g_\star$. The textbook value
$106.75$ is not a result of this file. The index of the neighboring strands is `UNIDEX.md`.

---

## 4. What the galaxy tails do if they are extended into the solar system **[D]** **[X]** for that extension

This section computes the residual of using a galactic interpolating function at solar-system
accelerations. It is not a prediction of the live theory. In the high-acceleration regime the gravitational
law is Newtonian gravity and GR (`OUTSIDE_GALAXIES.md`). The unscreened case $S=1$ in
`02_galaxy_dynamics/screen_mass_cassini.json` is why $\mu_{\rm std}$ stops at galaxies: the
keys `unscreened_S_eq_1_sigma_2014` are `5.3666…` and `5.7`, and
`unscreened_S_eq_1_sigma_2026` are `9.7222…` and `10.2777…`. $\lambda$ and $M$ are not fitted
to move $S$.

This replaces the old §4 ("screening") and old §6 ("$Q_2$ resolved by a 250× suppression").
**Both are retracted.** The old suppression factors $\mathcal{F}''/\mathcal{F}'\approx0.00233$,
$429\times$ and $250\times$ were all evaluated at $x_0\approx5.67$, which §3 has just deleted.

### 4.1 $\mathcal{F}_{\rm dual}$ puts AeST on the *tracking* branch, not the screening branch [D]

$\mathcal{J}'\to\lambda_s$ as $\mathcal{Y}\to\infty$, i.e. $\mathcal{J}\to\lambda_s\mathcal{Y}$.
In SZ's classification that is **tracking** ($\varphi\to\hat\Phi/\lambda_s$,
$G_N=(1+1/\lambda_s)\hat G$), not screening. Screening would require $\mathcal{J}$ to be built
only from powers $\mathcal{Y}^{p}$, $p\ge3/2$, with no linear piece — and SZ note that even
$p\to\infty$ "may be in conflict with Mercury's orbit". **The scalar fifth force does not
switch off in the solar system; it renormalises $G$ and leaves a residual.** Compute the residual.

### 4.2 The residual is a constant, and it is $\tilde a_0$ [D]

Spherical symmetry, $\hat g\equiv\hat GM/r^2$, $g_\varphi\equiv|\vec\nabla\varphi|$. The scalar
equation integrates exactly:

$$\lambda_s\frac{g_\varphi}{\tilde a_0+g_\varphi}\;g_\varphi=\hat g
\quad\Longrightarrow\quad
g_\varphi=\frac{\hat g+\sqrt{\hat g^{\,2}+4\lambda_s\hat g\,\tilde a_0}}{2\lambda_s}
=\frac{\hat g}{\lambda_s}+\tilde a_0-\frac{\lambda_s\tilde a_0^{2}}{\hat g}+\mathcal{O}(\hat g^{-2})$$

Total acceleration felt by matter, $g=\hat g+g_\varphi$:

$$\boxed{\;g(r)=\frac{G_NM}{r^2}+\tilde a_0+\mathcal{O}\!\big(a_0^2/g\big),\qquad
G_N=(1+1/\lambda_s)\hat G,\quad \tilde a_0=(1+\lambda_s)a_0\;}$$

Deep-MOND check ($\hat g\ll\tilde a_0$): $g_\varphi\to\sqrt{\hat g\tilde a_0/\lambda_s}
=\sqrt{G_NMa_0}/r$ ✓. The interpolation formula is algebraically consistent on that branch.
The constant term is what appears when this $\mu$ is evaluated at solar-system accelerations.
The live corpus does not put it there.

**The anomaly is $r$-independent and $\ge a_0$.** It is not a post-Newtonian correction that
decays, and it is not removable by choosing $\lambda_s$: $\tilde a_0=(1+\lambda_s)a_0>a_0$ for
every $\lambda_s>0$. Its origin is elementary: $1-\mu(x)=1/(1+x)$ falls off as $1/x$, so the
*force* deficit $a_0\,x\cdot[1-\mu]\to a_0$ tends to a constant. Any $\mu$ with a $1/x$ tail
does this. This is a statement about $\mu(x)=x/(1+x)$ alone — **it is independent of AeST vs
GEA vs any other completion.**

### 4.3 Numbers [D]

| test | predicted | bound | verdict |
|---|:-:|:-:|:-:|
| Mercury anomalous perihelion precession from constant radial acceleration, $\Delta\varpi=2\pi A_ra_{\rm orb}^{2}\sqrt{1-e^2}/(GM)$ per orbit | **−1.544 arcsec/century signed** ($|A_r|=\tilde a_0$, $e=0.205630$; Sunward scalar force, larger magnitude for larger positive tail) | EPM2011 residual $-0.002\pm0.003$ arcsec/cy; interval $[-0.008,+0.004]$, sign-matched edge $-0.008$ | **exceeds sign-matched 2σ allowance by factor 193.0616** |
| $\tilde a_0/r$ at Mercury, dimensional magnitude only | $1.9\times10^{-21}$ s⁻² | — | **not a quadrupole/tidal ($Q_2$) coefficient — retracted claim below** |

```
python3 - <<'EOF'
a0=1.1607e-10; GM=1.32712e20; a=5.7909e10; e=0.205630; period_yr=0.240846
d=2*math.pi*a0*a*a*math.sqrt(1-e*e)/GM
print(d, d*(100/period_yr)*206264.806, "arcsec/century")  # 1.5444929
print(a0/r)                                               # dimensional scale only; not Q2
EOF
```

**Correction (2026-09-12), see `MU_DUAL_SOLAR_SYSTEM_RECONCILIATION_2026-09-12.md`:** the
claim that follows — that row 2 is "the same physics as row 1, expressed as a quadrupole
scale" — is wrong. An independent third derivation found $\tilde a_0/r$ is a monopole/dipole
quantity (units acceleration/length), not the true ℓ=2 tidal coefficient a real Cassini-type
$Q_2$ bound constrains. The genuine ℓ=2 term from this same anomaly is ~9 orders of magnitude
*below* the Cassini bound, not above it — the opposite of what row 2 (now struck) claimed.
**Row 1 (Mercury precession) is unaffected by this correction and remains the valid,
load-bearing test** — it is a monopole/dipole effect, correctly identified and correctly
computed, and it alone is sufficient to falsify $\mu_{\rm dual}$ for solar-system use. The
$5.7\times10^5$ figure below is retracted as a quadrupole claim; treat it as void.

~~The two rows are **the same physics measured twice** (one constant residual force, expressed
as a precession and as a quadrupole scale), not independent tests.~~ Note also that Cassini is
not silenced by $\Psi=\Phi$: light deflection responds to $\Phi+\Psi=2\Phi$, and the
$\tilde a_0r$ piece of $\Phi$ is in there. What §7 retires is the *$\gamma\ne1$ slip* signal,
not Cassini.

**Corroboration in the literature [C].** This is a known class of failure, not an in-house
novelty — which upgrades it rather than weakening it:
- Milgrom, arXiv:1205.1317 — "a correction to the dynamics of isolated mass systems even when
  they are deep in the Newtonian regime… decreases only as a power of $R/R_M$", in exactly the
  modified-Poisson (AQUAL) formulation used here.
- Desmond, arXiv:2401.04796 — the solar-system quadrupole vs the Radial Acceleration Relation
  in AQUAL/QUMOND: the interpolating functions that fit the RAR are the ones the quadrupole
  excludes. That is this tension, stated as a general theorem about the $\mu$ family.
- Milgrom, arXiv:0906.4817; Hees et al. 2016 — inner-solar-system MOND/EFE anomalies.

~~Note the second row reproduces, to within rounding, the **$Q_2\sim10^{-21}$ s⁻² that the old
§6.2 attributed to the external field effect.** It is the same number; the old document then
divided it by 250 using a screening factor that §3–§4 have now deleted. Without that factor
the tension is the full $5.7\times10^5$.~~ **Retracted 2026-09-12 — see correction above; this
was a units/category error, not a real $Q_2$ bound.** The theory is still **[X]** for
"resolved," but on the correct ground: the Mercury precession row alone, not a false
quadrupole tension.

### 4.4 What would have to change — two branches [D]/[O]

**Branch A: change the tail.** A $\mu$ whose approach to 1 is $\mathcal{O}(1/x^2)$ kills the
residual: for $\mu_{\rm std}=x/\sqrt{1+x^2}$, $1-\mu\simeq1/(2x^2)$ and the residual force is
$\simeq a_0^2/(2g)=1.6\times10^{-19}$ m s⁻² at Mercury — 9 orders under that force scale. This figure is the isolated-Sun monopole. The external-field boundary is the paragraph below and `OUTSIDE_GALAXIES.md`.

This is a live internal conflict, not a symbol collision: $\mu_{\rm std}=x/\sqrt{1+x^2}$ is used
as *the MOND interpolation function* throughout this corpus —
`TARGET_D1` §"standard square-root interpolation", `TARGET_D2` (where $F_{\rm std}$ is shown to
satisfy all five constraints too), `FIRST_PRINCIPLES_PHYSICS_MONOGRAPH.md` §64,
`FIG_TREE_MONOGRAPH.md`, `MuProjection.lean` — while `CLM-01` and `CLM-02` of the claim ledger
carry $x/(1+x)$ and $x/\sqrt{1+x^2}$ as *separate* claims, the second already `[O]`. Most
starkly, `05_lean_formalization/AXIOMS_V2.lean:64` axiomatises the disjunction outright:
```
weak_field_balance : ∀ (x : ℝ), x > 0 → μ x = x / (1 + x) ∨ μ x = x / Real.sqrt (1 + x^2)
```
**§4.2 excludes the left branch from the solar system.** The $1/x^2$ tail removes that
constant residual. It does not admit the right branch to the solar system. The isolated-Sun
monopole being far below a bound is not the test in `screen_mass_cassini.json`, and that
file's unscreened $S=1$ run fails. Neither branch is the gravitational law of the high-acceleration interior.
$\mu_{\rm std}$ remains the galaxy axiom (`FRONT.md`). Deriving which branch a dual-channel
construction produces is closed as a route (2026-10-31). It is not reopened here.

**Branch B: keep $\mu=x/(1+x)$ and screen with higher derivatives.** SZ explicitly leave this
door open — screening may occur "via higher-derivative terms absent from (2)", i.e. structure in
$\mathcal{F}(\mathcal{Y},\mathcal{Q})$ or beyond it that suppresses $\varphi$ at large gradients
without altering the $\mathcal{J}'$ tail. Nothing in §4.2 excludes this branch; §4.2 excludes
the *two-derivative AQUAL sector alone*. Constructing such a term and showing it leaves the
galactic regime untouched is unattempted here. **[O]**

The kill in §4.3 is a kill of **using $\mu=x/(1+x)$ at solar-system accelerations** within
two-derivative AQUAL/AeST. It is not a license to use $\mu_{\rm std}$ there either. Stating
either function as the solar-system law would overclaim.

---

## 5. Ghost freedom [D] + [C]

**Old §7's conditions 1 and 3 are re-indexed.** There are no $c_1,c_2,c_3$, so
"$c_1+c_2+c_3>0$, $c_1+c_3>0$" is void **[X]**.

What survives, in the quasistatic scalar sector: positivity of the kinetic matrix for
perturbations of $\varphi$ requires $\mathcal{J}'>0$ (transverse) and
$\mathcal{J}'+2\mathcal{Y}\mathcal{J}''>0$ (longitudinal). For $\mathcal{F}_{\rm dual}$:

$$\mathcal{J}'=\lambda_s\frac{\tilde x}{1+\tilde x}>0,\qquad
\mathcal{J}''=\frac{\lambda_s}{2\tilde a_0^{2}}\cdot\frac{1}{\tilde x(1+\tilde x)^{2}}>0
\quad\forall\,\tilde x>0 \;\;\Rightarrow\;\; \mathcal{J}'+2\mathcal{Y}\mathcal{J}''>0 \;\checkmark$$

so the $\mathcal{J}$-sector is ghost-free for all $\mathcal{Y}>0$. **[D]** (Same algebra as the
2026-09-08 correction; the argument is now $\mathcal{Y}$, and the constant $\lambda_s/2\tilde a_0^2$
is new. The 2026-09-08 finding that the pre-correction $\mathcal{F}''$ expression was a
$d/du$ derivative missing chain-rule factors stands and is preserved here.)

**This is necessary, not sufficient. [O]** SZ's ghost-freedom result is for the *full* second-order
action and additionally constrains $K_B$ (the $F^2$ vector sector) and $\mathcal{K}_2$ (the
$\mathcal{Q}$ sector). Those are conditions on functions $\mathcal{F}_{\rm dual}$ does not
specify. The old §7's claim that "$\mathcal{F}''>0$ ⇒ the SZ ghost-free condition holds"
overstated the coverage.

---

## 6. Gravitational-wave speed: now structural, and derivable [D]

The old §8 asserted $c_T=c$ "because the free function only affects the vector sector" — which
was both unargued and, on the old disformal action, **false**: a disformal matter coupling
$\tilde g=e^{2\phi}g+\sigma^2A_\mu A_\nu$ makes photons and gravitons propagate on different
cones, which is exactly how TeVeS dies against GW170817 (Boran et al. 2018; Skordis & Złośnik
2019). The rewrite removes that term, and the result becomes derivable:

1. Matter and photons couple minimally to $g_{\mu\nu}$ ⇒ photons follow $g$-null cones. [C, §1]
2. TT sector: perturb $g_{ij}=a^2(\delta_{ij}+h^{TT}_{ij})$. $\phi$ is a scalar and $A_\mu$ a
   vector; neither carries a transverse-traceless spin-2 piece, so $\mathcal{Y}$, $\mathcal{Q}$
   and $\lambda(A^2+1)$ contribute **no** $\dot h^{TT}$ or $(\partial h^{TT})^2$ terms.
3. The only aether kinetic structure is $F_{\mu\nu}F^{\mu\nu}$. On the background $A_i=0$, this
   is quadratic in $\delta A$ and contributes to $h^{TT}$ only at $\mathcal{O}(\delta A^2h)$ —
   no contribution to the TT quadratic action. The general aether terms
   $c_1(\nabla_\mu A_\nu)^2+c_3(\nabla_\mu A_\nu)(\nabla^\nu A^\mu)$ that *would* shift $c_T$
   appear only in the combination $c_1=-c_3=K_B/2$, i.e. exactly $F^2$.
4. Hence the TT quadratic action is $\propto\int\sqrt{-g}\,\big[\dot h_{ij}^2-(\partial_kh_{ij})^2\big]$
   from $R$ alone: $c_T=c$ **exactly**, for every $\mathcal{F}$, hence for $\mathcal{F}_{\rm dual}$.

$|c_T/c-1|=0\le10^{-15}$. **[D]** (structural sketch; the full second-order expansion is
Skordis & Złośnik arXiv:1905.09465 **[C]**). This is the one claim the rewrite makes *stronger*:
it moves from asserted to structural, and it is the reason D9 had to be ground truth.

---

## 7. PPN: $\gamma=1$ is now cleaner, $\beta$ is open, and the binding constraint moved [D]/[O]

- **$\gamma=1$.** SZ derive $\Psi=\Phi$ directly from eq. (5) in the quasistatic weak field
  (their text between eqs. 5 and 6), for any $\mathcal{F}$. Light deflection responds to
  $\Phi+\Psi=2\Phi$ with the same $\Phi$ matter feels, so lensing matches the dynamical mass
  with no slip: $\gamma_{\rm PPN}=1$ **[C]**, now with a source rather than D9 §0.4's assertion.
- **`TARGET_D3` §7.3–§7.5 answer the wrong question.** Foster & Jacobson's $\gamma=\beta=1$ is a
  theorem about *Einstein-aether*, which has no scalar fifth force. AeST does. With $\Psi=\Phi$
  exact there is no metric slip to bound, so the Cassini $1.1\times10^8$ / MESSENGER
  $1.6\times10^5$ margins are margins on a null observable. **The binding solar-system
  observable is §4.2's constant $\tilde a_0$, and it fails.** `TARGET_D3` §7.7's nomination of
  $\alpha_1^{\rm PPN},\alpha_2^{\rm PPN}$ as "the tightest obstruction" is superseded **[X]**;
  they are still uncomputed **[O]**, but they are no longer the first thing that breaks.
- **$\beta$** requires second order in AeST and is not given by SZ. **[O]** Published quasistatic
  spherical AeST solutions: Verwayen, Skordis, Złośnik et al., arXiv:2304.05134. **[C]**
- `TARGET_D3` §7.2's expansion parameter $\mathcal{K}\mathcal{F}''/\mathcal{F}'=1/(2(1+\sqrt{\mathcal{K}}))$
  is unaffected by the rewrite — the algebra is identical with $\mathcal{Y}$ for $\mathcal{K}$ —
  but it is the size of the *relative* correction to tracking, and §4.2 shows that correction is
  a constant *force* $\tilde a_0$, which does not decay with $r$. Bounding $|\gamma-1|$ by it was
  the error.

---

## 8. Lean follow-up (flagged, not edited)

| file | issue | action |
|---|---|---|
| `SkordisZlosnikEmbedding.lean` | `sz_aqual_reduction` proves $2\mathcal{J}'(u^2)=u/(1+u)$; §2.1 shows the factor 2 is prefactor-dependent and fixes $\lambda_s$. The *theorem* is fine as algebra; its physical reading is convention-bound. | add the normalisation hypothesis explicitly; state $\lambda_s,\tilde a_0$ |
| `SkordisZlosnikEmbedding.lean` | `sz_weak_field_lensing` ($\Phi=\Psi$) and `sz_tensor_speed_luminal` ($c_T=c_\gamma=1$) — now *better* supported (§6, §7), but check substitutability: do they close if the aether term is changed to a non-$F^2$ combination? If yes they are vacuous. | substitutability test |
| `CovariantCompletion.lean` | `F_dual_ghost_free`, `F_dual_second_deriv_antitone` are real-analysis facts about $\mathcal{F}_{\rm dual}$ and survive verbatim. Any comment/def naming the argument $\mathcal{K}$ or referencing $c_1,c_2,c_3$ is now wrong. | rename argument to $\mathcal{Y}$; delete $c_i$ references |
| `TensorSpeed.lean` | `PPN_VACUITY_AUDIT_2026-09-08.md` §5 flags that it hard-codes the Maxwell case $c_1=K/2,\;c_3=-K/2,\;c_4=0$ as an assumption. **Under AeST that is no longer an assumption — it is the theory** (§6 step 3). The audit finding is repaired by the rewrite. | re-scope the audit note; state $K_B$ |
| *(new)* | Nothing formalises §4.2. A Lean statement that $\mu(x)=x/(1+x)$ implies $g-G_NM/r^2\to\tilde a_0$ (and that $\mu=x/\sqrt{1+x^2}$ implies $\to0$) would make the negative result machine-checked and non-vacuous by construction. | propose |

---

## 9. Summary ledger

| claim | tag | basis |
|---|:-:|---|
| AeST action = SZ eq. (5); matter minimal, aether only via $F^2$ | [C] | arXiv:2007.00082 |
| Old D7 §2 (vector $\mathcal{K}$ + disformal $\tilde g$) is not AeST; retracted | [X] | §0, `TARGET_D3` §7.1 |
| $c_1,c_2,c_3$ do not exist in AeST; $\alpha=3(c_1+3c_2+c_3)$ void | [X] | §1 |
| $\mathcal{F}_{\rm dual}$ transfers to $\mathcal{J}(\mathcal{Y})$ with no change of form | [D] | §2.1, sympy |
| $\mu_\varphi=\mathcal{J}'$, not $2\mathcal{J}'$, at prefactor $1/8\pi\hat G$; D9 §1/§2 inconsistent by 2 | [D] | §2.1 |
| $\tilde a_0=(1+\lambda_s)a_0$; $\lambda_s$ unfixed by MOND limit | [D]/[O] | §2.2 |
| $\mathcal{Y}\equiv0$ on FLRW ⇒ $x_0\approx5.67$, $\mathcal{F}''/\mathcal{F}'=0.00233$, $429\times$, $250\times$ all void | [X] | §3, §4 |
| $\mathcal{F}_{\rm dual}$ is tracking, not screening | [D] | §4.1 |
| Constant residual $g-G_NM/r^2\to\tilde a_0\ge a_0$ | **[D]**+**[C]** | §4.2; Milgrom arXiv:1205.1317 |
| Mercury precession 1.5″/cy vs $\sim10^{-3}$″/cy ($\sim10^3\times$ violation) — load-bearing test; the earlier "$Q_2$ off by $5.7\times10^5$" framing is retracted as a units/category error (see §4.3 correction, 2026-09-12) | **[X]** for $\mu=x/(1+x)$ **within two-derivative AQUAL/AeST** | §4.3; Desmond arXiv:2401.04796 |
| `AXIOMS_V2.lean:64` axiomatises $\mu=x/(1+x)\;\vee\;\mu=x/\sqrt{1+x^2}$; §4.2 breaks the disjunction | [D] | §4.4 branch A |
| ~~Higher-derivative screening could rescue $\mu=x/(1+x)$~~ — **run down in §11, closed** | **[X]** | §11.5 |
| BDEF prove $f'>0,\,2sf''+f'>0\Rightarrow\varphi''(r)<0$ ⇒ constant $\approx a_0$ residual is forced by ghost-freedom itself, for *any* $\mathcal{J}$ | [C] | §11.1; arXiv:1106.2538 |
| No AeST paper builds SZ's screening hatch (this search, 2026-09-12) | [C] | §11.1 |
| Screening the constant-tail D7 residual requires an operator-specific exponent; under the cubic $r_V\propto M^{1/3}$ baseline the sign-corrected requirement is $p_{\rm req}=1.7736$. The analyzed $G_2$ and $G_3$ families require and supply their own exponents (§11.3); no universal threshold is claimed. | [D] under the stated residual and saturation assumptions | §11.3 |
| $c_T=c$-safe Horndeski ($G_2,G_3\Box\phi,G_4$ const) gives $\sup p=2^-$ ⇒ window empty | [D] | §11.3 |
| Cubic Galileon at max allowed $r_V$: $g_\varphi=2.7\times10^{-11}$ m s⁻², only $4\times$ better than $\tilde a_0$, still $1.4\times10^5$ over bound | [D] | §11.3 |
| BDEF's working $p=3$ term is Riemann-coupled ($G_4(X)/G_5$) ⇒ excluded by GW170817 | [D]+[C] | §11.2; arXiv:1710.05877/05901/06394 |
| §6's $c_T=c$ argument does **not** cover second-derivative operators ($\nabla\nabla\phi$ carries $\partial h^{TT}$) | [D] | §11.2 |
| Aether-projected non-Horndeski screening operator: degeneracy, tensor speed, and its own mass-scaling/screening exponent remain to be derived | [O] | §11.4 |
| Conformal (chameleon/symmetron) screening survives GW170817 but breaks shift symmetry + MOND lensing | [O]/[C] | §11.4 |
| Branch A ($\mu=x/\sqrt{1+x^2}$) renormalises $G$ and does not screen. On galaxies it is the axiom `[A]`. The isolated-Sun monopole is not a solar-system pass | [D] for the transplant; boundary is unscreened $S=1$ | §11.5, §4.4, `OUTSIDE_GALAXIES.md` |
| $\mathcal{J}$-sector ghost-free ($\mathcal{J}'>0$, $\mathcal{J}''>0$) | [D] | §5 |
| Full AeST ghost-freedom ($K_B$, $\mathcal{K}_2$ conditions) | [O] | §5 |
| $c_T=c$ exactly, all $\mathcal{F}$ | [D]+[C] | §6; arXiv:1905.09465 |
| $\gamma_{\rm PPN}=1$ from $\Psi=\Phi$ | [C] | §7; SZ eq. (5)→(6) |
| $\beta$, $\alpha_1^{\rm PPN}$, $\alpha_2^{\rm PPN}$ for AeST | [O] | §7 |
| $\mu^{-1}\gtrsim$ Mpc and $w_0\gtrsim10^{-8}$ vs $w\lesssim0.02$ | [C]/[O] | §3.1 |
| $\mathcal{K}(\mathcal{Q})$ unspecified by this corpus | [O] | §3 |

---

## 10. Verdict

Rewriting D7 onto AeST costs the cosmological-screening story entirely and buys a genuinely
stronger $c_T=c$ (structural, not asserted) and a cleaner $\gamma=1$ (from $\Psi=\Phi$, not from
a vacuous theorem). $\mathcal{F}_{\rm dual}$ itself survives the transplant unchanged in form,
as $\mathcal{J}(\mathcal{Y})=2\lambda_s\tilde a_0^2\mathcal{F}_{\rm dual}(\sqrt{\mathcal{Y}}/\tilde a_0)$.
**The single tightest obstruction is no longer relativistic at all**: because $1-\mu=1/(1+x)$
decays like $1/x$, the dual-channel law leaves an $r$-independent anomalous acceleration
$\tilde a_0\ge a_0$ everywhere in the solar system. The D7 scalar gradient is outward and matter's
acceleration is $-\nabla\Phi$, so this extra acceleration is Sunward: Mercury's signed perihelion
contribution is negative. With the eccentric Gauss average it has magnitude 1.54449 arcsec/cy;
EPM2011's Mercury residual interval is $[-0.008,+0.004]$ arcsec/cy, giving a sign-matched
2σ magnitude allowance 0.008 and a factor 193.0616. This is a dataset-specific residual comparison,
not a universal bound or full ephemeris refit. The failure of the $1/x$ tail is corroborated as
a general AQUAL phenomenon by Milgrom (arXiv:1205.1317) and Desmond (arXiv:2401.04796). That kills $\mu(x)=x/(1+x)$ as a solar-system interpolation within
two-derivative AQUAL/AeST, regardless of the covariant completion, and it points at the
$\mu(x)=x/\sqrt{1+x^2}$ already used across this corpus — and axiomatised beside it as an
unresolved disjunction in `AXIOMS_V2.lean:64`. The $1/x^2$ tail is the isolated-Sun monopole,
about nine orders under that force scale. The boundary is the unscreened $S=1$ failure in
`OUTSIDE_GALAXIES.md`. One escape remained open: SZ's higher-derivative screening (§4.4 branch B).
**§11 closes that escape:** the only published construction that achieves the required
suppression (Babichev–Deffayet–Esposito-Farèse, arXiv:1106.2538) needs a Vainshtein exponent
$p=3$, which requires an explicit Riemann–$(\nabla\varphi)^2\nabla\nabla\varphi$ coupling —
exactly the Horndeski $G_4(X)/G_5$ sector excluded by GW170817. The $c_T=c$-safe sector
$G_2$ k-mouflage has $p_{\rm req}=2.5357>2$ after its $r_V\propto M^{1/2}$ scaling is included; the
$G_3=X^n\Box\varphi$ monomial family has $p_{\rm req}>p_{\rm available}$ for every real $n\ge1$
under the stated saturation condition. The cubic mass-scaling baseline requires $p_{\rm req}=1.7736$
and the cubic Galileon supplies only 1.5. Branch B costs $c_T=c$. Branch A remains the galaxy axiom.
It is not a solar-system pass.

---

## 11. Branch B run down: higher-derivative screening vs. $c_T=c$ **[D]**+**[C]**+**[X]**

Added 2026-09-12. §4.4 left branch B ("keep $\mu=x/(1+x)$, screen with higher derivatives")
unattempted. It has now been attempted. **It fails, and it fails for a structural reason that
is sharper than a numerical near-miss.**

### 11.1 The literature already contains the construction — and the matching no-go [C]

Searched arXiv (`abs:"Aether-Scalar-Tensor"`, `all:"relativistic MOND" AND all:"solar system"`,
`au:Skordis_C AND abs:screening`), 2026-09-12. Findings:

- **No AeST paper builds SZ's escape hatch.** The AeST quasistatic literature
  (Verwayen–Skordis–Złośnik arXiv:2304.05134; Mistele arXiv:2305.07742; Duraković–Skordis
  arXiv:2312.00889 [author attribution corrected 2026-09-30; previously "Kuzmichev et al."]) studies the *two-derivative* sector — Newtonian / MOND / ghost-condensate
  oscillatory regimes — and nowhere adds a screening operator. The hatch is still only a remark
  in the PRL. **[C]** (absence here is a statement about this search, not about the literature.)
- **The construction exists, in pre-AeST form:** Babichev, Deffayet & Esposito-Farèse,
  *Improving relativistic MOND with Galileon k-mouflage*, arXiv:1106.2538 (PRD 84, 061502).
  This is precisely branch B built out, ten years earlier, on TeVeS instead of AeST. **[C]**
- **BDEF independently prove §4.2's kill, in stronger form.** Verbatim (their §I): the RAQUAL
  consistency conditions $f'(s)>0$ and $2sf''(s)+f'(s)>0$ — *the same two conditions this
  document derives in §5 as $\mathcal{J}'>0$, $\mathcal{J}'+2\mathcal{Y}\mathcal{J}''>0$ —*
  "suffice to prove that $\varphi''(r)<0$, i.e. that $\varphi'(r)$ is a decreasing function of
  $r$, and the best we can obtain is thus an almost constant force $\varphi'(r)c^2\approx a_0$
  within the solar system… But solar-system tests are precise enough to rule out a constant
  anomalous acceleration even numerically as tiny as [$a_0$]."

  So §4.2 is not an in-house novelty and not an AeST artefact: **ghost-freedom itself forces the
  constant residual in any single-scalar two-derivative sector.** This upgrades §4.3 from
  "$\mu=x/(1+x)$ fails" to "*no* $\mathcal{J}$ escapes by shape alone, given §5". **[C]**

### 11.2 What BDEF's screening term actually is, and why it cannot be transplanted [D]

BDEF add (their eq. 5)
$$\mathcal{L}_{\rm Galileon}=-\tfrac{k}{3}\,\varepsilon^{\alpha\beta\gamma\delta}\varepsilon^{\mu\nu\rho\sigma}\,\varphi_{,\alpha}\varphi_{,\mu}\varphi_{;\beta\nu}R_{\gamma\delta\rho\sigma},\qquad k\approx(100\,{\rm kpc})^4$$
whose spherical first integral (their eq. 8, on a Schwarzschild background) is
$$4k\frac{r_s}{r^2}\varphi'^2+\frac{r^2c^2}{a_0}\varphi'^2+\epsilon r^2\varphi'\approx\frac{r_s}{2}$$
giving $\varphi'\propto1/r^2$ (Brans–Dicke), $\propto1/r$ (MOND), $\propto r$ (screened) in the
three regimes. The screened branch is *absolute*: the anomalous force $\to0$, not merely its
ratio to Newtonian.

**The obstruction.** That term carries an explicit Riemann tensor contracted with
$(\nabla\varphi)^2\nabla\nabla\varphi$ — the double-dual-Riemann structure, i.e. the Horndeski
$G_4(X)$/$G_5$ sector. GW170817 + GRB170817A force $|c_T/c-1|\lesssim10^{-15}$, which in
Horndeski requires $G_{4X}=0$ and $G_5=\text{const}$ (Creminelli–Vernizzi arXiv:1710.05877;
Ezquiaga–Zumalacárregui arXiv:1710.05901; Baker et al. arXiv:1710.06394; Sakstein–Jain
arXiv:1710.05893). **[C]** On the AeST background $\nabla_\mu\phi$ is non-vanishing and
time-dependent ($\mathcal{Q}=A^\mu\nabla_\mu\phi=\mathcal{Q}_0\neq0$, §1.1), so the shift is
generic, not evaded by $\dot\varphi\to0$.

This is precisely the claim §6 makes strongest. **D7 §6's $c_T=c$ argument does not survive the
addition of BDEF's term** — §6 step 2 ("$\phi$ is a scalar, carries no TT piece") is valid for
*first* derivatives only; $\nabla_\mu\nabla_\nu\phi$ carries Christoffels containing
$\partial h^{TT}$, and $R_{\gamma\delta\rho\sigma}$ carries $h^{TT}$ outright. **[D]**

(BDEF is doubly dead post-2017 anyway: its physical metric, eq. 7,
$\tilde g_{\mu\nu}=e^{-2\varphi}g_{\mu\nu}-2\sinh(2\varphi)U_\mu U_\nu$, is the TeVeS disformal
coupling — the standard $c_T\neq c_\gamma$ kill. AeST does not need that piece, so only the
Galileon term was ever a candidate for transplant. The Galileon term is the one that fails.)

### 11.3 Sign-corrected Mercury requirement and operator-family exponents [D]

Define the screening exponent by \(g_\varphi/\hat g\simeq(r/r_V)^p\) inside the Vainshtein radius, and impose the same unscreened-galaxy saturation convention used in the earlier calculation:
\[
r_V(M_{\rm gal})=r_{\rm MOND}(M_{\rm gal}).
\]

**First fix the force sign.** In the spherically symmetric positive-source branch of the AeST weak-field equations, the potential entering particle accelerations is \(\Phi=\tilde\Phi+\chi\). Equation (32) of Verwayen–Skordis–Złośnik gives an outward radial \(\nabla\tilde\Phi\) outside a positive source. Their equation (33) has \(\nabla\tilde\Phi=j(|\nabla\chi|/a_0)\nabla\chi\), with \(j>0\), so \(\nabla\chi\) points in the same outward direction. Hence the physical extra matter acceleration, \(-\nabla\chi\), is Sunward. This is also the sign of the D7 radial scalar tail, which is defined there by its positive magnitude \(g_\phi=|\nabla\phi|\) and added to the Newtonian acceleration magnitude.

In the Gauss convention used by Iorio, outward radial perturbing acceleration is \(A_r>0\), and
\[
\left\langle\dot\varpi\right\rangle
=A_r\frac{\sqrt{1-e^2}}{na}.
\]
A Sunward perturbation has \(A_r<0\), so the D7 extra perihelion shift is **negative**, not positive.

**Sign-matched Mercury comparison.** Use the live \(a_0=1.1607\times10^{-10}\,\mathrm{m\,s^{-2}}\). The constant-tail Mercury precession magnitude, from the Gauss secular average including \(e=0.205630\), is **1.5444929 arcsec/century** at the \(\lambda_s\to0\) limit; the signed D7 contribution is therefore **−1.5444929 arcsec/century** (and grows in magnitude with the tail).

The EPM2011 supplementary Mercury residual is \(-0.002\pm0.003\) arcsec/cy, so its 2σ interval is \([-0.008,+0.004]\). For the negative D7 prediction, the correct comparison edge is **−0.008 arcsec/cy**, not +0.004. The sign-corrected magnitude violation factor is
\[
1.5444929/0.008=\mathbf{193.0616}.
\]
This is a dataset-specific residual comparison, not a universal bound or a full ephemeris refit. The often-copied \(0.0016\) arcsec/cy uncertainty belongs to Venus, not Mercury. The old circular-orbit calculation and retracted \(5.7\times10^5\) dimensional/Q2 ratio remain superseded.

**Cubic mass-scaling baseline.** With \(r_V\propto M^{1/3}\), the corrected requirement is **\(p_{\rm req}=1.773597\)** for a \(10^{11}M_\odot\) spiral. The cubic Galileon supplies \(p=1.5\), leaving a gap of 0.2736.

**Pure \(G_2\) k-mouflage.** For \(\mathcal J'(\mathcal Y)\propto\mathcal Y^{m/2}\), the static flux law is \(r^2\mathcal J'(g^2)g\propto M\), so \(g^{m+1}\propto M/r^2\). The screened-to-Newtonian ratio scales as \(g/\hat g\propto r^{2m/(m+1)}\), giving \(p=2m/(m+1)\to2^-\). Matching screened and Newtonian branches gives \(r_V\propto M^{1/2}\). With that mass scaling, the corrected Mercury requirement is **\(p_{\rm req}=2.535746\)**, above the available supremum 2.

**\(G_3=X^n\Box\phi\) family.** The spherical first-integral derivation gives \(p_{\rm available}=2-1/(2n)\) and \(r_V\propto M^{\alpha_n}\), with \(\alpha_n=(2n-1)/(4n-1)\). The mass scaling and available exponent must vary together:

| \(n\) | \(\alpha_n\) | \(p_{\rm req}\) | \(p_{\rm available}\) | gap |
|---:|---:|---:|---:|---:|
| 1 | 0.3333 | 1.7736 | 1.5000 | 0.2736 |
| 2 | 0.4286 | 2.1414 | 1.7500 | 0.3914 |
| 3 | 0.4545 | 2.2697 | 1.8333 | 0.4364 |
| 4 | 0.4667 | 2.3351 | 1.8750 | 0.4601 |
| 5 | 0.4737 | 2.3746 | 1.9000 | 0.4746 |
| 6 | 0.4783 | 2.4012 | 1.9167 | 0.4845 |
| 8 | 0.4839 | 2.4345 | 1.9375 | 0.4970 |
| 10 | 0.4872 | 2.4546 | 1.9500 | 0.5046 |
| 20 | 0.4937 | 2.4950 | 1.9750 | 0.5200 |
| 50 | 0.4975 | 2.5194 | 1.9900 | 0.5294 |
| 100 | 0.4987 | 2.5276 | 1.9950 | 0.5326 |
| \(\infty\) | 0.5000 | 2.5357 | 2.0000 | 0.5357 |

This is now closed for the **continuous** \(n\ge1\) monomial family, not merely the sampled integers. Define
\[
D=\ln\frac{r_{\rm MOND}(M_{\rm gal})}{a_{\rm Merc}},\quad
L=\ln\frac{M_{\rm gal}}{M_\odot},\quad
B=-\ln\frac{a_{\rm req}}{g_{N,\rm Merc}}.
\]
Then
\[
p_{\rm req}(n)=\frac{B(4n-1)}{An+C},\quad
A=4D-2L,\quad C=L-D,
\]
and for \(\Delta(n)=p_{\rm req}(n)-[2-1/(2n)]\),
\[
\Delta'(n)=\frac{2BL}{(An+C)^2}-\frac{1}{2n^2}.
\]
At the stated inputs, \(A=39.2946\), \(C=2.84057\), \(\sqrt{4BL}=50.2370\), and \(A+C=42.1352\). Since \(An+C\le(A+C)n<\sqrt{4BL}\,n\) for every \(n\ge1\), \(\Delta'(n)>0\). The gap is already positive at \(n=1\) (0.2736); therefore it remains positive throughout the real continuous family \(n\ge1\), tending to 0.5357 as \(n\to\infty\).

At dwarf masses, using the cubic mass-scaling choice \(\alpha=1/3\), the requirement is **2.05425** at \(10^6M_\odot\) and **2.26974** at \(10^3M_\odot\), both above the available cubic \(p=1.5\).

The first-integral and mass-scaling derivation remains the one below: it is a spherical exponent calculation, not a nonlinear nested-field solution. The reproducible calculations and tests live in 02_galaxy_dynamics/vainshtein_family_bounds.py, VAINSHTEIN_FAMILY_BOUNDS.json, and test_vainshtein_family_bounds.py.

**Scope of this result.** The corrected sign changes the numerical allowance and required exponents, but the exponent-level obstruction remains for the analyzed \(G_2\) k-mouflage and \(G_3\) monomial families under the stated unscreened-galaxy saturation and power-law assumptions. This is not a no-go for arbitrary non-power-law functions, nor a solution of the nonlinear nested Sun–Milky-Way field equations. The BDEF \(p=3\) construction still uses the Riemann-coupled structure excluded by \(c_T=c\).

### 11.4 Items not reached, and one priced alternative [O]

- **Nesting / external-field effect.** The Sun sits inside the Milky Way. The exponent comparison
  above uses a saturation radius; it is not a nested two-body solution. The full Sun–Milky-Way
  boundary-value problem and its external-field response remain uncomputed. **[O]**
- **Beyond the power-law Horndeski families.** The $G_2$ and $G_3=X^n\Box\phi$ calculations
  constrain the power-law families written in §11.3; they do not exhaust arbitrary non-power-law
  functions. AeST also has the unit timelike $A_\mu$ and projector $q^{\mu\nu}$. An
  aether-projected operator outside standard Horndeski could evade the table, but it must be
  constructed, shown degenerate, and checked for $c_T=c$ by deriving its tensor quadratic action.
  No such operator or nested solution is in the record. **[O]**
- **Conformal (not disformal) screening — priced, not dismissed.** $\tilde g=e^{2\phi}g$
  preserves null cones, so chameleon/symmetron screening is not excluded by GW170817. Its price
  is a potential $V(\phi)$, which breaks the shift symmetry that AeST's
  $\mathcal K(\mathcal Q)$ ghost-condensate cosmology (§1.1, §3) is built on; conformal
  coupling alone also cannot produce MOND lensing (Bekenstein 1992 [C], restated by BDEF).
  This is a different theory, not a repair. **[O]**

### 11.5 Verdict on the analyzed power-law branch-B families [D]/[O]

The sign audit fixes the D7 scalar tail as Sunward, so its anomalous perihelion contribution is
negative. The EPM2011 Mercury residual is $-0.002\pm0.003$ arcsec/cy; the sign-matched 2σ
edge is $-0.008$ arcsec/cy, not $+0.004$. This is a dataset-specific residual comparison, not
a universal bound or a full ephemeris refit. With that input, §11.3 recomputes each operator's
required exponent with its own mass scaling. Pure $G_2$ k-mouflage requires $p_{\rm req}=2.5357>2$.
For $G_3=X^n\Box\phi$, the entire continuous real family $n\ge1$ has
$p_{\rm req}>p_{\rm available}$, proved by the positive derivative of the exponent gap.
The cubic Galileon fails at $p=1.5<p_{\rm req}=1.7736$. BDEF's $p=3$ construction still
uses a Riemann coupling that moves $c_T$ off $c$.

Accordingly, the stated **power-law Horndeski screening families** are excluded by this
exponent comparison under the unscreened-galaxy saturation assumption. Do not promote that to
a theorem about every possible Horndeski function or every AeST extension. An aether-projected
non-Horndeski operator, its tensor-speed/degeneracy conditions, and the fully nested field
solution remain open. The retracted claim that a screened $Q_2$ sits 119× below Cassini remains
retracted: the scaling estimate is not a nested solution and is not a Cassini pass.

Note what §11.1 does *not* let us keep: BDEF's $\varphi''<0$ theorem says that under §5's
ghost conditions the scalar force in the solar system is bounded below by its MOND-scale value
$\sim a_0$ in *magnitude*. That is compatible with $\mu=x/\sqrt{1+x^2}$ only because there the
scalar force is the *tracking* force $g_\varphi\simeq\hat g\gg a_0$ and the *residual*
$g_\varphi-\hat g\simeq a_0^2/2\hat g$ is what is small. Branch A does not screen; it renormalises
$G$ and leaves a decaying remainder. Any future claim that branch A "screens" would be wrong. **[D]**

**Update 2026-09-12, domain marked 2026-10-31.** `TARGET_D1_SUPPLEMENT_MU_STD_REBUILD.md`
solves $\mu_{\rm std}(g_\varphi/a_0)g_\varphi=\hat g$ exactly (50-digit `mpmath` Newton, not an
asymptotic estimate) at Mercury: residual $=1.5735\ldots\times10^{-19}$ m/s², matching the
analytic $a_0^2/(2\hat g)$ prediction to 10 significant figures. That match is the isolated-Sun
monopole. The $\sim1300\times$ figure is that monopole against the Cassini-equivalent force
scale in `TARGET_D1_SUPPLEMENT` §4.1. The boundary is the unscreened run $S=1$ in
`02_galaxy_dynamics/screen_mass_cassini.json`. The keys `unscreened_S_eq_1_sigma_2014` are
`5.3666…` and `5.7`, and `unscreened_S_eq_1_sigma_2026` are `9.7222…` and `10.2777…`. The run
fails. $\lambda$ and $M$ are not fitted. See `OUTSIDE_GALAXIES.md`. Ghost-free conditions
($\mathcal{J}'>0$, $\mathcal{J}'+2\mathcal{Y}\mathcal{J}''>0$) hold identically to §5's.
**What this solve does not settle:** D2's Padé[1/1] uniqueness proof does not apply to
$\mu_{\rm std}$ (not a rational function). The derivation route is closed (2026-10-31). On
galaxies $\mu_{\rm std}$ is an axiom `[A]` (`FRONT.md`). The Fisher identity and the
Hamilgrangian split are the record in `TARGET_D1_SUPPLEMENT` §3.
