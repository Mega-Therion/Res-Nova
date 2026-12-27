# Gate 3 gravity corridor — verifier receipt

**Scope.** This is a corridor computation for any future covariant gravity law entering the presently **VACANT** galaxy-law slot. It does not fill the slot. `a0 = 1.2e-10 m s^-2` is an empirical input **[E]**, not a derived quantity. Under res-nova R1/R12, the Cassini/ephemeris calculation below gates a claimed high-acceleration/covariant solar-system sector; it is not, by itself, a kill of a low-acceleration galaxy interpolation law. R16 keeps the adopted-law slot vacant.

**Machine receipt.**
- Verifier: `/tmp/gate3_work/verify_gate3_gravity.py` — Python stdlib only.
- Run: `python3 /tmp/gate3_work/verify_gate3_gravity.py`
- Result: **exit 0**, **108/108 checks PASS, 0 fail**.
- Groups: low-a/BTFR **42/42**, Saturn/PPN **24/24**, GW170817 **13/13**, clusters **29/29**.
- Captured stdout: `/tmp/gate3_work/verify_gate3_gravity.out`.
- SHA256 verifier: `b68e900b25e947519db9f32b285209df0bae2282d3d210fa4a82863a26df5441`.
- SHA256 captured output: `b6b013899c7dc5f5607053a551823a3e783c43c249710b2d6909a6837f2970dc`.

---

## A. Low-acceleration galactic regime and BTFR **[D]**

Use the algebraic interpolating-law convention

\[
x\equiv \frac{g}{a_0},\qquad y\equiv \frac{g_N}{a_0},\qquad x\mu(x)=y .
\]

For a circular orbit, \(g=v^2/r\) and \(g_N=GM/r^2\), hence exactly

\[
\frac{v^4}{GMa_0}=\frac{g^2}{g_Na_0}=\frac{x^2}{y}=\frac{x}{\mu(x)}.
\]

Consequently the exact deep-limit statement is

\[
\mu(x)=x+o(x)\quad\Longrightarrow\quad v_f^4=GMa_0 .
\]

It is exact asymptotically, not at finite \(x\). The exact finite-\(x\) correction factors checked are:

| family | exact \(x/\mu(x)\) | leading correction \(x/\mu-1\) |
|---|---:|---:|
| \(\mu_{\rm simple}=x/(1+x)\) | \(1+x\) | \(x\) exactly |
| \(\mu_{\rm std}=x/\sqrt{1+x^2}\) | \(\sqrt{1+x^2}\) | \(x^2/2+O(x^4)\) |
| \(\mu_{\rm exp}=1-e^{-x}\) | \(x/(1-e^{-x})\) | \(x/2+x^2/12+O(x^4)\) |
| \(\mu_n=x/(1+x^n)^{1/n}\) | \((1+x^n)^{1/n}\) | \(x^n/n+O(x^{2n})\) |

At \(y=10^{-12}\), direct inversion of \(x\mu(x)=y\) gave:

| case | \(x\) root | \(v_f^4/(GMa_0)-1\) |
|---|---:|---:|
| simple / \(n=1\) | \(1.000000500000125\times10^{-6}\) | \(+1.0000004995\times10^{-6}\) |
| standard / \(n=2\) | \(1.000000000000250\times10^{-6}\) | \(+5.0004445029\times10^{-13}\) |
| exponential | \(1.000000250000073\times10^{-6}\) | \(+5.0000020835\times10^{-7}\) |
| \(n=3,4\) | \(9.999999999999997\times10^{-7}\) | numerically zero, \(-4.44\times10^{-16}\) |

All seven cases (three named families plus \(n=1,2,3,4\)) have unit deep-MOND coefficient and converge to the exact BTFR normalization.

---

## B. Saturn/high-acceleration corridor **[D] arithmetic; full PPN [O]**

Inputs: \(r_{\rm Sat}=9.54\,{\rm AU}\), \(M_\odot=1.98847\times10^{30}\,{\rm kg}\), \(G=6.67430\times10^{-11}\) SI. These give

