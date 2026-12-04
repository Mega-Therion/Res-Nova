# Carrier candidate analysis — BLK-1930 `[O]` item

Date: 2026-12-04. Author: Devin. Status: analysis note `[I]`/design note — **no theorem is proved or claimed here**. Feeds the open item "physical carrier identification" in `BalancedArithmeticValuation.lean` and `manuscripts/2026-12-04-balanced-arithmetic/balanced_arithmetic.tex` §"Non-claims and open ledger".

Block discussion: BLK-2022 (posed to Muse and Grok; responses pending).

## 1. What a carrier must satisfy (the proved slot map)

From `05_lean_formalization/BalancedArithmeticValuation.lean` (33 theorems, all `[P]` over an arbitrary commutative domain `R`) and `BalancedArithmetic.lean` (26 theorems):

| Slot | Proved fact | What the carrier needs |
|---|---|---|
| Base ring | `R` commutative domain; `k = ZMod 2` gives `#k[[X]] = 𝔠` vs `#(Nat →₀ k) = ℵ₀` | a coefficient structure with genuine additive/multiplicative law |
| Station | `PowerSeries.order` is a valuation; `order_mul`: stations add under multiplication; packaged as `orderHom : R[[X]] →* Multiplicative ℕ∞` | a countable discrete "depth" index with `order(fg) = order f + order g` |
| Resolution | `constantCoeff` is a ring hom `R[[X]] →+* R`, kernel = `(X)` = `{f : 1 ≤ order f}` | a forgetful many-to-one map "interior → boundary", priced by `τ` |
| State layer | constants `↔ ZMod 3` via `tritDigit`; `balAdd` = literal `F₃` addition; retract (`constantCoeff` retraction, `C` section) | a 3-element held-state group law `{−1, 0, +1}` with `0` = held identity |
| Bounded counter | `PowerSeries.trunc n`, faithful below cutoff; quotient `R[[X]]/(X^N)` nilpotent (`X^N = 0`) | finite-horizon observability with an exact information-loss floor |
| Tropical law | `min_order_le_order_add`, `order_add_of_order_ne`: addition obeys `min` on stations | interference/superposition where the *lower*-station term wins |
| Cardinality split | countable syntax (polynomials `ℕ →₀ k`) vs continuum semantics (full series) | finitely-describable rules generating continuum-many states |
| `[O]` remainders | μ₁₂-grading on monomials; τ closed form; dynamics beyond bookkeeping | — |

A candidate "is" the carrier only if a state space of that system can be *identified* with (or faithfully embedded in) such an `R[[X]]` — not merely resemble it.

## 2. Candidates scored against the slot map

### 2.1 Water / H₂O phases (the manuscript sketch `[I]`)

- Fit: three held macrostates (ice/liquid/vapor) ↔ trit layer; macrostate ensembles ↔ series interior; resolution "which phase?" ↔ `constantCoeff`. Phase entropy ↔ `τ` (Boltzmann–Gibbs = Shannon of macrostate distribution, `[C]`).
- Break: molecular configuration space is continuum *from the start* — positions and momenta are reals. There is no countable-syntax/continuum-semantics *split*; the split is the whole space. Unless microstates are discretized (lattice gas), the cardinality slot fails.
- Verdict: good *interpretation* of held states, weak as literal carrier. Keeps its place as the motivating image only.

### 2.2 Energy (rejected at the prompt)

- Energy is a scalar observable, not a ring; no coefficient structure, no countable/continuum split, no station index. Confirmed rejection — it belongs to the dynamics rung, which the ledger already marks open.

### 2.3 String theory / M-theory (Block probe BLK-2022)

- What rhymes: brane charges form a **countable** lattice (K-theory of a finite CW complex is finitely generated); RR field *configurations* are continuum (differential K-theory / forms). That is a genuine countable/continuum separation — but it is a separation of *charge vs field*, not *syntax vs semantics of one state space*.
- String observables are formal power series in `g_s` and Kähler moduli; genus plays the role of grading; the divergent-asymptotic-series pathology rhymes with the proved `ℵ₀`/`𝔠` split (trans-series/Borel completion = continuum side closing over countable data).
- What breaks: the series lives in the **observables/amplitudes**, not the state carrier. String/M-theory state spaces are Fock spaces / C*-algebras; K-theory classifies charges and is not `R[[X]]`; no known M-theory structure puts an `X`-adic valuation on states themselves.
- Verdict: **not a carrier candidate as stated**; strong candidate for the rung *above* bookkeeping — a charge-ring (`K`-theory) + amplitude-series (genus grading) reading of the same slot map. Pending Muse/Grok weigh-in (BLK-2022).

