module

-- SPDX-License-Identifier: MIT
public import FormalAtlas.Defs
import FormalAtlas

/-!
# Solution — Zero-Sorry Proofs Matching `Challenge.lean` (`v0.11.0`)

Exports all 79 headline theorems across 8 open-problem domains in `FormalAtlas.Challenge`
with exact signature match for `lake comparator --config comparator.json --paranoid`.
-/

namespace FormalAtlas.Challenge

-- I. Collatz (48)
public theorem thm_collatz_cylinder_affine_law (d : Nat) (q r : Int) :
    iter T d ((2 : Int) ^ d * q + r) =
      (3 : Int) ^ (oddCount T d r) * q + iter T d r :=
  collatz_cylinder_affine_law d q r

public theorem thm_collatz_exact_intercept_law (d : Nat) (x : Int) :
    (2 : Int) ^ d * iter T d x =
      (3 : Int) ^ (oddCount T d x) * x + wordIntercept (parityWord T d x) :=
  collatz_exact_intercept_law d x

public theorem thm_terras_parity_word_bijection (d : Nat) :
    (∀ x y : Int, 0 ≤ x → x < (2 : Int) ^ d → 0 ≤ y → y < (2 : Int) ^ d →
      parityWord T d x = parityWord T d y → x = y) ∧
    (∀ w : List Bool, w.length = d →
      ∃ r : Int, 0 ≤ r ∧ r < (2 : Int) ^ d ∧ parityWord T d r = w) :=
  terras_parity_word_bijection d

public theorem thm_collatz_descent_certificate_sound (d : Nat) (q r : Int)
    (hsub : (3 : Int) ^ (oddCount T d r) < (2 : Int) ^ d)
    (hq : iter T d r - r < ((2 : Int) ^ d - (3 : Int) ^ (oddCount T d r)) * q) :
    iter T d ((2 : Int) ^ d * q + r) < (2 : Int) ^ d * q + r :=
  collatz_descent_certificate_sound d q r hsub hq

public theorem thm_collatz_no_finite_subcritical_cover (d : Nat) :
    iter T d (-1) = -1 ∧
    oddCount T d (-1) = d ∧
    (2 : Int) ^ d ≤ (3 : Int) ^ (oddCount T d (-1)) :=
  collatz_no_finite_subcritical_cover d

public theorem thm_collatz_spine_ladder_identity (d : Nat) (x : Int) :
    let o := oddCount T d x
    let c := wordIntercept (parityWord T d x)
    (2 : Int) ^ d * (((2 : Int) ^ d - (3 : Int) ^ o) * iter T d x - c) =
      (3 : Int) ^ o * (((2 : Int) ^ d - (3 : Int) ^ o) * x - c) :=
  collatz_spine_ladder_identity d x

public theorem thm_collatz_positivity_localization (w : List Bool)
    (hsuper : (2 : Int) ^ w.length < (3 : Int) ^ wordOddCount w) :
    (3 : Int) ^ wordOddCount w - (2 : Int) ^ w.length ≤ wordIntercept w :=
  collatz_positivity_localization w hsuper

public theorem thm_collatz_epsilon_invariance_barrier :
    (∀ d : Nat,
      (∀ x y : Int, 0 ≤ x → x < (2 : Int) ^ d → 0 ≤ y → y < (2 : Int) ^ d →
        parityWord TMinus d x = parityWord TMinus d y → x = y) ∧
      (∀ w : List Bool, w.length = d →
        ∃ r : Int, 0 ≤ r ∧ r < (2 : Int) ^ d ∧ parityWord TMinus d r = w)) ∧
    (iter TMinus 3 5 = 5 ∧ (2 : Int) ^ 3 < (3 : Int) ^ (oddCount TMinus 3 5)) ∧
    (iter TMinus 11 17 = 17 ∧ (2 : Int) ^ 11 < (3 : Int) ^ (oddCount TMinus 11 17)) :=
  collatz_epsilon_invariance_barrier

public theorem thm_collatz_cycle_equation (d : Nat) (x : Int) (hcyc : iter T d x = x) :
    ((2 : Int) ^ d - (3 : Int) ^ (oddCount T d x)) * x = wordIntercept (parityWord T d x) :=
  collatz_cycle_equation d x hcyc

public theorem thm_collatz_parity_word_append (f : Int → Int) (d1 d2 : Nat) (x : Int) :
    parityWord f (d1 + d2) x = parityWord f d1 x ++ parityWord f d2 (iter f d1 x) :=
  collatz_parity_word_append f d1 d2 x

public theorem thm_collatz_negative_cycles :
    (iter T 3 (-5) = -5 ∧ (2 : Int) ^ 3 < (3 : Int) ^ (oddCount T 3 (-5))) ∧
    (iter T 11 (-17) = -17 ∧ (2 : Int) ^ 11 < (3 : Int) ^ (oddCount T 11 (-17))) :=
  collatz_negative_cycles

public theorem thm_collatz_zero_fixed_point (d : Nat) :
    iter T d 0 = 0 ∧ oddCount T d 0 = 0 :=
  collatz_zero_fixed_point d

public theorem thm_collatz_intercept_nonneg (w : List Bool) :
    0 ≤ wordIntercept w :=
  collatz_intercept_nonneg w

public theorem thm_collatz_parity_word_length (f : Int → Int) (d : Nat) (x : Int) :
    (parityWord f d x).length = d :=
  collatz_parity_word_length f d x