\[
g_N=6.515941751649819\times10^{-5}\ {\rm m\,s^{-2}},\qquad
x_{\rm Sat}=g_N/a_0=542995.1459708182 .
\]

With \(\mu g=g_N\), the fractional anomalous acceleration is

\[
\delta\equiv\frac{g-g_N}{g_N}=\frac{1-\mu}{\mu}.
\]

For the \(n\)-family this is exact:

\[
\delta_n=(1+x^{-n})^{1/n}-1 .
\]

For the exponential family:

\[
\delta_{\rm exp}=\frac{1}{e^x-1}.
\]

A massless-Brans–Dicke-like force normalization \(\delta=\alpha_0^2\) would give the effective slip proxy

\[
|\gamma-1|_{\rm eff}=\frac{2\delta}{1+\delta}.
\]

This proxy is used only as a screening scale. It is **not** a derived PPN parameter for the missing covariant action.

| family at Saturn | \(\delta_g/g_N\) | Cassini proxy margin \(2.3\times10^{-5}/|\gamma-1|_{\rm eff}\) | Saturn ephemeris margin \(10^{-8}/\delta\) | verdict on naive high-x extrapolation |
|---|---:|---:|---:|---|
| \(n=1\), simple | \(1.841637089061091\times10^{-6}\) | \(6.244455678664\times\) | \(5.429951459708\times10^{-3}\) | **FAILS** ephemeris by \(184.163708906109\times\) |
| \(n=2\), standard | \(1.695813583901267\times10^{-12}\) | \(6.781405756618\times10^{6}\times\) | \(5.896874570962\times10^{3}\times\) | passes proxy by \(3.77\) dex |
| \(n=3\) | \(2.082048794832556\times10^{-18}\) | \(5.523405613039\times10^{12}\times\) | \(4.802961402643\times10^{9}\times\) | passes proxy |
| \(n=4\) | \(2.875783711348936\times10^{-24}\) | \(3.998909916144\times10^{18}\times\) | \(3.477312970560\times10^{15}\times\) | passes proxy |
| exponential | \(1/(e^x-1)>0\), \(\log_{10}\delta\simeq-235819.795595\) | enormous | enormous | passes proxy, mathematically nonzero |

The requested discriminant is reproduced: the \(1/x\) tail of \(\mu_{\rm simple}=n=1\) violates the \(10^{-8}\) Saturn ephemeris corridor, while the \(1/x^2\) tail of \(\mu_{\rm std}=n=2\) is \(1.696\times10^{-12}\) and clears that bound by \(5.90\times10^3\). Compared directly to \(2.3\times10^{-5}\) without the factor-of-two PPN proxy, all Cassini margins are larger by a factor of two; no pass/fail ordering changes.

**Boundary.** These are isolated-Sun monopole/force-ratio calculations. They do not compute the external-field quadrupole, a full PPN metric, ephemeris refit, lensing slip, or nested Milky-Way/Sun boundary solution. Those require the covariant action and remain **[O]**. Thus \(n\ge2\) passing here is necessary corridor arithmetic, not a solar-system validation.

---

## C. GW170817 tensor-speed gate **[D]**

In Horndeski conventions with \(X=-\tfrac12 g^{\mu\nu}\partial_\mu\phi\partial_\nu\phi\), the tensor quadratic action has

\[
\mathcal G_T=2\left[G_4-2XG_{4,X}
 -X(H\dot\phi\,G_{5,X}-G_{5,\phi})\right],
\]

\[
\mathcal F_T=2\left[G_4-X(\ddot\phi\,G_{5,X}+G_{5,\phi})\right],
\qquad c_T^2=\frac{\mathcal F_T}{\mathcal G_T}.
\]

If

\[
G_{4,X}=0,\qquad G_5=0
\]

(more weakly in the literature, \(G_5=\) constant), then \(\mathcal F_T=\mathcal G_T=2G_4\), so

\[
c_T^2=1
\]

identically, independent of the homogeneous background values. The verifier also uses a controlled counterexample with \(q=2XG_{4,X}/G_4=10^{-12}\); it gives

\[
\left|\frac{c_T}{c}-1\right|=5.00000000000375\times10^{-13},
\]

