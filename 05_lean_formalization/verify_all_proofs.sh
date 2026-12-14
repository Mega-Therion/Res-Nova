#!/usr/bin/env bash
# Res-Nova formal proof suite — one-command verification.
#
#   ./verify_all_proofs.sh
#
# Exits 0 only if every declared target elaborates with a zero exit status, no
# `sorry`, and no axioms beyond Lean's three standard ones (propext,
# Classical.choice, Quot.sound).
#
# Success criterion (revised 2026-08-16):
#   * The target list is EXPLICIT and is cross-checked against `lakefile.lean`
#     roots, so a new .lean file cannot silently join or leave the gate.
#   * Lean's actual per-target exit status is authoritative. Previously the gate
#     grepped stdout for "error:", which both misses non-zero exits that print no
#     such line and fires on the substring appearing in unrelated output.
#   * `grep '^axiom '` is retained but is NOT treated as sufficient. Assumptions
#     in this suite are carried as typeclass fields, structure fields, and
#     theorem hypotheses, which that grep cannot see. See THEORY_ASSUMPTION_AUDIT.md.
#     Do not describe a green run here as "zero unproven assumptions".
#
# Last recorded green run: all 17 targets, exit 0, on commit 109d38b under
# Lean v4.33.0-rc1 and Mathlib 5eec30bc. Transcript, per-target exit codes and
# checksums: VERIFICATION_RUN_003/01_lean/.
#
# That run used a Mathlib checkout that was already present in .lake/packages.
# Reproducing it on a machine with no pre-existing Mathlib (`lake exe cache
# get` from a fresh clone) is open problem O6 and is not claimed here.
set -uo pipefail
cd "$(dirname "$0")"

LAKE="${LAKE:-$HOME/.elan/bin/lake}"
STD_AXIOMS='propext|Classical.choice|Quot.sound'