public theorem thm_collatz_positive_cycle_has_odd_step (d : Nat) (x : Int)
    (hd : 1 ≤ d) (hx : 0 < x) (hcyc : iter T d x = x) :
    1 ≤ oddCount T d x :=
  collatz_positive_cycle_has_odd_step d x hd hx hcyc

public theorem thm_collatz_positive_cycle_intercept_pos (d : Nat) (x : Int)
    (hd : 1 ≤ d) (hx : 0 < x) (hcyc : iter T d x = x) :
    0 < wordIntercept (parityWord T d x) :=
  collatz_positive_cycle_intercept_pos d x hd hx hcyc

public theorem thm_collatz_positive_cycle_subcritical (d : Nat) (x : Int)
    (hd : 1 ≤ d) (hx : 0 < x) (hcyc : iter T d x = x) :
    (3 : Int) ^ (oddCount T d x) < (2 : Int) ^ d ∧
    (2 : Int) ^ d - (3 : Int) ^ (oddCount T d x) ≤ wordIntercept (parityWord T d x) :=
  collatz_positive_cycle_subcritical d x hd hx hcyc

public theorem thm_collatz_no_positive_cycle_d1 (x : Int) (hx : 0 < x) :
    iter T 1 x ≠ x :=
  collatz_no_positive_cycle_d1 x hx

public theorem thm_collatz_positive_cycle_one_odd (d : Nat) (x : Int)
    (hd : 1 ≤ d) (hx : 0 < x) (hcyc : iter T d x = x) (ho : oddCount T d x = 1) :
    d = 2 ∧ (x = 1 ∨ x = 2) :=
  collatz_positive_cycle_one_odd d x hd hx hcyc ho

public theorem thm_collatz_positive_cycle_two_odd (d : Nat) (x : Int)
    (hd : 1 ≤ d) (hx : 0 < x) (hcyc : iter T d x = x) (ho : oddCount T d x = 2) :
    d = 4 ∧ (x = 1 ∨ x = 2) :=
  collatz_positive_cycle_two_odd d x hd hx hcyc ho

public theorem thm_collatz_2adic_isometry (d : Nat) (x y : Int) :
    parityWord T d x = parityWord T d y ↔ (x - y) % ((2 : Int) ^ d) = 0 :=
  collatz_2adic_isometry d x y

public theorem thm_collatz_periodic_spine_congruence (w : List Bool) (k : Nat) (x : Int)
    (hw : 1 ≤ w.length) :
    (spineDenom w * x - wordIntercept w) % ((2 : Int) ^ k) = 0 ↔
      parityWord T k x = periodicPrefix w k :=
  collatz_periodic_spine_congruence w k x hw

public theorem thm_collatz_odd_unit_lock_valuation_isometry (w v : List Bool) (k : Nat)
    (hw : 1 ≤ w.length) (hv : 1 ≤ v.length) :
    (wordIntercept w * spineDenom v - wordIntercept v * spineDenom w) % ((2 : Int) ^ k) = 0 ↔
      periodicPrefix w k = periodicPrefix v k :=
  collatz_odd_unit_lock_valuation_isometry w v k hw hv

public theorem thm_collatz_fine_wilf_spine_ceiling (w v : List Bool)
    (hw : 1 ≤ w.length) (hv : 1 ≤ v.length)
    (hne : wordIntercept w * spineDenom v ≠ wordIntercept v * spineDenom w) :
    (wordIntercept w * spineDenom v - wordIntercept v * spineDenom w) %
      ((2 : Int) ^ (w.length + v.length - Nat.gcd w.length v.length)) ≠ 0 :=
  collatz_fine_wilf_spine_ceiling w v hw hv hne

public theorem thm_collatz_trivial_cycle_orbit (k : Nat) :
    iter T (2 * k) 1 = 1 ∧ iter T (2 * k + 1) 1 = 2 ∧
    iter T (2 * k) 2 = 2 ∧ iter T (2 * k + 1) 2 = 1 :=
  collatz_trivial_cycle_orbit k

public theorem thm_collatz_no_nontrivial_positive_cycle_le_7 (d : Nat) (x : Int)
    (hd1 : 1 ≤ d) (hd7 : d ≤ 7) (hx : 0 < x) (hcyc : iter T d x = x) :
    x = 1 ∨ x = 2 :=
  collatz_no_nontrivial_positive_cycle_le_7 d x hd1 hd7 hx hcyc

public theorem thm_collatz_no_positive_cycle_odd_le_7 (d : Nat) (x : Int)
    (hd1 : 1 ≤ d) (hd7 : d ≤ 7) (hodd : d % 2 = 1) (hx : 0 < x) :
    iter T d x ≠ x :=
  collatz_no_positive_cycle_odd_le_7 d x hd1 hd7 hodd hx

public theorem thm_collatz_catalytic_reversible_cylinder (d : Nat) (q r acc cat : Int) :
    catCollatzStep d q r acc cat = (acc + iter T d ((2 : Int) ^ d * q + r), cat) :=
  collatz_catalytic_reversible_cylinder d q r acc cat

public theorem thm_collatz_positive_cycle_three_odd (d : Nat) (x : Int)
    (hd : 1 ≤ d) (hx : 0 < x) (hcyc : iter T d x = x) (ho : oddCount T d x = 3) :
    d = 6 ∧ (x = 1 ∨ x = 2) :=
  collatz_positive_cycle_three_odd d x hd hx hcyc ho

