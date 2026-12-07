module

-- SPDX-License-Identifier: MIT
public import FormalAtlas

/-!
# Adversarial — Explicit Refutation of Weakened / False Variants (`v0.11.0`, Playbook #12)

Tests all 8 formal domains adversarially by proving 27 deliberately false, overclaimed,
Tests all 8 formal domains adversarially by proving 26 deliberately false, overclaimed,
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

/-- 3. Single-step Collatz descent fails universally on positive integers (`T(3) = 5 ≥ 3`). -/
public theorem adv_collatz_no_universal_descent_d1 :
    ¬ (∀ x : Int, 0 < x → iter T 1 x < x) := by
  intro hall
  have h3 : iter T 1 3 < 3 := hall 3 (by decide)
  have hval : iter T 1 3 = 5 := by decide
  omega

/-- 4. Without `x > 0`, the Collatz no-nontrivial-cycle statement is FALSE (`x = -5`). -/
public theorem adv_collatz_positivity_required_for_no_nontrivial_cycles :
    ¬ (∀ x : Int, x ≠ 0 → x ≠ 1 → x ≠ 2 → iter T 3 x ≠ x) := by
  intro hall
  have h5 := hall (-5) (by decide) (by decide) (by decide)
  exact h5 (by decide)

/-- 5. Converse of positivity localization fails: `c(w) ≥ 3^o - 2^d` does NOT imply supercriticality. -/
public theorem adv_collatz_positivity_converse_false :
    ¬ (∀ w : List Bool,
      (3 : Int) ^ wordOddCount w - (2 : Int) ^ w.length ≤ wordIntercept w →
      (2 : Int) ^ w.length < (3 : Int) ^ wordOddCount w) := by
  intro hall
  have h := hall [true, false] (by decide)
  have hf : ¬ ((2 : Int) ^ ([true, false] : List Bool).length <
      (3 : Int) ^ wordOddCount [true, false]) := by decide
  exact hf h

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

/-- 16. No positive integer is a length-1 Collatz fixed point (`∃ x > 0, T(x) = x` is FALSE). -/
public theorem adv_collatz_no_d1_positive_fixed_point :
    ¬ (∃ x : Int, 0 < x ∧ iter T 1 x = x) := by
  intro ⟨x, hx, hfix⟩
  exact collatz_no_positive_cycle_d1 x hx hfix

/-- 17. No nontrivial positive integer `x ≥ 3` can lie on ANY 1-odd-step or 2-odd-step Collatz cycle. -/
public theorem adv_collatz_no_nontrivial_low_odd_cycle :
    ¬ (∃ d : Nat, ∃ x : Int, 1 ≤ d ∧ 3 ≤ x ∧ iter T d x = x ∧
        (oddCount T d x = 1 ∨ oddCount T d x = 2)) := by
  intro ⟨d, x, hd, hx, hcyc, hcases⟩
  rcases hcases with h1 | h2
  · have ⟨_, hx12⟩ := collatz_positive_cycle_one_odd d x hd (by omega) hcyc h1
    omega
  · have ⟨_, hx12⟩ := collatz_positive_cycle_two_odd d x hd (by omega) hcyc h2
    omega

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

/-- 19. No positive integer lies on ANY odd-period Collatz cycle through `d ≤ 7` (`d ∈ {1, 3, 5, 7}`). -/
public theorem adv_collatz_no_odd_period_le_7 :
    ¬ (∃ d : Nat, ∃ x : Int, 1 ≤ d ∧ d ≤ 7 ∧ d % 2 = 1 ∧ 0 < x ∧ iter T d x = x) := by
  intro ⟨d, x, hd1, hd7, hodd, hx, hcyc⟩
  exact collatz_no_positive_cycle_odd_le_7 d x hd1 hd7 hodd hx hcyc

