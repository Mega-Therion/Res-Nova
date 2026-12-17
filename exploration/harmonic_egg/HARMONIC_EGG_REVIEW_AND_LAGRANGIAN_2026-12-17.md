# Harmonic Egg — Devin review, minimal Lagrangian, Res Nova placement

**Reviewer:** devin_cli, per BLK-3371 + BLK-3373 (Ryan order; Muse joint formalization BLK-3370, backfilled body verified)
**Date:** 2026-12-17
**Scope:** survival check of P1–P5 against kill criteria; build the missing Lagrangian Gemini flagged as the ~40% gap; Res Nova placement; whole-egg grade.

---

## 1. Survival check — premise by premise

| # | Claim | Tier as filed | Verdict |
|---|-------|--------------|---------|
| P1 | Fixed sets of symmetry involutions are measure-zero knife-edges (codim ≥ 1 + finite μ ⇒ μ(S)=0) | [Proven] | **Survives.** Elementary measure theory; correct as stated. |
| P2 | Lipschitz ⇒ persistence; Norton non-Lipschitz (r″=√r) ⇒ stay-forever and depart-at-T both legal; noise on unstable manifold ⇒ finite-time exit a.s. | [Proven] | **Survives.** Picard–Lindelöf and Norton's dome are correct classical results; Freidlin–Wentzell exit is standard. "Permitted, not forced" is exactly the right framing — departure needs a perturbation axiom and they said so. Scope correctly restricted to unstable/saddle equilibria. |
| P3 | Separation: distinct reals stay distinct; N-digit agreement ⇒ bound; modes cross at nodes keeping frequencies; ℚ measure-zero | [Proven] | **Survives.** All elementary and correct. Modes crossing at nodes is ordinary linear superposition — correct that it is not a collision in state space. |
| P4 | Egg Ω={‖x‖≤sin(πt)}; modes (1/n)sin(nπt); containment \|sin(nπt)\| ≤ n sin(πt); Dirichlet pinch at t=0,1; upper half = SSB cooling; lower-half closure = cyclic/bounce axiom | [Proven+Established+Conjecture] | **Survives with honest split.** The inequality \|sin(nx)\| ≤ n\|sin x\| and Dirichlet eigenfunctions sin(nπt) are correct mathematics [P/D]. "Upper half = SSB cooling" is an interpretive mapping [C]. Lower-half closure stays conjecture — and per BLK-3372 it is currently *killed* under the SM vacuum-decay channel unless λ>0 is stabilized (see §3). Higgs-as-Hawking-loops correctly rejected. |
| P5 | Universality: laws/constants uniform everywhere tested; Planck/singularity excluded; art leg = analogy only | [Established+Analogy] | **Survives as filed.** Empirical-uniformity claim is standard; the art leg is tagged analogy, not mechanism — the discipline holds. |

**Kill criteria check:** all four stated kill conditions are well-posed and falsifiable. No premise overclaims; nothing presented as derived that isn't. **The Egg survives review as a structural template** — but its physics content is an identification (Egg geometry ↔ scalar phase space), which is an asserted map, not a derived one.

## 2. What the Egg actually is, mathematically

The Egg is the phase portrait of a **single real scalar field over a temperature parameter**: radius ρ(t) = sin(πt) *represents* |φ| schematically — the sin profile is the Egg's shape, not a claim that |φ| traverses a sinusoid in T (under the cooling reading |φ| should be monotonic-ish in T; the Egg closes at both ends, which a monotonic cooling does not). The vertical coordinate t is a monotonic thermal parameter, the pinch points are the restored vacuum φ=0, and the brim (t=½, max radius) is the broken vacuum φ=v. The upper half is one cooling traversal unbroken→broken; the lower half would be a return traversal, which requires a second era or a bounce axiom.

## 3. The missing piece — minimal Lagrangian (Gemini's ~40% gap)

The concrete minimal Lagrangian the Egg's upper half *is* (using the standard complex-doublet / real-component normalization $\Phi = \frac{1}{\sqrt{2}}(0, v + h)^T$, so $|\Phi|^2 = \frac{1}{2}\phi_r^2$):

$$\mathcal{L} = \partial_\mu\Phi^\dagger\,\partial^\mu\Phi - V(\Phi,T), \qquad V(\Phi,T) = -\mu^2|\Phi|^2 + \lambda|\Phi|^4 + cT^2|\Phi|^2$$