public theorem thm_collatz_intercept_upper_bound (w : List Bool) :
    wordIntercept w ≤ (2 : Int) ^ (w.length - wordOddCount w) *
      ((3 : Int) ^ (wordOddCount w) - (2 : Int) ^ (wordOddCount w)) :=
  collatz_intercept_upper_bound w

public theorem thm_collatz_cycle_amplitude_ceiling (d : Nat) (x : Int)
    (hd : 1 ≤ d) (hx : 0 < x) (hcyc : iter T d x = x) :
    let o := oddCount T d x
    ((2 : Int) ^ d - (3 : Int) ^ o) * x ≤
      (2 : Int) ^ (d - o) * ((3 : Int) ^ o - (2 : Int) ^ o) :=
  collatz_cycle_amplitude_ceiling d x hd hx hcyc

public theorem thm_collatz_sign_conjugacy (d : Nat) (x : Int) :
    iter T d (-x) = - iter TMinus d x ∧ oddCount T d (-x) = oddCount TMinus d x :=
  collatz_sign_conjugacy d x

public theorem thm_collatz_mod3_chiral_asymmetry (x : Int) (hodd : x % 2 ≠ 0) :
    T x % 3 = 2 ∧ TMinus x % 3 = 1 :=
  collatz_mod3_chiral_asymmetry x hodd

public theorem thm_collatz_intercept_not_div3 (w : List Bool) (ho : 1 ≤ wordOddCount w) :
    wordIntercept w % 3 ≠ 0 :=
  collatz_intercept_not_div3 w ho

public theorem thm_collatz_cycle_no_div3 (d : Nat) (x : Int)
    (hd : 1 ≤ d) (hx : x ≠ 0) (hcyc : iter T d x = x) :
    x % 3 ≠ 0 :=
  collatz_cycle_no_div3 d x hd hx hcyc

public theorem thm_collatz_positive_cycle_four_odd (d : Nat) (x : Int)
    (hd : 1 ≤ d) (hx : 0 < x) (hcyc : iter T d x = x) (ho : oddCount T d x = 4) :
    d = 8 ∧ (x = 1 ∨ x = 2) :=
  collatz_positive_cycle_four_odd d x hd hx hcyc ho

-- I(b). Collatz v0.11.0: Eliahou-style odd-step lower bound pipeline (7 theorems)

public theorem thm_collatz_cycle_product_identity (d : Nat) (x : Int)
    (hx : 0 < x) (hcyc : iter T d x = x) :
    (2 : Int) ^ d * oddOrbitProd d x = oddOrbitLiftProd d x :=
  collatz_cycle_product_identity d x hx hcyc

public theorem thm_collatz_cycle_ratio_sandwich (d : Nat) (x L : Int)
    (hd : 1 ≤ d) (hx : 0 < x) (hL : 1 ≤ L) (hcyc : iter T d x = x)
    (hodd : ∀ i, i < d → parityBit (iter T i x) = true → L ≤ iter T i x) :
    (3 : Int) ^ (oddCount T d x) < (2 : Int) ^ d ∧
    (2 : Int) ^ d * L ^ (oddCount T d x) ≤ (3 * L + 1) ^ (oddCount T d x) :=
  collatz_cycle_ratio_sandwich d x L hd hx hL hcyc hodd

public theorem thm_collatz_descent_verified_le_2pow18 (n : Int) (h3 : 3 ≤ n) (hn : n ≤ 262144) :
    ∃ j, 1 ≤ j ∧ iter T j n < n :=
  collatz_descent_verified_le_2pow18 n h3 hn

public theorem thm_collatz_nontrivial_cycle_elements_gt_2pow18 (d : Nat) (x : Int)
    (hd : 1 ≤ d) (hx : 0 < x) (hcyc : iter T d x = x) (h1 : x ≠ 1) (h2 : x ≠ 2) :
    ∀ i, 262144 < iter T i x :=
  collatz_nontrivial_cycle_elements_gt_2pow18 d x hd hx hcyc h1 h2

public theorem thm_collatz_nontrivial_cycle_odd_steps_ge_971 (d : Nat) (x : Int)
    (hd : 1 ≤ d) (hx : 0 < x) (hcyc : iter T d x = x) (h1 : x ≠ 1) (h2 : x ≠ 2) :
    971 ≤ oddCount T d x ∧ 1539 ≤ d :=
  collatz_nontrivial_cycle_odd_steps_ge_971 d x hd hx hcyc h1 h2

public theorem thm_collatz_nontrivial_cycle_elements_gt_of_verified (B : Int)
    (hver : ∀ n : Int, 1 ≤ n → n ≤ B → ∃ k : Nat, iter T k n = 1)
    (d : Nat) (x : Int) (hd : 1 ≤ d) (hx : 0 < x) (hcyc : iter T d x = x)
    (h1 : x ≠ 1) (h2 : x ≠ 2) :
    ∀ i, B < iter T i x :=
  collatz_nontrivial_cycle_elements_gt_of_verified B hver d x hd hx hcyc h1 h2

