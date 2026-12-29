# Gate 3 gravity corridor — canonical integration note (2026-12-26)

**Status:** corridor arithmetic `[D]`; covariant realization and screening mechanism `[O]`; `a_0` empirical input `[E]`.
**Authority boundary:** this note does not fill the adopted galaxy-law slot. R16 leaves that slot **VACANT**. Under R1/R12, the Saturn/ephemeris arithmetic below gates a claimed high-acceleration or covariant solar-system sector; it is not, by itself, a kill of a low-acceleration galaxy interpolation law.

**Input normalization:** the immutable artifact and byte-identical mirror use the rounded empirical input `a_0=1.2×10^-10 m s^-2`. A separate companion rerun now records the canonical T1 extraction `a_0=1.1607×10^-10 m s^-2`; each receipt's Saturn values below are conditional on its stated input, and the mirror files remain unchanged.

## Receipt

Source artifact: `/home/mega/Chyren/hood/artifacts/2026-12-26__devin__gate3-gravity-corridor/`.

Portable in-repo mirror: `02_galaxy_dynamics/gate3_gravity_corridor_2026-12-26/`. Its `GATE3_GRAVITY_CORRIDOR.md`, `HOOD.json`, `verify_gate3_gravity.py`, and `verify_gate3_gravity.out` are byte-identical copies of the artifact files. Clean-checkout reproduction command: `python3 02_galaxy_dynamics/gate3_gravity_corridor_2026-12-26/verify_gate3_gravity.py`; the integration-lane run of that mirrored file exited `0`, printed **108/108 PASS**, and byte-matched the mirrored `.out` receipt.

- Verifier: `verify_gate3_gravity.py`, stdlib-only Python.
- Verifier SHA-256: `b68e900b25e947519db9f32b285209df0bae2282d3d210fa4a82863a26df5441`.
- Artifact receipt: exit `0`, **108/108 checks PASS**.
- Group counts: low-acceleration/BTFR 42/42, Saturn/PPN corridor 24/24, GW170817 13/13, clusters 29/29.
- Independent integration-lane rerun on a disposable copy before filing: exit `0`, **108/108 checks PASS**.

This is a Python machine-checked derivation, not a Lean `[P]` receipt.

## Canonical-a0 follow-up receipt

- Input: canonical T1 extraction `a_0=1.1607×10^-10 m s^-2` `[E]`.
- Companion: `gate3_gravity_corridor_2026-12-26/verify_gate3_gravity_canon_a0.py`, which replays the unchanged verifier source with the canonical input and input-specific scale guards.
- Output: `gate3_gravity_corridor_2026-12-26/verify_gate3_gravity_canon_a0.out`; command exit `0`, **108/108 checks PASS**.
- Exact recorded Saturn values: `x_Saturn=561380.352515707607381`; `n=1` has `delta=1.781323474394341×10^-6`, ephemeris pass margin `5.613803525157×10^-3×`, hence fails by `178.132347439434×`; `n=2` has `delta=1.586556660212904×10^-12` and ephemeris pass margin `6.302958003818×10^3×`.
- Scope is unchanged: isolated-Sun corridor arithmetic only, not a covariant screening or full solar-system validation.

## 1. Low-acceleration/BTFR boundary `[D]`

Using

\[
x\equiv \frac{g}{a_0},\qquad y\equiv\frac{g_N}{a_0},\qquad x\mu(x)=y,
\]

a circular orbit obeys exactly

\[
\frac{v^4}{GMa_0}=\frac{x^2}{y}=\frac{x}{\mu(x)}.
\]

Therefore

\[
\mu(x)=x+o(x)\quad\Longrightarrow\quad v_f^4=GMa_0
\]

as an exact asymptotic statement. Every family tested in the artifact (`simple`, `standard`, exponential, and the power-family members `n=1,2,3,4`) has unit asymptotic BTFR coefficient. Finite-`x` corrections are family-dependent; the asymptotic coefficient is not evidence for selecting a law.

## 2. Saturn/high-acceleration corridor `[D]` arithmetic; full solar-system physics `[O]`

At Saturn, with the artifact's stated solar-system constants and `a_0=1.2\times10^{-10}\,\mathrm{m\,s^{-2}}` `[E]`,