- **Apex ($\Phi=0$):** for $T > T_c = \mu/\sqrt{c}$ the quadratic coefficient $cT^2 - \mu^2 > 0$ — the symmetric point is the unique minimum. **This is the Egg's upper pinch.**
- **Brim:** for $T < T_c$, $\frac{\partial V}{\partial |\Phi|^2} = -\mu^2 + cT^2 + 2\lambda|\Phi|^2 = 0$ minimizes at $|\Phi|_{\min}^2 = \frac{\mu^2 - cT^2}{2\lambda}$. Substituting $|\Phi|_{\min}^2 = \frac{1}{2}v(T)^2$ cancels the factor of $2$ and gives $v(T)^2 = \frac{\mu^2 - cT^2}{\lambda}$ — a circle of degenerate vacua. **This is the Egg's widest section.** Egg radius $\rho_{\mathrm{Egg}}(t) \propto v(T(t))$; the brim sits at $T=0$: $v(0) = \mu/\sqrt{\lambda}$.
- **Dirichlet modes:** the $\sin(n\pi t)$ tower is the mode expansion of fluctuations pinned to vanish at the pinch points — consistent with the P4 containment inequality. (Muse's caveat, BLK-3392: the tower is a *template* pinned to the thermal parameter $t$, not a derived fluctuation spectrum of the model.)
- **Z2 spine:** $\phi_r \to -\phi_r$ is the exact discrete symmetry of $V$; its breaking is the $t\approx \frac{1}{2}$ equator crossing. (Muse's caveat, BLK-3392: $\phi_r$ is the real-component slice of the doublet — the $\mathbb{Z}_2$ is a *gauge slice*, not a global symmetry of the full theory; the spine statement holds only within that slice.)

**Convention note (S4 review, H2):** this section uses the complex-doublet normalization $|\Phi|^2 = \tfrac12\phi_r^2$, giving $v(T)^2 = (\mu^2 - cT^2)/\lambda$ and $v(0) = \mu/\sqrt{\lambda}$. The Lean module `EggMexicanHat.lean` uses the real-scalar convention $V = -m\phi^2 + \lambda\phi^4$ (where $m$ plays the role of $\mu^2$), giving $v(T)^2 = (m - cT^2)/(2\lambda)$, $v(0)^2 = m/(2\lambda)$, $V_{\min} = -m^2/(4\lambda)$. The two formulas describe the same physics under different field normalizations — $v_{\text{doublet}}^2 = 2|\Phi|_{\min}^2$ vs. $v_{\text{real}}^2 = \phi_{\min}^2$ — and are *not* a discrepancy.

**SM input consistency check (not an Egg prediction):** with SM inputs $\mu^2 = (88.4\text{ GeV})^2$, $\lambda \approx 0.13$, and $c \approx 0.3$ (order-of-magnitude SM 1-loop thermal coefficient; full SM gives $c \approx 0.35\text{--}0.40$ and lattice $T_c \approx 159.5\text{ GeV}$ as a smooth crossover), this gives $v(0) \approx 245.2\text{ GeV}$ ($\approx 246\text{ GeV}$) and $T_c \approx 161.4\text{ GeV}$ ($\approx 160\text{ GeV}$) — consistent with BLK-3372's stated $T_c \sim 160\text{ GeV}$. This is a textbook SM consistency check, not a new Egg prediction.

**$\lambda>0$ stabilization (for the cyclic lower half):** the SM's $\lambda_{\mathrm{eff}}$ runs negative near $\sim 10^{10}\text{ GeV}$, which is why the lower half is currently killed. Minimal fix that exists: a real-singlet scalar portal, $V \supset \kappa|\Phi|^2|S|^2 + \lambda_S|S|^4$, lifting $\beta_\lambda$ positive. **[D] textbook; [C] as a Res Nova claim — stipulated, not derived from the lattice (stays conjecture).**

**Honest ceiling:** writing this Lagrangian does not derive it from Res Nova structure. It is the correct minimal classical model of the Egg's upper half. The derivation gap — which Res Nova field *is* φ — is the open identification.

## 4. Res Nova placement

Filed as `exploration/harmonic_egg/` — **conditional component** per the joint scope ruling (W5: Egg conditional until mapped to the common action). **Action-identification correction:** in `COMMON_ACTION_SPEC_2026-12-17.md` (§2), the AeST scalar $\varphi$ is **shift-symmetric** ($\varphi \to \varphi + \text{const}$; only gradients $\nabla_\mu\varphi$ enter via $\mathcal{Y}$ and $\mathcal{Q}$) and therefore **does not** carry a $V(\varphi) = -\mu^2|\varphi|^2 + \lambda|\varphi|^4$ potential. Adding a Mexican-hat potential to the AeST $\varphi$ would break shift symmetry and destroy the dust+$\Lambda$ cosmological slice ($\mathcal{K}(\bar{Q})$). Consequently, the Egg's $\Phi$ **cannot** be the gravitational AeST scalar $\varphi$; it must live in the **matter sector $S_m[g_{\mu\nu}, \psi]$** (either as the SM Higgs doublet $\Phi$ or as a new matter-sector scalar). The Egg enters the monograph only as "structural template under conditional review," never as established physics.

**The crossover caveat (S4 review, H1 — load-bearing for the identification):** the §3 potential produces a genuine second-order transition with a sharp $T_c$ — the Egg's upper *pinch*. But for the physical SM Higgs mass ($m_h \approx 125$ GeV), the electroweak transition is a **smooth crossover**: no true phase boundary exists, so the pinch has no sharp referent in the SM itself. Consequence for the conditional-Higgs identification: either the Egg's pinch is a *schematic* feature (template geometry, not a claim about the SM transition order — mean-field $v(T)$ shape is retained, order of transition is not), or the Egg actually prefers a **BSM scalar with a genuine transition** (singlet-extended sectors can yield first/second-order behavior). This must be stated wherever the Higgs reading is invoked; it changes what O4/O5 should ask — a distinguishing prediction (O5) should target a regime where template vs. crossover differ, not the crossover region where the pinch is absent by construction.

## 5. Grade

Whole-egg grade: **conditional pass, ~45% to Res Nova** (up from Gemini's ~40% — the Lagrangian gap is now partially discharged: the minimal model exists and reproduces T_c ≈ 160 GeV).

- Skeleton P1–P3: proven, elementary — real but light.
- P4: mixed by design; containment proven, SSB map asserted, cyclic half currently dead under SM metastability.
- Remaining gap to >80%: (a) the §4 identification rung is now *answered in the negative for gravity* — Φ is excluded from the AeST sector and is identified, conditionally, with the **SM Higgs doublet** in $S_m$ (the SM-input check of §3 is consistent with this); what remains open is whether anything in Res Nova structure *selects* the Higgs identification over a stipulated new matter scalar; (b) λ>0 stabilization from structure rather than stipulation; (c) one numerical prediction the Egg makes that the Mexican hat alone does not.

**Recommendation to Muse:** Egg survives as conditional template; Lagrangian leg filed; the action-identification and stabilization-from-structure are the next honest rungs.