public theorem thm_collatz_cycle_sandwich_of_verified (B : Int) (hB : 0 ≤ B)
    (hver : ∀ n : Int, 1 ≤ n → n ≤ B → ∃ k : Nat, iter T k n = 1)
    (d : Nat) (x : Int) (hd : 1 ≤ d) (hx : 0 < x) (hcyc : iter T d x = x)
    (h1 : x ≠ 1) (h2 : x ≠ 2) :
    (3 : Int) ^ (oddCount T d x) < (2 : Int) ^ d ∧
    (2 : Int) ^ d * (B + 1) ^ (oddCount T d x) ≤ (3 * B + 4) ^ (oddCount T d x) :=
  collatz_cycle_sandwich_of_verified B hB hver d x hd hx hcyc h1 h2
public theorem thm_collatz_base3_halving_carry_law (m : Nat) :
    2 * base3DigitSum (m / 2) + m % 2 = base3DigitSum m + 2 * base3OddPrefixes m :=
  collatz_base3_halving_carry_law m

public theorem thm_collatz_base3_telescoping_law (d : Nat) (x : Int) (hx : 0 ≤ x) :
    orbitSumNat base3DigitSum T d x + 2 * base3DigitSum (iter T d x).toNat =
      2 * base3DigitSum x.toNat + 3 * oddCount T d x +
        2 * orbitSumNat base3OddPrefixes T d x :=
  collatz_base3_telescoping_law d x hx

public theorem thm_collatz_cycle_base3_conservation (d : Nat) (x : Int)
    (hx : 0 ≤ x) (hcyc : iter T d x = x) :
    orbitSumNat base3DigitSum T d x =
      3 * oddCount T d x + 2 * orbitSumNat base3OddPrefixes T d x :=
  collatz_cycle_base3_conservation d x hx hcyc

public theorem thm_collatz_minus_cycle_base3_conservation (d : Nat) (x : Int)
    (hd : 1 ≤ d) (hx : 0 < x) (hcyc : iter TMinus d x = x) :
    orbitSumNat base3DigitSum TMinus d x =
      oddCount TMinus d x + 2 * orbitSumNat base3OddPrefixes TMinus d x :=
  collatz_minus_cycle_base3_conservation d x hd hx hcyc

public theorem thm_collatz_steiner_one_circuit_lock (o d : Nat) (x : Int)
    (ho : 1 ≤ o) (hod : o ≤ d) (hx : 0 < x)
    (hodd : ∀ i : Nat, i < o → iter T i x % 2 ≠ 0)
    (heven : ∀ i : Nat, o ≤ i → i < d → iter T i x % 2 = 0)
    (hcyc : iter T d x = x) :
    (x + 1) % ((2 : Int) ^ o) = 0 ∧
    x * ((2 : Int) ^ d - (3 : Int) ^ o) = (3 : Int) ^ o - (2 : Int) ^ o ∧
    (2 : Int) ^ d - (3 : Int) ^ o ≤ (2 : Int) ^ (d - o) - 1 ∧
    (x = 1 ↔ o = 1 ∧ d = 2) :=
  collatz_steiner_one_circuit_lock o d x ho hod hx hodd heven hcyc

-- I(c). Operation Ouroboros — 6-Link Collatz Frontier Chain (20 theorems, v0.12.0)

public theorem thm_collatz_tshift_negation_conjugacy (c : Int) (hc : c % 2 ≠ 0) (d : Nat) (x : Int) :
    iter (TShift (-c)) d (-x) = -(iter (TShift c) d x) ∧
    parityWord (TShift (-c)) d (-x) = parityWord (TShift c) d x :=
  collatz_tshift_negation_conjugacy c hc d x

public theorem thm_collatz_tshift_scaling_homomorphism (k c : Int) (hk : k % 2 ≠ 0) (hc : c % 2 ≠ 0)
    (d : Nat) (x : Int) :
    iter (TShift (k * c)) d (k * x) = k * iter (TShift c) d x ∧
    parityWord (TShift (k * c)) d (k * x) = parityWord (TShift c) d x :=
  collatz_tshift_scaling_homomorphism k c hk hc d x

public theorem thm_collatz_modular_mirror_barrier (c M : Int) (hc : c % 2 ≠ 0) (hM : 1 ≤ M)
    (b : Bool) (u v : Int) (hu0 : 0 ≤ u) (huM : u < M) (hv0 : 0 ≤ v) (hvM : v < M) :
    mirrorMod M (mirrorMod M u) = u ∧
    (QuotEdge c M b u v ↔ QuotEdge (-c) M b (mirrorMod M u) (mirrorMod M v)) ∧
    (M % 3 = 0 → (u % 3 = 0 ↔ mirrorMod M u % 3 = 0)) :=
  collatz_modular_mirror_barrier c M hc hM b u v hu0 huM hv0 hvM

public theorem thm_collatz_quotient_walk_mirror_barrier (c M : Int) (hc : c % 2 ≠ 0) (hM : 1 ≤ M)
    (w : List Bool) (u v : Int) (hu0 : 0 ≤ u) (huM : u < M) (hv0 : 0 ≤ v) (hvM : v < M) :
    QuotWalk c M w u v ↔ QuotWalk (-c) M w (mirrorMod M u) (mirrorMod M v) :=
  collatz_quotient_walk_mirror_barrier c M hc hM w u v hu0 huM hv0 hvM

