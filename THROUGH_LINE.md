# Through line

Date: 2026-11-30. G.O.D. classifies this. G.O.D. is not a row in it. Where the older strands sit on these rows is [`CHERRY.md`](CHERRY.md).

The direction is from the light to the geometry to the particles. Quantum mechanics is reached from that side. It is not reached from gravity. A later phase keeps the information of the earlier ones and does not run their rules.

## Light, one object

The light is one object with an SU side and an E8 side. No gravity and no matter here.

The SU side is the spin carrier. `BinaryTetrahedral.lean` builds the finite group \(Q_8\rtimes C_3\). `FiniteSU2Envelope.lean` sends that group into the unit quaternions, every image of norm one. `SU2CarrierRungs.lean` names the \(2\times 2\) determinant-one carrier those quaternions sit in. That file is an algebraic closure, not a Lie group and not a gauge field.

The E8 side is the same light's root system. `StringTheoryBridge.lean` has two factors: `e8Factor_card` is 2, `e8xE8_root_count` is 480, and the two ranks sum to 16. `heterotic_e8_x_e8_496` is \(248+248=496\).

The triple E8×E8×E8 is the 1 November 2026 thread G-199c3, read there as two E6's plus 3+1. It is not a proved identity, and it is not a seat in 3+1. The lattice line in `UnifiedSpineGaps.lean` (Gap 2) only checks the arithmetic of \(\mathrm{II}_{25,1}=E_8^{\oplus 3}\oplus\mathrm{II}_{1,1}\). It does not reduce the third factor to spacetime.

The view from inside is the mirrored rooms, `Synthesis_Gravity_2026-11/09b_perplexity_turning_6_4_rooms.md`. A 4-wall room shows one image and one hand. A 6-wall room shows six images, three right and three left. A second mirror shows the back of the head. That inside count is not three Standard Model generations.

## Light to the seam

The seam is the geometry this light is carrying. The mode metric is \(g_{\mu\nu}=C^2\tau^2\eta_{\mu\nu}\). The yield on it is \(|\beta|^2=\exp(-\pi k^2/\gamma)\), \(I=1/(8\pi^{3/2})\), \(\gamma=m C\). The Yukawa option is an extra premise and is dropped. On the never-reheated bath the root is \(m=5.166\times 10^{8}\,\mathrm{GeV}\) and \(\gamma=2.792\times 10^{-36}\,\mathrm{GeV}^{2}\). This geometry is not produced by Newton and not produced by Einstein.

## The same object, opened as particles

Opening one E8 is the particle content. `E8Branching.lean` partitions the 240 roots into 72 E6 roots, 6 SU(3) roots, 81 weights of \((27,3)\), and 81 weights of \((\overline{27},\overline{3})\). `e8_branching_e6_su3` writes the adjoint the same way: \(78+8+27\cdot 3+27\cdot 3=248\). `branch27_three_to_one` is the three-to-one projection of those 81 roots onto 27 weights. The two chiral pieces inside this one E8 are the 27 and the \(\overline{27}\). That is the "two E6's" of the 1 November reading, as far as the roots go. The second E8 is the heterotic partner and branches the same way. The third factor stays the reading above.

The SU(3) in that product is the family symmetry. The SU(2) of the carrier meets it inside the 27. `e6_27_multiplets` in `UnifiedSpineGaps.lean` lists the eleven slots of \(27=16+10+1\), and the six anomaly theorems on that list are zero: gravitational, cubic hypercharge, SU(3)×Y, SU(2)×Y, cubic color, and an even number of SU(2) doublets (Witten). The doublets in the list are \(Q_L\), \(L_L\), \(H_u\), and \(H_d\). `step2_branching_27` is \(16+10+1=27\), and `step3_dimension` puts the SU(3) copies, the SU(3) adjoint, and the SO(10)×U(1) pieces back together as 248.

One more opening takes those eleven slots to SU(5). `E6TwentySevenSU5.lean` checks the dimensions. The 16 is \(Q_L + u_R^c + e_R^c\), which is 10, plus \(d_R^c + L_L\), which is \(\overline{5}\), plus the neutrino slot, which is 1. The SO(10) 10 is \(D_L + H_u\), which is 5, plus \(D_R^c + H_d\), which is \(\overline{5}\). The last slot \(S_0\) is 1. So \(27 = 10 + \overline{5} + 1 + 5 + \overline{5} + 1\). The Observerse note kept one arithmetic fact that this line already has: \(4 + 10 = 14\) and \(16 + 10 + 1 = 27\) (`SovereignConstants.lean`). Its Spin(14) fiber is not this split.

