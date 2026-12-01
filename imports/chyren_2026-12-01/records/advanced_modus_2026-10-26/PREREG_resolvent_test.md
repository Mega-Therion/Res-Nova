# Pre-registration (written BEFORE any matching): Neumann-series / resolvent reading of kappa  [O]

Date 2026-10-26. Source idea: radiosity video (u = e + Ku => u = (I-K)^-1 e, converges iff spectral radius < 1).

## Claim under test
"If repeated holds act as an operator K with spectral radius kappa = 0.9539 (canonical, theta = 0.7;
the 0.9561 'lock' value is rejected 2026-09-26 and not used), the resummed response has gain
G1 = 1/(1-kappa) = 21.70 or G2 = 1/(1-kappa^2) = 11.11."

## Pre-registered rules
1. A match counts only if a corpus quantity is DEFINED as a sum of repeated applications of one named
   operator, with spectral radius computed (not assumed) -- never because a number lands near 21.70/11.11.
2. Look-elsewhere: with +-1% windows around two targets and a log-uniform prior on [1e-2, 1e3],
   chance per dimensionless number = 0.35%; for 9 numbers 3%, for 50 numbers 16%. A 1% coincidence among
   many canonical numbers is therefore not evidence.
3. Failure condition: no operator is identified => claim is [O]-unsupported, parked, not "tested".

## Result (recorded after)
- Scanned the canonical band table (gamma 3.414, silver 2.414, x 3.264, eta_ceiling 1.899, eta_floor 0.881,
  kappa_locked 0.956): none within 1% of 11.11 or 21.70 (nearest relative miss 69%).
- Structural finding that settles it: kappa is a STATIONARY PROBABILITY (survival of an OR of two Bernoulli
  channels, D26 step 3), not an eigenvalue of any transition operator. The Neumann gain needs the operator's
  spectral radius. In the Markov model of idea 1 the operator is the chain's persistence lambda (second
  eigenvalue), giving integrated autocorrelation time tau = (1+lambda)/(1-lambda): chiral 2.99 vs vector 4.00
  at lambda = 0.6, theta = 0.7 (d28_markov.py).
- Verdict: claim as stated REFUTED (category error: probability vs eigenvalue). The surviving, testable
  object is lambda / tau from idea 1, not 1/(1-kappa).