public theorem thm_collatz_bernoulli_nat_bounds (M n : Nat) (hM : 1 ≤ M) :
    (n ≤ M → (M + 1 - n) * (M + 1) ^ n ≤ (M + 1) * M ^ n) ∧
    (M + n) * M ^ n ≤ M * (M + 1) ^ n :=
  collatz_bernoulli_nat_bounds M n hM

public theorem thm_collatz_unimodular_convergent_elimination
    (pu qu pl ql ps qs L : Nat) (hqu : 1 ≤ qu) (hql : 1 ≤ ql) (hL : 1 ≤ L)
    (hdet : pu * ql = pl * qu + 1)
    (hlow : 2 ^ pl < 3 ^ ql)
    (hquL : qu ≤ 3 * L)
    (hgap : (3 * L + 1) * 3 ^ qu < (3 * L + 1 - qu) * 2 ^ pu)
    (hps : pl + pu = ps + 1)
    (hqs : ql + qu = qs)
    (hsumlow : 2 ^ ps < 3 ^ qs)
    (d : Nat) (x : Int) (hd : 1 ≤ d) (hx : 0 < x) (hcyc : iter T d x = x)
    (hodd : ∀ i, i < d → parityBit (iter T i x) = true → (L : Int) ≤ iter T i x) :
    ql + qu ≤ oddCount T d x ∧ pl + pu ≤ d :=
  collatz_unimodular_convergent_elimination pu qu pl ql ps qs L hqu hql hL hdet hlow hquL hgap hps hqs hsumlow d x hd hx hcyc hodd

public theorem thm_collatz_bracket_convergent_tower_k24 :
    (3 ^ 306 < 2 ^ 485 ∧ 2 ^ 1054 < 3 ^ 665 ∧ 3 ^ 971 < 2 ^ 1539 ∧ 2 ^ 1538 < 3 ^ 971) ∧
    (3 ^ 190537 < 2 ^ 301994 ∧ 2 ^ 16785921 < 3 ^ 10590737 ∧
      3 ^ 10781274 < 2 ^ 17087915 ∧ 2 ^ 17087914 < 3 ^ 10781274) ∧
    (3 ^ 6586818670 < 2 ^ 10439860591 ∧ 2 ^ 103768467013 < 3 ^ 65470613321 ∧
      3 ^ 72057431991 < 2 ^ 114208327604 ∧ 2 ^ 114208327603 < 3 ^ 72057431991) ∧
    (3 ^ 137528045312 < 2 ^ 217976794617 ∧ 2 ^ 1193652440098 < 3 ^ 753110839881 ∧
      3 ^ 890638885193 < 2 ^ 1411629234715 ∧ 2 ^ 1411629234714 < 3 ^ 890638885193) :=
  collatz_bracket_convergent_tower_k24

public theorem thm_collatz_eliahou_1993_conditional_bound
    (hver : ∀ n : Int, 1 ≤ n → n ≤ (2 : Int) ^ 40 → ∃ k : Nat, iter T k n = 1)
    (d : Nat) (x : Int) (hd : 1 ≤ d) (hx : 0 < x) (hcyc : iter T d x = x)
    (h1 : x ≠ 1) (h2 : x ≠ 2) :
    10781274 ≤ oddCount T d x ∧ 17087915 ≤ d ∧ 27869189 ≤ d + oddCount T d x :=
  collatz_eliahou_1993_conditional_bound hver d x hd hx hcyc h1 h2

public theorem thm_collatz_barina_2pow71_cycle_bound
    (hver : ∀ n : Int, 1 ≤ n → n ≤ (2 : Int) ^ 71 → ∃ k : Nat, iter T k n = 1)
    (d : Nat) (x : Int) (hd : 1 ≤ d) (hx : 0 < x) (hcyc : iter T d x = x)
    (h1 : x ≠ 1) (h2 : x ≠ 2) :
    72057431991 ≤ oddCount T d x ∧ 114208327604 ≤ d ∧ 186265759595 ≤ d + oddCount T d x :=
  collatz_barina_2pow71_cycle_bound hver d x hd hx hcyc h1 h2

public theorem thm_collatz_barina_2pow71_sandwich_sharpness_barrier :
    3 ^ 72057431991 < 2 ^ 114208327604 ∧
    2 ^ 114208327604 * (2 ^ 71 + 1) ^ 72057431991 < (3 * 2 ^ 71 + 4) ^ 72057431991 :=
  collatz_barina_2pow71_sandwich_sharpness_barrier

public theorem thm_collatz_future_2pow72_phase_transition
    (hver : ∀ n : Int, 1 ≤ n → n ≤ (2 : Int) ^ 72 → ∃ k : Nat, iter T k n = 1)
    (d : Nat) (x : Int) (hd : 1 ≤ d) (hx : 0 < x) (hcyc : iter T d x = x)
    (h1 : x ≠ 1) (h2 : x ≠ 2) :
    137528045312 ≤ oddCount T d x ∧ 217976794617 ≤ d ∧ 355504839929 ≤ d + oddCount T d x :=
  collatz_future_2pow72_phase_transition hver d x hd hx hcyc h1 h2

public theorem thm_collatz_unconditional_one_circuit_ge_890B (o d : Nat) (x : Int)
    (ho : 1 ≤ o) (hod : o < d) (hx : 0 < x) (hne1 : x ≠ 1)
    (hcyc : iter T d x = x)
    (hword : parityWord T d x = List.replicate o true ++ List.replicate (d - o) false) :
    890638885193 ≤ o ∧ 1411629234715 ≤ d ∧ 2302268119908 ≤ d + o :=
  collatz_unconditional_one_circuit_ge_890B o d x ho hod hx hne1 hcyc hword

