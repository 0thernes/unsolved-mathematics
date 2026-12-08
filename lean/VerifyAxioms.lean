module

-- SPDX-License-Identifier: MIT
import Solution
import NonVacuity
import Adversarial

/-!
# VerifyAxioms — Explicit `#print axioms` Audit for All 61 Audited Declarations (`v0.12.0`)

38 headline theorems (`Solution.lean`) + 10 non-vacuity witnesses (`NonVacuity.lean`) +
13 adversarial false-variant refutations (`Adversarial.lean`) = 61 declarations.
(The 112 Collatz declarations moved to https://github.com/0thernes/collatz-conjecture on 2026-12-08.)
Every declaration must depend strictly on a subset of `{propext, Classical.choice, Quot.sound}`.
-/

#print axioms FormalAtlas.Challenge.thm_erdos_straus_mordell_840
#print axioms FormalAtlas.Challenge.thm_erdos_straus_multiplicative_closure
#print axioms FormalAtlas.Challenge.thm_erdos_straus_mordell_exceptions_small
#print axioms FormalAtlas.Challenge.thm_erdos_straus_symmetry
#print axioms FormalAtlas.Challenge.thm_erdos_straus_all_le_30
#print axioms FormalAtlas.Challenge.thm_lonely_runner_sharpness_all_n
#print axioms FormalAtlas.Challenge.thm_lonely_runner_n1
#print axioms FormalAtlas.Challenge.thm_lonely_runner_n2
#print axioms FormalAtlas.Challenge.thm_lonely_runner_speed_scaling
#print axioms FormalAtlas.Challenge.thm_lonely_runner_period_shift
#print axioms FormalAtlas.Challenge.thm_lonely_runner_neg_time
#print axioms FormalAtlas.Challenge.thm_lonely_runner_n3_nondiv4
#print axioms FormalAtlas.Challenge.thm_lonely_runner_n3
#print axioms FormalAtlas.Challenge.thm_brocard_brown_solutions
#print axioms FormalAtlas.Challenge.thm_brocard_exhaustive_le_12
#print axioms FormalAtlas.Challenge.thm_brocard_mod4_ge_4
#print axioms FormalAtlas.Challenge.thm_brocard_exhaustive_le_15
#print axioms FormalAtlas.Challenge.thm_brocard_not_div3_ge_3
#print axioms FormalAtlas.Challenge.thm_brocard_mod10_ge_5
#print axioms FormalAtlas.Challenge.thm_brocard_exhaustive_le_20
#print axioms FormalAtlas.Challenge.thm_euclid_infinitely_many_primes
#print axioms FormalAtlas.Challenge.thm_arbitrary_prime_gaps
#print axioms FormalAtlas.Challenge.thm_prime_odd_ge_3
#print axioms FormalAtlas.Challenge.thm_twin_prime_mod6
#print axioms FormalAtlas.Challenge.thm_goldbach_even_le_100
#print axioms FormalAtlas.Challenge.thm_goldbach_odd_binary_obstruction
#print axioms FormalAtlas.Challenge.thm_goldbach_binary_fails_at_11
#print axioms FormalAtlas.Challenge.thm_mersenne_exponent_prime
#print axioms FormalAtlas.Challenge.thm_perfect_numbers_first_four
#print axioms FormalAtlas.Challenge.thm_no_odd_perfect_le_100
#print axioms FormalAtlas.Challenge.thm_euclid_even_perfect
#print axioms FormalAtlas.Challenge.thm_euler_even_perfect_converse
#print axioms FormalAtlas.Challenge.thm_euclid_euler_even_perfect_iff
#print axioms FormalAtlas.Challenge.thm_mersenne_prime_divisor_congruence
#print axioms FormalAtlas.Challenge.thm_ramsey_R33_upper
#print axioms FormalAtlas.Challenge.thm_ramsey_R33_lower
#print axioms FormalAtlas.Challenge.thm_ramsey_R34_upper
#print axioms FormalAtlas.Challenge.thm_ramsey_R34_lower
#print axioms FormalAtlas.NonVacuity.witness_erdos_straus_hypotheses
#print axioms FormalAtlas.NonVacuity.witness_lonely_runner_concrete
#print axioms FormalAtlas.NonVacuity.witness_brocard_non_solution
#print axioms FormalAtlas.NonVacuity.witness_twin_primes_concrete
#print axioms FormalAtlas.NonVacuity.witness_goldbach_100
#print axioms FormalAtlas.NonVacuity.witness_mersenne_31
#print axioms FormalAtlas.NonVacuity.witness_lonely_runner_n3_concrete
#print axioms FormalAtlas.NonVacuity.witness_lonely_runner_n3_div4
#print axioms FormalAtlas.NonVacuity.witness_euclid_perfect_28
#print axioms FormalAtlas.NonVacuity.witness_mersenne_divisor_23_of_M11
#print axioms FormalAtlas.Adversarial.adv_erdos_straus_zero_denom_blocked
#print axioms FormalAtlas.Adversarial.adv_erdos_straus_wrong_witness_refuted
#print axioms FormalAtlas.Adversarial.adv_lonely_runner_strict_threshold_fails
#print axioms FormalAtlas.Adversarial.adv_lonely_runner_bad_time_refuted
#print axioms FormalAtlas.Adversarial.adv_brocard_false_candidates_refuted
#print axioms FormalAtlas.Adversarial.adv_non_primes_refuted
#print axioms FormalAtlas.Adversarial.adv_mersenne_converse_false
#print axioms FormalAtlas.Adversarial.adv_non_perfect_refuted
#print axioms FormalAtlas.Adversarial.adv_twin_prime_mod6_needs_ge_4
#print axioms FormalAtlas.Adversarial.adv_ramsey_R33_not_le_5
#print axioms FormalAtlas.Adversarial.adv_goldbach_requires_even
#print axioms FormalAtlas.Adversarial.adv_ramsey_R34_not_le_8
#print axioms FormalAtlas.Adversarial.adv_even_non_mersenne_not_perfect