# Explicit target list. Must equal the `roots` in lakefile.lean.
TARGETS=(
  PostulateReduction.lean \
  MuTermDiscreteSymmetry.lean \
  EquipartitionRestEnergy.lean \
  FirstRungFinite.lean \
  FirstRungTension.lean \
  FirstRungTensionMax.lean \
  FirstRungGateChoice.lean \
  SMGaugeFromSU5.lean \
  AGLPIndex.lean \
  ITTProgramLemmas.lean \
  AqualDispersionLandmarks.lean \
  CovariantDualScalarSeesaw.lean \
  ITT_Definitions.lean \
  ITT_Lensing.lean \
  RebuildSheet01.lean \
  ShadowLadderStreams.lean \
  TraceWindowChirality.lean \
  ThreeBridges.lean \
  SON_Casimir.lean \
  GeometrodynamicaFormal.lean \
  ThetaFixedPoint.lean \
  ChiralMirror.lean \
  TriScaleDynamicalFractal.lean \
  AQUALWeakForm.lean \
  AQUALFirstVariation.lean \
  AQUALFluxAdditivity.lean \
  GalaxyLawInverse.lean \
  MasterEquationSpec.lean \
  DoubletTripletSplit.lean \
  E6LightSlots.lean \
  E6TwentySevenSU5.lean \
  HyperchargeMatch.lean \
  KahlerPoint.lean \
  PancharatnamWindow.lean \
  SchoenBundle.lean \
  ThreeLabels.lean \
  BinaryTetrahedral.lean \
  TetrahedralQuotient.lean \
  TetrahedralAction.lean \
  TetrahedralEvenness.lean \
  FiniteSU2Envelope.lean \
  SU2MatrixEnvelope.lean \
  SU2CarrierRungs.lean \
  SU2FiniteFaithfulness.lean \
  PillarII_SecularRootQEC.lean \
  AXIOMS_V2.lean
  CartanTrialityGenerations.lean
  ChiralCellularDuality.lean
  ChiralCrackSketch.lean
  ChiralResidue.lean
  ChiralPartner.lean
  ChiralHolonomyOrientation.lean
  MobiusHolonomy.lean
  ScrewHolonomy.lean
  ScrewHandedness.lean
  Holocentricity.lean
  CeilingSeparation.lean
  DriftConeDuality.lean
  GenerationCycleChirality.lean
  CosmologicalSector.lean
  CovariantCompletion.lean
  DeSitterExtremal.lean
  DualChannelDerivation.lean
  GODActionKinematics.lean
  GenerationIndex.lean
  DiagonalConeIndex.lean
  Hamilgrangian.lean
  HorizonScale.lean
  HorizonCircle.lean
  RapidityNotForced.lean
  DescentPegs.lean
  ResponseMarks.lean
  CoherenceCone.lean
  GraphCurvature.lean
  PoincareAddition.lean
  ExchangeStep.lean
  PoincareStress.lean
  LatitudeNotTheStress.lean
  GapSignSelection.lean
  RegisteredRatioReceipt.lean
  CornerCharge.lean
  TraceAnomaly.lean
  ConicalCasimir.lean
  SameTwoPi.lean
  DynamicalWaveSpeed.lean
  AetherShear.lean
  HostParent.lean
  TidalAction.lean
  JunctionBit.lean
  ITActionClosure.lean
  MuProjection.lean
  MuStdUniqueness.lean
  MuStdDuality.lean
  MuNDuality.lean
  SZStdEmbedding.lean
  AeSTTotalScalarCorrespondence.lean
  GateHolonomySusceptibility.lean
  MuStdSelection.lean
  MuStdFoundations.lean
  MasterEquationCore.lean
  AQUALWeakFormDraft.lean
  AeSTStealthSector.lean
  PPNLimitsStd.lean
  LambdaSBound.lean
  PrecessionBound.lean
  CoshCosmology.lean
  PPNLimits.lean
  PillarIV_AntiDriftGate.lean
  PrintAxioms.lean
  PrintAxiomsD8.lean
  RamanujanGapDerivation.lean
  RamanujanModularBounds.lean
  RelativisticStability.lean
  RapidityEquipartition.lean
  SOCasimirGenuine.lean
  SovereignSpinCeiling.lean
  SkordisZlosnikEmbedding.lean
  SovereignSemiotics.lean
  TensorSpeed.lean
  TrialityFixedSubalgebra.lean \
  TrialityG2.lean \
  YettParadigm.lean \
  LeptonMassCollar.lean \
  YangMillsCasimirBound.lean \
  RiemannSpectralExpander.lean \
  StiefelLaplaceEigenvalue.lean
  QuarkMassLadder.lean
  InitialAlgebraExecution.lean
  ListInitialAlgebra.lean
  BinaryPrefixBasis.lean
  E8Roots.lean
  E8Branching.lean
  OctonionHopfShells.lean
  AeSTWeakFieldCondensate.lean
  AeSTHamiltonianLegendre.lean
  AeSTParameterizedNormalization.lean
  CassiniSymmetronWindow.lean
  AeSTVectorNoetherResidual.lean
  AeSTDiffeomorphismNoether.lean
  StringTheoryBridge.lean
  Wave3BBNAndSpinCCP2Bounds.lean
  ModelIdentity.lean
  ModelIdentityBindings.lean
  CP2SpincIndex.lean
  NoetherScoping.lean
  PostulateRAnalyticNoGo.lean
  SingleMetricSlipCancellation.lean
  CoupledAeSTStabilityBounds.lean
  EuclidWeakLensingTheory.lean
  BandCircle.lean
  SovereignConstants.lean
  BernoulliLegendreShell.lean
  RimOffset.lean
  IharaGraphRH.lean
  UnifiedSpineGaps.lean
  HillVortexCore.lean
  DispersionQuadrature.lean
  ToeplitzYWRDual.lean
  AeSTCurlVortexBalance.lean
  FataMorganaKTRisk.lean
  Nu6AndR3ScreeningBounds.lean
  GKSLMinimaxBridge.lean
  LensingMetricGeometry.lean
  ExpanderQuantumChannel.lean
  OrbifoldUCPBridge.lean
  MestreNagaoConcentration.lean \
  MeasureConcentrationRungs.lean \
  SphericalCapConcentration.lean
  ExpanderTomographyBridge.lean
  SymplecticSpinGlassBridge.lean
  CategoryChaosCopulaBridge.lean
  FirstRungOrder.lean
  ChiralityOneUp.lean
  BalancedArithmetic.lean
  BalancedArithmeticValuation.lean
  HeldOddsMu.lean
  HeldOddsMuStd.lean
  ChiralFisherPotential.lean
  DeSitterGudermannianBridge.lean
  PoincareStep.lean
  HeldResolutionOdds.lean
  TritInclusionExclusion.lean
  InclusionExclusionInverse.lean
  HeldOddsFixedPoint.lean
  LegendreRoundTrip.lean
  ZetaRoundTripWall.lean
  InvertSieveUnique.lean
  ApproximateTritSieve.lean
  MandelbrotBoundary.lean
  BenfordDigitHypothesis.lean
  CellularAutomatonCarrier.lean
  Basic.lean
  ChiralRepetitionCode.lean
  ConsonantalSubshift.lean
  Decoherence.lean
  Fidelity_Theta_Proof.lean
  Gods.lean
  HBK_SelfAdjoint.lean
  HedgehogSoldering.lean
  HolonomyCasimirCode.lean
  HopfThales.lean
  JacobianLadder.lean
  MuSimpleIdentities.lean
  Ordering.lean
  P_vs_NP_HolonomyNoGo.lean
  P_vs_NP_v6_InterfaceAudit.lean
  PerfectSO.lean
  Phase.lean
  PostulateLayer.lean
  Problem01_Stiefel_Holonomy.lean
  Problem02_Lindblad_SpectralGap.lean
  QeffDimension.lean
  QuartetHypercomplexOperators.lean
  RamanujanAcoustics.lean
  SecondOrderTorsionEntropy.lean
  SpectralGap.lean
  StiefelProjector.lean
  T14Constructor.lean
  ThreeWallCorridor.lean
  ThreeWallCorridorBound.lean
  ThreeWallCorridorConstructor.lean
  ThetaStar.lean
  Threshold.lean
  TorsionfulModularHamiltonian.lean
  WindingW.lean
  ax_GenerationIndex.lean
  yang_mills_sovereign.lean
  ChyrenLogic/Basic.lean
  ChyrenLogic/Decoherence.lean
  ChyrenLogic/Fidelity_Theta_Proof.lean
  ChyrenLogic/HedgehogSoldering.lean
  ChyrenLogic/HolonomyCasimirCode.lean
  ChyrenLogic/LeptonNodalIndex.lean
  ChyrenLogic/MuSimpleIdentities.lean
  ChyrenLogic/Ordering.lean
  ChyrenLogic/Phase.lean
  ChyrenLogic/QeffDimension.lean
  ChyrenLogic/RYTT_Primitives.lean
  ChyrenLogic/SOConnectivity.lean
  ChyrenLogic/SecondOrderTorsionEntropy.lean
  ChyrenLogic/SovereignConfinement.lean
  ChyrenLogic/SpectralGap.lean
  ChyrenLogic/Stiefel.lean
  ChyrenLogic/StiefelProjector.lean
  ChyrenLogic/T14Constructor.lean
  ChyrenLogic/TensionProof.lean
  ChyrenLogic/ThetaStar.lean
  ChyrenLogic/Threshold.lean
  ChyrenLogic/TorsionfulModularHamiltonian.lean
  AeSTADMGRKernel.lean
  AeSTAcalOrnamentRemainder.lean
  AeSTAppendixBAcalAChiSector.lean
  AeSTAppendixBAcalAKinetic.lean
  AeSTAppendixBAcalIAj.lean
  AeSTAppendixBAcalIPhi.lean
  AeSTAppendixBAcalQChiSector.lean
  AeSTAppendixBAcalQMomentum.lean
  AeSTAppendixBAcalTranscription.lean
  AeSTAppendixBBcalPi.lean
  AeSTAppendixBBcalPiI.lean
  AeSTAppendixBChiSectorWall.lean
  AeSTAppendixBCurvedInventoryWall.lean
  AeSTAppendixBEmbedConstruction.lean
  AeSTAppendixBFactorizations.lean
  AeSTAppendixBMinkowskiAcalJoint.lean
  AeSTAppendixBMomKinInventory.lean
  AeSTAppendixBXiCDefs.lean
  AeSTBSZ77CoefficientTranscription.lean
  AeSTBSZ77Inventory.lean
  AeSTBSZ77JointEightFreeze.lean
  AeSTBSZ77MinkowskiDepth.lean
  AeSTBSZ77MinkowskiFullCount.lean
  AeSTBSZ77SimultaneousMinkowski.lean
  AeSTBSZ77TermByTermLedger.lean
  AeSTBSZ77bMinkowskiSeal.lean
  AeSTBSZ77bSchematicDepth.lean
  AeSTBSZ77bdJointMinkowski.lean
  AeSTBSZ77dMinkowskiSeal.lean
  AeSTBSZ77fFluxConservation.lean
  AeSTBSZ77fMinkowskiSeal.lean
  AeSTBSZEInv.lean
  AeSTBSZKinv.lean
  AeSTBSZLegendreRoundtrip.lean
  AeSTBSZLegendreScopeWall.lean
  AeSTBSZSigmaInv.lean
  AeSTBcalHomogeneity.lean
  AeSTBcalJointScaling.lean
  AeSTBoundaryFalloffLedger.lean
  AeSTCanonicalPullbackPhi.lean
  AeSTCovariantADMRemainder.lean
  AeSTCurvedVsPinnedWall.lean
  AeSTDeltaRedContinuity.lean
  AeSTEmbedConjunctionInsufficiency.lean
  AeSTEmbedGateMarker.lean
  AeSTEmbedGateStillOpen.lean
  AeSTEmbedInsufficientWitnesses.lean
  AeSTEmbedObl4Probe.lean
  AeSTEmbedObl4RatioDivergence.lean
  AeSTEmbedPathObstruction.lean
  AeSTEmbedUnmetCount.lean
  AeSTEmbeddingObligationLedger.lean
  AeSTEndpointKineticMatrix.lean
  AeSTFLRW77bSpecialization.lean
  AeSTFLRW77dSpecialization.lean
  AeSTFLRW77fSpecialization.lean
  AeSTFLRWCombinedKineticPullback.lean
  AeSTFLRWCurvatureDensitization.lean
  AeSTFLRWDeSitterFriction.lean
  AeSTFLRWFrictionIdentity.lean
  AeSTFLRWGRKernelScopeWall.lean
  AeSTFLRWHBlockInventory.lean
  AeSTFLRWHBlockInventoryT28.lean
  AeSTFLRWHBlockMarker.lean
  AeSTFLRWIRScaffold.lean
  AeSTFLRWKinematicProgress.lean
  AeSTFLRWKineticConstantH.lean
  AeSTFLRWModeODE.lean
  AeSTFLRWQuadraticExpansionGap.lean
  AeSTFLRWQuadraticModes.lean
  AeSTFLRWQuadraticRequiredTerms.lean
  AeSTFLRWScalarKineticPullback.lean
  AeSTFixedAuxVsReducedHessian.lean
  AeSTHamiltonActionConsistency.lean
  AeSTHypersurfaceDeformationAlgebra.lean
  AeSTIntegrabilityScopeWall.lean
  AeSTLinearizedHamiltonianConstraint.lean
  AeSTLinearizedVacuumKernel.lean
  AeSTLiveJstdHredInventory.lean
  AeSTLiveQuadraticHamiltonian.lean
  AeSTLiveQuadraticLimit.lean
  AeSTLongitudinalPiCrosswalk.lean
  AeSTNoRadialKilling.lean
  AeSTNonlinearIRStatus.lean
  AeSTNonlinearTransferGap.lean
  AeSTPXZeroWitness.lean
  AeSTPYQuadraticCoeff.lean
  AeSTPiPhiBackgroundNotConstraint.lean
  AeSTPrimarySecondaryLedger.lean
  AeSTPrincipalSymbolNorm.lean
  AeSTR3ConsecutiveRatio.lean
  AeSTR3FalloffSufficiency.lean
  AeSTR3GeneralShellRatio.lean
  AeSTR3ShellAsymptotics.lean
  AeSTR3ShellMarker.lean
  AeSTR3ShellRatioDecay.lean
  AeSTRadialMomentumRightInverse.lean
  AeSTReducedHamiltonSkeleton.lean
  AeSTShellSurfaceDecay.lean
  AeSTSmearedFunctionalBrackets.lean
  AeSTTier25ScopeWall.lean
  AeSTTier26ScopeWall.lean
  AeSTTier27ScopeWall.lean
  AeSTTier28ScopeWall.lean
  AeSTVacuumConstraintPrototype.lean
  AeSTVectorDiscrepancyLedger.lean
  AeSTVectorVacuumLinearization.lean
  AeSTWeightedFalloffPrototype.lean
  Bridge001DDiracSlice.lean
  ConstitutiveSelectionPacket.lean
  EffectiveFluidPacket.lean
  PhyslibClassicalSubstrateCite.lean
  SubstrateIdentificationPacket.lean
  ChyrenLogic/TorsionfulModularHamiltonian.lean \
  # Appended 2026-12-13 (inventory repair): lakefile roots previously missing from the
  # gate; declared upstream by the Tier 7-28 / census commits. Lake order preserved.
  PhyslibClassicalSubstrateCite.lean \
  AeSTFixedAuxVsReducedHessian.lean \
  AeSTPiPhiBackgroundNotConstraint.lean \
  AeSTLiveQuadraticLimit.lean \
  AeSTLiveQuadraticHamiltonian.lean \
  AeSTHypersurfaceDeformationAlgebra.lean \
  AeSTNonlinearIRStatus.lean \
  AeSTFLRWIRScaffold.lean \
  AeSTDeltaRedContinuity.lean \
  AeSTNonlinearTransferGap.lean \
  AeSTSmearedFunctionalBrackets.lean \
  AeSTPrimarySecondaryLedger.lean \
  AeSTVectorDiscrepancyLedger.lean \
  AeSTFLRWQuadraticModes.lean \
  AeSTHamiltonActionConsistency.lean \
  AeSTLiveJstdHredInventory.lean \
  AeSTFLRWModeODE.lean \
  AeSTEmbeddingObligationLedger.lean \
  AeSTCovariantADMRemainder.lean \
  AeSTBoundaryFalloffLedger.lean \
  AeSTBSZ77Inventory.lean \
  AeSTVacuumConstraintPrototype.lean \
  AeSTFLRWQuadraticRequiredTerms.lean \
  AeSTWeightedFalloffPrototype.lean \
  AeSTReducedHamiltonSkeleton.lean \
  AeSTLinearizedVacuumKernel.lean \
  AeSTFLRWScalarKineticPullback.lean \
  AeSTShellSurfaceDecay.lean \
  AeSTEndpointKineticMatrix.lean \
  AeSTVectorVacuumLinearization.lean \
  AeSTFLRWCombinedKineticPullback.lean \
  AeSTBSZ77CoefficientTranscription.lean \
  AeSTAppendixBEmbedConstruction.lean \
  AeSTFLRWQuadraticExpansionGap.lean \
  AeSTR3FalloffSufficiency.lean \
  AeSTAppendixBAcalTranscription.lean \
  AeSTBSZ77TermByTermLedger.lean \
  AeSTEmbedPathObstruction.lean \
  AeSTFLRWKinematicProgress.lean \
  AeSTR3ShellAsymptotics.lean \
  AeSTAppendixBFactorizations.lean \
  AeSTBSZ77MinkowskiDepth.lean \
  AeSTEmbedInsufficientWitnesses.lean \
  AeSTFLRWFrictionIdentity.lean \
  AeSTR3ShellRatioDecay.lean \
  AeSTBcalHomogeneity.lean \
  AeSTBSZ77fFluxConservation.lean \
  AeSTEmbedConjunctionInsufficiency.lean \
  AeSTFLRWDeSitterFriction.lean \
  AeSTR3GeneralShellRatio.lean \
  AeSTBcalJointScaling.lean \
  AeSTBSZ77SimultaneousMinkowski.lean \
  AeSTEmbedUnmetCount.lean \
  AeSTFLRWKineticConstantH.lean \
  AeSTR3ConsecutiveRatio.lean \
  AeSTPrincipalSymbolNorm.lean \
  AeSTNoRadialKilling.lean \
  AeSTCanonicalPullbackPhi.lean \
  AeSTLinearizedHamiltonianConstraint.lean \
  AeSTRadialMomentumRightInverse.lean \
  AeSTLongitudinalPiCrosswalk.lean \
  AeSTPYQuadraticCoeff.lean \
  AeSTPXZeroWitness.lean \
  AeSTIntegrabilityScopeWall.lean \
  AeSTAppendixBBcalPi.lean \
  AeSTAppendixBAcalIAj.lean \
  AeSTAppendixBAcalIPhi.lean \
  AeSTAppendixBBcalPiI.lean \
  AeSTAppendixBCurvedInventoryWall.lean \
  AeSTAppendixBAcalQMomentum.lean \
  AeSTAppendixBAcalAKinetic.lean \
  AeSTAppendixBXiCDefs.lean \
  AeSTEmbedGateStillOpen.lean \
  AeSTAppendixBMomKinInventory.lean \
  AeSTAppendixBAcalQChiSector.lean \
  AeSTAppendixBAcalAChiSector.lean \
  AeSTAppendixBMinkowskiAcalJoint.lean \
  AeSTBSZ77bSchematicDepth.lean \
  AeSTAppendixBChiSectorWall.lean \
  AeSTBSZKinv.lean \
  AeSTBSZSigmaInv.lean \
  AeSTBSZEInv.lean \
  AeSTBSZLegendreRoundtrip.lean \
  AeSTBSZLegendreScopeWall.lean \
  AeSTFLRWCurvatureDensitization.lean \
  AeSTADMGRKernel.lean \
  AeSTAcalOrnamentRemainder.lean \
  AeSTEmbedObl4Probe.lean \
  AeSTFLRWGRKernelScopeWall.lean \
  AeSTFLRW77bSpecialization.lean \
  AeSTBSZ77bMinkowskiSeal.lean \
  AeSTEmbedObl4RatioDivergence.lean \
  AeSTFLRWHBlockMarker.lean \
  AeSTTier25ScopeWall.lean \
  AeSTBSZ77dMinkowskiSeal.lean \
  AeSTFLRW77dSpecialization.lean \
  AeSTBSZ77bdJointMinkowski.lean \
  AeSTFLRWHBlockInventory.lean \
  AeSTTier26ScopeWall.lean \
  AeSTBSZ77fMinkowskiSeal.lean \
  AeSTBSZ77MinkowskiFullCount.lean \
  AeSTR3ShellMarker.lean \
  AeSTEmbedGateMarker.lean \
  AeSTTier27ScopeWall.lean \
  AeSTFLRW77fSpecialization.lean \
  AeSTBSZ77JointEightFreeze.lean \
  AeSTFLRWHBlockInventoryT28.lean \
  AeSTCurvedVsPinnedWall.lean \
  AeSTTier28ScopeWall.lean \
  SubstrateIdentificationPacket.lean \
  ConstitutiveSelectionPacket.lean \
  Bridge001DDiracSlice.lean \
  EffectiveFluidPacket.lean \
)