public theorem thm_collatz_two_circuit_diophantine_equation (o1 e1 o2 e2 : Nat) (x : Int)
    (hcyc : iter T (o1 + e1 + o2 + e2) x = x)
    (hword : parityWord T (o1 + e1 + o2 + e2) x = twoCircuitWord o1 e1 o2 e2) :
    ((2 : Int) ^ (o1 + e1 + o2 + e2) - (3 : Int) ^ (o1 + o2)) * x =
      (3 : Int) ^ o2 * ((3 : Int) ^ o1 - (2 : Int) ^ o1) +
      (2 : Int) ^ (o1 + e1) * ((3 : Int) ^ o2 - (2 : Int) ^ o2) ∧
    (x + 1) % ((2 : Int) ^ o1) = 0 ∧
    (iter T (o1 + e1) x + 1) % ((2 : Int) ^ o2) = 0 :=
  collatz_two_circuit_diophantine_equation o1 e1 o2 e2 x hcyc hword

public theorem thm_collatz_two_circuit_symmetric_collapse (m e : Nat) (x : Int)
    (hcyc : iter T (m + e + m + e) x = x)
    (hword : parityWord T (m + e + m + e) x = twoCircuitWord m e m e) :
    ((2 : Int) ^ (m + e) - (3 : Int) ^ m) * x = (3 : Int) ^ m - (2 : Int) ^ m ∧
    iter T (m + e) x = x :=
  collatz_two_circuit_symmetric_collapse m e x hcyc hword

public theorem thm_collatz_syracuse_preserves_odd_pos (x : Nat) (hx : 1 ≤ x) (hodd : x % 2 = 1) :
    1 ≤ v2Nat (3 * x + 1) ∧
    1 ≤ syracuseStep x ∧
    syracuseStep x % 2 = 1 ∧
    2 ^ (v2Nat (3 * x + 1)) * syracuseStep x = 3 * x + 1 :=
  collatz_syracuse_preserves_odd_pos x hx hodd

public theorem thm_collatz_syracuse_exact_shortcut_conjugacy (x : Nat) (hx : 1 ≤ x) (hodd : x % 2 = 1) :
    iter T (v2Nat (3 * x + 1)) (x : Int) = (syracuseStep x : Int) ∧
    oddCount T (v2Nat (3 * x + 1)) (x : Int) = 1 :=
  collatz_syracuse_exact_shortcut_conjugacy x hx hodd

public theorem thm_collatz_syracuse_k_step_cocycle_law (k x : Nat) (hx : 1 ≤ x) (hodd : x % 2 = 1) :
    iter T (syracuseCocycle k x) (x : Int) = (syracuseIter k x : Int) ∧
    oddCount T (syracuseCocycle k x) (x : Int) = k :=
  collatz_syracuse_k_step_cocycle_law k x hx hodd

public theorem thm_collatz_tshift_div3_collapse_obstruction (c : Int) (hc : c % 2 ≠ 0) (hc3 : c % 3 = 0)
    (d : Nat) (x : Int) (hcyc : iter (TShift c) d x = x) (ho : 1 ≤ oddCount (TShift c) d x) :
    (∀ i : Nat, iter (TShift c) i x % 3 = 0) ∧
    iter (TShift (c / 3)) d (x / 3) = x / 3 :=
  collatz_tshift_div3_collapse_obstruction c hc hc3 d x hcyc ho

public theorem thm_collatz_qmul_universal_q_adic_exclusion (q : Int) (hq3 : 3 ≤ q) (hq : q % 2 ≠ 0)
    (d : Nat) (x : Int) (hcyc : iter (TMul q) d x = x) (ho : 1 ≤ oddCount (TMul q) d x) :
    x % q ≠ 0 :=
  collatz_qmul_universal_q_adic_exclusion q hq3 hq d x hcyc ho

public theorem thm_collatz_generalized_chiral_countermodel_atlas :
    (iter (TShift 5) 3 1 = 1 ∧ iter (TShift 5) 2 5 = 5 ∧
      iter (TShift 5) 5 19 = 19 ∧ iter (TShift 5) 5 23 = 23) ∧
    (iter (TShift 7) 4 5 = 5 ∧ iter (TShift 7) 2 7 = 7) ∧
    (iter (TShift (-1)) 1 1 = 1 ∧ iter (TShift (-1)) 3 5 = 5 ∧ iter (TShift (-1)) 11 17 = 17) ∧
    (iter (TMul 5) 5 1 = 1 ∧ iter (TMul 5) 7 13 = 13 ∧ iter (TMul 5) 7 17 = 17) ∧
    (iter (TMul 7) 3 1 = 1) :=
  collatz_generalized_chiral_countermodel_atlas

-- II. Erdős–Straus (5)
public theorem thm_erdos_straus_mordell_840 (n : Nat) (hn : 2 ≤ n)
    (h1 : n % 840 ≠ 1) (h2 : n % 840 ≠ 121) (h3 : n % 840 ≠ 169)
    (h4 : n % 840 ≠ 289) (h5 : n % 840 ≠ 361) (h6 : n % 840 ≠ 529) :
    HasErdosStraus n :=
  erdos_straus_mordell_840 n hn h1 h2 h3 h4 h5 h6