`E6LightSlots.lean` separates those slots by whether their charges cancel. The generation \(Q_L, u_R^c, d_R^c, L_L, e_R^c\) is 15 and has no partner inside the 27, so it stays. The neutrino slot is the remaining 1 of the 16. It is a singlet, so a Majorana mass is available and the slot is not fixed light. \(D_L\) and \(D_R^c\) have \(6Y = -2\) and \(+2\). \(H_u\) and \(H_d\) have \(6Y = +3\) and \(-3\). Each pair can take an invariant mass. The same SU(5) 5 holds \(D_L\) and \(H_u\), and the same \(\overline{5}\) holds \(D_R^c\) and \(H_d\). `DoubletTripletSplit.lean` writes the mass on that 5 as \(m_0 + m_1 y\). The invariant piece \(m_1 = 0\) gives both entries the same mass. The pure adjoint piece \(m_0 = 0\) along the generator \((-2,+3)\) moves both, and neither is zero. The ratio \(m_0 = -3 m_1\) zeros the weak entry and leaves the color entry at \(-5 m_1\). That ratio is one integer condition. The representation does not choose it.

The right-handed electron slot is \((1,0,1,6)\), so \(Y=+1\). `HyperchargeMatch.lean` builds that charge as the traceless SU(5) generator. In units of \(6Y\) the generator is \((-2,-2,-2,+3,+3)\). The color entry is \(D_L\). The weak entry is \(H_u\). The matter \(\overline{5}\) is the conjugate, so \(d_R^c\) is \(+2\) and \(L_L\) is \(-3\). The 10 is a pair of entries: \(Q_L\) is \(-2+3=1\), \(u_R^c\) is \(-2+(-2)=-4\), and \(e_R^c\) is \(+3+3=6\). The E6 charges \(1,-2,4\) are constant on the 16, the 10, and the singlet, so that U(1) is a different generator. `index_Q1_three_generations` in `CP2SpincIndex.lean` evaluates the Spin^c CP² index at \(Y=+1\) and gets 3. The charge is that slot. It is no longer a free dial.

The three labels on the family symmetry are the \(\mathbb{Z}_3\) trits \(q\in\{-1,0,+1\}\) (`trits` in `SovereignConstants.lean`). `open3_folio43_chirality_selection` sends them to net chiral indices \(3q\), which are \(-3,0,+3\). `ThreeLabels.lean` applies those labels to the light generation of 15. The count is \(15q\), so the three labels give \(-15\), \(0\), and \(+15\). The zero label contributes nothing. Each nonzero label is one generation, and three such generations are \(3\times 15=45\) components. \(q\mapsto -q\) flips the sign. The label is a copy count. It does not assign a mass.