# --- Invariant: TARGETS must equal the lakefile roots -----------------------
# Added 2026-08-28. The comment above has always asserted this, but nothing
# enforced it, and the lists silently diverged: `Hamilgrangian` was declared as
# a lakefile root while being absent from TARGETS, so the flagship module of the
# Hamilgrangian canonization was the one module this gate never checked. A
# comment is not a constraint; this is.
# Strip `--` comment lines first: a backtick inside a comment (e.g. citing
# `3 = 3` in an audit note) would otherwise be parsed as a root name.
# The first right-bracket used to end this range. A comment of the form
# [C] therefore dropped every root below it. Skip comments, and end the
# first roots block on a line that is only the closing bracket. Canary and
# gate libraries sit in later roots blocks and stay out of this list.
_roots=$(awk '
  BEGIN {capture=0; done=0}
  done { next }
  /roots := #\[/ { capture=1; next }
  capture && /^[[:space:]]*--/ { next }
  capture && /^[[:space:]]*][[:space:]]*$/ { done=1; next }
  capture { print }
' lakefile.lean | grep -oE '`[A-Za-z0-9_.]+' | tr -d '`' | tr '.' '/' | sort)
_roots=$(awk '/roots := #\[/{f=1} f{print} f&&/^[[:space:]]*\]/{exit}' lakefile.lean \
         | grep -v '^[[:space:]]*--' \
         | grep -oE '`[A-Za-z0-9_.]+' | tr -d '`' | tr '.' '/' | sort)