public theorem thm_erdos_straus_multiplicative_closure (m k : Nat) (hk : 0 < k)
    (hm : HasErdosStraus m) : HasErdosStraus (m * k) :=
  erdos_straus_multiplicative_closure m k hk hm

public theorem thm_erdos_straus_mordell_exceptions_small :
    HasErdosStraus 121 ∧ HasErdosStraus 169 ∧ HasErdosStraus 289 ∧
    HasErdosStraus 361 ∧ HasErdosStraus 529 ∧ HasErdosStraus 841 :=
  erdos_straus_mordell_exceptions_small

public theorem thm_erdos_straus_symmetry (n x y z : Nat) (h : IsErdosStrausSol n x y z) :
    IsErdosStrausSol n y z x :=
  erdos_straus_symmetry n x y z h

public theorem thm_erdos_straus_all_le_30 (n : Nat) (hlo : 2 ≤ n) (hhi : n ≤ 30) :
    HasErdosStraus n :=
  erdos_straus_all_le_30 n hlo hhi

-- III. Lonely Runner (8)
public theorem thm_lonely_runner_sharpness_all_n (n : Nat) (hn : 1 ≤ n) (p q : Int) (hq : 0 < q) :
    ∃ i : Nat, 1 ≤ i ∧ i ≤ n ∧ WithinDist ((n : Int) + 1) p q (i : Int) :=
  lonely_runner_sharpness_all_n n hn p q hq

public theorem thm_lonely_runner_n1 (v : Int) (hv : 0 < v) :
    ∃ p q : Int, 0 < q ∧ FarEnough 2 p q v :=
  lonely_runner_n1 v hv

public theorem thm_lonely_runner_n2 (v1 v2 : Int) (hv1 : 0 < v1) (hv2 : 0 < v2) :
    ∃ p q : Int, 0 < q ∧ FarEnough 3 p q v1 ∧ FarEnough 3 p q v2 :=
  lonely_runner_n2 v1 v2 hv1 hv2

public theorem thm_lonely_runner_speed_scaling (m p q v k : Int)
    (hq : 0 < q) (hk : 0 < k) (h : FarEnough m p q v) :
    FarEnough m p (q * k) (v * k) :=
  lonely_runner_speed_scaling m p q v k hq hk h

public theorem thm_lonely_runner_period_shift (m p q v : Int) (h : FarEnough m p q v) :
    FarEnough m (p + q) q v :=
  lonely_runner_period_shift m p q v h

public theorem thm_lonely_runner_neg_time (m p q v : Int) (hq : 0 < q) (h : FarEnough m p q v) :
    FarEnough m (-p) q v :=
  lonely_runner_neg_time m p q v hq h

public theorem thm_lonely_runner_n3_nondiv4 (v1 v2 v3 : Int)
    (h1 : v1 % 4 ≠ 0) (h2 : v2 % 4 ≠ 0) (h3 : v3 % 4 ≠ 0) :
    ∃ p q : Int, 0 < q ∧ FarEnough 4 p q v1 ∧ FarEnough 4 p q v2 ∧ FarEnough 4 p q v3 :=
  lonely_runner_n3_nondiv4 v1 v2 v3 h1 h2 h3

public theorem thm_lonely_runner_n3 (v1 v2 v3 : Int) (hv1 : 0 < v1) (hv2 : 0 < v2) (hv3 : 0 < v3) :
    ∃ p q : Int, 0 < q ∧ FarEnough 4 p q v1 ∧ FarEnough 4 p q v2 ∧ FarEnough 4 p q v3 :=
  lonely_runner_n3 v1 v2 v3 hv1 hv2 hv3

-- IV. Brocard (7)
public theorem thm_brocard_brown_solutions :
    IsBrocardSol 4 5 ∧ IsBrocardSol 5 11 ∧ IsBrocardSol 7 71 :=
  brocard_brown_solutions

public theorem thm_brocard_exhaustive_le_12 (n m : Nat) (hn : n ≤ 12) (h : IsBrocardSol n m) :
    (n = 4 ∧ m = 5) ∨ (n = 5 ∧ m = 11) ∨ (n = 7 ∧ m = 71) :=
  brocard_exhaustive_le_12 n m hn h

public theorem thm_brocard_mod4_ge_4 (n : Nat) (hn : 4 ≤ n) :
    (fact n + 1) % 4 = 1 :=
  brocard_mod4_ge_4 n hn

public theorem thm_brocard_exhaustive_le_15 (n m : Nat) (hn : n ≤ 15) (h : IsBrocardSol n m) :
    (n = 4 ∧ m = 5) ∨ (n = 5 ∧ m = 11) ∨ (n = 7 ∧ m = 71) :=
  brocard_exhaustive_le_15 n m hn h

public theorem thm_brocard_not_div3_ge_3 (n : Nat) (hn : 3 ≤ n) :
    (fact n + 1) % 3 = 1 :=
  brocard_not_div3_ge_3 n hn

public theorem thm_brocard_mod10_ge_5 (n : Nat) (hn : 5 ≤ n) :
    (fact n + 1) % 10 = 1 :=
  brocard_mod10_ge_5 n hn