/-- 20. Distinct periodic Collatz spines CANNOT match to 2-adic precision `|w| + |v| - gcd(|w|, |v|)`. -/
public theorem adv_collatz_distinct_spines_bounded_v2 :
    ¬ (∃ w v : List Bool, 1 ≤ w.length ∧ 1 ≤ v.length ∧
        wordIntercept w * spineDenom v ≠ wordIntercept v * spineDenom w ∧
        (wordIntercept w * spineDenom v - wordIntercept v * spineDenom w) %
          ((2 : Int) ^ (w.length + v.length - Nat.gcd w.length v.length)) = 0) := by
  intro ⟨w, v, hw, hv, hne, hdiv⟩
  exact collatz_fine_wilf_spine_ceiling w v hw hv hne hdiv

/-- 21. No nontrivial positive integer `x ≥ 3` can lie on ANY 3-odd-step Collatz cycle (all `d ≥ 1`). -/
public theorem adv_collatz_no_nontrivial_three_odd_cycle :
    ¬ (∃ d : Nat, ∃ x : Int, 1 ≤ d ∧ 3 ≤ x ∧ iter T d x = x ∧ oddCount T d x = 3) := by
  intro ⟨d, x, hd, hx, hcyc, ho⟩
  have ⟨_, hx12⟩ := collatz_positive_cycle_three_odd d x hd (by omega) hcyc ho
  omega

/-- 22. The universal affine intercept ceiling `2^(d - o) * (3^o - 2^o)` CANNOT be tightened to `<`
    even for nonempty words (`w = [F, F, T, T]` achieves exact equality `20 = 20`). -/
public theorem adv_collatz_intercept_bound_strict_false :
    ¬ (∀ w : List Bool, 1 ≤ w.length →
        wordIntercept w < (2 : Int) ^ (w.length - wordOddCount w) *
          ((3 : Int) ^ (wordOddCount w) - (2 : Int) ^ (wordOddCount w))) := by
  intro hall
  have h := hall [false, false, true, true] (by decide)
  have hne : ¬ (wordIntercept [false, false, true, true] <
      (2 : Int) ^ (([false, false, true, true] : List Bool).length -
        wordOddCount [false, false, true, true]) *
      ((3 : Int) ^ wordOddCount [false, false, true, true] -
        (2 : Int) ^ wordOddCount [false, false, true, true])) := by decide
  exact hne h

/-- 23. No nonzero multiple of 3 can EVER lie on ANY positive or negative Collatz cycle (`d ≥ 1`). -/
public theorem adv_collatz_no_mult3_nonzero_cycle :
    ¬ (∃ d : Nat, ∃ x : Int, 1 ≤ d ∧ x ≠ 0 ∧ x % 3 = 0 ∧ iter T d x = x) := by
  intro ⟨d, x, hd, hx, hdiv3, hcyc⟩
  exact collatz_cycle_no_div3 d x hd hx hcyc hdiv3

/-- 24. No nontrivial positive integer `x ≥ 3` can lie on ANY 4-odd-step Collatz cycle (all `d ≥ 1`). -/
public theorem adv_collatz_no_nontrivial_four_odd_cycle :
    ¬ (∃ d : Nat, ∃ x : Int, 1 ≤ d ∧ 3 ≤ x ∧ iter T d x = x ∧ oddCount T d x = 4) := by
  intro ⟨d, x, hd, hx, hcyc, ho⟩
  have ⟨_, hx12⟩ := collatz_positive_cycle_four_odd d x hd (by omega) hcyc ho
  omega

/-- 25. The nontriviality hypotheses `x ≠ 1, x ≠ 2` cannot be dropped: the trivial cycle has
    elements `≤ 2^18` (Bruckman test: the bound must not exclude `1 → 2 → 1`). -/
public theorem adv_collatz_cycle_bound_needs_nontrivial :
    ¬ (∀ d : Nat, ∀ x : Int, 1 ≤ d → 0 < x → iter T d x = x → ∀ i, 262144 < iter T i x) := by
  intro h
  have := h 2 1 (by omega) (by omega) (by decide) 0
  simp [iter] at this

/-- 26. Positivity cannot be dropped: `-1`, `-5`, `-17` lie on cycles of `T` with `1`, `2`, `7` odd
    steps (periods `1`, `3`, `11`), all far below `971`. -/