_targets=$(printf '%s\n' "${TARGETS[@]}" | sed 's/\.lean$//' | sort)
if [ "$_roots" != "$_targets" ]; then
  echo "FATAL: verify_all_proofs.sh TARGETS != lakefile.lean roots." >&2
  echo "Only in lakefile roots:" >&2
  comm -23 <(printf '%s\n' "$_roots") <(printf '%s\n' "$_targets") | sed 's/^/  /' >&2
  echo "Only in TARGETS:" >&2
  comm -13 <(printf '%s\n' "$_roots") <(printf '%s\n' "$_targets") | sed 's/^/  /' >&2
  echo "A module missing from TARGETS is a module this gate does not verify." >&2
  exit 2
fi
echo "[gate] TARGETS == lakefile roots ($(printf '%s\n' "$_roots" | wc -l) modules)"

if [ ! -e .lake/packages/mathlib ]; then
  echo "Mathlib not present. Run:  lake exe cache get" >&2
  echo "(A fresh-clone fetch has not been walked; see open problem O6.)" >&2
  exit 2
fi

# --- target list integrity -------------------------------------------------
# Drift between this list, the lakefile roots, and the files on disk is itself a
# gate failure: it is how five phantom modules survived in the manuscript.
declare -i drift=0
# Match against a precomputed list with a here-string. `printf | grep -q` under `set -o pipefail` raced: grep -q
# exits on the first match, printf can then take SIGPIPE, and pipefail reported a declared target as drift.
_target_list=$(printf '%s\n' "${TARGETS[@]}")
for f in *.lean; do
  case "$f" in lakefile.lean) continue;; esac
  grep -qxF -- "$f" <<<"$_target_list" || { echo "DRIFT $f on disk but not a declared target"; drift=1; }
