import Mathlib.Analysis.SpecialFunctions.Arsinh
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Tactic

/-!
# H0 — Substrate Identification Packet (SIP)

## Method (binding)

What cannot yet be derived from a more primitive dynamical law is stated
as a **constitutive hypothesis** of the theory. Everything that follows
from that hypothesis plus algebra is a **theorem**. Whatever physics
remains after the theorems is a **prediction**.

No laboratory agreement is required to close this packet.

## Constitutive hypothesis (SIP)

For a held-direction lean `p ∈ (0,1)`:

* **Object face.** `x_phys = odds(p) = p/(1−p)`.
* **Response face.** `μ_phys = mu_std(x_phys) = x_phys/√(1+x_phys²)`.

## Theorems under SIP

Normalized lean, tanh/arsinh velocity, direction components sum of squares = 1,
reciprocity, perfect-hold `(1, 1/√2)`.

## Predictions

* P1: measured `|∇Φ|/a₀` = measured odds of the held lean.
* P2: measured μ = `tanh(arsinh x)`.
* P3: direction swap inverts odds and exchanges μ components.

`0 sorry`.
-/

namespace ResNova.SubstrateIdentificationPacket

open Real

noncomputable section

/-- Live interpolating function. -/
def mu_std (x : ℝ) : ℝ := x / Real.sqrt (1 + x ^ 2)

/-- Odds of a lean in (0,1). -/
def odds (p : ℝ) : ℝ := p / (1 - p)

def upLean (p : ℝ) : ℝ := p
def downLean (p : ℝ) : ℝ := 1 - p

/-- Constitutive H0 hypothesis: object face + response face. -/
structure SIP (p : ℝ) (hp0 : 0 < p) (hp1 : p < 1) where
  x_phys : ℝ
  mu_phys : ℝ
  object_face : x_phys = odds (upLean p)
  response_face : mu_phys = mu_std x_phys

theorem mu_std_eq_tanh_arsinh (x : ℝ) :
    mu_std x = Real.tanh (Real.arsinh x) := by
  unfold mu_std
  exact (Real.tanh_arsinh x).symm