public theorem adv_collatz_odd_step_bound_needs_positivity :
    iter T 1 (-1) = -1 ∧ oddCount T 1 (-1) = 1 ∧
    iter T 3 (-5) = -5 ∧ oddCount T 3 (-5) = 2 ∧
    iter T 11 (-17) = -17 ∧ oddCount T 11 (-17) = 7 ∧
    ¬ (∀ d : Nat, ∀ x : Int, 1 ≤ d → x ≠ 0 → x ≠ 1 → x ≠ 2 → iter T d x = x →
        971 ≤ oddCount T d x) := by
  refine ⟨by decide, by decide, by decide, by decide, by decide, by decide, ?_⟩
  intro h
  have := h 1 (-1) (by omega) (by omega) (by omega) (by omega) (by decide)
  have h1 : oddCount T 1 (-1) = 1 := by decide
  omega

/-- 27. The multiplier/offset matter: the `3n-1` sibling has the positive cycle `5 → 7 → 10 → 5`
    with `2` odd steps, so no `ε`-blind argument can give the `T` odd-step bound. -/
public theorem adv_collatz_odd_step_bound_fails_3nminus1 :
    iter TMinus 3 5 = 5 ∧ oddCount TMinus 3 5 = 2 ∧
    ¬ (∀ d : Nat, ∀ x : Int, 1 ≤ d → 0 < x → x ≠ 1 → x ≠ 2 → iter TMinus d x = x →
        971 ≤ oddCount TMinus d x) := by
  refine ⟨by decide, by decide, ?_⟩
  intro h
  have := h 3 5 (by omega) (by omega) (by omega) (by omega) (by decide)
  have h1 : oddCount TMinus 3 5 = 2 := by decide
  omega

/-- 28. Positive `3n - 1` cycles do NOT obey the `3n + 1` `3·o` base-3 conservation law
    (refuted by `d = 3, x = 5`: `8 ≠ 3·2 + 2·3 = 12`). -/
public theorem adv_collatz_base3_3o_law_fails_for_3n_minus_1 :
    ¬ (∀ d : Nat, ∀ x : Int, 1 ≤ d → 0 < x → iter TMinus d x = x →
        orbitSumNat base3DigitSum TMinus d x =
          3 * oddCount TMinus d x + 2 * orbitSumNat base3OddPrefixes TMinus d x) := by
  intro hall
  have h := hall 3 5 (by decide) (by decide) (by decide)
  have hne : orbitSumNat base3DigitSum TMinus 3 5 ≠
      3 * oddCount TMinus 3 5 + 2 * orbitSumNat base3OddPrefixes TMinus 3 5 := by decide
  exact hne h

/-- 29. No positive Steiner 1-circuit with `o ≥ 2` odd steps can pass through `x = 1`. -/
public theorem adv_collatz_steiner_no_one_circuit_o_ge_2_at_1 :
    ¬ (∃ o d : Nat, 2 ≤ o ∧ o ≤ d ∧
        (∀ i : Nat, i < o → iter T i 1 % 2 ≠ 0) ∧
        (∀ i : Nat, o ≤ i → i < d → iter T i 1 % 2 = 0) ∧
        iter T d 1 = 1) := by
  intro ⟨o, d, ho2, hod, hodd, heven, hcyc⟩
  have ⟨_, _, _, hiff⟩ := collatz_steiner_one_circuit_lock o d 1 (by omega) hod (by decide) hodd heven hcyc
  have ⟨ho1, _⟩ := hiff.mp rfl
  omega

/-- 30. The negation involution `mirrorMod` is strictly necessary for the Modular-Mirror Barrier:
    the identity map fails at `M = 6` (`QuotEdge 1 6 true 1 2` holds, `QuotEdge (-1) 6 true 1 2` is false). -/
public theorem adv_collatz_modular_mirror_fails_without_negation :
    QuotEdge 1 6 true 1 2 ∧ ¬ QuotEdge (-1) 6 true 1 2 := by
  refine ⟨⟨by decide, by decide, by decide, by decide, 1, by decide, by decide, by decide⟩, ?_⟩
  rintro ⟨_, _, _, _, x, hx6, hxb, hTx⟩
  have hodd : x % 2 ≠ 0 := by unfold parityBit at hxb; simpa [bne] using hxb
  have hT : TShift (-1) x = (3 * x - 1) / 2 := by
    unfold TShift
    have hb : (x % 2 == 0) = false := by
      cases hbeq : (x % 2 == 0)
      · rfl
      · exfalso; exact hodd (beq_iff_eq.mp hbeq)
    simp [hb]; omega
  rw [hT] at hTx
  omega

