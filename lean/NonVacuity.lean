module

-- SPDX-License-Identifier: MIT
public import FormalAtlas

/-!
# NonVacuity — Concrete Witnesses Defeating Vacuous-Hypothesis Objections (`v0.11.0`)

Per the Defensible Independent AI Research Playbook v1.3, every conditional hypothesis
bundle in `Challenge.lean` across all 8 domains is paired with an explicit concrete
non-vacuity witness (23 witnesses total).
non-vacuity witness (22 witnesses total).
-/

namespace FormalAtlas.NonVacuity

/-- Witness 1: Collatz descent certificate (`d=2, r=1, q=1 => T²(5) = 4 < 5`). -/
public theorem witness_descent_certificate :
    (3 : Int) ^ (oddCount T 2 1) < (2 : Int) ^ 2 ∧
    iter T 2 1 - 1 < ((2 : Int) ^ 2 - (3 : Int) ^ (oddCount T 2 1)) * 1 ∧
    iter T 2 ((2 : Int) ^ 2 * 1 + 1) = 4 := by
  exact ⟨by decide, by decide, by decide⟩

/-- Witness 2: Supercritical parity word `[T, T, F]` (`c = 5 ≥ 1`, `ρ = -5`). -/
public theorem witness_positivity_localization :
    let w := [true, true, false]
    (2 : Int) ^ w.length < (3 : Int) ^ wordOddCount w ∧
    wordIntercept w = 5 ∧
    (3 : Int) ^ wordOddCount w - (2 : Int) ^ w.length = 1 := by
  exact ⟨by decide, by decide, by decide⟩

/-- Witness 3: Subcritical positive fixed point `1 → 2 → 1` (`[T, F]`). -/
public theorem witness_subcritical_positive_cycle :
    let w := [true, false]
    (3 : Int) ^ wordOddCount w < (2 : Int) ^ w.length ∧
    wordIntercept w = 1 ∧
    iter T 2 1 = 1 := by
  exact ⟨by decide, by decide, by decide⟩

/-- Witness 4: Erdős–Straus non-exceptional `97` and exceptional square `121`. -/
public theorem witness_erdos_straus_hypotheses :
    (2 ≤ 97 ∧ 97 % 840 ≠ 1 ∧ 97 % 840 ≠ 121 ∧ 97 % 840 ≠ 169 ∧
      97 % 840 ≠ 289 ∧ 97 % 840 ≠ 361 ∧ 97 % 840 ≠ 529) ∧
    IsErdosStrausSol 121 44 121 484 := by
  exact ⟨by decide, by unfold IsErdosStrausSol; decide⟩

/-- Witness 5: Lonely Runner `n=2` speeds `(3, 10)` at `t = 1/6` and sharpness at `1/3`. -/
public theorem witness_lonely_runner_concrete :
    FarEnough 3 1 6 3 ∧ FarEnough 3 1 6 10 ∧ WithinDist 3 1 3 1 := by
  unfold FarEnough WithinDist
  exact ⟨by decide, by decide, by decide⟩

/-- Witness 6: Brocard non-solution `6! + 1 = 721` (`26² < 721 < 27²`). -/
public theorem witness_brocard_non_solution : ¬ IsBrocardSol 6 26 ∧ ¬ IsBrocardSol 6 27 := by
  unfold IsBrocardSol
  exact ⟨by decide, by decide⟩

/-- Witness 7: Twin primes `(5, 7)` and `(11, 13)` satisfy `IsPrime` and `p % 6 = 5`. -/
public theorem witness_twin_primes_concrete :
    IsPrime 5 ∧ IsPrime 7 ∧ IsPrime 11 ∧ IsPrime 13 ∧ 5 % 6 = 5 ∧ 11 % 6 = 5 := by
  exact ⟨isPrimeBool_sound 5 (by decide), isPrimeBool_sound 7 (by decide),
         isPrimeBool_sound 11 (by decide), isPrimeBool_sound 13 (by decide),
         by decide, by decide⟩

/-- Witness 8: Goldbach witness `100 = 3 + 97` with both summands certified prime. -/
public theorem witness_goldbach_100 :
    IsPrime 3 ∧ IsPrime 97 ∧ 3 + 97 = 100 := by
  exact ⟨isPrimeBool_sound 3 (by decide), isPrimeBool_sound 97 (by decide), by decide⟩

/-- Witness 9: Mersenne prime `2^5 - 1 = 31` has prime exponent `5`. -/
public theorem witness_mersenne_31 :
    IsPrime (2 ^ 5 - 1) ∧ IsPrime 5 := by
  exact ⟨isPrimeBool_sound 31 (by decide), isPrimeBool_sound 5 (by decide)⟩