which is \(500\times\) the GW170817 bound.

For a disformal Jordan/Einstein relation

\[
\widetilde g_{\mu\nu}=A(\phi,X)g_{\mu\nu}
 +B(\phi,X)\partial_\mu\phi\,\partial_\nu\phi,
\]

on a homogeneous scalar background define

\[
u\equiv \frac{2BX}{A}=\frac{B\dot\phi^2}{A}.
\]

With photons on the Jordan cone and tensors on the Einstein cone, their relative speed obeys

\[
\frac{c_T^2}{c_\gamma^2}=\frac{A}{A-2BX}=\frac{1}{1-u},
\qquad
\frac{c_T}{c_\gamma}-1=(1-u)^{-1/2}-1.
\]

Thus \(B=0\) (or an exactly vanishing/screened \(u\)) is the structural luminal condition. For \(d=10^{-15}\), the exact allowed interval is

\[
u_{\min}=\frac{-2d+d^2}{(1-d)^2}
 =-2.000000000000003\times10^{-15},
\]

\[
u_{\max}=\frac{2d+d^2}{(1+d)^2}
 =+1.999999999999997\times10^{-15}.
\]

If \(|B|\sim1/M_{\rm Pl}^2\) and \(A\sim1\), this becomes the background-dependent tuning requirement

\[
\frac{|\dot\phi|}{M_{\rm Pl}^2}<4.472135955000\times10^{-8}.
\]

A Planck-suppressed nonzero \(B\) is therefore not excluded independently of the background, but it is not safe by dimensional suppression alone: \(u=10^{-12}\) violates by \(500\times\), \(u=10^{-6}\) by \(5.0\times10^8\times\), and \(u=0.1\) by \(5.4\times10^{13}\times\). Unless the action sets \(B=0\) identically or a screen/tuning keeps \(|u|<2\times10^{-15}\) in every relevant epoch, GW170817 kills the branch.

---

## D. Cluster residual corridor **[D] no-go for one Yukawa; physical realization [O]**

Interpret the stated pure-MOND cluster discrepancy \(R=1.96\) in the linear mass/force-normalization sense. The extra acceleration required at \(r_{\rm cl}=1\) Mpc is then

\[
\epsilon_{\rm cl}=R-1=0.96
\]

relative to the pure-MOND baseline. This linear normalization is deliberately conservative: \(R\) is a mass ratio, whereas the needed quantity is an acceleration ratio. In the deep-MOND limit \(g\propto\sqrt{M}\), the corresponding fraction would only be \(\sqrt{R}-1=0.4\). For the explicit \(n=2\) algebraic reference, \(y=x^2/\sqrt{1+x^2}\) is inverted exactly through \(z=x^2\), \(z^2-y^2z-y^2=0\); multiplying the source by \(R\) at baseline \(x=1,2,3\) requires fractional extra accelerations \(0.626828101299533\), \(0.818159124484126\), and \(0.888171849778383\), respectively. The conversion is therefore model- and baseline-dependent, but even the lowest alternative (\(0.4\)) requires cluster/galaxy contrast \(40>1\), so the Yukawa obstruction below is unaffected. The other corridor ceilings are

\[
\epsilon(10\,{\rm kpc})<10^{-2},\qquad
\epsilon(9.54\,{\rm AU})<10^{-8}.
\]

Therefore any screening kernel \(S\) must supply at least the contrasts

\[
\frac{S(1\,{\rm Mpc})}{S(10\,{\rm kpc})}\ge\frac{0.96}{0.01}=96,
\qquad
\frac{S(1\,{\rm Mpc})}{S({\rm Saturn})}\ge\frac{0.96}{10^{-8}}=9.6\times10^7.
\]

For a single positive massive-scalar/Yukawa correction, the static point-source force shape relative to its zero-range normalization is

\[
Y(q)=(1+q)e^{-q},\qquad q=\mu_m r,
\]

so \(\epsilon_Y(r)=\alpha Y(\mu_m r)\). Since \(r_{\rm cl}/r_{\rm gal}=100\), put \(z=\mu_m r_{\rm gal}\). The required cluster/galaxy contrast would be

