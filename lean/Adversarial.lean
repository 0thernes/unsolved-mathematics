module

-- SPDX-License-Identifier: MIT
public import FormalAtlas

/-!
# Adversarial — Explicit Refutation of Weakened / False Variants (`v0.11.0`, Playbook #12)

Tests all 7 formal domains adversarially by proving 13 deliberately false, overclaimed,
or degenerately weakened statements are PROVABLY FALSE under our definitions.
-/

namespace FormalAtlas.Adversarial
/-- 1. Zero denominators are strictly excluded from `IsErdosStrausSol`. -/
public theorem adv_erdos_straus_zero_denom_blocked (n y z : Nat) :
    ¬ IsErdosStrausSol n 0 y z := by
  unfold IsErdosStrausSol
  omega

/-- 2. A false Erdős–Straus triple (`4/5 ≠ 1/2 + 1/3 + 1/6 = 1`) is refuted. -/
public theorem adv_erdos_straus_wrong_witness_refuted :
    ¬ IsErdosStrausSol 5 2 3 6 := by
  unfold IsErdosStrausSol
  decide

/-- 6. Strict improvement over `1 / (n + 1)` in Lonely Runner is impossible for canonical speeds. -/
public theorem adv_lonely_runner_strict_threshold_fails :
    ¬ (∀ n : Nat, 1 ≤ n → ∃ p q : Int, 0 < q ∧
      ∀ i : Nat, 1 ≤ i → i ≤ n → ¬ WithinDist ((n : Int) + 1) p q (i : Int)) := by
  intro hall
  have ⟨p, q, hq, hstrict⟩ := hall 2 (by decide)
  have ⟨i, hi1, hi2, hwi⟩ := lonely_runner_sharpness_all_n 2 (by decide) p q hq
  exact hstrict i hi1 hi2 hwi

/-- 7. Time `t = 1/9` does NOT satisfy `FarEnough 3` for speed `v = 1` (`1/9 < 1/3`). -/
public theorem adv_lonely_runner_bad_time_refuted :
    ¬ FarEnough 3 1 9 1 := by
  unfold FarEnough
  decide

/-- 8. Non-Brown factorials near squares (`6!+1`, `8!+1`, `13!+1`, `16!+1`) are refuted. -/
public theorem adv_brocard_false_candidates_refuted :
    ¬ IsBrocardSol 6 26 ∧ ¬ IsBrocardSol 8 200 ∧ ¬ IsBrocardSol 13 78911 ∧ ¬ IsBrocardSol 16 4574143 := by
  unfold IsBrocardSol
  exact ⟨by decide, by decide, by decide, by decide⟩

/-- 9. `0` and `1` and composite `9 = 3 × 3` are strictly NOT prime under `IsPrime`. -/
public theorem adv_non_primes_refuted :
    ¬ IsPrime 0 ∧ ¬ IsPrime 1 ∧ ¬ IsPrime 9 := by
  refine ⟨fun h => by have := h.1; omega, fun h => by have := h.1; omega, ?_⟩
  intro h9
  have h3 : 3 ∣ 9 := ⟨3, rfl⟩
  have hc := h9.2 3 h3
  omega

/-- 10. Converse of Mersenne exponent necessity fails (`n = 11` is prime, yet `2^11 - 1 = 2047 = 23 × 89` is composite). -/
public theorem adv_mersenne_converse_false :
    IsPrime 11 ∧ ¬ IsPrime (2 ^ 11 - 1) := by
  refine ⟨isPrimeBool_sound 11 (by decide), ?_⟩
  intro hm
  have h23 : 23 ∣ 2 ^ 11 - 1 := ⟨89, by decide⟩
  have hc := hm.2 23 h23
  omega

/-- 11. Abundant number `12` (`σ(12) = 28 ≠ 24`) and deficient `15` are NOT perfect. -/
public theorem adv_non_perfect_refuted :
    ¬ IsPerfect 12 ∧ ¬ IsPerfect 15 := by
  unfold IsPerfect
  exact ⟨by decide, by decide⟩