done
for t in "${TARGETS[@]}"; do
  [ -f "$t" ] || { echo "DRIFT $t declared as target but absent from disk"; drift=1; }
  _m=${t%.lean}; grep -q "\`${_m//\//.}\b" lakefile.lean || { echo "DRIFT $t not among lakefile.lean roots"; drift=1; }
done
if [ "$drift" -ne 0 ]; then
  echo; echo "RESULT: FAIL (target list drift — fix before trusting any result)"; exit 1
fi

# Dependencies must exist as oleans before per-file elaboration: PrintAxioms.lean
# imports CovariantCompletion.
echo "building library (required for cross-module imports)…"
if ! "$LAKE" build; then
  echo "FAIL  lake build returned non-zero; per-target results would be unreliable"
  echo; echo "RESULT: FAIL"; exit 1
fi

declare -i fail=0 ok=0
for f in "${TARGETS[@]}"; do
  out="$("$LAKE" env lean "$f" 2>&1)"
  status=$?                      # authoritative: Lean's own exit status

  if [ "$status" -ne 0 ]; then
    echo "FAIL  $f — lean exited $status"
    grep -i "error" <<<"$out" | head -3 | sed 's/^/        /'
    fail=1; continue
  fi
  # Lean 4 emits: declaration uses `sorry`  (BACKTICKS, not single quotes).
  # The old pattern used single quotes and never matched, so sorries passed
  # straight through this gate. Match either quoting style.
  if grep -qE "uses [\x27\x60]sorry[\x27\x60]" <<<"$out"; then
    echo "FAIL  $f — contains sorry"
    fail=1; continue
  fi
  # `#print axioms` lines list dependencies; anything outside the standard three
  # means an unproven assumption is propping the result up. Note that a file with
  # no `#print axioms` line passes this check trivially.
  if grep 'depends on axioms' <<<"$out" \
       | grep -oP '(?<=\[).*(?=\])' | tr ',' '\n' | sed 's/ //g' \
       | grep -vE "^($STD_AXIOMS)$" | grep -q .; then
    echo "FAIL  $f — non-standard axiom dependency"
    grep 'depends on axioms' <<<"$out" | sed 's/^/        /'
    fail=1; continue
  fi
  if grep -qE '^\s*axiom\s' "$f"; then
    echo "FAIL  $f — declares a custom axiom"
    fail=1; continue
  fi

  echo "OK    $f"
  ok=$((ok+1))
done

echo
echo "verified: $ok / ${#TARGETS[@]} target(s)"
if [ "$fail" -eq 0 ]; then
  echo "RESULT: PASS"
  echo "NOTE: this certifies elaboration, absence of sorry, and a standard axiom"
  echo "      footprint. It does not certify that assumptions carried as typeclass"
  echo "      or structure fields are physically justified — see THEORY_ASSUMPTION_AUDIT.md."
else
  echo "RESULT: FAIL"
fi
exit "$fail"