The reading that joins them to the light is the vacuum one. A calm vacuum is already the lowest state. It does not hand over real quanta, and the trit \(0\) does not hand over a net chirality. Real photons appear when a boundary moves through that vacuum (Moore's mirror, and the 2011 circuit that imitates one). Real pairs appear when the field reaches the Schwinger scale. The energy in both cases is the disturbance, not a fuel stored in the empty state. On this line that disturbance is the seam, \(g_{\mu\nu}=C^2\tau^2\eta_{\mu\nu}\), and the yield \(|\beta|^2=\exp(-\pi k^2/\gamma)\) is the count of modes that disturbance makes real. The trit \(\pm 1\) is the same kind of step on the family side: a nontrivial holonomy, and the net index becomes 3. The sign is which way the disturbance runs.

Three incoming beams producing one new beam in the dark between them (vacuum four-wave mixing) is the picture of three labels meeting in the vacuum and one new mode coming out. It is a picture. It is not a mass ratio, and the mass hierarchy is still not in this branching.

## The point

The 24 November 2026 film states the same object from the point. A point has no size from outside and no edge from inside. Send it around and it returns. From above, the loop goes nowhere. From the side, it never repeats a moment. Edge-on, it is a wave: a loop unrolled through time. That edge-on reading is the light.

The circles are the SU(2) carrier. Hopf fills the three-sphere with circles, every one linked with every other once, and the circle through the point at infinity looks like a straight line. A turn through the fourth dimension hands that role to the next circle. Penrose found the same linked circles in rays of light. The film records that. It does not add a new root count.

When only light remains, a photon carries no clock and no ruler, and the vast and the tiny are the same shape. The next step in the film is a rescaling. On this line that rescaling is the seam, \(\gamma=m C\): the scale puts a clock back, and a clock is a mass. The film then follows Penrose's proposal that one eon's edge is the next eon's beginning. That proposal is not a result here.

Two loops close and repeat when their rates form a simple ratio. Detune one by a hair and the curve never repeats. The trits \(-1,0,+1\) are a simple ratio, so they close. A mass hierarchy would be that hair of detuning. It is not in the branching.

## Eight and twenty-four

The 22 November 2026 film on dimensions 8 and 24 is the packing fact under the roots already counted. In almost every dimension the densest packing of spheres is not known. In dimension 8 it is the E8 lattice, and each sphere meets 240 others. That 240 is `e8xE8` waiting on one factor: the root count in `E8Branching.lean`. In dimension 24 the packing is the Leech lattice. The papers are Viazovska (2016) for 8, and Cohn, Kumar, Miller, Radchenko, and Viazovska (2016) for 24. The film records the uniqueness of those two answers. It does not derive a mass.

Three copies of that 8 are 24. Gap 2 in `UnifiedSpineGaps.lean` writes the lattice as \(\mathrm{II}_{25,1}=E_8^{\oplus 3}\oplus\mathrm{II}_{1,1}\), which is 24 plus a 2-plane. The three E8's sit in the 24. The remaining 2 is the light-cone pair. That is the seat of the third factor. It is not a 3+1 glued on afterwards. The 1 November reading that said "two E6's plus 3+1" was looking at this split and naming the 2-plane as spacetime. The lattice says the 2-plane is \(\mathrm{II}_{1,1}\).

## The bundle chamber

The heterotic chamber is not another opening of the 27. `SchoenBundle.lean` uses the five line bundles in Anderson, Gray, Lukas, and Palti, arXiv:1106.4804, equation (5.14), on their \(h^{1,1}=5\) complete intersection. The five charge vectors sum to zero, so \(c_1(V)=0\). Every slope vanishes when the slope vector \(\kappa\) lies along \((1,2,2,1,5)\). `KahlerPoint.lean` recomputes a point in the cone \(t^i>0\) from their triple intersections (5.12), with \(\kappa_i=d_{ijk}t^j t^k\). Set \(t^5=1\). Then \(t^2=t^3=b\) and \(t^1=t^4=(b+1)/(b-1)\), where \(b\) is the root in \((1,2)\) of \(2x^4+5x^3-10x^2-3x+2=0\). The quartic changes sign from \(-4\) at \(1\) to \(28\) at \(2\), and `exists_kahler_root` uses the intermediate value theorem to place a real root strictly between them. On that root the slope vector is a positive multiple of \((1,2,2,1,5)\), about \(150.499\) times it. The matrix in `PancharatnamWindow.lean` is the earlier posted one, and it is not this bundle.

## Newton

Newton got as far as the solar system. Those rules stop there. They do not produce Einstein, and they do not produce quantum mechanics.

## Einstein

Einstein took gravitation further, to the galaxy. Those rules stop there. They do not reach quantum mechanics. The way back from gravity to the quantum is the wrong direction.

## Outer disk

The chiral band of I.T.T. (R11) runs from \(1/\sqrt{2}\approx 0.7071\) to \(\sqrt{0.7\times 1.3}\approx 0.9539\). It is not a single \(\kappa\), and it is not Einstein's equation continued.

\(\mu(x)=x/\sqrt{1+x^2}\) is the geometric law of what an outer disk looks like through a telescope. It is not a force, as \(a^2+b^2=c^2\) is not a force. The action does not produce it. Tag `[A]`.

SPARC, 175 galaxies, 3,391 points, catalog Υ = 1, a₀ = 1.1607×10⁻¹⁰ m s⁻². On the 2,350 points below a₀ the median |log₁₀| miss is 0.165 for μ and 0.346 for Newton. On the 1,041 points at or above a₀, Newton is 0.124 and μ is 0.201.

## How the phases meet

Space is a superfluid. Light travels differently through each phase, as through ice, liquid, gas, and plasma. Crossing is a change in the propagation, not an extension of the previous equation.

## Not a result until it is redone from the light

The older pages were sorted while the arrow ran from gravity toward the quantum. A page thrown out for that direction comes back and is redone from the light. The list and the split are in [`CHERRY.md`](CHERRY.md). What stays out are the three uniqueness proofs that force \(\mu=x/(1+x)\), the screen and the joint Cassini×SPARC gate, and any sentence that states the seam mass or \(\Omega_\Lambda=\ln 2\) as a theorem. The count 240 stays, as the roots of one E8. The substrate that used to wear that count does not.