/-- 12. Twin-prime mod-6 theorem strictly requires `p ≥ 4` (`p = 3` has `3 % 6 = 3 ≠ 5`). -/
public theorem adv_twin_prime_mod6_needs_ge_4 :
    IsPrime 3 ∧ IsPrime 5 ∧ 3 % 6 ≠ 5 := by
  exact ⟨isPrimeBool_sound 3 (by decide), isPrimeBool_sound 5 (by decide), by decide⟩

/-- 13. Ramsey bound `R(3, 3) ≤ 5` is FALSE (refuted directly by `ramsey_R33_lower`). -/
public theorem adv_ramsey_R33_not_le_5 :
    ¬ (∀ c : Fin 5 → Fin 5 → Bool, (∀ i j, c i j = c j i) → HasMonoTriangle c) := by
  intro hall
  exact ramsey_R33_lower.2 (hall c5Color ramsey_R33_lower.1)

/-- 14. Binary Goldbach fails on odd integer `11` (requires even hypothesis). -/
public theorem adv_goldbach_requires_even :
    ¬ (∀ n : Nat, 4 ≤ n → ∃ p q : Nat, IsPrime p ∧ IsPrime q ∧ p + q = n) := by
  intro hall
  exact goldbach_binary_fails_at_11 (hall 11 (by decide))

/-- 15. Ramsey bound `R(3, 4) ≤ 8` is FALSE (refuted directly by `ramsey_R34_lower`). -/
public theorem adv_ramsey_R34_not_le_8 :
    ¬ (∀ c : Fin 8 → Fin 8 → Bool, (∀ i j, c i j = c j i) →
      HasColorTriangle c true ∨ HasColorK4 c false) := by
  intro hall
  rcases hall c8Color ramsey_R34_lower.1 with h3 | h4
  · exact ramsey_R34_lower.2.1 h3
  · exact ramsey_R34_lower.2.2 h4

/-- 18. Even integers of Euclid shape with composite `2^p - 1` (`p = 4`: `8 * 15 = 120`) are NOT perfect. -/
public theorem adv_even_non_mersenne_not_perfect :
    ¬ IsPerfect (2 ^ (4 - 1) * (2 ^ 4 - 1)) := by
  intro hperf
  have ⟨p, hp2, hmp, heq⟩ := euler_even_perfect_converse 120 (by decide) hperf
  have h120 : 2 ^ (p - 1) * (2 ^ p - 1) = 120 := heq.symm
  have hmono : ∀ a b : Nat, a ≤ b → 2 ^ a ≤ 2 ^ b := by
    intro a b
    induction b with
    | zero =>
      intro h
      have ha0 : a = 0 := by omega
      subst ha0
      exact Nat.le_refl 1
    | succ k ih =>
      intro h
      by_cases he : a = k + 1
      · subst he; exact Nat.le_refl _
      · have := ih (by omega); rw [Nat.pow_succ]; omega
  -- p ≥ 5 forces 2^(p-1) * (2^p - 1) ≥ 16 * 31 = 496 > 120
  have hple4 : p ≤ 4 := by
    by_cases hge5 : 5 ≤ p
    · have h1 : 2 ^ 4 ≤ 2 ^ (p - 1) := hmono 4 (p - 1) (by omega)
      have h2 : 2 ^ 5 ≤ 2 ^ p := hmono 5 p hge5
      have hprod : 16 * 31 ≤ 2 ^ (p - 1) * (2 ^ p - 1) := Nat.mul_le_mul (by omega) (by omega)
      omega
    · omega
  by_cases hp2' : p = 2
  · rw [hp2'] at h120; simp at h120
  · by_cases hp3' : p = 3
    · rw [hp3'] at h120; simp at h120
    · have hp4' : p = 4 := by omega
      rw [hp4'] at hmp
      have h3 : 3 ∣ 2 ^ 4 - 1 := ⟨5, by decide⟩
      have hc := hmp.2 3 h3
      omega

end FormalAtlas.Adversarial