/-- Witness 10: Lonely Runner `n=3` non-div-4 triple `(1, 2, 3)` achieves `≥ 1/4` at `t = 1/4`. -/
public theorem witness_lonely_runner_n3_concrete :
    FarEnough 4 1 4 1 ∧ FarEnough 4 1 4 2 ∧ FarEnough 4 1 4 3 := by
  unfold FarEnough
  exact ⟨by decide, by decide, by decide⟩

/-- Witness 11: Lonely Runner `n=3` Subcase 3c triple `(3, 5, 60)` (`4*3 ∣ 60` and `4*5 ∣ 60`)
    achieves exact circular separation `≥ 1/4` at `t = 61 / 480`. -/
public theorem witness_lonely_runner_n3_div4 :
    FarEnough 4 61 480 3 ∧ FarEnough 4 61 480 5 ∧ FarEnough 4 61 480 60 := by
  unfold FarEnough
  exact ⟨by decide, by decide, by decide⟩

/-- Witness 12: Euclid even-perfect instantiation at `p = 3` (`2^3 - 1 = 7` prime → `28` perfect). -/
public theorem witness_euclid_perfect_28 :
    IsPrime (2 ^ 3 - 1) ∧ IsPerfect (2 ^ (3 - 1) * (2 ^ 3 - 1)) := by
  exact ⟨isPrimeBool_sound 7 (by decide), euclid_even_perfect 3 (by decide) (isPrimeBool_sound 7 (by decide))⟩

/-- Witness 13: Euler Mersenne divisor instantiation at `p = 11`, `q = 23` (`23 ∣ 2^11 - 1`, `22 ∣ 23 - 1`). -/
public theorem witness_mersenne_divisor_23_of_M11 :
    IsPrime 11 ∧ IsPrime 23 ∧ 23 ∣ 2 ^ 11 - 1 ∧ 2 * 11 ∣ 23 - 1 := by
  exact ⟨isPrimeBool_sound 11 (by decide), isPrimeBool_sound 23 (by decide),
         ⟨89, by decide⟩, ⟨1, by decide⟩⟩

/-- Witness 14: Trivial 2-odd-step Collatz cycle `1 → 2 → 1 → 2 → 1` (`d = 4`, `o = 2`). -/
public theorem witness_collatz_two_odd_trivial_cycle :
    iter T 4 1 = 1 ∧ oddCount T 4 1 = 2 ∧ iter T 4 2 = 2 ∧ oddCount T 4 2 = 2 := by
  exact ⟨by decide, by decide, by decide, by decide⟩

/-- Witness 15: Odd-unit-lock Fine–Wilf sharpness on `w = [T, F]` vs `v = [T, F, T]`:
    distinct rational spines (`1` vs `-5`) agree on 3 bits (`2^3 | sep`), fail at `2^4` (`|w|+|v|-gcd = 4`). -/
public theorem witness_odd_unit_lock_fine_wilf :
    let w := [true, false]
    let v := [true, false, true]
    wordIntercept w * spineDenom v ≠ wordIntercept v * spineDenom w ∧
    (wordIntercept w * spineDenom v - wordIntercept v * spineDenom w) % ((2 : Int) ^ 3) = 0 ∧
    (wordIntercept w * spineDenom v - wordIntercept v * spineDenom w) % ((2 : Int) ^ 4) ≠ 0 := by
  exact ⟨by decide, by decide, by decide⟩

/-- Witness 16: Catalytic zero-workspace reversible cylinder evaluation at `d=2, q=1, r=1, acc=10, cat=999`. -/
public theorem witness_catalytic_cylinder :
    catCollatzStep 2 1 1 10 999 = (14, 999) := by
  decide

/-- Witness 17: Trivial 3-odd-step Collatz cycle `1 → 2 → 1 → 2 → 1 → 2 → 1` (`d = 6`, `o = 3`). -/
public theorem witness_collatz_three_odd_trivial_cycle :
    iter T 6 1 = 1 ∧ oddCount T 6 1 = 3 ∧ iter T 6 2 = 2 ∧ oddCount T 6 2 = 3 := by
  exact ⟨by decide, by decide, by decide, by decide⟩