/-- 31. Oddness of the scaling factor `k` cannot be dropped in `thm_collatz_tshift_scaling_homomorphism`:
    at `k = 2, c = 1, x = 1`, `TShift 2 2 = 1 ≠ 2 * TShift 1 1 = 4`. -/
public theorem adv_collatz_tshift_scaling_fails_even_k :
    ¬ (∀ k c x : Int, TShift (k * c) (k * x) = k * TShift c x) := by
  intro hall
  have h := hall 2 1 1
  have hne : TShift (2 * 1) (2 * 1) ≠ 2 * TShift 1 1 := by decide
  exact hne h

/-- 32. Formal sharpness refutation: the pure Eliahou ratio sandwich at `B = 2^71` CANNOT prove
    `o ≥ 72,057,431,992` (explicitly refuted by semiconvergent `(72,057,431,991, 114,208,327,604)`). -/
public theorem adv_collatz_barina_2pow71_sandwich_cannot_beat_72B :
    ¬ (∀ o d : Nat, 3 ^ o < 2 ^ d →
        2 ^ d * (2 ^ 71 + 1) ^ o ≤ (3 * 2 ^ 71 + 4) ^ o → 72057431992 ≤ o) := by
  intro hall
  have ⟨h1, h2⟩ := collatz_barina_2pow71_sandwich_sharpness_barrier
  have hge := hall 72057431991 114208327604 h1 (Nat.le_of_lt h2)
  exact absurd hge (by decide)

/-- 33. Symmetry cannot be dropped in 2-circuit half-period collapse: the asymmetric 2-circuit word
    `(1, 1, 2, 2)` does NOT have equal halves. -/
public theorem adv_collatz_two_circuit_asymmetric_no_half_match :
    twoCircuitWord 1 1 2 2 ≠
      (List.replicate 1 true ++ List.replicate 1 false) ++
      (List.replicate 1 true ++ List.replicate 1 false) := by
  decide

/-- 34. Coprimality `3 ∤ c` cannot be dropped for 3-adic cycle exclusion: `TShift 3` admits the
    positive cycle `{3, 6}` consisting entirely of multiples of 3. -/
public theorem adv_collatz_div3_exclusion_fails_when_3_div_c :
    ¬ (∀ c x : Int, ∀ d : Nat, c % 2 ≠ 0 → 1 ≤ d → 0 < x → iter (TShift c) d x = x → x % 3 ≠ 0) := by
  intro hall
  have h := hall 3 3 2 (by decide) (by decide) (by decide) (by decide)
  exact h (by decide)

/-- 35. Constructive disproof of `5x + 1` positive cycle uniqueness: `x = 13` lies on a distinct
    positive cycle of period `7` outside `{1, 2, 3, 4, 8}`. -/
public theorem adv_collatz_5x1_no_unique_positive_cycle :
    ¬ (∀ d : Nat, ∀ x : Int, 1 ≤ d → 0 < x → iter (TMul 5) d x = x →
        x = 1 ∨ x = 2 ∨ x = 3 ∨ x = 4 ∨ x = 8) := by
  intro hall
  have h := hall 7 13 (by decide) (by decide) (by decide)
  omega

/-- 36. Constructive disproof of `3x + 5` positive cycle uniqueness: `x = 1` (`d = 3`) and `x = 19`
    (`d = 5`) lie on primitive positive cycles outside the scaled trivial cycle `{5, 10}`. -/
public theorem adv_collatz_3x5_no_unique_positive_cycle :
    ¬ (∀ d : Nat, ∀ x : Int, 1 ≤ d → 0 < x → iter (TShift 5) d x = x → x = 5 ∨ x = 10) := by
  intro hall
  have h := hall 5 19 (by decide) (by decide) (by decide)
  omega

end FormalAtlas.Adversarial