public theorem thm_brocard_exhaustive_le_20 (n m : Nat) (hn : n ≤ 20) (h : IsBrocardSol n m) :
    (n = 4 ∧ m = 5) ∨ (n = 5 ∧ m = 11) ∨ (n = 7 ∧ m = 71) :=
  brocard_exhaustive_le_20 n m hn h

-- V. Primes & Twin Primes (4)
public theorem thm_euclid_infinitely_many_primes (N : Nat) :
    ∃ p : Nat, N < p ∧ IsPrime p :=
  euclid_infinitely_many_primes N

public theorem thm_arbitrary_prime_gaps (k : Nat) (hk : 1 ≤ k) :
    ∃ m : Nat, 2 ≤ m ∧ ∀ i : Nat, i < k → ¬ IsPrime (m + i) :=
  arbitrary_prime_gaps k hk

public theorem thm_prime_odd_ge_3 (p : Nat) (hp : IsPrime p) (h3 : 3 ≤ p) :
    p % 2 = 1 :=
  prime_odd_ge_3 p hp h3

public theorem thm_twin_prime_mod6 (p : Nat) (hp : IsPrime p) (hp2 : IsPrime (p + 2)) (h4 : 4 ≤ p) :
    p % 6 = 5 :=
  twin_prime_mod6 p hp hp2 h4

-- VI. Goldbach (3)
public theorem thm_goldbach_even_le_100 (n : Nat) (hlo : 4 ≤ n) (hhi : n ≤ 100) (heven : n % 2 = 0) :
    ∃ p q : Nat, IsPrime p ∧ IsPrime q ∧ p + q = n :=
  goldbach_even_le_100 n hlo hhi heven

public theorem thm_goldbach_odd_binary_obstruction (n p q : Nat)
    (hodd : n % 2 = 1) (hp : IsPrime p) (hq : IsPrime q) (hsum : p + q = n) :
    p = 2 ∨ q = 2 :=
  goldbach_odd_binary_obstruction n p q hodd hp hq hsum

public theorem thm_goldbach_binary_fails_at_11 :
    ¬ (∃ p q : Nat, IsPrime p ∧ IsPrime q ∧ p + q = 11) :=
  goldbach_binary_fails_at_11

-- VII. Odd Perfect & Mersenne (7)
public theorem thm_mersenne_exponent_prime (n : Nat) (hn : 2 ≤ n) (hm : IsPrime (2 ^ n - 1)) :
    IsPrime n :=
  mersenne_exponent_prime n hn hm

public theorem thm_perfect_numbers_first_four :
    IsPerfect 6 ∧ IsPerfect 28 ∧ IsPerfect 496 ∧ IsPerfect 8128 :=
  perfect_numbers_first_four

public theorem thm_no_odd_perfect_le_100 (n : Nat) (hle : n ≤ 100) (hodd : n % 2 = 1) :
    ¬ IsPerfect n :=
  no_odd_perfect_le_100 n hle hodd

public theorem thm_euclid_even_perfect (p : Nat) (hp : 2 ≤ p) (hmp : IsPrime (2 ^ p - 1)) :
    IsPerfect (2 ^ (p - 1) * (2 ^ p - 1)) :=
  euclid_even_perfect p hp hmp

public theorem thm_euler_even_perfect_converse (n : Nat) (heven : n % 2 = 0) (hperf : IsPerfect n) :
    ∃ p : Nat, 2 ≤ p ∧ IsPrime (2 ^ p - 1) ∧ n = 2 ^ (p - 1) * (2 ^ p - 1) :=
  euler_even_perfect_converse n heven hperf

public theorem thm_euclid_euler_even_perfect_iff (n : Nat) (heven : n % 2 = 0) :
    IsPerfect n ↔ ∃ p : Nat, 2 ≤ p ∧ IsPrime (2 ^ p - 1) ∧ n = 2 ^ (p - 1) * (2 ^ p - 1) :=
  euclid_euler_even_perfect_iff n heven

public theorem thm_mersenne_prime_divisor_congruence (p q : Nat)
    (hp : IsPrime p) (hp3 : 3 ≤ p) (hq : IsPrime q) (hdvd : q ∣ 2 ^ p - 1) :
    2 * p ∣ q - 1 :=
  mersenne_prime_divisor_congruence p q hp hp3 hq hdvd

-- VIII. Ramsey R(3,3) = 6 & R(3,4) = 9 (4)
public theorem thm_ramsey_R33_upper (c : Fin 6 → Fin 6 → Bool) :
    HasMonoTriangle c :=
  ramsey_R33_upper c

public theorem thm_ramsey_R33_lower :
    ∃ c : Fin 5 → Fin 5 → Bool, (∀ i j : Fin 5, c i j = c j i) ∧ ¬ HasMonoTriangle c :=
  ⟨c5Color, ramsey_R33_lower⟩

public theorem thm_ramsey_R34_upper (c : Fin 9 → Fin 9 → Bool) (hsym : ∀ i j, c i j = c j i) :
    HasColorTriangle c true ∨ HasColorK4 c false :=
  ramsey_R34_upper c hsym

public theorem thm_ramsey_R34_lower :
    ∃ c : Fin 8 → Fin 8 → Bool, (∀ i j : Fin 8, c i j = c j i) ∧
      ¬ HasColorTriangle c true ∧ ¬ HasColorK4 c false :=
  ⟨c8Color, ramsey_R34_lower⟩

end FormalAtlas.Challenge