/-- Witness 18: Sharp attainment of `collatz_intercept_upper_bound` on `w = [F, F, T, T]` (`c = 20 = 2^2 * (3^2 - 2^2)`). -/
public theorem witness_collatz_intercept_bound_sharp :
    let w := [false, false, true, true]
    wordIntercept w = 20 ∧
    (2 : Int) ^ (w.length - wordOddCount w) *
      ((3 : Int) ^ (wordOddCount w) - (2 : Int) ^ (wordOddCount w)) = 20 := by
  exact ⟨by decide, by decide⟩

/-- Witness 19: Chiral mod-3 phase-lock asymmetry & exact sign conjugacy on `x = 5` (`T(5)=8≡2`, `TMinus(5)=7≡1`, `T³(-5) = -TMinus³(5) = -5`). -/
public theorem witness_collatz_mod3_chiral_asymmetry :
    T 5 % 3 = 2 ∧ TMinus 5 % 3 = 1 ∧ iter T 3 (-5) = - iter TMinus 3 5 := by
  exact ⟨by decide, by decide, by decide⟩

/-- Witness 20: Trivial 4-odd-step Collatz cycle `1 ↔ 2` repeated 4 times (`d = 8`, `o = 4`). -/
public theorem witness_collatz_four_odd_trivial_cycle :
    iter T 8 1 = 1 ∧ oddCount T 8 1 = 4 ∧ iter T 8 2 = 2 ∧ oddCount T 8 2 = 4 := by
  exact ⟨by decide, by decide, by decide, by decide⟩

/-- Witness 21: Product identity on the trivial cycle `1 → 2 → 1` (`d = 2`): `2² · 1 = 3·1 + 1`. -/
public theorem witness_collatz_product_identity_trivial :
    iter T 2 1 = 1 ∧ (2 : Int) ^ 2 * oddOrbitProd 2 1 = oddOrbitLiftProd 2 1 := by
  exact ⟨by decide, by decide⟩

/-- Witness 22: the verification hypothesis `hver` is satisfiable (it holds for `B = 8`), and the
    descent theorem has content (`27` needs `j = 59` shortcut steps to fall below itself). -/
public theorem witness_collatz_verified_hypothesis_B8 :
    (∀ n : Int, 1 ≤ n → n ≤ 8 → ∃ k : Nat, iter T k n = 1) ∧
    iter T 58 27 ≥ 27 ∧ iter T 59 27 < 27 := by
  refine ⟨?_, by decide +kernel, by decide +kernel⟩
  intro n h1 h8
  have : n = 1 ∨ n = 2 ∨ n = 3 ∨ n = 4 ∨ n = 5 ∨ n = 6 ∨ n = 7 ∨ n = 8 := by omega
  rcases this with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · exact ⟨0, rfl⟩
  · exact ⟨1, by decide⟩
  · exact ⟨5, by decide⟩
  · exact ⟨2, by decide⟩
  · exact ⟨4, by decide⟩
  · exact ⟨6, by decide⟩
  · exact ⟨11, by decide⟩
  · exact ⟨3, by decide⟩

/-- Witness 23 (mutation regression, `a = 5`): the shortcut `5x+1` map has the positive cycle
    `13 → 33 → 83 → 208 → 104 → 52 → 26 → 13` with only `3` odd steps, so the `971`-odd-step bound
    genuinely depends on the multiplier `3`. -/
public def T5 (x : Int) : Int := if x % 2 == 0 then x / 2 else (5 * x + 1) / 2

public theorem witness_collatz_5x1_short_cycle :
    iter T5 7 13 = 13 ∧ oddCount T5 7 13 = 3 := by
  exact ⟨by decide, by decide⟩
/-- Witness 24: Concrete 3:1 Chiral Base-3 Conservation Break on `1 ↔ 2` (`3n+1`: `3 = 3·1 + 2·0`),
    `5 → 7 → 10 → 5` (`3n-1`: `8 = 1·2 + 2·3`), and the `17`-cycle (`3n-1`, `d=11, o=7`: `35 = 7 + 2·14`). -/
public theorem witness_collatz_base3_chiral_conservation_break :
    (orbitSumNat base3DigitSum T 2 1 = 3 * oddCount T 2 1 + 2 * orbitSumNat base3OddPrefixes T 2 1) ∧
    (orbitSumNat base3DigitSum TMinus 3 5 = oddCount TMinus 3 5 + 2 * orbitSumNat base3OddPrefixes TMinus 3 5) ∧
    (orbitSumNat base3DigitSum TMinus 11 17 = oddCount TMinus 11 17 + 2 * orbitSumNat base3OddPrefixes TMinus 11 17) := by
  exact ⟨by decide, by decide, by decide⟩

