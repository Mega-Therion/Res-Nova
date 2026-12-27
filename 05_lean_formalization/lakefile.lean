import Lake
open Lake DSL

/-!
# Res-Nova Formal Proof Suite

Build scaffolding for the Lean 4 modules backing the `[P]`-tagged claims in
`README.md` and `final_manuscript.tex`.

Mathlib is pinned by `lake-manifest.json` to the exact revision the suite was
verified against, so `lake env lean <Module>.lean` is reproducible rather than
toolchain-dependent.

    lake exe cache get      # fetch prebuilt Mathlib oleans
    lake build              # build every module below
-/

package «ResNovaFormal» where
  leanOptions := #[
    ⟨`autoImplicit, false⟩
  ]

require mathlib from git
  "https://github.com/leanprover-community/mathlib4.git" @ "5eec30bc56ed5a23be2e27c544a949ba0bceddeb"

@[default_target]
lean_lib «ResNovaFormal» where
  srcDir := "."
  roots := #[
    `AXIOMS_V2,
    `BinaryTetrahedral,
    `TetrahedralQuotient,
    `TetrahedralAction,
    `TetrahedralEvenness,
    `FiniteSU2Envelope,
    `SU2MatrixEnvelope,
    `SU2CarrierRungs,
    `SU2FiniteFaithfulness,
    `PillarII_SecularRootQEC,
    `CartanTrialityGenerations,
    `ChiralCellularDuality,
    `ChiralCrackSketch,
    `ChiralResidue,
    `ChiralPartner,
    `ChiralHolonomyOrientation,
    `MobiusHolonomy,
    `ScrewHolonomy,
    `ScrewHandedness,
    `Holocentricity,
    `CeilingSeparation,
    `DriftConeDuality,
    `GenerationCycleChirality,
    `CosmologicalSector,
    `CovariantCompletion,
    `DeSitterExtremal,
    `DualChannelDerivation,
    `GODActionKinematics,
    -- ADDED 2026-10-12. Periodic-domain types (T3 = (R/Z)^3) and the alignment-along-velocity
    -- interface. Interfaces only; no persistence theorem.
    -- ADDED 2026-10-08. The periodic target (Fefferman's statement B) as a Prop, the
    -- alignment obligation over genuine solutions, and four sanity theorems. No proof of B.
    -- AUDITED VACUOUS 2026-08-29 (D47_generation_index_audit.md). Compiles and is
    -- sorry-free, which is why it is gated -- but `z3NetChirality` returns 3/-3/0
    -- because those literals are written into its if-then-else, and the theorem
    -- proves a function returning 3/-3/0 returns 3/-3/0. Demonstrated by
    -- substitution: the identical proof with 42 and 17 in place of 3 compiles
    -- clean. The old `mckay_generation_count` was `3 = 3`. Passing this gate means
    -- the file ELABORATES; it is not evidence for any generation count.
    -- IN-FILE CORRECTION APPLIED 2026-09-09: both theorems renamed to state what
    -- they actually prove (`z3NetChirality_takes_defined_literals_VACUOUS_D47`,
    -- `mckayArrowsPerNode_eq_three_DEFINITIONAL_PLACEHOLDER`), matching the
    -- honest-relabel treatment already applied to CartanTrialityGenerations.lean.
    -- This comment is retained as the audit trail; see the file's own header for
    -- the correction.
    `GenerationIndex,
    -- ADDED 2026-09-09. Ported from
    -- Chyren/Research_and_Data/01_Bob_Packages/archive_previous_iterations/2026-08-02_decomposition/lean_repo/GenerationIndex.lean
    -- (RY, 2026-07-27; renamed to avoid the filename collision with
    -- GenerationIndex.lean above). Contains a genuine, sabotage-tested,
    -- non-vacuous theorem (DiagonalForced: exhaustive enumeration over 27 Z3
    -- weight triples) alongside bookkeeping literals transcribed from an
    -- external Python E8 root-system computation, not derived in Lean. See
    -- the file's own header for the full honest split and the one open
    -- physical premise the chain still rests on.
    `DiagonalConeIndex,
    `Hamilgrangian,
    `HorizonScale,
    -- KMS horizon a_H = c H, distinguished acceleration a_* = c H / sqrt(4 π^2 - 1).
    `HorizonCircle,
    -- KMS, the entropy maximum, Fisher stationarity, and the SU(5) Wilson line do not force that rapidity.
    `RapidityNotForced,
    -- One radian of rapidity and one radian of gudermannian sit above the KMS horizon. The circle fraction sits below it.
    `DescentPegs,
    -- Log slope of mu_std is one half at unit celerity. Bend mass of the second derivative peaks at celerity one half.
    `ResponseMarks,
    -- One-radian Rindler cone angle, KMS wavelength matching, and the circle celerity are algebraically equivalent. The cone-angle postulate remains an input.
    `CoherenceCone,
    -- Graph curvature of mu_std peaks once on the positive ray, strictly between celerity one half and one.
    `GraphCurvature,
    -- Collinear rapidities add. The Galilean sum agrees only when one rapidity vanishes or the two cancel. The circle latitude is not a rotation.
    `PoincareAddition,
    -- One contact exchanges the energy drop. A drop is a source. A held energy with a foreign datum is a constraint. A repeated datum is redundant.
    `ExchangeStep,
    -- Abraham's 4/3 plus Poincaré's binding stress -1/3 books the momentum onto the energy. Both factors are inputs.
    `PoincareStress,
    -- That booked value is the asymptote of mu_std. It is not the circle latitude 1/(2π), and neither input factor is either.
    `LatitudeNotTheStress,
    -- A positive gap against a reference scale is matched only above that scale. Algebra of mu_std.
    `GapSignSelection,
    -- Arithmetic on the 2026-12-11 registered-fit endpoints. The endpoints are transcribed rationals.
    `RegisteredRatioReceipt,
    -- A corner boost charge linear in the angle vanishes only at zero boost. Unit charge forces one radian, and the Euclidean 2π cancels between the two horizon temperatures.
    `CornerCharge,
    -- A flat trace anomaly is zero. A shared quartic coefficient cancels, leaving (a/H)^4, which is not the circle latitude.
    `TraceAnomaly,
    -- The conical Casimir factor vanishes only at opening 2π. That opening is not one radian and is not 1/(2π).
    `ConicalCasimir,
    -- The cone's smooth opening and the thermal divisor are the same 2π. Dividing only one horizon by it is an extra rule.
    `SameTwoPi,
    -- The dynamical angle is a minimally coupled scalar, so c13 = 0 and the tensor speed is 1.
    `DynamicalWaveSpeed,
    -- Aether shear enters as c13. The tensor speed is 1 exactly when that coefficient vanishes.
    `AetherShear,
    -- Host deletion is the norm of two covectors. One covector is not enough, and the two-scalar parent is luminal.
    `HostParent,
    -- A constant host push cancels in the finite difference. The separation action sees only the tide.
    `TidalAction,
    -- Junction slots and the role of the boundary bit. The shared KMS factor is redundant. The one-sided divisor, the latitude, and an integer winding are constraints.
    `JunctionBit,
    `ITActionClosure,
    `MuProjection,
    -- ADDED 2026-09-12. Formalizes TARGET_D2_SUPPLEMENT_MU_STD_UNIQUENESS.md
    -- Theorems A/B/C + the corrected ghost-free convexity. Read the file header:
    -- Postulate R, the chiral coordinate and mu'(0)=1 are INPUTS, and A and B are
    -- one postulate in two dresses, not two independent corroborations.
    `MuStdUniqueness,
    `MuStdDuality,
    -- ADDED 2026-09-27. l^n family mu_n = x/(1+x^n)^(1/n): duality mu_n(x)^n + mu_n(1/x)^n = 1
    -- for every n (MuStdDuality is n=2); mu_n(1)=2^(-1/n). Cassini EFE admits only n >= 4.36.
    `MuNDuality,
    -- ADDED 2026-09-27. D9 on the live branch by calculus: J_std(Y)=F_std(sqrt Y) differentiates to mu_std/2.
    `SZStdEmbedding,
    -- Galactic F_std of Y. Derivative recovers mu_std. Hessian signs. Anisotropic remainders.
    `FStdGalaxyTensorSpeed,
    `GateHolonomySusceptibility,
    `MuStdSelection,
    `MuStdFoundations,
    `AeSTStealthSector,
    `AeSTDraggedBranchExactness,
    `AeSTC2LiftAlphaBound,
    `AeSTPPNExtraction,
    `AeSTScalarSubluminality,
    `PPNLimitsStd,
    `LambdaSBound,
    `PrecessionBound,
    `CoshCosmology,
    `PPNLimits,
    `PillarIV_AntiDriftGate,
    `PrintAxioms,
    `PrintAxiomsD8,
    `RamanujanModularBounds,
    `RelativisticStability,
    `RapidityEquipartition,
    `SOCasimirGenuine,
    `SovereignSpinCeiling,
    `SkordisZlosnikEmbedding,
    `SovereignSemiotics,
    `TensorSpeed,
    `TrialityG2,
    `TrialityFixedSubalgebra,
    `YettParadigm,
    `RamanujanGapDerivation,
    `LeptonMassCollar,
    `YangMillsCasimirBound,
    `RiemannSpectralExpander,
    `StiefelLaplaceEigenvalue,
    `QuarkMassLadder,
    -- ADDED 2026-10-14. D7/D9: the scalar-channel function whose TOTAL law is mu_std, and its 11.2788 bound.
    `AeSTTotalScalarCorrespondence,
    `MasterEquationCore,
    -- ADDED 2026-11-01. The AQUAL weak-form contract draft (RN-AQUAL-FIELD-001).
    -- Definitions and one inherited constitutive identity; it does not prove the
    -- field equation, integrability, or that the weak form follows from an action.
    `AQUALWeakFormDraft,
    `InitialAlgebraExecution,
    `ListInitialAlgebra,
    `BinaryPrefixBasis,
    -- RESTORED 2026-11-17: the six roots above were dropped by 95f4578b (E8Roots).
    -- ADDED 2026-11-11. The E8 root system: 240 roots on the doubled integer
    -- lattice, classification, root-system axioms, simple roots + Cartan matrix.
    `E8Roots,
    -- ADDED 2026-12-15. Exact finite Cartan/Gram determinant receipt;
    -- matrix algebra only, not yet lattice generation or unimodularity.
    `E8CartanDeterminant,
    -- ADDED 2026-12-15. Inverse-free integer Cartan inverse laws from det=1;
    -- matrix algebra only, not lattice self-duality, theta modularity, or physics.
    `E8CartanInverseLaws,
    -- ADDED 2026-11-15. The E8 → SO(10) branching at the weight level:
    -- 248 = (8,1) ⊕ (1,78) ⊕ (3,27) ⊕ (3̄,27̄) under E6 × SU(3), then
    -- E6 ⊃ SO(10) × U(1). Builds on E8Roots.
    `E8Branching,
    -- ADDED 2026-12-15. Constructive generation of the doubled E8 lattice by
    -- the eight simple roots; integer-span algebra only, not independence,
    -- covolume, theta modularity, or physics.
    `E8SimpleRootGeneration,
    -- ADDED 2026-12-15. Exact simple-root coordinate determinant and real
    -- linear independence; algebraic linear algebra only, not generation,
    -- covolume, theta modularity, or physics.
    `E8SimpleRootRealIndependence,
    -- ADDED 2026-12-15. Unique integer simple-root coordinates for the doubled
    -- E8 lattice; lattice algebra only, not ZLattice/covolume packaging,
    -- theta modularity, or physics.
    `E8SimpleRootLatticeBasis,
    -- ADDED 2026-12-15. Mathlib ZLattice covolume packaging of the simple-root
    -- spans: doubled covolume 256 and half-scaled covolume 1; not lattice-set
    -- transport, self-duality, theta modularity, or physics.
    `E8SimpleRootCovolume,
    -- ADDED 2026-12-15. Set-level transport identifying the canonical covolume
    -- simple-root span in real coordinate space with the corpus' doubled E8
    -- lattice image; lattice algebra only, not self-duality, theta modularity, or physics.
    `E8SimpleRootLatticeTransport,
    -- ADDED 2026-12-15. Half-scaled transport identifying the normalized
    -- simple-root span with the standard real image of the corpus' doubled E8
    -- lattice; lattice algebra only, not self-duality, theta modularity, or physics.
    `E8SimpleRootNormalizedTransport,
    -- ADDED 2026-12-15. Normalized simple-root Gram matrix in real coordinates;
    -- lattice algebra only, not dual-lattice self-duality, theta modularity, or physics.
    `E8NormalizedSimpleRootGram,
    -- ADDED 2026-12-15. Integrality of normalized simple-root span inner products;
    -- lattice algebra only, not the dual converse, self-duality, theta modularity, or physics.
    `E8NormalizedSimpleRootIntegrality,
    -- ADDED 2026-12-16. Inverse-coefficient converse and coordinate self-duality
    -- of the normalized simple-root span. NOT theta modularity, Poisson
    -- summation, Theta_E8=E4, an operator, a mass gap, or physics.
    `E8NormalizedLatticeSelfDuality,
    -- ADDED 2026-11-17. Octonionic Complex-Hopf S7 isometry, CP2 quaternionic S3
    -- shells, and Z3 <= SU(3) <= G2 diagonal subalgebra selection (BLK-1408, BLK-1411).
    `OctonionHopfShells,
    -- ADDED 2026-11-17. AeST off-shell metric variation chain rule, static spherical
    -- reduction, weak-field condensate/Helmholtz equation, and BLK-1420 benchmark.
    `AeSTWeakFieldCondensate,
    -- ADDED 2026-12-12 (Tier 7.1). Cite-only pin of Mega-Therion/physlib tip 65b90a2
    -- (T0–T6 classical substrate). No lake dependency on physlib (toolchain 4.33 vs 4.36).
    `PhyslibClassicalSubstrateCite,
    -- ADDED 2026-11-17. Closed-form BSZ auxiliary potential U(nu, mu), secondary
    -- constraints S^(mu)/S^(nu), and C^{AB} invertibility for live mu_std AeST (BLK-1430).
    `AeSTHamiltonianLegendre,
    -- ADDED 2026-12-12 (Tier 7.3). Fixed-aux vs reduced Hessian (Bridge 001G): frozen-ν
    -- σσ=0 ≠ reduced 2K₂; Schur complement 4K₂; det M_red,end = 2 K₂ K_B³.
    `AeSTFixedAuxVsReducedHessian,
    -- ADDED 2026-12-12 (Tier 7.4). Π=c·2K₂(σ−Q₀) ⇒ Π=0 selects background σ=Q₀, not
    -- an independent primary constraint (Bridge 001G §4).
    `AeSTPiPhiBackgroundNotConstraint,
    -- ADDED 2026-12-12 (Tier 7.5). Regulated ν̄→0 live quadratic: λ₂=0, cs²/M²,
    -- grad 2b/K_B, C₀(k)<0; J_std quadratic jet absent (Bridge 001I).
    `AeSTLiveQuadraticLimit,
    -- ADDED 2026-12-12 (Tier 7.6). H_live^(2) coefficient inventory + C_Ψ / shift
    -- markers + det M₃ < 0 (Bridge 001I §2).
    `AeSTLiveQuadraticHamiltonian,
    -- ADDED 2026-12-12 (Tier 7.7). Hypersurface-deformation algebra structure +
    -- N_phys=6 (Bridge 001H §5–6); functional expansion cited, not re-derived.
    `AeSTHypersurfaceDeformationAlgebra,
    -- ADDED 2026-12-12 (Tier 7.8). Nonlinear IR status seal: V(s) asymptotes,
    -- Bridge 001D [C]/ explicit NON-CLAIM of global stability / FLRW.
    `AeSTNonlinearIRStatus,
    -- ADDED 2026-12-12 (Tier 8.1). FLRW kinematic IR scaffold: k_phys=k/a, H=ȧ/a;
    -- Minkowski C₀ non-transfer; no FLRW stability verdict.
    `AeSTFLRWIRScaffold,
    -- ADDED 2026-12-12 (Tier 8.2). Off-endpoint Δ_red continuity with live J_std;
    -- endpoint 2K₂; J''·(χ²A²Y)→0 at A²=0 (Bridge 001G/H).
    `AeSTDeltaRedContinuity,
    -- ADDED 2026-12-12 (Tier 8.3). Appendix-B nonlinear transfer gap: refuse
    -- silent [C]→[D]; embedding / FLRW IR remain [O].
    `AeSTNonlinearTransferGap,
    -- ADDED 2026-12-12 (Tier 8.4). Explicit smeared {D,D}/{D,H}/{H,H} Fourier /
    -- finite-dim structure functions beyond T7.7 cite; ¬full ADM expansion.
    `AeSTSmearedFunctionalBrackets,
    -- ADDED 2026-12-12 (Tier 8.5). Primary/secondary classification ledger tied
    -- to live reduced action (Bridge 001J #4); N_phys=6 as consequence.
    `AeSTPrimarySecondaryLedger,
    -- ADDED 2026-12-19 (Tier 8.6). Off-endpoint Hessian closed determinant;
    -- unique rank-drop at the endpoint vertex on the physical branch.
    `AeSTOffEndpointHessian,
    -- ADDED 2026-12-19 (Tier 8.8). Term-by-term smeared brackets of the live
    -- T7.6 constraint set: {C_Psi,C_Psi}=0, {D,C_Psi} via h-channel only,
    -- {D,D}=0 at the quadratic truncation (linearized HSD pattern).
    `AeSTLiveQuadraticBrackets,
    -- ADDED 2026-12-19 (Tier 8.9). Computed {H[N],H[M]} from the live T7.6
    -- quadratic Hamiltonian: pure charge-density form in the covariant
    -- momentum, sector weights w_f = 4*c_kin*c_grad (field-dependent
    -- structure functions). Coefficient-level seal of the lattice
    -- computation in scripts/verify_t89_hh_cubic_structure.py.
    `AeSTHHCubicStructure,
    -- ADDED 2026-12-12 (Tier 8.6). Vector-equation b vs Fu 2b discrepancy ledger;
    -- action-derived b authoritative for pinned D7; erratum/BSZ check [O].
    `AeSTVectorDiscrepancyLedger,
    -- ADDED 2026-12-12 (Tier 8.7). FLRW/dS quadratic mode pullback on T8.1
    -- scaffold; ¬derived FLRW Hamiltonian; ¬stability (closes Tier 8 spine).
    `AeSTFLRWQuadraticModes,
    -- ADDED 2026-12-12 (Tier 9.1). Hamilton(Legendre(L_pinned)) ⇒ action b;
    -- Fu 2b incompatible generically; BSZ (77) term-by-term still [O].
    `AeSTHamiltonActionConsistency,
    -- ADDED 2026-12-12 (Tier 9.2). Live J_std inventory in H_red: direct + μ
    -- channels; quadratic jet 0; ¬full explicit off-endpoint closed form.
    `AeSTLiveJstdHredInventory,
    -- ADDED 2026-12-12 (Tier 9.3). Time-dependent FLRW mode ODE template
    -- δ̈+3Hδ̇+ω²(k_phys)δ; ¬derived FLRW action; ¬stability.
    `AeSTFLRWModeODE,
    -- ADDED 2026-12-12 (Tier 9.4). Embedding obligation ledger for [C]↛[D];
    -- all four obligations unmet; W,Z insufficient.
    `AeSTEmbeddingObligationLedger,
    -- ADDED 2026-12-12 (Tier 9.5). Covariant→ADM remainder checklist; closes
    -- Tier 9 spine (kinematics [D]; EH/F̂ cited; boundary [O]).
    `AeSTCovariantADMRemainder,
    -- ADDED 2026-12-12 (Tier 10.1). Boundary/falloff class ledger (001H §1);
    -- compact/rapid markers; ¬AeST ℝ³ falloff theorem.
    `AeSTBoundaryFalloffLedger,
    -- ADDED 2026-12-12 (Tier 10.2). BSZ (77a)–(77h) field-content inventory;
    -- 8 slots; ¬coefficient transcription; ¬term-by-term verify.
    `AeSTBSZ77Inventory,
    -- ADDED 2026-12-12 (Tier 10.3). Vacuum/homogeneous constraint-surface
    -- prototype; ¬Appendix-B embed; ¬[C]→[D].
    `AeSTVacuumConstraintPrototype,
    -- ADDED 2026-12-12 (Tier 10.4). FLRW quadratic H required-term ledger;
    -- 5 blocks owed; ¬derived; ¬stability; closes Tier 10.
    `AeSTFLRWQuadraticRequiredTerms,
    -- ADDED 2026-12-12 (Tier 11.1). Weighted 1D poly-decay falloff prototype;
    -- witnesses R=9,99; ¬AeST ℝ³ theorem.
    `AeSTWeightedFalloffPrototype,
    -- ADDED 2026-12-12 (Tier 11.2). Reduced Hamilton slot skeleton (6 pairs);
    -- ¬BSZ transcription; ¬full explicit H_red.
    `AeSTReducedHamiltonSkeleton,
    -- ADDED 2026-12-12 (Tier 11.3). Linearized vacuum constraint kernel;
    -- δΠ=c·2K₂·δσ; ¬Appendix-B; ¬[C]→[D].
    `AeSTLinearizedVacuumKernel,
    -- ADDED 2026-12-12 (Tier 11.4). FLRW scalar kinetic pullback Π²/(4K₂a³);
    -- ¬full derived H; ¬stability; closes Tier 11.
    `AeSTFLRWScalarKineticPullback,
    -- ADDED 2026-12-12 (Tier 12.1). 3D shell surface integrand decay;
    -- n=2 prototype; n=1 insufficient; ¬AeST ℝ³ theorem.
    `AeSTShellSurfaceDecay,
    -- ADDED 2026-12-12 (Tier 12.2). Endpoint kinetic matrix H_kin sector sum;
    -- det=2K₂K_B³; ¬BSZ transcription.
    `AeSTEndpointKineticMatrix,
    -- ADDED 2026-12-12 (Tier 12.3). Vector vacuum linearization δΠ=K_B·δE;
    -- ¬Appendix-B; ¬[C]→[D].
    `AeSTVectorVacuumLinearization,
    -- ADDED 2026-12-12 (Tier 12.4). Combined FLRW kinetic pullback;
    -- ¬full derived H; ¬stability; closes Tier 12.
    `AeSTFLRWCombinedKineticPullback,
    -- ADDED 2026-12-12 (Tier 13.1). BSZ (77a)–(77h) skeletons + simple Bcal;
    -- ¬full Acal; ¬term-by-term vs pinned action.
    `AeSTBSZ77CoefficientTranscription,
    -- ADDED 2026-12-12 (Tier 13.2). Appendix-B embed construction ledger;
    -- obl1–4 unmet; ¬[C]→[D].
    `AeSTAppendixBEmbedConstruction,
    -- ADDED 2026-12-12 (Tier 13.3). FLRW quadratic H expansion gap;
    -- 5 blocks owed; kinetic pullback ≠ full H.
    `AeSTFLRWQuadraticExpansionGap,
    -- ADDED 2026-12-12 (Tier 13.4). ℝ³ falloff sufficiency class n≥2;
    -- ¬AeST theorem; closes Tier 13.
    `AeSTR3FalloffSufficiency,
    -- ADDED 2026-12-13 (Tier 14.1). Appendix-B closed Acal/Bcal identities;
    -- curved Acal_(q_ij) still schematic.
    `AeSTAppendixBAcalTranscription,
    -- ADDED 2026-12-13 (Tier 14.2). Term-by-term (77) checklist vs pinned D7;
    -- 2 curved eqs still open.
    `AeSTBSZ77TermByTermLedger,
    -- ADDED 2026-12-13 (Tier 14.3). Embed-path obstruction depth;
    -- promotion gate open; ¬[C]→[D].
    `AeSTEmbedPathObstruction,
    -- ADDED 2026-12-13 (Tier 14.4). FLRW kinematic Hubble/densitization;
    -- blocks 1,2,4,5 still owed.
    `AeSTFLRWKinematicProgress,
    -- ADDED 2026-12-13 (Tier 14.5). ℝ³ shell asymptotics n=1 vs n≥2;
    -- ¬live AeST theorem; closes Tier 14.
    `AeSTR3ShellAsymptotics,
    -- ADDED 2026-12-13 (Tier 15.1). Appendix-B finite-dim factorizations;
    -- curved Acal still not live tensors.
    `AeSTAppendixBFactorizations,
    -- ADDED 2026-12-13 (Tier 15.2). (77) Minkowski depth; 5 sealed / 2 curved open.
    `AeSTBSZ77MinkowskiDepth,
    -- ADDED 2026-12-13 (Tier 15.3). Embed insufficient-witness ledger; ¬[C]→[D].
    `AeSTEmbedInsufficientWitnesses,
    -- ADDED 2026-12-13 (Tier 15.4). FLRW Hubble↔friction identity; blocks 1,2,4,5 owed.
    `AeSTFLRWFrictionIdentity,
    -- ADDED 2026-12-13 (Tier 15.5). ℝ³ shell ratio decay; ¬AeST theorem; closes Tier 15.
    `AeSTR3ShellRatioDecay,
    -- ADDED 2026-12-13 (Tier 16.1). Bcal homogeneity / scaling.
    `AeSTBcalHomogeneity,
    -- ADDED 2026-12-13 (Tier 16.2). (77f) flux-conservation proxy.
    `AeSTBSZ77fFluxConservation,
    -- ADDED 2026-12-13 (Tier 16.3). Embed conjunction insufficiency; ¬[C]→[D].
    `AeSTEmbedConjunctionInsufficiency,
    -- ADDED 2026-12-13 (Tier 16.4). FLRW constant-H (de Sitter) friction.
    `AeSTFLRWDeSitterFriction,
    -- ADDED 2026-12-13 (Tier 16.5). ℝ³ general shell ratio; ¬theorem; closes Tier 16.
    `AeSTR3GeneralShellRatio,
    -- ADDED 2026-12-13 (Tier 17.1). Joint Bcal Gt×μ / momenta×λ scaling.
    `AeSTBcalJointScaling,
    -- ADDED 2026-12-13 (Tier 17.2). Simultaneous Minkowski (77a)+(77e).
    `AeSTBSZ77SimultaneousMinkowski,
    -- ADDED 2026-12-13 (Tier 17.3). Embed unmet-obl count = 4; ¬[C]→[D].
    `AeSTEmbedUnmetCount,
    -- ADDED 2026-12-13 (Tier 17.4). FLRW kinetic + constant-H marker.
    `AeSTFLRWKineticConstantH,
    -- ADDED 2026-12-13 (Tier 17.5). ℝ³ consecutive ratio; ¬theorem; closes Tier 17.
    `AeSTR3ConsecutiveRatio,
    -- ADDED 2026-12-13 (Tier 18.1). Principal-symbol norm identity.
    `AeSTPrincipalSymbolNorm,
    -- ADDED 2026-12-13 (Tier 18.2). No radial Euclidean Killing field.
    `AeSTNoRadialKilling,
    -- ADDED 2026-12-13 (Tier 18.3). Canonical pullback phi reconstruction.
    `AeSTCanonicalPullbackPhi,
    -- ADDED 2026-12-13 (Tier 18.4). Linearized Hamiltonian constraint identity.
    `AeSTLinearizedHamiltonianConstraint,
    -- ADDED 2026-12-13 (Tier 18.5). Radial momentum right inverse; closes Tier 18.
    `AeSTRadialMomentumRightInverse,
    -- ADDED 2026-12-13 (Tier 19.1). Longitudinal ADM div Pi crosswalk.
    `AeSTLongitudinalPiCrosswalk,
    -- ADDED 2026-12-13 (Tier 19.2/19.3). PY quadratic coeff C0 < 0.
    `AeSTPYQuadraticCoeff,
    -- ADDED 2026-12-13 (Tier 19.4). PX=0 concrete live-branch witness.
    `AeSTPXZeroWitness,
    -- ADDED 2026-12-13 (Tier 19.5). Integrability scope wall; closes Tier 19.
    `AeSTIntegrabilityScopeWall,
    -- ADDED 2026-12-13 (Tier 20.1). Appendix-B Bcal_(Π) closed form.
    `AeSTAppendixBBcalPi,
    -- ADDED 2026-12-13 (Tier 20.2). Appendix-B Acal^i_(A_j) antisym from formula.
    `AeSTAppendixBAcalIAj,
    -- ADDED 2026-12-13 (Tier 20.3). Appendix-B Acal^i_(φ) Minkowski vanish.
    `AeSTAppendixBAcalIPhi,
    -- ADDED 2026-12-13 (Tier 20.4). Appendix-B Bcal_(Π^i) Minkowski reduction.
    `AeSTAppendixBBcalPiI,
    -- ADDED 2026-12-13 (Tier 20.5). Curved Acal inventory wall; closes Tier 20.
    `AeSTAppendixBCurvedInventoryWall,
    -- ADDED 2026-12-13 (Tier 21.1). Acal_(q_ij) momentum-sector proxy.
    `AeSTAppendixBAcalQMomentum,
    -- ADDED 2026-12-13 (Tier 21.2). Acal_(A_i) kinetic finite-dim.
    `AeSTAppendixBAcalAKinetic,
    -- ADDED 2026-12-13 (Tier 21.3). Ξ / C₁ / C₂ algebraic identities.
    `AeSTAppendixBXiCDefs,
    -- ADDED 2026-12-13 (Tier 21.4). Embed gate still open.
    `AeSTEmbedGateStillOpen,
    -- ADDED 2026-12-13 (Tier 21.5). Mom/kin inventory wall; closes Tier 21.
    `AeSTAppendixBMomKinInventory,
    -- ADDED 2026-12-13 (Tier 22.1). Acal_(q_ij) χ/A·Dφ sector.
    `AeSTAppendixBAcalQChiSector,
    -- ADDED 2026-12-13 (Tier 22.2). Acal_(A_i) χ-sector.
    `AeSTAppendixBAcalAChiSector,
    -- ADDED 2026-12-13 (Tier 22.3). Joint Minkowski Acal vanish.
    `AeSTAppendixBMinkowskiAcalJoint,
    -- ADDED 2026-12-13 (Tier 22.4). (77b)/(77d) schematic depth ledger.
    `AeSTBSZ77bSchematicDepth,
    -- ADDED 2026-12-13 (Tier 22.5). χ-sector inventory wall; closes Tier 22.
    `AeSTAppendixBChiSectorWall,
    -- ADDED 2026-12-13 (Tier 23.1). BSZ K^{ij} Legendre inverse.
    `AeSTBSZKinv,
    -- ADDED 2026-12-13 (Tier 23.2). BSZ Ξσ Legendre inverse.
    `AeSTBSZSigmaInv,
    -- ADDED 2026-12-13 (Tier 23.3). BSZ K_B E^i Legendre inverse.
    `AeSTBSZEInv,
    -- ADDED 2026-12-13 (Tier 23.4). Trace-free Legendre roundtrip.
    `AeSTBSZLegendreRoundtrip,
    -- ADDED 2026-12-13 (Tier 23.5). Legendre scope wall; closes Tier 23.
    `AeSTBSZLegendreScopeWall,
    -- ADDED 2026-12-13 (Tier 24.1). FLRW densitized curvature proxy.
    `AeSTFLRWCurvatureDensitization,
    -- ADDED 2026-12-13 (Tier 24.2). ADM GR-kernel isolation.
    `AeSTADMGRKernel,
    -- ADDED 2026-12-13 (Tier 24.3). AeST ornament remainder ledger.
    `AeSTAcalOrnamentRemainder,
    -- ADDED 2026-12-13 (Tier 24.4). Embed obl4 amplitude-ray probe.
    `AeSTEmbedObl4Probe,
    -- ADDED 2026-12-13 (Tier 24.5). FLRW/GR/obl4 scope wall; closes Tier 24.
    `AeSTFLRWGRKernelScopeWall,
    -- ADDED 2026-12-13 (Tier 25.1). FLRW (77b) specialization.
    `AeSTFLRW77bSpecialization,
    -- ADDED 2026-12-13 (Tier 25.2). Minkowski (77b) seal.
    `AeSTBSZ77bMinkowskiSeal,
    -- ADDED 2026-12-13 (Tier 25.3). Obl4 ratio divergence.
    `AeSTEmbedObl4RatioDivergence,
    -- ADDED 2026-12-13 (Tier 25.4). FLRW H block marker.
    `AeSTFLRWHBlockMarker,
    -- ADDED 2026-12-13 (Tier 25.5). Tier 25 scope wall; closes Tier 25.
    `AeSTTier25ScopeWall,
    -- ADDED 2026-12-13 (Tier 26.1). Minkowski (77d) seal.
    `AeSTBSZ77dMinkowskiSeal,
    -- ADDED 2026-12-13 (Tier 26.2). FLRW (77d) specialization.
    `AeSTFLRW77dSpecialization,
    -- ADDED 2026-12-13 (Tier 26.3). Joint Minkowski (77b)+(77d).
    `AeSTBSZ77bdJointMinkowski,
    -- ADDED 2026-12-13 (Tier 26.4). FLRW H block inventory update.
    `AeSTFLRWHBlockInventory,
    -- ADDED 2026-12-13 (Tier 26.5). Tier 26 scope wall; closes Tier 26.
    `AeSTTier26ScopeWall,
    -- ADDED 2026-12-13 (Tier 27.1). Minkowski (77f) seal.
    `AeSTBSZ77fMinkowskiSeal,
    -- ADDED 2026-12-13 (Tier 27.2). Full Minkowski (77) count ledger.
    `AeSTBSZ77MinkowskiFullCount,
    -- ADDED 2026-12-13 (Tier 27.3). ℝ³ shell marker; ¬AeST ℝ³ theorem.
    `AeSTR3ShellMarker,
    -- ADDED 2026-12-13 (Tier 27.4). Embed / obl4 gate marker.
    `AeSTEmbedGateMarker,
    -- ADDED 2026-12-13 (Tier 27.5). Tier 27 scope wall; closes Tier 27.
    `AeSTTier27ScopeWall,
    -- ADDED 2026-12-13 (Tier 28.1). FLRW (77f) specialization.
    `AeSTFLRW77fSpecialization,
    -- ADDED 2026-12-13 (Tier 28.2). Joint Minkowski 8-sector freeze.
    `AeSTBSZ77JointEightFreeze,
    -- ADDED 2026-12-13 (Tier 28.3). FLRW H inventory after (77f).
    `AeSTFLRWHBlockInventoryT28,
    -- ADDED 2026-12-13 (Tier 28.4). Curved-vs-pinned honesty wall.
    `AeSTCurvedVsPinnedWall,
    -- ADDED 2026-12-13 (Tier 28.5). Tier 28 scope wall; closes Tier 28.
    `AeSTTier28ScopeWall,
    -- ADDED 2026-12-13 (H0). Substrate identification SIP packet.
    `SubstrateIdentificationPacket,
    -- ADDED 2026-12-17 (H-09). Substrate -> mu_std conditional identification (BLK-3385).
    `SubstrateMuStdIdentification,
    -- ADDED 2026-12-17 (BLK-3385). Exact AQUAL inversion x(y), unique positive solution.
    `AqualExactInversion,
    -- ADDED 2026-12-17 (W5/BLK-3373). Egg Mexican-hat + finite-T phase structure.
    `EggMexicanHat,
    -- ADDED 2026-12-18 (BLK-3433 wrap line). Hawking-ledger monotonicity + sorted-channel edge.
    `BlackFunnelWrap,
    -- ADDED 2026-12-13 (H1). Constitutive μ_std selection packet.
    `ConstitutiveSelectionPacket,
    -- ADDED 2026-12-13 (H3). Bridge 001D Dirac stratum slice.
    `Bridge001DDiracSlice,
    -- ADDED 2026-12-13 (H5). Effective-fluid packet. File was committed without a root.
    `EffectiveFluidPacket,
    -- ADDED 2026-11-17. Cassini-SPARC symmetron screening window (2026-11-15 work):
    -- galaxy lower bound, scale upper bound => Cassini 2-sigma, integer witnesses.
    `CassiniSymmetronWindow,
    -- ADDED 2026-11-17. Fu et al. (2024) Eq. (4) vector-variation discrepancy (b vs 2b)
    -- and nonzero constrained Noether/Bianchi residual in 1+1 Minkowski space (PR #215 / BLK-1436 #5).
    `AeSTVectorNoetherResidual,
    -- ADDED 2026-11-17 (Issue #217 / BLK-1443, Muse). Parameterized scalar-channel
    -- calculus normalization J(Y) = 2 lam a^2 F_std(sqrt Y / a); calculus only.
    `AeSTParameterizedNormalization,
    -- ADDED 2026-11-17 (Issue #217 obligations 3-4). Arbitrary-dimension off-shell
    -- diffeomorphism Noether identity, minimal-coupling matter conservation, and C^2
    -- 1+1D curved-metric fderiv verification of div(sqrt(-g) V) and div T = E_chi d chi.
    `AeSTDiffeomorphismNoether,
    -- ADDED 2026-11-17 (PR #210). Adjacent root-data bookkeeping only; not a physical
    -- unification result.
    `StringTheoryBridge,
    -- ADDED 2026-11-17 (Wave 3 #1 BBN bounds + BLK-1450/BLK-1461 E8 x CP2 Spin^c Gate 2).
    -- Pure algebraic/arithmetic bounds on G_cosmo vs J_tot non-folding, zero-sum SU(3) twists,
    -- O(-1)^3/O(-4)^3 uniqueness, and E8 248 vs (27,3) chiral Spin^c charge-locking.
    `Wave3BBNAndSpinCCP2Bounds,
    -- ADDED 2026-11-17 (foundations audit 2026-11-13 Sec. 6 step 1). The canonical
    -- model-identity manifest as one Lean record, with open Sec. 7 questions stored as
    -- open slots. Data plus bookkeeping checks; proves no physics.
    `ModelIdentity,
    -- ADDED 2026-11-17. Wave/AeST theorems restated with their physics literals read
    -- from ModelIdentity.canonical; sabotage_model_identity.sh mutates each field.
    `ModelIdentityBindings,
    -- ADDED 2026-11-19 (O44/O15, BLK-1518/BLK-1522). Spin^c Dirac index polynomial on CP^2
    -- twisted by O(Q), Serre duality Q <-> -3 - Q (h^0=3 vs h^2=3), and Dolan cross-check.
    `CP2SpincIndex,
    -- ADDED 2026-11-19 (O44, BLK-1522). First formalizable chunks (B1-B3) of the
    -- diffeomorphism Noether identity in a t-only reduced 2D model.
    `NoetherScoping,
    -- ADDED 2026-11-19. Postulate R analytic induced-metric brane no-go (even on x >= 0),
    -- J_std''(y) blowup at y -> 0+, and exact analytic auxiliary-susceptibility supremum
    -- F_std(x) = sup over s in 0..1 of (s x^2/2 - (artanh s - s)/2).
    -- (No square brackets in comments here: verify_all_proofs.sh ends the roots range at the first one.)
    `PostulateRAnalyticNoGo,
    -- ADDED 2026-11-20. Single-metric AeST AQUAL & Tidal-QUMOND on-shell anisotropic stress,
    -- (Phi')^2 self-stress cancellation, exact Newtonian/deep-MOND O(v^4/c^4) slip ODEs,
    -- and standalone deep-MOND chi linear-slip no-go.
    `SingleMetricSlipCancellation,
    -- ADDED 2026-11-20. Coupled 2x2 AeST FLRW stability determinant factorization, SZ22 limit,
    -- all-k instability when M_gap^2 < 0, Qbar-independent power-law K_B lower bound, and
    -- universal running-lambda_s(Q) existence criterion (stiff p=2 no-go, global Cosh, AM-GM).
    `CoupledAeSTStabilityBounds,
    -- ADDED 2026-11-21 (BLK-1567). Adjacent E.H.Y.E.H. / Euclid / 4Leibniz Lean 4 companions
    -- landed for claim-gate resolution; no square brackets in comments inside roots.
    `EuclidWeakLensingTheory,
    `BandCircle,
    `SovereignConstants,
    -- ADDED 2026-12-15. Exact initial q-coefficient receipt for the classical
    -- E8 theta / Eisenstein / Ramanujan discriminant bridge; adjacent arithmetic, not physics.
    `E8ThetaRamanujanBridge,
    -- Companion q^4-q^6 coefficient and initial Hecke spot-check receipt;
    -- adjacent finite arithmetic, not general Hecke theory or physics.
    `E8ThetaRamanujanHeckeReceipt,
    -- ADDED 2026-12-15. Pinned-mathlib analytic discriminant coefficient
    -- receipt through q^6; modular-form arithmetic only, not lattice theta.
    `EisensteinDeltaCoefficients,
    -- ADDED 2026-12-16. Initial finite E8 lattice-shell comparison with
    -- actual E4 q-expansion coefficients; no analytic theta modularity.
    `E8ThetaInitialCoefficients,
    `BernoulliLegendreShell,
    `RimOffset,
    `IharaGraphRH,
    -- ADDED 2026-11-27. Zero-Mathlib Lean 4 companion for Unified Wick-CPT / Spin(8) / 3x2 Spine v2 audit.
    `UnifiedSpineGaps,
    -- ADDED 2026-11-27. Zero-Mathlib Lean 4 companion for Hill spherical vortex core and AdS5 acceleration algebra.
    `HillVortexCore,
    -- ADDED 2026-11-27. Zero-Mathlib Lean 4 companion for 3D phase-space dispersion quadrature law Q_3D(V/sigma).
    `DispersionQuadrature,
    -- ADDED 2026-11-27. Zero-Mathlib Lean 4 companion for Toeplitz / Fejer-Riesz YWR operator-system dual (arXiv:2609.40028).
    `ToeplitzYWRDual,
    -- ADDED 2026-11-27. Zero-Mathlib Lean 4 companion for AeST K_B curl-vortex energy balance (Angle 3).
    `AeSTCurlVortexBalance,
    -- ADDED 2026-11-27. Zero-Mathlib Lean 4 companion for Fata Morgana K-T risk bounds.
    `FataMorganaKTRisk,
    -- ADDED 2026-11-28 (Issues #186/#187). Exact nu6 sixth-power slope gap factorization,
    -- 1/(M6 - 1) single-valuedness threshold, C3 mass-term suppression, and R3 spatial projector trace orthogonality.
    `Nu6AndR3ScreeningBounds,
    -- Master-equation spine, promoted from imports/chyren_2026-12-01 (triage 2026-12-01).
    `AQUALWeakForm,
    `AQUALFirstVariation,
    `AQUALFluxAdditivity,
    `GalaxyLawInverse,
    `MasterEquationSpec,
    -- Triage batch 2 from imports/chyren_2026-12-01 (2026-12-01): physics modules, build test.
    `AqualDispersionLandmarks,
    `CovariantDualScalarSeesaw,
    `ITT_Definitions,
    `ITT_Lensing,
    `RebuildSheet01,
    `ShadowLadderStreams,
    `TraceWindowChirality,
    `ThreeBridges,
    `SON_Casimir,
    `GeometrodynamicaFormal,
    `ThetaFixedPoint,
    `ThetaDressingGeometry,
    `ChiralMirror,
    `TriScaleDynamicalFractal,
    -- SM-from-ITT program items 1-4, 6, 7 (2026-12-01).
    `SMGaugeFromSU5,
    `AGLPIndex,
    `ITTProgramLemmas,
    -- Three-postulate attack P4-P6 (2026-12-01).
    `PostulateReduction,
    `MuTermDiscreteSymmetry,
    `EquipartitionRestEnergy,
    -- First Rung (Muse, 2026-12-02) plus review companions (Claude Code CLI); adjacent.
    `FirstRungFinite,
    `FirstRungTension,
    `FirstRungTensionMax,
    `FirstRungGateChoice,
    -- SU(5) / heterotic lane (2026-11-30); adjacent, not Table 2. Registered 2026-12-01.
    `DoubletTripletSplit,
    `E6LightSlots,
    `E6TwentySevenSU5,
    `HyperchargeMatch,
    `KahlerPoint,
    `PancharatnamWindow,
    `SchoenBundle,
    `ThreeLabels,
    -- Inward Bridge Walk Angles 4-8 (2026-12-02; adjacent, not Table 2).
    `GKSLMinimaxBridge,
    `LensingMetricGeometry,
    `ExpanderQuantumChannel,
    `OrbifoldUCPBridge,
    `MestreNagaoConcentration,
    -- ADDED 2026-12-09 (BLK-2582). Measure-concentration successor rungs to
    -- MestreNagaoConcentration: Chebyshev T3, weighted exponential Markov
    -- (Chernoff), one-sided Cantelli tail, Hasse-normalized weighted tail
    -- concentration and its unweighted tail-count corollary.
    `MeasureConcentrationRungs,
    -- ADDED 2026-12-09 (Devin dispatch, RY-commissioned). Spherical cap measure
    -- concentration: exact cap fractions (S1, S2, S3), consistency with the
    -- cap/hemisphere normalisation, monotone shrinkage in dimension, geometric
    -- decay in the polar exponent, and the S2 cosine second moment.
    `SphericalCapConcentration,
    -- New Inward Bridge directions (2026-12-02; adjacent, not Table 2).
    `ExpanderTomographyBridge,
    `SymplecticSpinGlassBridge,
    `CategoryChaosCopulaBridge,
    -- R10 order accounting and the one-dimension-up chirality fact (2026-12-03; adjacent).
    `FirstRungOrder,
    `ChiralityOneUp,
    -- Balanced arithmetic founding identification aleph_0 = 0 (BLK-1930, 2026-12-04; adjacent).
    `BalancedArithmetic,
    -- Power-series valuation template for balanced arithmetic (BLK-1930 follow-up; adjacent). NOTE: no right-bracket may appear in this comment — verify_all_proofs.sh extracts roots via a sed range terminated by the first right-bracket and would truncate the list.
    `BalancedArithmeticValuation,
    -- Two directions through held: resUp and resDown invert the odds (adjacent).
    `HeldResolutionOdds,
    -- odds of the two directions read back through mu_derived (adjacent).
    `HeldOddsMu,
    -- live mu_std reads direction odds as a normalized two-component lean vector; algebra only.
    `HeldOddsMuStd,
    -- binary-entropy curvature is Bernoulli Fisher information; the zero-normalized
    -- potential for the Fisher-weighted quadratic lean is auxPot. Calculus only.
    `ChiralFisherPotential,
    -- conditional identity: latitude 1/(2*pi) pairs with celerity 1/sqrt(4*pi^2-1).
    `DeSitterGudermannianBridge,
    -- Poincaré's reservoir named as the vacuum: odds a/a_H, response = μ_std, thermal rapidity 1/(2π).
    `PoincareStep,
    -- trit-valued IE wall: sign sieve is the unique exact inversion (adjacent).
    `TritInclusionExclusion,
    -- inclusion-exclusion inverse: invert of bundle returns f on S (adjacent).
    `InclusionExclusionInverse,
    -- the two directions meet at lean one half; mu_std there is one over square root of two (adjacent).
    `HeldOddsFixedPoint,
    -- H10 is the mu round trip times x; DESI returns the pair (adjacent).
    `LegendreRoundTrip,
    -- the proved round trip stops at mu_derived and is not one over zeta (adjacent).
    `ZetaRoundTripWall,
    -- invert's weights are the unique exact sieve, so an exact trit inverse is impossible (adjacent).
    `InvertSieveUnique,
    -- held sizes give an explicit sieve defect and one log reserve each (adjacent).
    `ApproximateTritSieve,
    -- classical seed 0 names the note's Mandelbrot parameter set and its frontier (adjacent).
    `MandelbrotBoundary,
    -- Benford masses from the same note sum to one; a digit bin is not a ratio (adjacent).
    `BenfordDigitHypothesis,
    -- CA/lattice carrier candidate for the power-series slot map (BLK-1930 follow-up; adjacent).
    -- NOTE: no right-bracket may appear in this comment — verify_all_proofs.sh extracts roots via a sed range terminated by the first right-bracket and would truncate the list.
    `CellularAutomatonCarrier,
    `Basic,
    `ChiralRepetitionCode,
    `ChyrenLogic.Basic,
    `ChyrenLogic.Decoherence,
    `ChyrenLogic.Fidelity_Theta_Proof,
    `ChyrenLogic.HedgehogSoldering,
    `ChyrenLogic.HolonomyCasimirCode,
    `ChyrenLogic.LeptonNodalIndex,
    `ChyrenLogic.MuSimpleIdentities,
    `ChyrenLogic.Ordering,
    `ChyrenLogic.Phase,
    `ChyrenLogic.QeffDimension,
    `ChyrenLogic.RYTT_Primitives,
    `ChyrenLogic.SOConnectivity,
    `ChyrenLogic.SecondOrderTorsionEntropy,
    `ChyrenLogic.SovereignConfinement,
    `ChyrenLogic.SpectralGap,
    `ChyrenLogic.Stiefel,
    `ChyrenLogic.StiefelProjector,
    `ChyrenLogic.T14Constructor,
    `ChyrenLogic.TensionProof,
    `ChyrenLogic.ThetaStar,
    `ChyrenLogic.Threshold,
    `ChyrenLogic.TorsionfulModularHamiltonian,
    `ConsonantalSubshift,
    `Decoherence,
    `Fidelity_Theta_Proof,
    `Gods,
    `HBK_SelfAdjoint,
    `HedgehogSoldering,
    `HolonomyCasimirCode,
    `HopfThales,
    `JacobianLadder,
    `MuSimpleIdentities,
    `Ordering,
    `P_vs_NP_HolonomyNoGo,
    `P_vs_NP_v6_InterfaceAudit,
    `PerfectSO,
    `Phase,
    `PostulateLayer,
    `Problem01_Stiefel_Holonomy,
    `Problem02_Lindblad_SpectralGap,
    `QeffDimension,
    `QuartetHypercomplexOperators,
    `RamanujanAcoustics,
    `SecondOrderTorsionEntropy,
    `SpectralGap,
    `StiefelProjector,
    `T14Constructor,
    -- Three-Wall Constrained Emergence: Muse's corridor schema (BLK-2388/2389)
    -- plus the two bound instantiations (trit First-Rung pricing; T14 kernel
    -- possibility). NOTE: no right-bracket may appear in this comment —
    -- verify_all_proofs.sh extracts roots via a sed range terminated by the
    -- first right-bracket and would truncate the list.
    `ThreeWallCorridor,
    `ThreeWallCorridorBound,
    `ThreeWallCorridorConstructor,
    `ThetaStar,
    `Threshold,
    `TorsionfulModularHamiltonian,
    `WindingW,
    `ax_GenerationIndex,
    `yang_mills_sovereign,
    `SovereignGovernor,
    `GoldenThreadPolicy,
    -- Evolutionary recurrence probe algebra + IT-action orbit resummation
    -- obstruction (2026-12-22); manuscript Sec. "Evolutionary recurrence"
    -- and the O15 capacity-relaxation mechanism algebra.
    `EvolutionaryRecurrence,
    `ITActionOrbitResummation,
    `AeSTH3P2GaugeFixedPositivity,
    `DressedKernelExt,
  ]

/-!
Production gate (BLK-3036). `ResNova.Gated` is the import lock.
`resnova-audit` walks a compiled environment. Canary modules stay out of the gate.
-/
lean_lib «ResNovaGate» where
  srcDir := "."
  roots := #[`ResNova.Gated]

lean_lib «ResNovaCanary» where
  srcDir := "."
  roots := #[
    `ResNova.Canary.PlantedSorry,
    `ResNova.Canary.PlantedAxiom,
    `ResNova.Canary.PlantedVacuous
  ]

lean_exe «resnova-audit» where
  root := `Audit.EnvWalker
  supportInterpreter := true