\[
g_N=6.515941751649819\times10^{-5}\,\mathrm{m\,s^{-2}},
\qquad x_{\rm Sat}=542995.1459708182.
\]

For the power family `\mu_n=x/(1+x^n)^{1/n}`, the fractional anomalous acceleration is exactly

\[
\delta_n=(1+x^{-n})^{1/n}-1.
\]

The discriminating rows are:

| family at Saturn | `\delta=(g-g_N)/g_N` | Saturn ephemeris margin `10^-8/\delta` | corridor verdict |
|---|---:|---:|---|
| `n=1` (`1/x` tail) | `1.841637089061091×10^-6` | `5.429951459708×10^-3` | fails by `184.163708906109×` |
| `n=2` (`1/x^2` tail) | `1.695813583901267×10^-12` | `5.896874570962×10^3` | passes this monopole arithmetic |
| `n=3` | `2.082048794832556×10^-18` | `4.802961402643×10^9` | passes this monopole arithmetic |
| `n=4` | `2.875783711348936×10^-24` | `3.477312970560×10^15` | passes this monopole arithmetic |
| exponential | positive, `\log10 delta ≈ -235819.795595` | enormous | passes this monopole arithmetic, mathematically nonzero |

For reference, the artifact's factor-of-two effective-slip proxy gives Cassini margins `6.244455678664×` for `n=1` and `6.781405756618×10^6×` for `n=2`; compared directly with `2.3×10^-5` without that proxy all margins are larger by another factor of two. The decisive discriminant in the artifact is nevertheless the stated Saturn ephemeris corridor, which the `n=1` tail fails. These are isolated-Sun monopole/force-ratio calculations. They do **not** compute the external-field quadrupole, full PPN metric, ephemeris refit, lensing slip, or nested Milky-Way/Sun boundary solution. Passing this corridor is necessary arithmetic, not solar-system validation.

## 3. GW170817 tensor-luminality corridor `[D]`

For Horndeski tensor factors `\mathcal G_T` and `\mathcal F_T`, exact luminality follows structurally when

\[
G_{4,X}=0,\qquad G_5=0
\]

(with the weaker constant-`G_5` case noted in the artifact). These are **sufficient structural routes, not necessary conditions**. For nonzero background `X` and nonzero tensor kinetic factor `\mathcal G_T`, direct equality of the tensor coefficients requires

\[
2G_{4,X}+(H\dot\phi-\ddot\phi)G_{5,X}-2G_{5,\phi}=0,
\]

so cancellations involving nonzero derivative couplings are mathematically possible; for example, when `G_{5,X}=0`, exact cancellation occurs at `G_{4,X}=G_{5,\phi}`. The corridor consequence is therefore not that nonzero couplings are logically impossible. It is that luminality must be enforced structurally, by cancellation, or by screening; smallness alone is not a mechanism. Planck suppression of an uncancelled nonzero derivative coupling is not sufficient by itself: the artifact's controlled counterexample with `q=2XG_{4,X}/G_4=10^-12` violates the GW170817 bound by about `500×`.

For a disformal relation

\[
\widetilde g_{\mu\nu}=A g_{\mu\nu}+B\partial_\mu\phi\,\partial_\nu\phi,
\qquad u_{\rm dis}\equiv\frac{2BX}{A}=\frac{B\dot\phi^2}{A},
\]

the exact allowed interval at bound `d=10^-15` is

\[
-2.000000000000003\times10^{-15}
<u_{\rm dis}<
1.999999999999997\times10^{-15}.
\]

Thus `B=0` identically, or a real screen/structural reason keeping `u_{\rm dis}` inside this interval in every relevant epoch, is required. The symbol is written `u_{\rm dis}` here to avoid collision with the Novus Gate 1 length ratio `u=r_0/R`.

## 4. Cluster residual corridor and Yukawa no-go `[D]`; mechanism `[O]`

Interpreting the stated pure-MOND cluster discrepancy `R=1.96` in the conservative linear force-normalization sense gives required fractional extra acceleration `0.96` at 1 Mpc, against ceilings `10^-2` at 10 kpc and `10^-8` at Saturn. Any environmental screening kernel must therefore supply at least