/-- Witness 25: Concrete Steiner 1-circuit witness at `o = 1, d = 2, x = 1`. -/
public theorem witness_collatz_steiner_one_circuit_trivial :
    iter T 0 1 % 2 ≠ 0 ∧ iter T 1 1 % 2 = 0 ∧ iter T 2 1 = 1 ∧
    ((1 : Int) + 1) % ((2 : Int) ^ 1) = 0 ∧
    (1 : Int) * ((2 : Int) ^ 2 - (3 : Int) ^ 1) = (3 : Int) ^ 1 - (2 : Int) ^ 1 := by
  exact ⟨by decide, by decide, by decide, by decide, by decide⟩

/-- Witness 26: Concrete Modular-Mirror isomorphism edge in `G_{+1}(6) ≅ G_{-1}(6)`:
    `1 →_odd 2` in `G_{+1}(6)` mirrors via `mirrorMod 6` identically to `5 →_odd 4` in `G_{-1}(6)`. -/
public theorem witness_collatz_modular_mirror_m6 :
    QuotEdge 1 6 true 1 2 ∧
    QuotEdge (-1) 6 true (mirrorMod 6 1) (mirrorMod 6 2) ∧
    mirrorMod 6 1 = 5 ∧ mirrorMod 6 2 = 4 := by
  refine ⟨⟨by decide, by decide, by decide, by decide, 1, by decide, by decide, by decide⟩,
    ⟨by decide, by decide, by decide, by decide, -1, by decide, by decide, by decide⟩,
    by decide, by decide⟩

/-- Witness 27: Concrete 160-bit Dyadic Rational Bracket at convergent `(p₃, q₃) = (8, 5)`. -/
public theorem witness_collatz_bracket_k3 :
    HasLog23Bracket 8 5 1539688967723091140165198836112627378732175847741
      1539688967723091140165198836112627378732175847750 := by
  unfold HasLog23Bracket bracketScale; constructor <;> decide

/-- Witness 28: Concrete Simons–de Weger 2-circuit `(1, 1, 1, 1)` at `x = 1`, verifying exact
    2-circuit Diophantine equation, double divisibility locks, and symmetric half-period collapse. -/
public theorem witness_collatz_two_circuit_trivial_doubled :
    iter T (1 + 1 + 1 + 1) 1 = 1 ∧
    parityWord T (1 + 1 + 1 + 1) 1 = twoCircuitWord 1 1 1 1 ∧
    ((2 : Int) ^ 4 - (3 : Int) ^ 2) * 1 =
      (3 : Int) ^ 1 * ((3 : Int) ^ 1 - (2 : Int) ^ 1) +
      (2 : Int) ^ 2 * ((3 : Int) ^ 1 - (2 : Int) ^ 1) := by
  exact ⟨by decide, by decide, by decide⟩

/-- Witness 29: Concrete accelerated Syracuse valuation cocycle on the classic `x = 7` orbit:
    `5` Syracuse odd steps (`7 → 11 → 17 → 13 → 5 → 1`) and `V₅(7) = 11` shortcut `T`-steps
    (`16` standard `3n+1` steps), matching `iter T 11 7 = 1` and `oddCount T 11 7 = 5`. -/
public theorem witness_collatz_syracuse_cocycle_7 :
    syracuseIter 5 7 = 1 ∧
    syracuseCocycle 5 7 = 11 ∧
    iter T 11 7 = 1 ∧
    oddCount T 11 7 = 5 := by
  exact ⟨by decide, by decide, by decide, by decide⟩

/-- Witness 30: Concrete `3 ∣ c` 3-adic cycle collapse for `TShift 3` (`{3, 6} → {1, 2}`). -/
public theorem witness_collatz_tshift_div3_collapse_c3 :
    iter (TShift 3) 2 3 = 3 ∧ oddCount (TShift 3) 2 3 = 1 ∧
    (3 : Int) % 3 = 0 ∧ iter (TShift 1) 2 1 = 1 := by
  exact ⟨by decide, by decide, by decide, by decide⟩

/-- Witness 31: Concrete nontrivial positive cycle `{13, 33, 83, 208, 104, 52, 26}` of `TMul 5`
    (`5x + 1`), confirming `5 ∤ 13` per universal `q`-adic cycle exclusion. -/
public theorem witness_collatz_qmul_5x1_13_cycle :
    iter (TMul 5) 7 13 = 13 ∧ oddCount (TMul 5) 7 13 = 3 ∧ (13 : Int) % 5 ≠ 0 := by
  exact ⟨by decide, by decide, by decide⟩

end FormalAtlas.NonVacuity