\[
C_Y(z)=\frac{Y(100z)}{Y(z)}
=e^{-99z}\frac{1+100z}{1+z}\ge96.
\]

But with \(L(z)=\ln C_Y(z)\),

\[
L(z)=-99z+\ln(1+100z)-\ln(1+z),\qquad L'(0)=0,
\]

and

\[
L''(z)=\frac{1}{(1+z)^2}-\frac{10000}{(1+100z)^2}
=\frac{-9999-19800z}{(1+z)^2(1+100z)^2}<0
\quad(z\ge0).
\]

Hence \(C_Y(z)\le C_Y(0)=1\). A single monotonic Yukawa term is short of the required contrast by at least \(96\times\), independent of its normalization \(\alpha\) and before the Saturn constraint is even imposed. **A massless limit does not rescue it; massive Yukawa only makes the contrast worse.** This is an exact corridor obstruction to a simple \(\mu_m^2\Phi\) massive-scalar repair, not a no-go theorem for every density-, curvature-, or environment-dependent screen.

The constraints are logically satisfiable by a steep activation profile. As a minimal arithmetic witness — explicitly **not** a proposed covariant theory — the verifier uses

\[
\epsilon_*(r)=\frac{606}{625}\,
 \frac{r^2}{r^2+(100\,{\rm kpc})^2}.
\]

Then exactly,

\[
\epsilon_*(1\,{\rm Mpc})
=\frac{606}{625}\frac{100}{101}
=\frac{24}{25}=0.96,
\]

\[
\epsilon_*(10\,{\rm kpc})
=\frac{606}{625}\frac{1}{101}
=\frac{6}{625}=0.0096<0.01,
\]

and numerically

\[
\epsilon_*(9.54\,{\rm AU})=2.074144885206415\times10^{-19},
\]

which is below \(10^{-8}\) by \(4.821263968262\times10^{10}\times\). Its cluster/galaxy shape contrast is exactly \(100>96\). For the geometrically centered logistic family \(r^k/(r^k+r_0^k)\), \(r_0=\sqrt{(10\,{\rm kpc})(1\,{\rm Mpc})}=100\) kpc, the minimum steepness is

\[
k_{\min}=\frac{2\ln 96}{\ln 100}=1.9822712330395684;
\]

the witness uses \(k=2\).

**Physical meaning of the witness.** It only prices the required activation sharpness. A real candidate must derive the environmental trigger, not insert radius by hand. Since cluster accelerations \(a\sim a_0\)–\(3a_0\) can overlap galaxy-scale accelerations, a pure function of \(x=g/a_0\) is not obviously sufficient; density, curvature, topology, large-scale environment, or another covariant invariant must separate the regimes. That mechanism is **[O]**.

---

## Corridor verdict

**[D] what is now numerically fixed**

1. Every tested interpolation family has the correct unit deep-MOND coefficient and the exact asymptotic BTFR normalization \(v_f^4=GMa_0\).
2. A naive single-function high-\(x\) tail \(1/x\) is incompatible with the stated Saturn ephemeris corridor; tails falling as \(1/x^2\) or faster pass that monopole arithmetic by large margins.
3. Tensor luminality is exact only under the structural Horndeski/disformal restrictions: \(G_{4,X}=0\), \(G_5=0\) (or constant), and vanishing/screened disformal \(u\).
4. One monotonic Yukawa scalar cannot produce the required cluster-versus-galaxy contrast. Any cluster closure needs sharply activated environmental screening with contrast floors \(96\) (galaxy) and \(9.6\times10^7\) (Saturn).

**[O] what remains open**

- The adopted galaxy-law slot is still vacant; no family is promoted.
- \(a_0\) remains an empirical input **[E]**.
- The unique covariant action, its quasistatic weak-field limit, lensing/PPN potentials, external-field quadrupole, nested solar-system solution, cosmological background, and cluster screening mechanism remain open.
- The logistic cluster profile is an arithmetic existence witness only, not a proposed physics model.

**Final receipt:** fresh run after the final verifier edits: exit **0**, **108/108 checks PASS**.