\[
\frac{S(1\,{\rm Mpc})}{S(10\,{\rm kpc})}\ge96,
\qquad
\frac{S(1\,{\rm Mpc})}{S({\rm Saturn})}\ge9.6\times10^7.
\]

For one positive massive-scalar/Yukawa correction with shape `Y(q)=(1+q)e^{-q}`, `q=\mu_m r`, and radius ratio 100,

\[
C_Y(z)=\frac{Y(100z)}{Y(z)}
=e^{-99z}\frac{1+100z}{1+z}\le1.
\]

Hence a single monotonic Yukawa term cannot produce the required contrast of at least 96, independent of normalization; the massless limit does not rescue it, and making the Yukawa massive only worsens the contrast. The artifact also registers the nonlinear mass-to-force ambiguity (`sqrt(1.96)-1=0.4` rather than `0.96` in a deep-MOND reading); even that weaker requirement would need contrast 40, so the no-go is unchanged.

The rational profile

\[
\varepsilon_{\rm act}(r)=\frac{606}{625}\frac{r^2}{r^2+(100\,{\rm kpc})^2}
\]

is only an arithmetic existence witness: exactly `24/25=0.96` at 1 Mpc, exactly `6/625=0.0096` at 10 kpc, and `2.074144885206415×10^-19` at Saturn. It is **not** a proposed theory. A real candidate must derive the environmental trigger through a covariant invariant, not insert radius by hand. The symbol is written `\varepsilon_{\rm act}` here to avoid collision with the Novus hopping prediction `\epsilon_*`.

## 5. Canonical consequences

1. No interpolation family is promoted. The adopted-law slot remains **VACANT** under R16.
2. `a_0` remains an empirical input `[E]`, not a derived quantity.
3. A naive single-function `1/x` high-acceleration tail is incompatible with the stated Saturn ephemeris corridor; `1/x^2` or faster tails pass that monopole arithmetic by the tabulated margins. This is boundary arithmetic for a covariant sector, not a direct galaxy-law ruling.
4. Tensor luminality requires structural cancellation or screening, not merely small dimensionless couplings; the listed restrictions are sufficient routes, not necessary conditions.
5. Cluster closure requires sharply activated environmental screening with contrast floors 96 (galaxy ceiling) and `9.6×10^7` (Saturn); one monotonic Yukawa scalar is exactly insufficient.
6. The remaining frontier is completion and validation of the covariant candidate's screening sector: environmental invariant, quasistatic weak-field limit, full lensing/PPN potentials, external-field solution, ephemeris refit, cosmological background, and cluster realization. The artifact phrases this as an unidentified covariant action because it is corridor-only and cross-program; inside Res-Nova the AeST candidate exists mathematically, but the physical screening completion remains `[O]`.

## 6. Cross-program handoff, not Res-Nova canon

The same 2026-12-26 machine-checked round sharpened the Novus frontier in two neighboring lanes:

- Gate 1 (`/home/mega/Chyren/hood/artifacts/2026-12-26__devin__gate1-bi-duality-and-self-energy-regulator/`, 15/15; Lane A `/home/mega/Chyren/hood/artifacts/2026-12-26__devin__gate1-laneA-u1-unique-point/`, 12/12; addendum `/home/mega/Chyren/hood/artifacts/2026-12-26__devin__gate1-addendum-r0-equals-R/`, 8/8): closure is reduced to one geometric equation for `u=r_0/R`; `u=1` is a structural unique point but remains dynamically `[O]`.
- Gate 2 (`/home/mega/Chyren/hood/artifacts/2026-12-26__devin__gate2-center-holonomy-closure/`, 149/149; `/home/mega/Chyren/hood/artifacts/2026-12-26__devin__gate2b-distribution-and-representation/`, 16/16): closure is by specification, not derivation; sector N-ality/representation, center-class selector `k`, and flux distribution remain `[O]`.

Those are Novus-facing results. They do not alter Res-Nova canon by themselves. The program-wide frontier after this round is:

1. **Gate 1:** derive the geometric equation for `u=r_0/R`.
2. **Gate 2:** specify sector N-ality/representation and select the center class `k` (with flux distribution constrained or derived).
3. **Gate 3:** realize and validate covariant environmental screening inside the corridor mapped here.