### 2.4 Discrete local-rule systems: CA / lattice gas / lattice gauge (new candidate class)

This is the class the slot map most naturally selects, and it was not previously on the candidate list:

- **Countable syntax → continuum semantics, literally**: configurations of a 1D CA over a finite alphabet on `ℤ` form `{0,…,q−1}^ℤ` — continuum-many — while every *finite patch* and every *finite rule table* is countable. Finite-rule/continuum-configuration is exactly the proved split, with polynomials ↔ finite patches and series ↔ full configurations.
- **Trit layer**: a 3-state (or `Z/3`-valued) local alphabet realizes `balAdd = F₃` addition natively; held `0` = the identity configuration patch.
- **Station ↔ causal depth**: CA generation `n` gives a filtration — `F_n` = states determined by the first `n` update layers. Truncating the series at degree `< N` is *literally* simulating `N` generations; the quotient `X^N = 0` is the finite-horizon memory floor. `constantCoeff` = "keep only the initial condition" — resolution that forgets all dynamics, priced by how much history is discarded (`τ` ↔ entropy of the forgotten tail).
- **Tropical min-law**: CA superposition isn't linear, but the *order* of first disagreement between two configurations propagates at finite speed — the lower-depth term dominates observables until the fronts meet. This is the closest physical image of `min_order_le_order_add` found so far `[I]` — needs checking, not claiming.
- **μ₁₂-grading**: 12-site rings / 12-fold symmetric lattices are standard CA/gauge substrates; a `μ₁₂` action on monomials could act as spatial rotation on the lattice `[I]`.
- **Water connection**: a lattice gas *is* water made discrete — ice/liquid/vapor are literally the standard lattice-gas phases. The manuscript sketch survives, upgraded: H₂O becomes the *name* of the CA/lattice-gas model, not a continuum molecular gas.
- Breaks / honest costs: (a) the X-adic valuation is algebraic (`order(fg) = order f + order g` under *multiplication*); CA composition gives a *semigroup* law on time, and spatial composition is not multiplication of series — the ring structure on configurations is not obvious and may need to be *imposed* (e.g., configurations as formal sums of local patterns, making the configuration space itself `R[[X]]`-shaped by construction rather than discovered). (b) `τ` closed form and all dynamics remain `[O]` regardless.

### 2.5 Information Tension / TTEY substrate (RY's drive, unprobed)

- The tension-network state space has not been formalized; if its states are networks/graphs with discrete tension values, the same countable-rules/continuum-configurations split may apply. Listed for completeness — needs RY input on what the tension state space actually is.

## 3. Synthesis

The slot map does not select a *substance*; it selects a **type**: a system whose states are generated by countable local rules from a finite local alphabet, observed through finite-horizon truncations, with a forgetful resolution to a finite held-state group. Water fails the cardinality slot as a continuum gas but survives as a lattice gas. M-theory supplies the charge/amplitude rhyme but not the state carrier. The strongest current candidate class is **discrete local-rule systems with `Z/3`-valued local states** — where `R[[X]]` is not metaphor but a candidate *construction*: configurations = formal series over local patterns, `X` = generation depth, truncation = finite-horizon simulation, `constantCoeff` = initial-condition readout.

Proposed next rung (if RY approves): formalize the *candidate construction* — not a claim that a physical system is `R[[X]]`, but the theorem that a CA/lattice-gas configuration space built as formal series over local patterns satisfies the same slot map (order, resolution kernel, truncation faithfulness, `F₃` constant layer). That converts `[O]` "physical carrier identification" into the sharper `[O]` "does the construction's dynamics match any named physical system" — the same move the valuation template made for bookkeeping.

## 4. Epistemic ledger

- `[P]`: all slot-map facts in §1 (Lean-verified, gate `verify_all_proofs.sh` RESULT: PASS, 199/199 targets, 2026-12-04).
- `[C]`: K-theory finite generation for finite CW; Boltzmann–Gibbs = Shannon of macrostate distribution.
- `[I]`: water-phase reading; CA tropical-law image; μ₁₂-as-lattice-symmetry; lattice-gas = discrete water.
- `[O]`: physical carrier identification; μ₁₂-grading; τ closed form; whether any candidate's *dynamics* matches the bookkeeping; whether the charge-ring/amplitude-series split (BLK-2022) is the correct refinement of the slot map.