theorem mu_std_up_odds_normalized (p : ℝ) (hp0 : 0 < p) (hp1 : p < 1) :
    mu_std (odds (upLean p)) = p / Real.sqrt (p ^ 2 + (1 - p) ^ 2) := by
  have hcomp : 0 < 1 - p := by linarith
  have hcomp_ne : (1 : ℝ) - p ≠ 0 := ne_of_gt hcomp
  have hsplit :
      1 + (p / (1 - p)) ^ 2 = (p ^ 2 + (1 - p) ^ 2) / (1 - p) ^ 2 := by
    field_simp [hcomp_ne]
    ring
  have hsqrt :
      Real.sqrt (1 + (p / (1 - p)) ^ 2) =
        Real.sqrt (p ^ 2 + (1 - p) ^ 2) / (1 - p) := by
    rw [hsplit, Real.sqrt_div' _ (sq_nonneg (1 - p)), Real.sqrt_sq hcomp.le]
  unfold mu_std upLean odds
  rw [hsqrt]
  field_simp [hcomp_ne]

theorem mu_std_down_odds_normalized (p : ℝ) (hp0 : 0 < p) (_hp1 : p < 1) :
    mu_std (odds (downLean p)) =
      (1 - p) / Real.sqrt (p ^ 2 + (1 - p) ^ 2) := by
  have hp_ne : p ≠ 0 := ne_of_gt hp0
  have hsplit :
      1 + ((1 - p) / p) ^ 2 = (p ^ 2 + (1 - p) ^ 2) / p ^ 2 := by
    field_simp [hp_ne]
  have hsqrt :
      Real.sqrt (1 + ((1 - p) / p) ^ 2) =
        Real.sqrt (p ^ 2 + (1 - p) ^ 2) / p := by
    rw [hsplit, Real.sqrt_div' _ (sq_nonneg p), Real.sqrt_sq hp0.le]
  unfold mu_std downLean odds
  have hden : (1 : ℝ) - (1 - p) = p := by ring
  rw [hden, hsqrt]
  field_simp [hp_ne]

theorem direction_components_square_to_one (p : ℝ) (hp0 : 0 < p) (hp1 : p < 1) :
    mu_std (odds (upLean p)) ^ 2 + mu_std (odds (downLean p)) ^ 2 = 1 := by
  rw [mu_std_up_odds_normalized p hp0 hp1, mu_std_down_odds_normalized p hp0 hp1]
  have hpos : 0 < p ^ 2 + (1 - p) ^ 2 := by positivity
  rw [div_pow, div_pow, Real.sq_sqrt hpos.le]
  field_simp [hpos.ne']

theorem directions_invert_odds (p : ℝ) (hp0 : 0 < p) (hp1 : p < 1) :
    odds (downLean p) = 1 / odds (upLean p) := by
  unfold downLean upLean odds
  have hcomp : (1 : ℝ) - p ≠ 0 := by linarith
  have hp_ne : p ≠ 0 := ne_of_gt hp0
  have hp' : (1 : ℝ) - (1 - p) = p := by ring
  rw [hp']
  field_simp [hcomp, hp_ne]

theorem mu_std_at_one : mu_std (1 : ℝ) = 1 / Real.sqrt 2 := by
  unfold mu_std
  norm_num

/-- Under SIP, μ_phys is the normalized up lean. -/
theorem mu_phys_eq_normalized_lean
    (p : ℝ) (hp0 : 0 < p) (hp1 : p < 1) (s : SIP p hp0 hp1) :
    s.mu_phys = p / Real.sqrt (p ^ 2 + (1 - p) ^ 2) := by
  calc s.mu_phys
      = mu_std s.x_phys := s.response_face
    _ = mu_std (odds (upLean p)) := by rw [s.object_face]
    _ = p / Real.sqrt (p ^ 2 + (1 - p) ^ 2) :=
        mu_std_up_odds_normalized p hp0 hp1

theorem mu_phys_eq_tanh_arsinh
    (p : ℝ) (hp0 : 0 < p) (hp1 : p < 1) (s : SIP p hp0 hp1) :
    s.mu_phys = Real.tanh (Real.arsinh s.x_phys) := by
  rw [s.response_face]
  exact mu_std_eq_tanh_arsinh s.x_phys

def mu_down_phys (p : ℝ) (hp0 : 0 < p) (hp1 : p < 1) (_s : SIP p hp0 hp1) : ℝ :=
  mu_std (odds (downLean p))

theorem direction_components_complete
    (p : ℝ) (hp0 : 0 < p) (hp1 : p < 1) (s : SIP p hp0 hp1) :
    s.mu_phys ^ 2 + mu_down_phys p hp0 hp1 s ^ 2 = 1 := by
  unfold mu_down_phys
  have hx : s.mu_phys = mu_std (odds (upLean p)) := by
    rw [s.response_face, s.object_face]
  rw [hx]
  exact direction_components_square_to_one p hp0 hp1

theorem reciprocity_odds
    (p : ℝ) (hp0 : 0 < p) (hp1 : p < 1) (_s : SIP p hp0 hp1) :
    odds (downLean p) = 1 / odds (upLean p) :=
  directions_invert_odds p hp0 hp1

theorem perfect_hold
    (p : ℝ) (hp : p = 1 / 2)
    (s : SIP p (by subst p; norm_num) (by subst p; norm_num)) :
    s.x_phys = 1 ∧ s.mu_phys = 1 / Real.sqrt 2 := by
  subst p
  have hx : s.x_phys = odds (upLean (1 / 2)) := s.object_face
  have h1 : odds (upLean (1 / 2 : ℝ)) = 1 := by
    unfold upLean odds; norm_num
  refine ⟨?_, ?_⟩
  · rw [hx, h1]
  · have hx1 : s.x_phys = 1 := by rw [hx, h1]
    rw [s.response_face, hx1]
    exact mu_std_at_one

def sip_is_constitutive_hypothesis : Prop := True
theorem sip_constitutive : sip_is_constitutive_hypothesis := trivial

def sip_derived_from_action : Prop := False
theorem sip_not_derived_from_action : ¬ sip_derived_from_action :=
  fun h => nomatch h

theorem h0_ledger
    (p : ℝ) (hp0 : 0 < p) (hp1 : p < 1) (s : SIP p hp0 hp1) :
    s.mu_phys = p / Real.sqrt (p ^ 2 + (1 - p) ^ 2) ∧
    s.mu_phys = Real.tanh (Real.arsinh s.x_phys) ∧
    s.mu_phys ^ 2 + mu_down_phys p hp0 hp1 s ^ 2 = 1 ∧
    odds (downLean p) = 1 / odds (upLean p) ∧
    sip_is_constitutive_hypothesis ∧
    ¬ sip_derived_from_action :=
  ⟨mu_phys_eq_normalized_lean p hp0 hp1 s,
   mu_phys_eq_tanh_arsinh p hp0 hp1 s,
   direction_components_complete p hp0 hp1 s,
   reciprocity_odds p hp0 hp1 s,
   sip_constitutive,
   sip_not_derived_from_action⟩

end

end ResNova.SubstrateIdentificationPacket
