import ChyrenLogic.QeffDimension
import ChyrenLogic.MuProjection
-- import ChyrenLogic.YettParadigm   -- QUARANTINED [BLK-1264]: placeholder axioms at lines 41-54 without proofs; file retained intact on disk per BLK-1253.
import ChyrenLogic.SovereignConfinement
import ChyrenLogic.SovereignRegularity
-- import ChyrenLogic.YangMillsMeters   -- SUPERSEDED SUBSTRATE: targets V_240(R^58000),
--   the big-dimension Stiefel frame that reference_triality_supersedes_bigdim (memory)
--   records as retired in favor of Cartan Triality on V_2(R^3). Fixing this file's
--   syntax would make a retired hypothesis compile, not resurrect real math.
import ChyrenLogic.ITActionClosure
import ChyrenLogic.HedgehogSoldering
import ChyrenLogic.Basic
import ChyrenLogic.DeSitterExtremal
import ChyrenLogic.Fidelity_Theta_Proof
import ChyrenLogic.HolonomyCasimirCode
import ChyrenLogic.MuSimpleIdentities
import ChyrenLogic.SOConnectivity
import ChyrenLogic.SecondOrderTorsionEntropy
import ChyrenLogic.StiefelProjector
import ChyrenLogic.LeptonNodalIndex
import ChyrenLogic.TorsionfulModularHamiltonian
import ChyrenLogic._ax_deco
-- import ChyrenLogic.AQUAL   -- candidate: 01_Bob_Packages/archive_previous_iterations/2026-08-03_resubmission/
import ChyrenLogic.Threshold
import ChyrenLogic.Phase
import ChyrenLogic.Stiefel
-- import ChyrenLogic.E8Roots   -- candidate: 02_Documents/ars_magna_2026-07-10/formal_lean/
import ChyrenLogic.Ordering
import ChyrenLogic.SpectralGap
-- import ChyrenLogic.StiefelSpectralGap   -- SUPERSEDED SUBSTRATE. Stays excluded.
--   Hardcodes StiefelManifold 240 58000 (lines 260, 364, 370) -- the retired
--   big-dimension frame, not the current Cartan Triality V_2(R^3) substrate.
--   The file's own header (lines 16-17) says so. Exclusion rests on SUBSTRATE
--   alone and the decision is unchanged.
--
--   UPDATE 2026-08-29: the "15+ Mathlib-version-skew errors" this note used to
--   cite are gone -- the file was repaired and now builds clean (32 errors -> 0,
--   2620 jobs, 0 sorry, 21 theorems, 1 declared axiom). That does NOT reinstate
--   it: compiling is not currency, and the substrate is still retired.
--   The repair was worth doing for what it exposed, not for the file:
--     * yettragrammaton_g_val asserted 0.9539/0.7 > 1.363. The value is
--       1.3627142857..., so the theorem was FALSE. kappa/theta is a LIVE
--       constant, and YangMillsMeters.lean:50 already used the correct > 1.362
--       -- this file was the outlier. Corrected.
--     * spectral_gap_pos_iff was unprovable as stated (built an RYHamiltonian
--       from a merely-Hermitian matrix, which is not positive semidefinite).
--     * Two theorems compared `eigenvalues` at 0,1 while spectral_gap is defined
--       by `eigenvalues₀` at n-2,n-1 -- and SpectralGap.lean:39-43 records that
--       `eigenvalues` is reindexed by an arbitrary equivalence, so it is not
--       order-preserving. Those hypotheses were not about the lowest eigenvalues.
--   Nothing could have found these by reading; only the compiler could.
-- import ChyrenLogic.stiefel_manifold
import ChyrenLogic.Decoherence
-- import ChyrenLogic.InformationContinuity
-- import ChyrenLogic.AccretionCollar
-- import ChyrenLogic.AccretionKinematics
-- import ChyrenLogic.AccretionLuminosity
-- import ChyrenLogic.Unification
-- import ChyrenLogic.Quantum
-- import ChyrenLogic.Macro
-- import ChyrenLogic.Evolution
-- import ChyrenLogic.ChyrenMaster   -- candidate: 07_Domain_Tiers_and_Data/Datasets/research/ChyrenLogic/
-- import ChyrenLogic.NodalCollar   -- candidate: 02_Documents/ars_magna_2026-07-10/formal_lean/
-- import ChyrenLogic.QEDVertexCollar
-- import ChyrenLogic.CollarMeasure
-- import ChyrenLogic.CollarMeasureSpace
-- import ChyrenLogic.CollarFiniteness
-- import ChyrenLogic.CollarIntegral   -- candidate: 07_Domain_Tiers_and_Data/Datasets/research/ChyrenLogic/
-- import ChyrenLogic.FeynmanCollar
-- import ChyrenLogic.WardCollar   -- candidate: 07_Domain_Tiers_and_Data/Datasets/research/ChyrenLogic/

/-!
## Modules present but not buildable, or excluded on purpose

`YangMillsMeters` and `StiefelSpectralGap` are excluded not because they fail
to compile on a technicality, but because their content targets
`StiefelManifold 240 58000` — the big-dimension Stiefel frame that
`reference_triality_supersedes_bigdim` (memory) records as superseded by
Cartan Triality on `V_2(R^3)`. Fixing their syntax would make a retired
hypothesis compile, which is not evidence of anything current.

`SecondOrderTorsionEntropy`, `TorsionfulModularHamiltonian`, and `_ax_deco`
were previously broken (Lean-reserved `λ` used as a variable name; two
genuinely false/underdetermined theorem statements; a stale namespace
reference) and are now fixed and importing cleanly — see git history on this
file for the fix commits.

`YettParadigm` is quarantined (`-- import ChyrenLogic.YettParadigm`) per BLK-1264
because lines 41–54 declare unproved placeholder axioms (`sorry`/`axiom`
scaffolding). Per BLK-1253, `ChyrenLogic/YettParadigm.lean` stays intact on
disk rather than being deleted, while excluded from live `ChyrenLogic` exports
until its claims are proved from primitives.

This is the difference between "N files are in the directory" and "the
library builds". Only the second is evidence about anything.
-/

/-!
## Quarantined imports

The commented-out imports above (other than `YangMillsMeters` and
`StiefelSpectralGap`, explained above) were imported by this root but **no
file for them exists in `ChyrenLogic/`**, so `lake build ChyrenLogic` failed
outright with `no such file or directory`. A root that cannot build is not a
library; it is a promise the directory does not keep.

They are commented out rather than deleted, and rather than being
back-filled from wherever a file of the same name happens to sit. Copies
exist elsewhere in the tree, but almost all of them are in archive or
superseded locations (`archive_previous_iterations/`, `ars_magna_2026-07-10/`,
`07_Domain_Tiers_and_Data/`), and pulling those in would import dead corpus
into a live library on the strength of a filename match.

`MuProjection` was the one exception — it exists in the **published**
Res-Nova artifact (`Res_Nova_Monograph/05_lean_formalization/`) — so it was
restored.

To reinstate any of the rest: confirm the source is current work, copy the
file into `ChyrenLogic/`, uncomment its import, and rebuild.
-/
