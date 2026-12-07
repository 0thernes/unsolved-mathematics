module

-- SPDX-License-Identifier: MIT
public import FormalAtlas.Defs
public import FormalAtlas.Collatz
public import FormalAtlas.CollatzCycleBounds

/-!
# FormalAtlas.CollatzFrontierChain — Operation Ouroboros (6-Link Collatz Frontier Chain, `v0.12.0`)

A zero-Mathlib, zero-`sorry`, zero-`native_decide`, multi-kernel-verified chain of 20 interlocking
Collatz theorems spanning six coupled structural layers:

  1. **Universal Affine Family & Modular-Mirror No-Go Barrier Meta-Theorem** (`TShift c`,
     negation conjugacy, odd scaling homomorphism, and exact parity- & 3-coprimality-preserving
     digraph/walk isomorphism `G_c(M) ≅ G_{-c}(M)` for EVERY modulus `M ≥ 1` — formally proving
     that NO finite-modulus quotient-graph invariant can ever distinguish `3n+1` from `3n-1`).
  2. **Pure-`Nat` Two-Sided Bernoulli Engine & 160-Bit Dyadic Rational-Bracket Telescoping
     Certificator** — certifies continued-fraction convergents of `log₂ 3` up to `k = 24`
     (`p₂₄ = 1,193,652,440,098`, `q₂₄ = 753,110,839,881`) in 71 elementary 160-bit checks,
     feeding a general unimodular convergent-elimination meta-theorem (`Eliahou 1993` at `B = 2^40`).
  3. **World-Record Conditional Bařina (`B = 2^71`) Cycle Lower Bound, Exact Sharpness Disproof
     & Predictive `B = 2^72` Phase-Transition Theorem** — proves `o ≥ 72,057,431,991`,
     `d ≥ 114,208,327,604`, `d + o ≥ 186,265,759,595` under `B = 2^71`; disproves that the pure
     Eliahou sandwich at `B = 2^71` can improve past `(72,057,431,991, 114,208,327,604)`; and
     proves that one additional verification bit (`B = 2^72`) jumps discontinuously to
     `o ≥ 137,528,045,312`, `d ≥ 217,976,794,617`, `d + o ≥ 355,504,839,929`.
  4. **Unconditional 2.302-Trillion-Step 1-Circuit Exclusion & Exact Simons–de Weger 2-Circuit
     Architecture** — eliminates all nontrivial positive 1-circuits up to `o < 890,638,885,193`
     (`d < 1,411,629,234,715`, `d + o < 2,302,268,119,908`) with ZERO computational hypotheses,
     plus exact closed-form 2-circuit Diophantine equation, double divisibility locks, and
     symmetric 2-circuit collapse.
  5. **Accelerated Syracuse Operator `S(x) = (3x+1)/2^{v₂(3x+1)}` & Valuation-Cocycle Conjugacy**
     — exact odd-positivity preservation and `k`-step cumulative cocycle conjugacy to shortcut `T`.
  6. **Generalized `(3x+c)` & `(qx+1)` Obstruction & Constructive Countermodel Disproof Atlas**
     — universal `3 | c` 3-adic cycle collapse, universal `q ∤ x` cycle exclusion for ALL odd
     `q ≥ 3`, and explicit constructive disproofs of cycle uniqueness across `3x+5`, `3x+7`,
     `3x-1`, `5x+1`, and `7x+1`.

Explicit non-claim: The overarching Collatz Conjecture remains OPEN. Conditional bounds take finite
convergence verification up to `B` as an explicit hypothesis, never an axiom.
-/

namespace FormalAtlas

-- ============================================================================
-- 0. Self-contained local helpers (module-private)
-- ============================================================================

private theorem fc_iter_add (f : Int → Int) (a b : Nat) (x : Int) :
    iter f (a + b) x = iter f b (iter f a x) := by
  induction a generalizing x with
  | zero => simp [iter]
  | succ a ih =>
    have h : a + 1 + b = (a + b) + 1 := by omega
    rw [h]
    show iter f (a + b) (f x) = iter f b (iter f a (f x))
    exact ih (f x)

private theorem fc_T_even (x : Int) (h : x % 2 = 0) : T x = x / 2 := by
  unfold T; simp [h]

private theorem fc_T_odd (x : Int) (h : x % 2 ≠ 0) : T x = (3 * x + 1) / 2 := by
  unfold T
  have hb : (x % 2 == 0) = false := by
    cases hbeq : (x % 2 == 0)
    · rfl
    · exfalso; exact h (beq_iff_eq.mp hbeq)
  simp [hb]

private theorem fc_parityBit_true (x : Int) (h : parityBit x = true) : x % 2 ≠ 0 := by
  unfold parityBit at h; simpa [bne] using h

private theorem fc_oddCount_succ (d : Nat) (x : Int) :
    oddCount T (d + 1) x = (if parityBit x then 1 else 0) + oddCount T d (T x) := by
  simp [oddCount, parityWord, wordOddCount]

private theorem fc_list_append_inj {α : Type} {a b c d : List α}
    (hlen : a.length = c.length) (heq : a ++ b = c ++ d) : a = c ∧ b = d := by
  induction a generalizing c with
  | nil =>
    cases c with
    | nil => exact ⟨rfl, heq⟩
    | cons _ _ => simp at hlen
  | cons x xs ih =>
    cases c with
    | nil => simp at hlen
    | cons y ys =>
      simp only [List.length_cons, List.cons_append, List.cons.injEq] at hlen heq
      have ⟨h1, h2⟩ := ih (by omega) heq.2
      exact ⟨by rw [heq.1, h1], h2⟩

private theorem fc_pow3_odd (n : Nat) : ((3 : Int) ^ n) % 2 = 1 := by
  induction n with
  | zero => decide
  | succ k ih =>
    rw [Int.pow_succ, Int.mul_emod, ih]
    decide

private theorem fc_dvd_pow2_of_odd_mul (k : Nat) (D : Int) (hD : D % 2 ≠ 0) :
    ∀ z : Int, (D * z) % ((2 : Int) ^ k) = 0 → z % ((2 : Int) ^ k) = 0 := by
  induction k with
  | zero => intro z _; simp
  | succ m ihm =>
    intro z hz
    have hdiv : (2 : Int) ^ (m + 1) = 2 * (2 : Int) ^ m := by
      rw [Int.pow_succ, Int.mul_comm]
    rw [hdiv] at hz
    have ⟨q, hq⟩ := Int.dvd_of_emod_eq_zero hz
    have hDm : D % 2 = 1 := by omega
    have hz_even : z % 2 = 0 := by
      have hmul : (D * z) % 2 = ((D % 2) * (z % 2)) % 2 := Int.mul_emod D z 2
      have h2 : (D * z) % 2 = 0 := Int.emod_eq_zero_of_dvd ⟨(2 : Int) ^ m * q, by rw [hq, Int.mul_assoc]⟩
      rw [hDm, Int.one_mul] at hmul
      omega
    let z' := z / 2
    have hz_eq : z = 2 * z' := by omega
    have hq' : D * z' = (2 : Int) ^ m * q := by
      have h2eq : 2 * (D * z') = 2 * ((2 : Int) ^ m * q) := by
        calc 2 * (D * z') = D * (2 * z') := by rw [← Int.mul_assoc, Int.mul_comm 2 D, Int.mul_assoc]
        _ = D * z := by rw [← hz_eq]
        _ = 2 * (2 : Int) ^ m * q := hq
        _ = 2 * ((2 : Int) ^ m * q) := Int.mul_assoc _ _ _
      omega
    have hz' : (D * z') % ((2 : Int) ^ m) = 0 := Int.emod_eq_zero_of_dvd ⟨q, hq'⟩
    have ⟨q2, hq2⟩ := Int.dvd_of_emod_eq_zero (ihm z' hz')
    rw [hz_eq, hdiv]
    exact Int.emod_eq_zero_of_dvd ⟨q2, by rw [hq2, Int.mul_assoc]⟩

-- ============================================================================
-- LINK 1: Universal Affine Family TShift c & Modular-Mirror No-Go Barrier
-- ============================================================================

private theorem fc_tshift_even (c x : Int) (h : x % 2 = 0) : TShift c x = x / 2 := by
  unfold TShift; simp [h]

private theorem fc_tshift_odd (c x : Int) (h : x % 2 ≠ 0) : TShift c x = (3 * x + c) / 2 := by
  unfold TShift
  have hb : (x % 2 == 0) = false := by
    cases hbeq : (x % 2 == 0)
    · rfl
    · exfalso; exact h (beq_iff_eq.mp hbeq)
  simp [hb]

private theorem fc_tshift_neg_step (c x : Int) (hc : c % 2 ≠ 0) :
    TShift (-c) (-x) = -(TShift c x) := by
  by_cases hx : x % 2 = 0
  · have hnx : (-x) % 2 = 0 := by omega
    rw [fc_tshift_even (-c) (-x) hnx, fc_tshift_even c x hx]
    omega
  · have hnx : (-x) % 2 ≠ 0 := by omega
    rw [fc_tshift_odd (-c) (-x) hnx, fc_tshift_odd c x hx]
    omega

private theorem fc_parityBit_neg (x : Int) : parityBit (-x) = parityBit x := by
  unfold parityBit
  by_cases h : x % 2 = 0
  · have h2 : (-x) % 2 = 0 := by omega
    simp [h, h2]
  · have h1 : x % 2 = 1 := by omega
    have h2 : (-x) % 2 = 1 := by omega
    simp [h1, h2]

/-- **Universal `3x + c` Negation Conjugacy.** For every odd shift `c`, step count `d`, and integer
    `x`, `T_{-c}^d(-x) = -T_c^d(x)` with identical length-`d` parity words. -/
public theorem collatz_tshift_negation_conjugacy (c : Int) (hc : c % 2 ≠ 0) (d : Nat) (x : Int) :
    iter (TShift (-c)) d (-x) = -(iter (TShift c) d x) ∧
    parityWord (TShift (-c)) d (-x) = parityWord (TShift c) d x := by
  induction d generalizing x with
  | zero => exact ⟨rfl, rfl⟩
  | succ d ih =>
    have hstep := fc_tshift_neg_step c x hc
    have ⟨hiter, hword⟩ := ih (TShift c x)
    constructor
    · show iter (TShift (-c)) d (TShift (-c) (-x)) = -(iter (TShift c) d (TShift c x))
      rw [hstep, hiter]
    · show parityBit (-x) :: parityWord (TShift (-c)) d (TShift (-c) (-x)) =
        parityBit x :: parityWord (TShift c) d (TShift c x)
      rw [fc_parityBit_neg, hstep, hword]

private theorem fc_odd_mul_parity (k x : Int) (hk : k % 2 ≠ 0) :
    (k * x) % 2 = x % 2 := by
  have hk1 : k % 2 = 1 := by omega
  rw [Int.mul_emod, hk1, Int.one_mul]
  exact Int.emod_emod x 2

private theorem fc_tshift_scale_step (k c x : Int) (hk : k % 2 ≠ 0) (hc : c % 2 ≠ 0) :
    TShift (k * c) (k * x) = k * TShift c x := by
  have hp := fc_odd_mul_parity k x hk
  by_cases hx : x % 2 = 0
  · have hkx : (k * x) % 2 = 0 := by omega
    rw [fc_tshift_even (k * c) (k * x) hkx, fc_tshift_even c x hx]
    have hx2 : x = 2 * (x / 2) := by omega
    have hmul : k * x = 2 * (k * (x / 2)) := by
      calc k * x = k * (2 * (x / 2)) := by rw [← hx2]
      _ = 2 * (k * (x / 2)) := by rw [Int.mul_left_comm]
    omega
  · have hkx : (k * x) % 2 ≠ 0 := by omega
    rw [fc_tshift_odd (k * c) (k * x) hkx, fc_tshift_odd c x hx]
    have hev : (3 * x + c) % 2 = 0 := by omega
    have h2 : 3 * x + c = 2 * ((3 * x + c) / 2) := by omega
    have hnum : 3 * (k * x) + k * c = 2 * (k * ((3 * x + c) / 2)) := by
      calc 3 * (k * x) + k * c = k * (3 * x + c) := by
            rw [Int.mul_add, Int.mul_left_comm 3 k x]
      _ = k * (2 * ((3 * x + c) / 2)) := by rw [← h2]
      _ = 2 * (k * ((3 * x + c) / 2)) := by rw [Int.mul_left_comm]
    omega

/-- **Universal Odd Scaling Homomorphism.** For all odd `k, c ∈ ℤ`, step count `d`, and `x ∈ ℤ`,
    `T_{kc}^d(kx) = k · T_c^d(x)` with identical parity words. -/
public theorem collatz_tshift_scaling_homomorphism (k c : Int) (hk : k % 2 ≠ 0) (hc : c % 2 ≠ 0)
    (d : Nat) (x : Int) :
    iter (TShift (k * c)) d (k * x) = k * iter (TShift c) d x ∧
    parityWord (TShift (k * c)) d (k * x) = parityWord (TShift c) d x := by
  induction d generalizing x with
  | zero => exact ⟨rfl, rfl⟩
  | succ d ih =>
    have hstep := fc_tshift_scale_step k c x hk hc
    have ⟨hiter, hword⟩ := ih (TShift c x)
    have hpb : parityBit (k * x) = parityBit x := by
      unfold parityBit; rw [fc_odd_mul_parity k x hk]
    constructor
    · show iter (TShift (k * c)) d (TShift (k * c) (k * x)) = k * iter (TShift c) d (TShift c x)
      rw [hstep, hiter]
    · show parityBit (k * x) :: parityWord (TShift (k * c)) d (TShift (k * c) (k * x)) =
        parityBit x :: parityWord (TShift c) d (TShift c x)
      rw [hpb, hstep, hword]

private theorem fc_mirrorMod_range (M u : Int) (hM : 1 ≤ M) :
    0 ≤ mirrorMod M u ∧ mirrorMod M u < M := by
  unfold mirrorMod
  exact ⟨Int.emod_nonneg (-u) (by omega), Int.emod_lt_of_pos (-u) (by omega)⟩

private theorem fc_mirrorMod_invol (M u : Int) (hu0 : 0 ≤ u) (huM : u < M) :
    mirrorMod M (mirrorMod M u) = u := by
  unfold mirrorMod
  by_cases h0 : u = 0
  · subst h0; simp
  · have h1 : (-u) % M = M - u := by
      have hsub : -u = (M - u) + (-1) * M := by omega
      rw [hsub, Int.add_mul_emod_self_right, Int.emod_eq_of_lt (by omega) (by omega)]
    rw [h1]
    have h2 : -(M - u) = u + (-1) * M := by omega
    rw [h2, Int.add_mul_emod_self_right, Int.emod_eq_of_lt hu0 huM]

private theorem fc_neg_emod_eq_mirrorMod (M x : Int) :
    (-x) % M = mirrorMod M (x % M) := by
  unfold mirrorMod
  have h1 : x = x % M + M * (x / M) := (Int.emod_add_mul_ediv x M).symm
  have h2 : -x = -(x % M) + (-(x / M)) * M := by
    have : -(M * (x / M)) = (-(x / M)) * M := by
      rw [Int.mul_comm, Int.neg_mul]
    omega
  rw [h2, Int.add_mul_emod_self_right]

private theorem fc_quotEdge_forward (c M : Int) (hc : c % 2 ≠ 0) (hM : 1 ≤ M)
    (b : Bool) (u v : Int) (he : QuotEdge c M b u v) :
    QuotEdge (-c) M b (mirrorMod M u) (mirrorMod M v) := by
  rcases he with ⟨_, _, _, _, x, hxu, hxb, hTv⟩
  have ⟨hmu0, hmuM⟩ := fc_mirrorMod_range M u hM
  have ⟨hmv0, hmvM⟩ := fc_mirrorMod_range M v hM
  refine ⟨hmu0, hmuM, hmv0, hmvM, -x, ?_, ?_, ?_⟩
  · rw [fc_neg_emod_eq_mirrorMod M x, hxu]
  · rw [fc_parityBit_neg, hxb]
  · rw [fc_tshift_neg_step c x hc, fc_neg_emod_eq_mirrorMod M (TShift c x), hTv]

/-- **The Modular-Mirror Isomorphism Barrier (Formal No-Go Meta-Theorem).**
    For EVERY modulus `M ≥ 1`, EVERY odd shift `c`, EVERY parity bit `b`, and EVERY residues
    `u, v ∈ [0, M)`, the negation involution `mirrorMod M u = (-u) mod M` induces an exact
    involutive, parity-preserving, 3-coprimality-preserving directed-graph isomorphism between the
    quotient automata `G_c(M)` and `G_{-c}(M)` on `ℤ/Mℤ`.
    In particular (at `c = 1`), NO finite-modulus quotient-graph isomorphism invariant can ever
    distinguish `3n + 1` from `3n - 1`. -/
public theorem collatz_modular_mirror_barrier (c M : Int) (hc : c % 2 ≠ 0) (hM : 1 ≤ M)
    (b : Bool) (u v : Int) (hu0 : 0 ≤ u) (huM : u < M) (hv0 : 0 ≤ v) (hvM : v < M) :
    mirrorMod M (mirrorMod M u) = u ∧
    (QuotEdge c M b u v ↔ QuotEdge (-c) M b (mirrorMod M u) (mirrorMod M v)) ∧
    (M % 3 = 0 → (u % 3 = 0 ↔ mirrorMod M u % 3 = 0)) := by
  have hinv_u := fc_mirrorMod_invol M u hu0 huM
  have hinv_v := fc_mirrorMod_invol M v hv0 hvM
  refine ⟨hinv_u, ⟨fc_quotEdge_forward c M hc hM b u v, ?_⟩, ?_⟩
  · intro he'
    have hnc : (-c) % 2 ≠ 0 := by omega
    have hback := fc_quotEdge_forward (-c) M hnc hM b (mirrorMod M u) (mirrorMod M v) he'
    rw [Int.neg_neg, hinv_u, hinv_v] at hback
    exact hback
  · intro hM3
    unfold mirrorMod
    by_cases hu : u = 0
    · subst hu; simp
    · have h1 : (-u) % M = M - u := by
        have hsub : -u = (M - u) + (-1) * M := by omega
        rw [hsub, Int.add_mul_emod_self_right, Int.emod_eq_of_lt (by omega) (by omega)]
      rw [h1]; omega

/-- **Quotient-Walk & Cycle Mirror Barrier.** For EVERY modulus `M ≥ 1`, EVERY odd shift `c`, and
    EVERY parity word `w`, the parity-labeled walks (and in particular closed directed cycles when
    `u = v`) of `G_c(M)` and `G_{-c}(M)` are in exact word-preserving bijection via `mirrorMod M`. -/
public theorem collatz_quotient_walk_mirror_barrier (c M : Int) (hc : c % 2 ≠ 0) (hM : 1 ≤ M)
    (w : List Bool) (u v : Int) (hu0 : 0 ≤ u) (huM : u < M) (hv0 : 0 ≤ v) (hvM : v < M) :
    QuotWalk c M w u v ↔ QuotWalk (-c) M w (mirrorMod M u) (mirrorMod M v) := by
  have hfwd : ∀ (c' : Int), c' % 2 ≠ 0 → ∀ (w' : List Bool) (u' v' : Int),
      QuotWalk c' M w' u' v' → QuotWalk (-c') M w' (mirrorMod M u') (mirrorMod M v') := by
    intro c' hc' w'
    induction w' with
    | nil =>
      intro u' v' h
      rcases h with ⟨_, _, rfl⟩
      have ⟨h0, hlt⟩ := fc_mirrorMod_range M u' hM
      exact ⟨h0, hlt, rfl⟩
    | cons b bs ih =>
      intro u' v' h
      rcases h with ⟨mid, hedge, hrest⟩
      exact ⟨mirrorMod M mid, fc_quotEdge_forward c' M hc' hM b u' mid hedge, ih mid v' hrest⟩
  constructor
  · exact hfwd c hc w u v
  · intro hback
    have hnc : (-c) % 2 ≠ 0 := by omega
    have h := hfwd (-c) hnc w (mirrorMod M u) (mirrorMod M v) hback
    rw [Int.neg_neg, fc_mirrorMod_invol M u hu0 huM, fc_mirrorMod_invol M v hv0 hvM] at h
    exact h

-- ============================================================================
-- LINK 2: Pure-Nat Two-Sided Bernoulli Engine & 160-Bit Dyadic Bracket Tower
-- ============================================================================

private theorem fc_bernoulli_upper_core (M n : Nat) (h1 : 1 ≤ n) (hle : n ≤ M + 1) :
    (M + 1 - n) * (M + 1) ^ (n - 1) ≤ M ^ n := by
  induction n with
  | zero => omega
  | succ k ih =>
    cases k with
    | zero => simp
    | succ m =>
      have hih := ih (by omega) (by omega)
      have hstep : (M - (m + 1)) * (M + 1) ≤ M * (M - m) := by
        have e1 : (M - (m + 1)) * (M + 1) = (M - (m + 1)) * M + (M - (m + 1)) := Nat.mul_succ _ _
        have e2 : M * (M - m) = (M - m) * M := Nat.mul_comm _ _
        have hsub : M - m = (M - (m + 1)) + 1 := by omega
        rw [e1, e2, hsub, Nat.succ_mul]
        omega
      have hsub1 : M + 1 - (m + 1 + 1) = M - (m + 1) := by omega
      have hsub2 : M + 1 - (m + 1) = M - m := by omega
      have hpow1 : m + 1 + 1 - 1 = (m + 1 - 1) + 1 := by omega
      rw [hsub1, hpow1, Nat.pow_succ, Nat.pow_succ]
      rw [hsub2] at hih
      calc (M - (m + 1)) * ((M + 1) ^ (m + 1 - 1) * (M + 1))
          = ((M - (m + 1)) * (M + 1)) * (M + 1) ^ (m + 1 - 1) := by
            simp only [Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm]
        _ ≤ (M * (M - m)) * (M + 1) ^ (m + 1 - 1) := Nat.mul_le_mul_right _ hstep
        _ = M * ((M - m) * (M + 1) ^ (m + 1 - 1)) := Nat.mul_assoc _ _ _
        _ ≤ M * M ^ (m + 1) := Nat.mul_le_mul_left _ hih
        _ = M ^ (m + 1) * M := Nat.mul_comm _ _

/-- **Pure-`Nat` Two-Sided Bernoulli Engine.** For all `M ≥ 1` and `n : Nat`:
    1. Upper bound (`n ≤ M`): `(M + 1 - n) · (M + 1)^n ≤ (M + 1) · M^n`.
    2. Lower bound (all `n`): `(M + n) · M^n ≤ M · (M + 1)^n`.
    Zero real numbers, zero floats, zero axioms. -/
public theorem collatz_bernoulli_nat_bounds (M n : Nat) (_hM : 1 ≤ M) :
    (n ≤ M → (M + 1 - n) * (M + 1) ^ n ≤ (M + 1) * M ^ n) ∧
    (M + n) * M ^ n ≤ M * (M + 1) ^ n := by
  constructor
  · intro hle
    cases n with
    | zero => simp
    | succ k =>
      have hc := fc_bernoulli_upper_core M (k + 1) (by omega) (by omega)
      have hkk : k + 1 - 1 = k := by omega
      rw [hkk] at hc
      have hmul := Nat.mul_le_mul_left (M + 1) hc
      have e1 : (M + 1) * ((M + 1 - (k + 1)) * (M + 1) ^ k) =
          (M + 1 - (k + 1)) * (M + 1) ^ (k + 1) := by
        rw [Nat.pow_succ]; simp only [Nat.mul_assoc, Nat.mul_comm]
      rw [e1] at hmul
      exact hmul
  · induction n with
    | zero => simp
    | succ k ih =>
      have hstep : (M + (k + 1)) * M ≤ (M + k) * (M + 1) := by
        rw [Nat.mul_succ]; simp only [Nat.add_mul]; omega
      calc (M + (k + 1)) * M ^ (k + 1)
          = ((M + (k + 1)) * M) * M ^ k := by
            rw [Nat.pow_succ]; simp only [Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm]
        _ ≤ ((M + k) * (M + 1)) * M ^ k := Nat.mul_le_mul_right _ hstep
        _ = (M + 1) * ((M + k) * M ^ k) := by
            rw [Nat.mul_comm (M + k) (M + 1), Nat.mul_assoc]
        _ ≤ (M + 1) * (M * (M + 1) ^ k) := Nat.mul_le_mul_left _ ih
        _ = M * (M + 1) ^ (k + 1) := by
            rw [Nat.pow_succ]; simp only [Nat.mul_comm, Nat.mul_left_comm]

private theorem fc_pow_le_cancel (a b n : Nat) (hn : 1 ≤ n) (h : a ^ n ≤ b ^ n) : a ≤ b := by
  by_cases hab : a ≤ b
  · exact hab
  · exfalso
    have hlt : b ^ n < a ^ n := Nat.pow_lt_pow_left (by omega) (by omega)
    omega

/-- **General Unimodular Convergent-Elimination Meta-Theorem.**
    Given ANY unimodular convergent/semiconvergent pair `(pu, qu)` (upper) and `(pl, ql)` (lower)
    with `pu · ql = pl · qu + 1`, `2^{pl} < 3^{ql}`, `pl + pu = ps + 1`, `2^{ps} < 3^{ql + qu}`,
    and linear Bernoulli gap `(3L + 1) · 3^{qu} < (3L + 1 - qu) · 2^{pu}` (`qu ≤ 3L`), EVERY
    positive Collatz cycle `T^d(x) = x` whose odd elements are all `≥ L ≥ 1` MUST satisfy
    `ql + qu ≤ oddCount T d x` and `pl + pu ≤ d`. -/
public theorem collatz_unimodular_convergent_elimination
    (pu qu pl ql ps qs L : Nat) (_hqu : 1 ≤ qu) (hql : 1 ≤ ql) (hL : 1 ≤ L)
    (hdet : pu * ql = pl * qu + 1)
    (hlow : 2 ^ pl < 3 ^ ql)
    (hquL : qu ≤ 3 * L)
    (hgap : (3 * L + 1) * 3 ^ qu < (3 * L + 1 - qu) * 2 ^ pu)
    (hps : pl + pu = ps + 1)
    (hqs : ql + qu = qs)
    (hsumlow : 2 ^ ps < 3 ^ qs)
    (d : Nat) (x : Int) (hd : 1 ≤ d) (hx : 0 < x) (hcyc : iter T d x = x)
    (hodd : ∀ i, i < d → parityBit (iter T i x) = true → (L : Int) ≤ iter T i x) :
    ql + qu ≤ oddCount T d x ∧ pl + pu ≤ d := by
  have ⟨hsubI, hsandI⟩ := collatz_cycle_ratio_sandwich d x (L : Int) hd hx (by omega) hcyc hodd
  have hsub : 3 ^ (oddCount T d x) < 2 ^ d := by exact_mod_cast hsubI
  have hsand : 2 ^ d * L ^ (oddCount T d x) ≤ (3 * L + 1) ^ (oddCount T d x) := by
    exact_mod_cast hsandI
  have ho1 : 1 ≤ oddCount T d x := collatz_positive_cycle_has_odd_step d x hd hx hcyc
  -- Step 1: Derive (3L + 1)^qu < 2^pu * L^qu from Bernoulli upper bound + linear gap
  have hbern := (collatz_bernoulli_nat_bounds (3 * L) qu (by omega)).1 hquL
  have hpowL : 0 < L ^ qu := Nat.pow_pos (by omega)
  have h3L_pow : (3 * L) ^ qu = 3 ^ qu * L ^ qu := Nat.mul_pow 3 L qu
  have hgapL : (3 * L + 1) * (3 * L) ^ qu < (3 * L + 1 - qu) * (2 ^ pu * L ^ qu) := by
    rw [h3L_pow]
    have h1 := Nat.mul_lt_mul_of_pos_right hgap hpowL
    simpa [Nat.mul_assoc] using h1
  have hstrict_mul : (3 * L + 1 - qu) * (3 * L + 1) ^ qu <
      (3 * L + 1 - qu) * (2 ^ pu * L ^ qu) := Nat.lt_of_le_of_lt hbern hgapL
  have hkill : (3 * L + 1) ^ qu < 2 ^ pu * L ^ qu :=
    Nat.lt_of_mul_lt_mul_left hstrict_mul
  -- Step 2: Prove ql + qu ≤ oddCount T d x by unimodular lattice decomposition
  let o := oddCount T d x
  have ho_ge : ql + qu ≤ o := by
    by_cases hlt : o < ql + qu
    · exfalso
      have h1 : (2 ^ pl) ^ o < (3 ^ ql) ^ o := Nat.pow_lt_pow_left hlow (by omega)
      have h2 : (3 ^ o) ^ ql < (2 ^ d) ^ ql := Nat.pow_lt_pow_left hsub (by omega)
      rw [← Nat.pow_mul, ← Nat.pow_mul] at h1 h2
      rw [Nat.mul_comm o ql] at h2
      have h2pow : 2 ^ (pl * o) < 2 ^ (d * ql) := Nat.lt_trans h1 h2
      have hb_lt : pl * o < d * ql := (Nat.pow_lt_pow_iff_right (by omega)).mp h2pow
      have ha_le : pu * o ≤ d * qu := by
        by_cases ha_gt : d * qu < pu * o
        · exfalso
          let a := pu * o - d * qu
          let b := d * ql - pl * o
          have ha1 : 1 ≤ a := by omega
          have hb1 : 1 ≤ b := by omega
          have hid : a * ql + b * qu = o := by
            have hI : ((a : Int) * (ql : Int) + (b : Int) * (qu : Int)) = (o : Int) := by
              have hdetI : (pu : Int) * (ql : Int) - (pl : Int) * (qu : Int) = 1 := by
                have : (pu * ql : Nat) = pl * qu + 1 := hdet
                omega
              have haI : (a : Int) = (pu : Int) * (o : Int) - (d : Int) * (qu : Int) := by
                dsimp [a]; omega
              have hbI : (b : Int) = (d : Int) * (ql : Int) - (pl : Int) * (o : Int) := by
                dsimp [b]; omega
              rw [haI, hbI, Int.sub_mul, Int.sub_mul]
              have hc1 : (d : Int) * (qu : Int) * (ql : Int) = (d : Int) * (ql : Int) * (qu : Int) := by
                simp only [Int.mul_comm, Int.mul_left_comm]
              have hc2 : (pu : Int) * (o : Int) * (ql : Int) - (pl : Int) * (o : Int) * (qu : Int) =
                  ((pu : Int) * (ql : Int) - (pl : Int) * (qu : Int)) * (o : Int) := by
                rw [Int.sub_mul]
                simp only [Int.mul_assoc, Int.mul_comm, Int.mul_left_comm]
              rw [hdetI, Int.one_mul] at hc2
              omega
            exact_mod_cast hI
          have hge1 : ql ≤ a * ql := by
            have := Nat.mul_le_mul_right ql ha1; simpa using this
          have hge2 : qu ≤ b * qu := by
            have := Nat.mul_le_mul_right qu hb1; simpa using this
          omega
        · omega
      have hpow_le : 2 ^ (pu * o) ≤ 2 ^ (d * qu) := Nat.pow_le_pow_right (by omega) ha_le
      have hstep1 : (2 ^ pu * L ^ qu) ^ o ≤ (2 ^ d * L ^ o) ^ qu := by
        rw [Nat.mul_pow, Nat.mul_pow, ← Nat.pow_mul, ← Nat.pow_mul, ← Nat.pow_mul, ← Nat.pow_mul,
            Nat.mul_comm qu o]
        exact Nat.mul_le_mul_right _ hpow_le
      have hstep2 : (2 ^ d * L ^ o) ^ qu ≤ ((3 * L + 1) ^ qu) ^ o := by
        have hs := Nat.pow_le_pow_left hsand qu
        rw [← Nat.pow_mul, Nat.mul_comm o qu, Nat.pow_mul] at hs
        exact hs
      have hcancel := fc_pow_le_cancel (2 ^ pu * L ^ qu) ((3 * L + 1) ^ qu) o ho1
        (Nat.le_trans hstep1 hstep2)
      omega
    · omega
  -- Step 3: Deduce pl + pu ≤ d from ql + qu ≤ o and 2^ps < 3^qs
  have hd_ge : pl + pu ≤ d := by
    have h3le : 3 ^ qs ≤ 3 ^ o := Nat.pow_le_pow_right (by omega) (by omega)
    have h2lt : 2 ^ ps < 2 ^ d := Nat.lt_of_lt_of_le hsumlow (Nat.le_trans h3le (Nat.le_of_lt hsub))
    have hlt_exp : ps < d := (Nat.pow_lt_pow_iff_right (by omega)).mp h2lt
    omega
  exact ⟨ho_ge, hd_ge⟩

-- ---- 160-bit Dyadic Rational-Bracket Combinators ----

private theorem bracket_scale_pos : 0 < bracketScale := by
  unfold bracketScale; decide

private theorem bracket_mul {p1 q1 L1 U1 p2 q2 L2 U2 : Nat}
    (h1 : HasLog23Bracket p1 q1 L1 U1)
    (h2 : HasLog23Bracket p2 q2 L2 U2)
    (L' U' : Nat)
    (hL : L' * bracketScale ≤ L1 * L2)
    (hU : U1 * U2 ≤ U' * bracketScale) :
    HasLog23Bracket (p1 + p2) (q1 + q2) L' U' := by
  rcases h1 with ⟨h1L, h1U⟩
  rcases h2 with ⟨h2L, h2U⟩
  constructor
  · have hmulL : (L1 * 3 ^ q1) * (L2 * 3 ^ q2) < (bracketScale * 2 ^ p1) * (bracketScale * 2 ^ p2) :=
      Nat.mul_lt_mul_of_lt_of_lt h1L h2L
    have he1 : (L1 * 3 ^ q1) * (L2 * 3 ^ q2) = (L1 * L2) * 3 ^ (q1 + q2) := by
      rw [Nat.pow_add]; simp only [Nat.mul_assoc, Nat.mul_left_comm]
    have he2 : (bracketScale * 2 ^ p1) * (bracketScale * 2 ^ p2) =
        bracketScale * (bracketScale * 2 ^ (p1 + p2)) := by
      rw [Nat.pow_add]; simp only [Nat.mul_assoc, Nat.mul_left_comm]
    rw [he1, he2] at hmulL
    have hle : bracketScale * (L' * 3 ^ (q1 + q2)) ≤ (L1 * L2) * 3 ^ (q1 + q2) := by
      have := Nat.mul_le_mul_right (3 ^ (q1 + q2)) hL
      simpa [Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm] using this
    exact Nat.lt_of_mul_lt_mul_left (Nat.lt_of_le_of_lt hle hmulL)
  · have hmulU : (bracketScale * 2 ^ p1) * (bracketScale * 2 ^ p2) < (U1 * 3 ^ q1) * (U2 * 3 ^ q2) :=
      Nat.mul_lt_mul_of_lt_of_lt h1U h2U
    have he1 : (bracketScale * 2 ^ p1) * (bracketScale * 2 ^ p2) =
        bracketScale * (bracketScale * 2 ^ (p1 + p2)) := by
      rw [Nat.pow_add]; simp only [Nat.mul_assoc, Nat.mul_left_comm]
    have he2 : (U1 * 3 ^ q1) * (U2 * 3 ^ q2) = (U1 * U2) * 3 ^ (q1 + q2) := by
      rw [Nat.pow_add]; simp only [Nat.mul_assoc, Nat.mul_left_comm]
    rw [he1, he2] at hmulU
    have hle : (U1 * U2) * 3 ^ (q1 + q2) ≤ bracketScale * (U' * 3 ^ (q1 + q2)) := by
      have := Nat.mul_le_mul_right (3 ^ (q1 + q2)) hU
      simpa [Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm] using this
    exact Nat.lt_of_mul_lt_mul_left (Nat.lt_of_lt_of_le hmulU hle)

private theorem bracket_cert_upper {p q L U : Nat} (hb : HasLog23Bracket p q L U)
    (hSL : bracketScale ≤ L) : 3 ^ q < 2 ^ p := by
  have h1 : bracketScale * 3 ^ q ≤ L * 3 ^ q := Nat.mul_le_mul_right _ hSL
  exact Nat.lt_of_mul_lt_mul_left (Nat.lt_of_le_of_lt h1 hb.1)

private theorem bracket_cert_lower {p q L U : Nat} (hb : HasLog23Bracket p q L U)
    (hUS : U ≤ bracketScale) : 2 ^ p < 3 ^ q := by
  have h1 : U * 3 ^ q ≤ bracketScale * 3 ^ q := Nat.mul_le_mul_right _ hUS
  exact Nat.lt_of_mul_lt_mul_left (Nat.lt_of_lt_of_le hb.2 h1)

private theorem bracket_cert_lt_two {p q L U : Nat} (p' : Nat) (hp : p = p' + 1)
    (hb : HasLog23Bracket p q L U) (hU2 : U ≤ 2 * bracketScale) : 2 ^ p' < 3 ^ q := by
  have h1 : bracketScale * 2 ^ p < (2 * bracketScale) * 3 ^ q :=
    Nat.lt_of_lt_of_le hb.2 (Nat.mul_le_mul_right _ hU2)
  have hpow : 2 ^ p = 2 * 2 ^ p' := by
    rw [hp, Nat.pow_succ, Nat.mul_comm]
  rw [hpow] at h1
  have h2 : (2 * bracketScale) * 2 ^ p' < (2 * bracketScale) * 3 ^ q := by
    simpa [Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm] using h1
  exact Nat.lt_of_mul_lt_mul_left h2

private theorem bracket_cert_gap {p q L U M : Nat} (hb : HasLog23Bracket p q L U)
    (hgapS : (3 * M + 1) * bracketScale ≤ (3 * M + 1 - q) * L) :
    (3 * M + 1) * 3 ^ q < (3 * M + 1 - q) * 2 ^ p := by
  have hpos : 0 < 3 * M + 1 - q := by
    by_cases h0 : 3 * M + 1 - q = 0
    · rw [h0, Nat.zero_mul] at hgapS
      have hS := bracket_scale_pos
      have : 0 < (3 * M + 1) * bracketScale := Nat.mul_pos (by omega) hS
      omega
    · omega
  have h1 : bracketScale * ((3 * M + 1) * 3 ^ q) ≤ (3 * M + 1 - q) * (L * 3 ^ q) := by
    have := Nat.mul_le_mul_right (3 ^ q) hgapS
    simpa [Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm] using this
  have h2 : (3 * M + 1 - q) * (L * 3 ^ q) < (3 * M + 1 - q) * (bracketScale * 2 ^ p) :=
    Nat.mul_lt_mul_of_pos_left hb.1 hpos
  have h3 : bracketScale * ((3 * M + 1) * 3 ^ q) < bracketScale * ((3 * M + 1 - q) * 2 ^ p) := by
    have hlt := Nat.lt_of_le_of_lt h1 h2
    simpa [Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm] using hlt
  exact Nat.lt_of_mul_lt_mul_left h3

-- ---- 71-Step Exact 160-Bit Dyadic Telescoping Certificate (k = 0 .. 24 + 4 Semiconvergents) ----

private theorem br_k0 : HasLog23Bracket 1 1 974334424887268612135789888477522013103955028650 974334424887268612135789888477522013103955028651 := by
  unfold HasLog23Bracket bracketScale; constructor <;> decide
private theorem br_k1 : HasLog23Bracket 2 1 1948668849774537224271579776955044026207910057301 1948668849774537224271579776955044026207910057302 := by
  unfold HasLog23Bracket bracketScale; constructor <;> decide
private theorem br_k2 : HasLog23Bracket 3 2 1299112566516358149514386517970029350805273371533 1299112566516358149514386517970029350805273371536 :=
  bracket_mul br_k1 br_k0 1299112566516358149514386517970029350805273371533 1299112566516358149514386517970029350805273371536 (by decide) (by decide)
private theorem br_p3_sq1 : HasLog23Bracket 6 4 1154766725792318355123899127084470534049131885806 1154766725792318355123899127084470534049131885812 :=
  bracket_mul br_k2 br_k2 1154766725792318355123899127084470534049131885806 1154766725792318355123899127084470534049131885812 (by decide) (by decide)
private theorem br_k3 : HasLog23Bracket 8 5 1539688967723091140165198836112627378732175847741 1539688967723091140165198836112627378732175847750 :=
  bracket_mul br_p3_sq1 br_k1 1539688967723091140165198836112627378732175847741 1539688967723091140165198836112627378732175847750 (by decide) (by decide)
private theorem br_p4_sq1 : HasLog23Bracket 16 10 1622059159411980789639057210061039543026489781978 1622059159411980789639057210061039543026489781998 :=
  bracket_mul br_k3 br_k3 1622059159411980789639057210061039543026489781978 1622059159411980789639057210061039543026489781998 (by decide) (by decide)
private theorem br_k4 : HasLog23Bracket 19 12 1441830363921760701901384186720924038245768695090 1441830363921760701901384186720924038245768695112 :=
  bracket_mul br_p4_sq1 br_k2 1441830363921760701901384186720924038245768695090 1441830363921760701901384186720924038245768695112 (by decide) (by decide)
private theorem br_p5_sq1 : HasLog23Bracket 38 24 1422423858602953243875562691789944362899734076984 1422423858602953243875562691789944362899734077029 :=
  bracket_mul br_k4 br_k4 1422423858602953243875562691789944362899734076984 1422423858602953243875562691789944362899734077029 (by decide) (by decide)
private theorem br_p5_a1 : HasLog23Bracket 57 36 1403278557693563632322366946760160300270351327333 1403278557693563632322366946760160300270351327400 :=
  bracket_mul br_k4 br_p5_sq1 1403278557693563632322366946760160300270351327333 1403278557693563632322366946760160300270351327400 (by decide) (by decide)
private theorem br_k5 : HasLog23Bracket 65 41 1478351073125729587961012092060086571478230204923 1478351073125729587961012092060086571478230205004 :=
  bracket_mul br_p5_a1 br_k3 1478351073125729587961012092060086571478230204923 1478351073125729587961012092060086571478230205004 (by decide) (by decide)
private theorem br_k6 : HasLog23Bracket 84 53 1458453012520566750049211686192820404122335984002 1458453012520566750049211686192820404122335984105 :=
  bracket_mul br_k5 br_k4 1458453012520566750049211686192820404122335984002 1458453012520566750049211686192820404122335984105 (by decide) (by decide)
private theorem br_p7_sq1 : HasLog23Bracket 168 106 1455410747000563756478465180100087720820275011236 1455410747000563756478465180100087720820275011442 :=
  bracket_mul br_k6 br_k6 1455410747000563756478465180100087720820275011236 1455410747000563756478465180100087720820275011442 (by decide) (by decide)
private theorem br_p7_sq2 : HasLog23Bracket 336 212 1449345240798485971049279920488267387791644624235 1449345240798485971049279920488267387791644624646 :=
  bracket_mul br_p7_sq1 br_p7_sq1 1449345240798485971049279920488267387791644624235 1449345240798485971049279920488267387791644624646 (by decide) (by decide)
private theorem br_p7_a2 : HasLog23Bracket 420 265 1446321973668994206859820213856196406924169662738 1446321973668994206859820213856196406924169663251 :=
  bracket_mul br_k6 br_p7_sq2 1446321973668994206859820213856196406924169662738 1446321973668994206859820213856196406924169663251 (by decide) (by decide)
private theorem br_k7 : HasLog23Bracket 485 306 1462996405370958211586052758571761685460883204162 1462996405370958211586052758571761685460883204762 :=
  bracket_mul br_p7_a2 br_k5 1462996405370958211586052758571761685460883204162 1462996405370958211586052758571761685460883204762 (by decide) (by decide)
private theorem br_p8_sq1 : HasLog23Bracket 970 612 1464492702202659370816701383126200876141308287089 1464492702202659370816701383126200876141308288291 :=
  bracket_mul br_k7 br_k7 1464492702202659370816701383126200876141308287089 1464492702202659370816701383126200876141308288291 (by decide) (by decide)
private theorem br_k8 : HasLog23Bracket 1054 665 1461437838169359337372089384064643715323387972132 1461437838169359337372089384064643715323387973435 :=
  bracket_mul br_p8_sq1 br_k6 1461437838169359337372089384064643715323387972132 1461437838169359337372089384064643715323387973435 (by decide) (by decide)
private theorem br_p9_sq1 : HasLog23Bracket 2108 1330 1461374041792850620474996059168766027246765146809 1461374041792850620474996059168766027246765149416 :=
  bracket_mul br_k8 br_k8 1461374041792850620474996059168766027246765146809 1461374041792850620474996059168766027246765149416 (by decide) (by decide)
private theorem br_p9_a1 : HasLog23Bracket 3162 1995 1461310248201255191946117324508671175381174967133 1461310248201255191946117324508671175381174971044 :=
  bracket_mul br_k8 br_p9_sq1 1461310248201255191946117324508671175381174967133 1461310248201255191946117324508671175381174971044 (by decide) (by decide)
private theorem br_p9_sq2 : HasLog23Bracket 4216 2660 1461246457394451481526323021698074393799360118369 1461246457394451481526323021698074393799360123584 :=
  bracket_mul br_p9_sq1 br_p9_sq1 1461246457394451481526323021698074393799360118369 1461246457394451481526323021698074393799360123584 (by decide) (by decide)
private theorem br_p9_a2 : HasLog23Bracket 7378 4655 1461055101681575035932640660557124542659374041655 1461055101681575035932640660557124542659374050781 :=
  bracket_mul br_p9_a1 br_p9_sq2 1461055101681575035932640660557124542659374041655 1461055101681575035932640660557124542659374050781 (by decide) (by decide)
private theorem br_p9_sq3 : HasLog23Bracket 8432 5320 1460991322012722601492921620096235522849220213755 1460991322012722601492921620096235522849220224184 :=
  bracket_mul br_p9_sq2 br_p9_sq2 1460991322012722601492921620096235522849220213755 1460991322012722601492921620096235522849220224184 (by decide) (by decide)
private theorem br_p9_sq4 : HasLog23Bracket 16864 10640 1460481184882316637931944649229733330546667287756 1460481184882316637931944649229733330546667308608 :=
  bracket_mul br_p9_sq3 br_p9_sq3 1460481184882316637931944649229733330546667287756 1460481184882316637931944649229733330546667308608 (by decide) (by decide)
private theorem br_p9_a4 : HasLog23Bracket 24242 15295 1460034961013957793694778147915070686336770312683 1460034961013957793694778147915070686336770342649 :=
  bracket_mul br_p9_a2 br_p9_sq4 1460034961013957793694778147915070686336770312683 1460034961013957793694778147915070686336770342649 (by decide) (by decide)
private theorem br_k9 : HasLog23Bracket 24727 15601 1461528228993508413687139013026626908160733731757 1461528228993508413687139013026626908160733762354 :=
  bracket_mul br_p9_a4 br_k7 1461528228993508413687139013026626908160733731757 1461528228993508413687139013026626908160733762354 (by decide) (by decide)
private theorem br_p10_sq1 : HasLog23Bracket 49454 31202 1461554821139942665884060012531333589643380211254 1461554821139942665884060012531333589643380272450 :=
  bracket_mul br_k9 br_k9 1461554821139942665884060012531333589643380211254 1461554821139942665884060012531333589643380272450 (by decide) (by decide)
private theorem br_k10 : HasLog23Bracket 50508 31867 1461491019656757878665243148364601003394840717848 1461491019656757878665243148364601003394840780345 :=
  bracket_mul br_p10_sq1 br_k8 1461491019656757878665243148364601003394840717848 1461491019656757878665243148364601003394840780345 (by decide) (by decide)
private theorem br_p11_sq1 : HasLog23Bracket 101016 63734 1461480402059749259210548812630849618055995293992 1461480402059749259210548812630849618055995418986 :=
  bracket_mul br_k10 br_k10 1461480402059749259210548812630849618055995293992 1461480402059749259210548812630849618055995418986 (by decide) (by decide)
private theorem br_k11 : HasLog23Bracket 125743 79335 1461506993335984222201428271665651862970146656556 1461506993335984222201428271665651862970146812150 :=
  bracket_mul br_p11_sq1 br_k9 1461506993335984222201428271665651862970146656556 1461506993335984222201428271665651862970146812150 (by decide) (by decide)
private theorem br_k12 : HasLog23Bracket 176251 111202 1461496375622928301402313648593761930105073944066 1461496375622928301402313648593761930105074162157 :=
  bracket_mul br_k11 br_k10 1461496375622928301402313648593761930105073944066 1461496375622928301402313648593761930105074162157 (by decide) (by decide)
private theorem br_k13 : HasLog23Bracket 301994 190537 1461501731608726880065686049518159571386005630598 1461501731608726880065686049518159571386006004284 :=
  bracket_mul br_k12 br_k11 1461501731608726880065686049518159571386005630598 1461501731608726880065686049518159571386006004284 (by decide) (by decide)
private theorem br_p14_sq1 : HasLog23Bracket 603988 381074 1461501825886556923554873956506920917364484823258 1461501825886556923554873956506920917364485570631 :=
  bracket_mul br_k13 br_k13 1461501825886556923554873956506920917364484823258 1461501825886556923554873956506920917364485570631 (by decide) (by decide)
private theorem br_p14_a1 : HasLog23Bracket 905982 571611 1461501920164393048671640864277822747182221775332 1461501920164393048671640864277822747182222896392 :=
  bracket_mul br_k13 br_p14_sq1 1461501920164393048671640864277822747182221775332 1461501920164393048671640864277822747182222896392 (by decide) (by decide)
private theorem br_p14_sq2 : HasLog23Bracket 1207976 762148 1461502014442235255416379083451427728057158574959 1461502014442235255416379083451427728057160069706 :=
  bracket_mul br_p14_sq1 br_p14_sq1 1461502014442235255416379083451427728057158574959 1461502014442235255416379083451427728057160069706 (by decide) (by decide)
private theorem br_p14_a2 : HasLog23Bracket 2113958 1333759 1461502297275798365422344715973692947893235807800 1461502297275798365422344715973692947893238423609 :=
  bracket_mul br_p14_a1 br_p14_sq2 1461502297275798365422344715973692947893235807800 1461502297275798365422344715973692947893238423609 (by decide) (by decide)
private theorem br_p14_sq3 : HasLog23Bracket 2415952 1524296 1461502391553664898682891287469876814855353138506 1461502391553664898682891287469876814855356128001 :=
  bracket_mul br_p14_sq2 br_p14_sq2 1461502391553664898682891287469876814855353138506 1461502391553664898682891287469876814855356128001 (by decide) (by decide)
private theorem br_p14_sq4 : HasLog23Bracket 4831904 3048592 1461503145776816103477801103374375740044435472725 1461503145776816103477801103374375740044441451720 :=
  bracket_mul br_p14_sq3 br_p14_sq3 1461503145776816103477801103374375740044435472725 1461503145776816103477801103374375740044441451720 (by decide) (by decide)
private theorem br_p14_a4 : HasLog23Bracket 6945862 4382351 1461503805722392693402727724732464739244466473140 1461503805722392693402727724732464739244475067951 :=
  bracket_mul br_p14_a2 br_p14_sq4 1461503805722392693402727724732464739244466473140 1461503805722392693402727724732464739244475067951 (by decide) (by decide)
private theorem br_p14_sq5 : HasLog23Bracket 9663808 6097184 1461504654224286186818183565578655207421963433186 1461504654224286186818183565578655207421975391189 :=
  bracket_mul br_p14_sq4 br_p14_sq4 1461504654224286186818183565578655207421963433186 1461504654224286186818183565578655207421975391189 (by decide) (by decide)
private theorem br_p14_a5 : HasLog23Bracket 16609670 10479535 1461506822620252047278263781953362892549444454098 1461506822620252047278263781953362892549465006948 :=
  bracket_mul br_p14_a4 br_p14_sq5 1461506822620252047278263781953362892549444454098 1461506822620252047278263781953362892549465006948 (by decide) (by decide)
private theorem br_k14 : HasLog23Bracket 16785921 10590737 1461501560893609317063872396032667972309570300812 1461501560893609317063872396032667972309591071681 :=
  bracket_mul br_p14_a5 br_k12 1461501560893609317063872396032667972309570300812 1461501560893609317063872396032667972309591071681 (by decide) (by decide)
private theorem br_k15 : HasLog23Bracket 17087915 10781274 1461501655171428348146785735691895281019132835467 1461501655171428348146785735691895281019153980024 :=
  bracket_mul br_k14 br_k13 1461501655171428348146785735691895281019132835467 1461501655171428348146785735691895281019153980024 (by decide) (by decide)
private theorem br_p16_sq1 : HasLog23Bracket 34175830 21562548 1461501673011953995868874692160028300223873598185 1461501673011953995868874692160028300223915887301 :=
  bracket_mul br_k15 br_k15 1461501673011953995868874692160028300223873598185 1461501673011953995868874692160028300223915887301 (by decide) (by decide)
private theorem br_p16_sq2 : HasLog23Bracket 68351660 43125096 1461501708693005944650027399271382748694525213613 1461501708693005944650027399271382748694609791848 :=
  bracket_mul br_p16_sq1 br_p16_sq1 1461501708693005944650027399271382748694525213613 1461501708693005944650027399271382748694609791848 (by decide) (by decide)
private theorem br_k16 : HasLog23Bracket 85137581 53715833 1461501632255708611235216633423135053306062955954 1461501632255708611235216633423135053306168305056 :=
  bracket_mul br_p16_sq2 br_k14 1461501632255708611235216633423135053306062955954 1461501632255708611235216633423135053306168305056 (by decide) (by decide)
private theorem br_p17_sq1 : HasLog23Bracket 170275162 107431666 1461501627180514321890811654835976804427445051033 1461501627180514321890811654835976804427655749238 :=
  bracket_mul br_k16 br_k16 1461501627180514321890811654835976804427445051033 1461501627180514321890811654835976804427655749238 (by decide) (by decide)
private theorem br_p17_a1 : HasLog23Bracket 255412743 161147499 1461501622105320050170469835753682637108270393123 1461501622105320050170469835753682637108586440429 :=
  bracket_mul br_k16 br_p17_sq1 1461501622105320050170469835753682637108270393123 1461501622105320050170469835753682637108586440429 (by decide) (by decide)
private theorem br_k17 : HasLog23Bracket 272500658 171928773 1461501639945845294255141706157853597049775971261 1461501639945845294255141706157853597050113163129 :=
  bracket_mul br_p17_a1 br_k15 1461501639945845294255141706157853597049775971261 1461501639945845294255141706157853597050113163129 (by decide) (by decide)
private theorem br_k18 : HasLog23Bracket 357638239 225644606 1461501634870650978206053738128757481561892866780 1461501634870650978206053738128757481562335407750 :=
  bracket_mul br_k17 br_k16 1461501634870650978206053738128757481561892866780 1461501634870650978206053738128757481562335407750 (by decide) (by decide)
private theorem br_k19 : HasLog23Bracket 630138897 397573379 1461501637485593349855588034588635129703755801274 1461501637485593349855588034588635129704535534114 :=
  bracket_mul br_k18 br_k17 1461501637485593349855588034588635129703755801274 1461501637485593349855588034588635129704535534114 (by decide) (by decide)
private theorem br_p20_sq1 : HasLog23Bracket 1260277794 795146758 1461501637640283781523864211374893730834160523044 1461501637640283781523864211374893730835719988725 :=
  bracket_mul br_k19 br_k19 1461501637640283781523864211374893730834160523044 1461501637640283781523864211374893730835719988725 (by decide) (by decide)
private theorem br_p20_a1 : HasLog23Bracket 1890416691 1192720137 1461501637794974213208513363076791795828130690188 1461501637794974213208513363076791795830469888710 :=
  bracket_mul br_k19 br_p20_sq1 1461501637794974213208513363076791795828130690188 1461501637794974213208513363076791795830469888710 (by decide) (by decide)
private theorem br_p20_sq2 : HasLog23Bracket 2520555588 1590293516 1461501637949664644909535489696062297466833708490 1461501637949664644909535489696062297469952639854 :=
  bracket_mul br_p20_sq1 br_p20_sq1 1461501637949664644909535489696062297466833708490 1461501637949664644909535489696062297469952639854 (by decide) (by decide)
private theorem br_p20_a2 : HasLog23Bracket 4410972279 2783013653 1461501638413735940110839719075438150065765286481 1461501638413735940110839719075438150071223416370 :=
  bracket_mul br_p20_a1 br_p20_sq2 1461501638413735940110839719075438150065765286481 1461501638413735940110839719075438150071223416370 (by decide) (by decide)
private theorem br_p20_sq3 : HasLog23Bracket 5041111176 3180587032 1461501638568426371877353745381528126098742244968 1461501638568426371877353745381528126104980107700 :=
  bracket_mul br_p20_sq2 br_p20_sq2 1461501638568426371877353745381528126098742244968 1461501638568426371877353745381528126104980107700 (by decide) (by decide)
private theorem br_p20_a3 : HasLog23Bracket 9452083455 5963600685 1461501639651259394701395227550248849642420449507 1461501639651259394701395227550248849654116442138 :=
  bracket_mul br_p20_a2 br_p20_sq3 1461501639651259394701395227550248849642420449507 1461501639651259394701395227550248849654116442138 (by decide) (by decide)
private theorem br_k20 : HasLog23Bracket 9809721694 6189245291 1461501637191007450797739413609607238902675183161 1461501637191007450797739413609607238914813716744 :=
  bracket_mul br_p20_a3 br_k18 1461501637191007450797739413609607238902675183161 1461501637191007450797739413609607238914813716744 (by decide) (by decide)
private theorem br_k21 : HasLog23Bracket 10439860591 6586818670 1461501637345697882434835591195149901861911758192 1461501637345697882434835591195149901874830024617 :=
  bracket_mul br_k20 br_k19 1461501637345697882434835591195149901861911758192 1461501637345697882434835591195149901874830024617 (by decide) (by decide)
private theorem br_p22_sq1 : HasLog23Bracket 20879721182 13173637340 1461501637360492846666136120951044420131588517137 1461501637360492846666136120951044420157425049988 :=
  bracket_mul br_k21 br_k21 1461501637360492846666136120951044420131588517137 1461501637360492846666136120951044420157425049988 (by decide) (by decide)
private theorem br_p22_sq2 : HasLog23Bracket 41759442364 26347274680 1461501637390082775129186494293922429475661866841 1461501637390082775129186494293922429527334932545 :=
  bracket_mul br_p22_sq1 br_p22_sq1 1461501637390082775129186494293922429475661866841 1461501637390082775129186494293922429527334932545 (by decide) (by decide)
private theorem br_p22_sq3 : HasLog23Bracket 83518884728 52694549360 1461501637449262632057084496304076791678079157374 1461501637449262632057084496304076791781425288788 :=
  bracket_mul br_p22_sq2 br_p22_sq2 1461501637449262632057084496304076791678079157374 1461501637449262632057084496304076791781425288788 (by decide) (by decide)
private theorem br_p22_a3 : HasLog23Bracket 93958745319 59281368030 1461501637464057596289433424999207214689029878861 1461501637464057596289433424999207214805294276703 :=
  bracket_mul br_k21 br_p22_sq3 1461501637464057596289433424999207214689029878861 1461501637464057596289433424999207214805294276703 (by decide) (by decide)
private theorem br_k22 : HasLog23Bracket 103768467013 65470613321 1461501637324162128870742391756844744963730591554 1461501637324162128870742391756844745092133522970 :=
  bracket_mul br_p22_a3 br_k20 1461501637324162128870742391756844744963730591554 1461501637324162128870742391756844745092133522970 (by decide) (by decide)
private theorem br_p23_sq1 : HasLog23Bracket 207536934026 130941226642 1461501637317421339537831040903411478318845258950 1461501637317421339537831040903411478575651121781 :=
  bracket_mul br_k22 br_k22 1461501637317421339537831040903411478318845258950 1461501637317421339537831040903411478575651121781 (by decide) (by decide)
private theorem br_k23 : HasLog23Bracket 217976794617 137528045312 1461501637332216303768845323671922661619494461312 1461501637332216303768845323671922661889218590572 :=
  bracket_mul br_p23_sq1 br_k21 1461501637332216303768845323671922661619494461312 1461501637332216303768845323671922661889218590572 (by decide) (by decide)
private theorem br_p24_sq1 : HasLog23Bracket 435953589234 275056090624 1461501637333529689334006994907897755156708381469 1461501637333529689334006994907897755696156639990 :=
  bracket_mul br_k23 br_k23 1461501637333529689334006994907897755156708381469 1461501637333529689334006994907897755696156639990 (by decide) (by decide)
private theorem br_p24_sq2 : HasLog23Bracket 871907178468 550112181248 1461501637336156460464333878220854301194750916992 1461501637336156460464333878220854302273647434037 :=
  bracket_mul br_p24_sq1 br_p24_sq1 1461501637336156460464333878220854301194750916992 1461501637336156460464333878220854302273647434037 (by decide) (by decide)
private theorem br_p24_a2 : HasLog23Bracket 1089883973085 687640226560 1461501637337469846029499090297835755816908877234 1461501637337469846029499090297835757165529523542 :=
  bracket_mul br_k23 br_p24_sq2 1461501637337469846029499090297835755816908877234 1461501637337469846029499090297835757165529523542 (by decide) (by decide)
private theorem br_k24 : HasLog23Bracket 1193652440098 753110839881 1461501637330729056696526361122559903390627305646 1461501637330729056696526361122559904867650883366 :=
  bracket_mul br_p24_a2 br_k22 1461501637330729056696526361122559903390627305646 1461501637330729056696526361122559904867650883366 (by decide) (by decide)
private theorem br_s7_8 : HasLog23Bracket 1539 971 1462932540958069560877190276011812963272903341091 1462932540958069560877190276011812963272903342997 :=
  bracket_mul br_k8 br_k7 1462932540958069560877190276011812963272903341091 1462932540958069560877190276011812963272903342997 (by decide) (by decide)
private theorem br_s13_14 : HasLog23Bracket 17087915 10781274 1461501655171428348146785735691895281019132835467 1461501655171428348146785735691895281019153980024 :=
  bracket_mul br_k14 br_k13 1461501655171428348146785735691895281019132835467 1461501655171428348146785735691895281019153980024 (by decide) (by decide)
private theorem br_s21_22 : HasLog23Bracket 114208327604 72057431991 1461501637338957093101824912380533620352525138626 1461501637338957093101824912380533620493846336470 :=
  bracket_mul br_k22 br_k21 1461501637338957093101824912380533620352525138626 1461501637338957093101824912380533620493846336470 (by decide) (by decide)
private theorem br_s23_24 : HasLog23Bracket 1411629234715 890638885193 1461501637332042442261686695836709281951088418119 1461501637332042442261686695836709283697836125101 :=
  bracket_mul br_k24 br_k23 1461501637332042442261686695836709281951088418119 1461501637332042442261686695836709283697836125101 (by decide) (by decide)

/-- **160-Bit Dyadic Convergent Tower Certificate (`k = 7 .. 24`, up to `1.41 × 10¹²`-bit exponents).**
    Certifies exact integer power inequalities across all four historic continued-fraction
    milestones of `log₂ 3` using 71 elementary 160-bit checks (zero real analysis, zero axioms). -/
public theorem collatz_bracket_convergent_tower_k24 :
    (3 ^ 306 < 2 ^ 485 ∧ 2 ^ 1054 < 3 ^ 665 ∧ 3 ^ 971 < 2 ^ 1539 ∧ 2 ^ 1538 < 3 ^ 971) ∧
    (3 ^ 190537 < 2 ^ 301994 ∧ 2 ^ 16785921 < 3 ^ 10590737 ∧
      3 ^ 10781274 < 2 ^ 17087915 ∧ 2 ^ 17087914 < 3 ^ 10781274) ∧
    (3 ^ 6586818670 < 2 ^ 10439860591 ∧ 2 ^ 103768467013 < 3 ^ 65470613321 ∧
      3 ^ 72057431991 < 2 ^ 114208327604 ∧ 2 ^ 114208327603 < 3 ^ 72057431991) ∧
    (3 ^ 137528045312 < 2 ^ 217976794617 ∧ 2 ^ 1193652440098 < 3 ^ 753110839881 ∧
      3 ^ 890638885193 < 2 ^ 1411629234715 ∧ 2 ^ 1411629234714 < 3 ^ 890638885193) :=
  ⟨⟨bracket_cert_upper br_k7 (by decide), bracket_cert_lower br_k8 (by decide),
      bracket_cert_upper br_s7_8 (by decide), bracket_cert_lt_two 1538 rfl br_s7_8 (by decide)⟩,
    ⟨bracket_cert_upper br_k13 (by decide), bracket_cert_lower br_k14 (by decide),
      bracket_cert_upper br_s13_14 (by decide), bracket_cert_lt_two 17087914 rfl br_s13_14 (by decide)⟩,
    ⟨bracket_cert_upper br_k21 (by decide), bracket_cert_lower br_k22 (by decide),
      bracket_cert_upper br_s21_22 (by decide), bracket_cert_lt_two 114208327603 rfl br_s21_22 (by decide)⟩,
    ⟨bracket_cert_upper br_k23 (by decide), bracket_cert_lower br_k24 (by decide),
      bracket_cert_upper br_s23_24 (by decide), bracket_cert_lt_two 1411629234714 rfl br_s23_24 (by decide)⟩⟩

/-- **Eliahou (1993) Conditional Cycle Lower Bound (`B = 2^40`).**
    Under the explicit finite verification hypothesis `∀ 1 ≤ n ≤ 2^40, ∃ k, T^k(n) = 1`, every
    nontrivial positive Collatz cycle satisfies `o ≥ 10,781,274`, shortcut period `d ≥ 17,087,915`,
    and total standard `3n+1` length `d + o ≥ 27,869,189`. -/
public theorem collatz_eliahou_1993_conditional_bound
    (hver : ∀ n : Int, 1 ≤ n → n ≤ (2 : Int) ^ 40 → ∃ k : Nat, iter T k n = 1)
    (d : Nat) (x : Int) (hd : 1 ≤ d) (hx : 0 < x) (hcyc : iter T d x = x)
    (h1 : x ≠ 1) (h2 : x ≠ 2) :
    10781274 ≤ oddCount T d x ∧ 17087915 ≤ d ∧ 27869189 ≤ d + oddCount T d x := by
  have hgt := collatz_nontrivial_cycle_elements_gt_of_verified ((2 : Int) ^ 40) hver d x hd hx hcyc h1 h2
  have hres := collatz_unimodular_convergent_elimination
    301994 190537 16785921 10590737 17087914 10781274 (2 ^ 40 + 1)
    (by decide) (by decide) (by decide) (by decide)
    (bracket_cert_lower br_k14 (by decide))
    (by decide)
    (bracket_cert_gap (M := 2 ^ 40 + 1) br_k13 (by decide))
    (by decide) (by decide)
    (bracket_cert_lt_two 17087914 rfl br_s13_14 (by decide))
    d x hd hx hcyc (fun i _ _ => by have := hgt i; omega)
  exact ⟨hres.1, hres.2, by omega⟩

-- ============================================================================
-- LINK 3: World-Record Bařina (B = 2^71) Bound, Sharpness Barrier & B = 2^72 Jump
-- ============================================================================

/-- **World-Record Conditional Bařina (`B = 2^71`) Cycle Lower Bound (186.26 Billion Steps).**
    Conditional strictly on Bařina's (2025) finite verification bound `∀ 1 ≤ n ≤ 2^71, ∃ k, T^k(n) = 1`
    (supplied as an explicit hypothesis, never an axiom), EVERY nontrivial positive Collatz cycle
    satisfies `o ≥ 72,057,431,991` odd steps, shortcut period `d ≥ 114,208,327,604`, and standard
    `3n + 1` cycle length `d + o ≥ 186,265,759,595`. -/
public theorem collatz_barina_2pow71_cycle_bound
    (hver : ∀ n : Int, 1 ≤ n → n ≤ (2 : Int) ^ 71 → ∃ k : Nat, iter T k n = 1)
    (d : Nat) (x : Int) (hd : 1 ≤ d) (hx : 0 < x) (hcyc : iter T d x = x)
    (h1 : x ≠ 1) (h2 : x ≠ 2) :
    72057431991 ≤ oddCount T d x ∧ 114208327604 ≤ d ∧ 186265759595 ≤ d + oddCount T d x := by
  have hgt := collatz_nontrivial_cycle_elements_gt_of_verified ((2 : Int) ^ 71) hver d x hd hx hcyc h1 h2
  have hres := collatz_unimodular_convergent_elimination
    10439860591 6586818670 103768467013 65470613321 114208327603 72057431991 (2 ^ 71 + 1)
    (by decide) (by decide) (by decide) (by decide)
    (bracket_cert_lower br_k22 (by decide))
    (by decide)
    (bracket_cert_gap (M := 2 ^ 71 + 1) br_k21 (by decide))
    (by decide) (by decide)
    (bracket_cert_lt_two 114208327603 rfl br_s21_22 (by decide))
    d x hd hx hcyc (fun i _ _ => by have := hgt i; omega)
  exact ⟨hres.1, hres.2, by omega⟩

private theorem fc_sharpness_from_bracket {P Q L U B : Nat} (hb : HasLog23Bracket P Q L U)
    (hchk : (3 * (B + 1)) * U ≤ (3 * (B + 1) + Q) * bracketScale) :
    2 ^ P * (B + 1) ^ Q < (3 * B + 4) ^ Q := by
  have hposM : 0 < 3 * (B + 1) := by omega
  have hbl := (collatz_bernoulli_nat_bounds (3 * (B + 1)) Q (by omega)).2
  have hposB : 0 < (B + 1) ^ Q := Nat.pow_pos (by omega)
  have hstep1 : (3 * (B + 1) * bracketScale) * (2 ^ P * (B + 1) ^ Q) <
      (3 * (B + 1) * U) * (3 ^ Q * (B + 1) ^ Q) := by
    have h1 := Nat.mul_lt_mul_of_pos_left hb.2 hposM
    have h2 := Nat.mul_lt_mul_of_pos_right h1 hposB
    calc (3 * (B + 1) * bracketScale) * (2 ^ P * (B + 1) ^ Q)
        = (3 * (B + 1) * (bracketScale * 2 ^ P)) * (B + 1) ^ Q := by
          simp only [Nat.mul_assoc]
      _ < (3 * (B + 1) * (U * 3 ^ Q)) * (B + 1) ^ Q := h2
      _ = (3 * (B + 1) * U) * (3 ^ Q * (B + 1) ^ Q) := by
          simp only [Nat.mul_assoc]
  have hMQ : 3 ^ Q * (B + 1) ^ Q = (3 * (B + 1)) ^ Q := (Nat.mul_pow 3 (B + 1) Q).symm
  have hstep2 : (3 * (B + 1) * U) * (3 ^ Q * (B + 1) ^ Q) ≤
      ((3 * (B + 1) + Q) * bracketScale) * (3 * (B + 1)) ^ Q := by
    rw [hMQ]
    exact Nat.mul_le_mul_right _ hchk
  have hstep3 : ((3 * (B + 1) + Q) * bracketScale) * (3 * (B + 1)) ^ Q ≤
      (3 * (B + 1) * bracketScale) * (3 * (B + 1) + 1) ^ Q := by
    have h1 := Nat.mul_le_mul_left bracketScale hbl
    calc ((3 * (B + 1) + Q) * bracketScale) * (3 * (B + 1)) ^ Q
        = bracketScale * ((3 * (B + 1) + Q) * (3 * (B + 1)) ^ Q) := by
          simp only [Nat.mul_assoc, Nat.mul_comm]
      _ ≤ bracketScale * (3 * (B + 1) * (3 * (B + 1) + 1) ^ Q) := h1
      _ = (3 * (B + 1) * bracketScale) * (3 * (B + 1) + 1) ^ Q := by
          simp only [Nat.mul_assoc, Nat.mul_comm]
  have hlt := Nat.lt_of_lt_of_le (Nat.lt_of_lt_of_le hstep1 hstep2) hstep3
  have hfin := Nat.lt_of_mul_lt_mul_left hlt
  have hbase : 3 * (B + 1) + 1 = 3 * B + 4 := by omega
  rw [hbase] at hfin
  exact hfin

/-- **Exact Sharpness / Non-Improvability Disproof of the Pure Eliahou Sandwich at `B = 2^71`.**
    Proves that the semiconvergent pair `(o, d) = (72,057,431,991, 114,208,327,604)` DOES satisfy
    the pure Eliahou cleared-denominator sandwich `3^o < 2^d ∧ 2^d (2^71 + 1)^o < (3·2^71 + 4)^o`,
    rigorously disproving any claim that the pure sandwich at `B = 2^71` alone can exclude `o = 72,057,431,991`. -/
public theorem collatz_barina_2pow71_sandwich_sharpness_barrier :
    3 ^ 72057431991 < 2 ^ 114208327604 ∧
    2 ^ 114208327604 * (2 ^ 71 + 1) ^ 72057431991 < (3 * 2 ^ 71 + 4) ^ 72057431991 :=
  ⟨bracket_cert_upper br_s21_22 (by decide),
    fc_sharpness_from_bracket (B := 2 ^ 71) br_s21_22 (by decide)⟩

/-- **Predictive `B = 2^72` Phase-Transition Theorem (355.5 Billion Steps).**
    Proves that extending finite Collatz convergence verification by just ONE bit beyond Bařina (2025)
    (`B = 2^72`) crosses the critical threshold of semiconvergent `(114,208,327,604, 72,057,431,991)`
    (`2^{71.88}`) and forces every nontrivial positive cycle to jump discontinuously to
    `o ≥ 137,528,045,312`, `d ≥ 217,976,794,617`, and standard length `d + o ≥ 355,504,839,929`. -/
public theorem collatz_future_2pow72_phase_transition
    (hver : ∀ n : Int, 1 ≤ n → n ≤ (2 : Int) ^ 72 → ∃ k : Nat, iter T k n = 1)
    (d : Nat) (x : Int) (hd : 1 ≤ d) (hx : 0 < x) (hcyc : iter T d x = x)
    (h1 : x ≠ 1) (h2 : x ≠ 2) :
    137528045312 ≤ oddCount T d x ∧ 217976794617 ≤ d ∧ 355504839929 ≤ d + oddCount T d x := by
  have hgt := collatz_nontrivial_cycle_elements_gt_of_verified ((2 : Int) ^ 72) hver d x hd hx hcyc h1 h2
  have hres := collatz_unimodular_convergent_elimination
    114208327604 72057431991 103768467013 65470613321 217976794616 137528045312 (2 ^ 72 + 1)
    (by decide) (by decide) (by decide) (by decide)
    (bracket_cert_lower br_k22 (by decide))
    (by decide)
    (bracket_cert_gap (M := 2 ^ 72 + 1) br_s21_22 (by decide))
    (by decide) (by decide)
    (bracket_cert_lt_two 217976794616 rfl br_k23 (by decide))
    d x hd hx hcyc (fun i _ _ => by have := hgt i; omega)
  exact ⟨hres.1, hres.2, by omega⟩

-- ============================================================================
-- LINK 4: Unconditional 2.302-Trillion-Step 1-Circuit Exclusion & 2-Circuits
-- ============================================================================

private def oneCircuitSmallCheck : Nat → Bool
  | 0 => true
  | 1 => true
  | o + 1 =>
    let k := o + 1
    let p3 := 3 ^ k
    let p2k := 2 ^ k
    let d := Nat.log2 p3 + 1
    let p2d := 2 ^ d
    decide (p3 - p2k < (p2k - 1) * (p2d - p3)) && oneCircuitSmallCheck o

private theorem fc_oneCircuitSmallCheck_80 : oneCircuitSmallCheck 80 = true := by decide +kernel

private theorem fc_oneCircuitSmallCheck_sound (N : Nat) (h : oneCircuitSmallCheck N = true) :
    ∀ k, 2 ≤ k → k ≤ N →
      3 ^ k - 2 ^ k < (2 ^ k - 1) * (2 ^ (Nat.log2 (3 ^ k) + 1) - 3 ^ k) := by
  induction N with
  | zero => intro k h2 hle; omega
  | succ m ih =>
    cases m with
    | zero => intro k h2 hle; omega
    | succ r =>
      simp only [oneCircuitSmallCheck, Bool.and_eq_true, decide_eq_true_eq] at h
      intro k h2 hle
      by_cases hk : k = r + 2
      · subst hk; exact h.1
      · exact ih h.2 k h2 (by omega)

private theorem fc_wordOddCount_append (a b : List Bool) :
    wordOddCount (a ++ b) = wordOddCount a + wordOddCount b := by
  induction a with
  | nil => simp [wordOddCount]
  | cons c cs ih => simp [wordOddCount, ih]; omega

private theorem fc_wordOddCount_rep_true (k : Nat) :
    wordOddCount (List.replicate k true) = k := by
  induction k with
  | zero => rfl
  | succ k ih => simp only [List.replicate_succ, wordOddCount, ↓reduceIte, ih]; omega

private theorem fc_wordOddCount_rep_false (k : Nat) :
    wordOddCount (List.replicate k false) = 0 := by
  induction k with
  | zero => rfl
  | succ k ih => simp only [List.replicate_succ, wordOddCount, Bool.false_eq_true, ↓reduceIte, Nat.zero_add, ih]

private theorem fc_parityWord_getD (d : Nat) (x : Int) (i : Nat) (hi : i < d) :
    (parityWord T d x).getD i false = parityBit (iter T i x) := by
  induction d generalizing x i with
  | zero => omega
  | succ d ih =>
    cases i with
    | zero => rfl
    | succ j => exact ih (T x) j (by omega)

private theorem fc_replicate_getD {α : Type} (v defv : α) (n i : Nat) (hi : i < n) :
    (List.replicate n v).getD i defv = v := by
  induction n generalizing i with
  | zero => omega
  | succ n ih =>
    cases i with
    | zero => rfl
    | succ j => exact ih j (by omega)

private theorem fc_odd_block_ge_start (m : Nat) (x : Int) (hx : 0 < x)
    (hodd : parityWord T m x = List.replicate m true) :
    ∀ i, i < m → x ≤ iter T i x := by
  induction m generalizing x with
  | zero => intro i hi; omega
  | succ m ih =>
    simp only [parityWord, List.replicate_succ, List.cons.injEq] at hodd
    intro i hi
    cases i with
    | zero => exact Int.le_refl x
    | succ j =>
      have hxb : x % 2 ≠ 0 := fc_parityBit_true x hodd.1
      have hTx : T x = (3 * x + 1) / 2 := fc_T_odd x hxb
      have hTx_ge : x ≤ T x := by omega
      have hTx_pos : 0 < T x := by omega
      have hrec := ih (T x) hTx_pos hodd.2 j (by omega)
      exact Int.le_trans hTx_ge hrec

private theorem fc_one_circuit_split (o e : Nat) (x : Int)
    (hw : parityWord T (o + e) x = List.replicate o true ++ List.replicate e false) :
    parityWord T o x = List.replicate o true ∧
    parityWord T e (iter T o x) = List.replicate e false := by
  have hsplit := collatz_parity_word_append T o e x
  rw [hsplit] at hw
  exact fc_list_append_inj (by simp [collatz_parity_word_length]) hw

private theorem fc_one_circuit_all_odd_ge_start (o e : Nat) (x : Int) (hx : 0 < x)
    (hw : parityWord T (o + e) x = List.replicate o true ++ List.replicate e false) :
    ∀ i, i < o + e → parityBit (iter T i x) = true → x ≤ iter T i x := by
  have ⟨h1, h2⟩ := fc_one_circuit_split o e x hw
  intro i hi hbi
  by_cases hio : i < o
  · exact fc_odd_block_ge_start o x hx h1 i hio
  · exfalso
    have hbit := fc_parityWord_getD e (iter T o x) (i - o) (by omega)
    rw [h2, fc_replicate_getD false false e (i - o) (by omega)] at hbit
    have hidx : o + (i - o) = i := by omega
    rw [← fc_iter_add, hidx] at hbit
    rw [hbi] at hbit
    cases hbit

/-- **Unconditional 2.302-Trillion-Step 1-Circuit Exclusion (ZERO Computational Hypotheses!).**
    Every nontrivial positive 1-circuit Collatz cycle (`o` consecutive odd steps followed by `d - o`
    halvings, `1 ≤ o < d`, `T^d(x) = x`, `x ≠ 1`) MUST satisfy `o ≥ 890,638,885,193`,
    `d ≥ 1,411,629,234,715`, and standard `3n+1` length `d + o ≥ 2,302,268,119,908` —
    proved completely unconditionally without Baker's theorem or any external verification bound. -/
public theorem collatz_unconditional_one_circuit_ge_890B (o d : Nat) (x : Int)
    (ho : 1 ≤ o) (hod : o < d) (hx : 0 < x) (hne1 : x ≠ 1)
    (hcyc : iter T d x = x)
    (hword : parityWord T d x = List.replicate o true ++ List.replicate (d - o) false) :
    890638885193 ≤ o ∧ 1411629234715 ≤ d ∧ 2302268119908 ≤ d + o := by
  have hword_sum : parityWord T (o + (d - o)) x =
      List.replicate o true ++ List.replicate (d - o) false := by
    have hdo : o + (d - o) = d := by omega
    rw [hdo]; exact hword
  have ⟨hw_odd, hw_even⟩ := fc_one_circuit_split o (d - o) x hword_sum
  have hodd_step : ∀ i : Nat, i < o → iter T i x % 2 ≠ 0 := by
    intro i hi
    have hbit := fc_parityWord_getD o x i hi
    rw [hw_odd, fc_replicate_getD true false o i hi] at hbit
    exact fc_parityBit_true (iter T i x) hbit.symm
  have heven_step : ∀ i : Nat, o ≤ i → i < d → iter T i x % 2 = 0 := by
    intro i hio hid
    have hbit := fc_parityWord_getD (d - o) (iter T o x) (i - o) (by omega)
    rw [hw_even, fc_replicate_getD false false (d - o) (i - o) (by omega)] at hbit
    have hidx : o + (i - o) = i := by omega
    rw [← fc_iter_add, hidx] at hbit
    unfold parityBit at hbit
    by_cases he : iter T i x % 2 = 0
    · exact he
    · exfalso
      have h1 : (iter T i x % 2 != 0) = true := by simp [bne, he]
      rw [h1] at hbit; cases hbit
  have hlock := collatz_steiner_one_circuit_lock o d x ho (Nat.le_of_lt hod) hx hodd_step heven_step hcyc
  -- Compute oddCount T d x = o
  have hoc : oddCount T d x = o := by
    unfold oddCount; rw [hword, fc_wordOddCount_append, fc_wordOddCount_rep_true, fc_wordOddCount_rep_false]
    omega
  -- Rule out o = 1 (x = 1 contradicts hne1)
  have ho2 : 2 ≤ o := by
    by_cases h1 : o = 1
    · exfalso
      have heq := hlock.2.1
      rw [h1] at heq
      have hsub := (collatz_positive_cycle_subcritical d x (by omega) hx hcyc).1
      rw [hoc, h1] at hsub
      have h31 : (3 : Int) ^ 1 = 3 := rfl
      have h21 : (2 : Int) ^ 1 = 2 := rfl
      rw [h31, h21] at heq
      rw [h31] at hsub
      have hd1 : 1 ≤ (2 : Int) ^ d - 3 := by omega
      have hle : x * 1 ≤ x * ((2 : Int) ^ d - 3) := Int.mul_le_mul_of_nonneg_left hd1 (by omega)
      omega
    · omega
  -- From 2^o ∣ (x + 1) and x > 0, deduce 2^o - 1 ≤ x
  have hx_ge : (2 : Int) ^ o - 1 ≤ x := by
    have ⟨q, hq⟩ := Int.dvd_of_emod_eq_zero hlock.1
    have hq_pos : 1 ≤ q := by
      have hp : (0 : Int) < (2 : Int) ^ o := by exact_mod_cast Nat.pow_pos (show 0 < 2 by omega)
      by_cases hq0 : q ≤ 0
      · have : (2 : Int) ^ o * q ≤ 0 := Int.mul_nonpos_of_nonneg_of_nonpos (by omega) hq0
        omega
      · omega
    have hmul : (2 : Int) ^ o * 1 ≤ (2 : Int) ^ o * q :=
      Int.mul_le_mul_of_nonneg_left hq_pos (by exact_mod_cast Nat.zero_le (2 ^ o))
    omega
  -- Case split: 2 ≤ o ≤ 80 ruled out by direct Steiner inequality + kernel decide!
  have ho81 : 81 ≤ o := by
    by_cases hle80 : o ≤ 80
    · exfalso
      have hsubI := (collatz_positive_cycle_subcritical d x (by omega) hx hcyc).1
      rw [hoc] at hsubI
      have hsubN : 3 ^ o < 2 ^ d := by exact_mod_cast hsubI
      have hd_min : Nat.log2 (3 ^ o) + 1 ≤ d := by
        have h1 : 2 ^ Nat.log2 (3 ^ o) ≤ 3 ^ o :=
          Nat.log2_self_le (Nat.pos_iff_ne_zero.mp (Nat.pow_pos (show 0 < 3 by omega)))
        exact (Nat.pow_lt_pow_iff_right (by omega)).mp (Nat.lt_of_le_of_lt h1 hsubN)
      have h2le : 2 ^ (Nat.log2 (3 ^ o) + 1) ≤ 2 ^ d := Nat.pow_le_pow_right (by omega) hd_min
      have hmulI : ((2 : Int) ^ o - 1) * ((2 : Int) ^ d - (3 : Int) ^ o) ≤ (3 : Int) ^ o - (2 : Int) ^ o := by
        have := Int.mul_le_mul_of_nonneg_right hx_ge (show 0 ≤ (2 : Int) ^ d - (3 : Int) ^ o by omega)
        rw [hlock.2.1] at this; exact this
      have hmulN : (2 ^ o - 1) * (2 ^ d - 3 ^ o) ≤ 3 ^ o - 2 ^ o := by
        have h23 : 2 ^ o ≤ 3 ^ o := Nat.pow_le_pow_left (by omega) o
        have h12 : 1 ≤ 2 ^ o := Nat.one_le_pow o 2 (by omega)
        have hI : ((2 ^ o - 1 : Nat) : Int) * ((2 ^ d - 3 ^ o : Nat) : Int) ≤
            ((3 ^ o - 2 ^ o : Nat) : Int) := by
          rw [Int.ofNat_sub h12, Int.ofNat_sub (Nat.le_of_lt hsubN), Int.ofNat_sub h23]
          simpa using hmulI
        exact_mod_cast hI
      have hchk := fc_oneCircuitSmallCheck_sound 80 fc_oneCircuitSmallCheck_80 o ho2 hle80
      have hmono : (2 ^ o - 1) * (2 ^ (Nat.log2 (3 ^ o) + 1) - 3 ^ o) ≤ (2 ^ o - 1) * (2 ^ d - 3 ^ o) :=
        Nat.mul_le_mul_left _ (Nat.sub_le_sub_right h2le (3 ^ o))
      omega
    · omega
  -- For o ≥ 81, every odd element of the 1-circuit satisfies iter T i x ≥ x ≥ 2^o - 1 ≥ 2^80 - 1!
  have hL80 : (2 : Int) ^ 80 - 1 ≤ x := by
    have : (2 : Int) ^ 80 ≤ (2 : Int) ^ o := by
      exact_mod_cast Nat.pow_le_pow_right (show 0 < 2 by omega) (by omega)
    omega
  have hall_odd : ∀ i, i < d → parityBit (iter T i x) = true → ((2 ^ 80 - 1 : Nat) : Int) ≤ iter T i x := by
    intro i hi hbi
    have hxi := fc_one_circuit_all_odd_ge_start o (d - o) x hx hword_sum i (by omega) hbi
    have hcast : ((2 ^ 80 - 1 : Nat) : Int) = (2 : Int) ^ 80 - 1 := by decide
    omega
  have hres := collatz_unimodular_convergent_elimination
    217976794617 137528045312 1193652440098 753110839881 1411629234714 890638885193 (2 ^ 80 - 1)
    (by decide) (by decide) (by decide) (by decide)
    (bracket_cert_lower br_k24 (by decide))
    (by decide)
    (bracket_cert_gap (M := 2 ^ 80 - 1) br_k23 (by decide))
    (by decide) (by decide)
    (bracket_cert_lt_two 1411629234714 rfl br_s23_24 (by decide))
    d x (by omega) hx hcyc hall_odd
  rw [hoc] at hres
  exact ⟨hres.1, hres.2, by omega⟩

-- ---- Exact Simons–de Weger 2-Circuit Architecture ----

private theorem fc_wordIntercept_append (a b : List Bool) :
    wordIntercept (a ++ b) =
      (3 : Int) ^ wordOddCount b * wordIntercept a + (2 : Int) ^ a.length * wordIntercept b := by
  induction a with
  | nil => simp [wordIntercept]
  | cons c cs ih =>
    cases c with
    | false =>
      simp only [List.cons_append, List.length_cons, wordIntercept, ih]
      rw [Int.pow_succ]
      simp only [Int.mul_add, Int.mul_assoc, Int.mul_comm, Int.mul_left_comm]
    | true =>
      simp only [List.cons_append, List.length_cons, wordIntercept, fc_wordOddCount_append, ih]
      rw [Int.pow_add, Int.pow_succ]
      simp only [Int.mul_add, Int.mul_assoc, Int.mul_comm, Int.mul_left_comm, Int.add_assoc]

private theorem fc_wordIntercept_rep_true (k : Nat) :
    wordIntercept (List.replicate k true) = (3 : Int) ^ k - (2 : Int) ^ k := by
  induction k with
  | zero => rfl
  | succ k ih =>
    simp only [List.replicate_succ, wordIntercept, fc_wordOddCount_rep_true, ih]
    rw [Int.pow_succ (3 : Int), Int.pow_succ (2 : Int)]
    omega

private theorem fc_wordIntercept_rep_false (k : Nat) :
    wordIntercept (List.replicate k false) = 0 := by
  induction k with
  | zero => rfl
  | succ k ih => simp [List.replicate_succ, wordIntercept, ih]

private theorem fc_odd_block_dvd (k : Nat) (x : Int)
    (h : parityWord T k x = List.replicate k true) :
    (x + 1) % ((2 : Int) ^ k) = 0 := by
  have hlaw := collatz_exact_intercept_law k x
  have hoc : oddCount T k x = k := by unfold oddCount; rw [h, fc_wordOddCount_rep_true]
  rw [hoc, h, fc_wordIntercept_rep_true] at hlaw
  have hmul : (3 : Int) ^ k * (x + 1) = (2 : Int) ^ k * (iter T k x + 1) := by
    rw [Int.mul_add, Int.mul_add, Int.mul_one, Int.mul_one]; omega
  have hmod : ((3 : Int) ^ k * (x + 1)) % ((2 : Int) ^ k) = 0 :=
    Int.emod_eq_zero_of_dvd ⟨iter T k x + 1, hmul⟩
  exact fc_dvd_pow2_of_odd_mul k ((3 : Int) ^ k) (by have := fc_pow3_odd k; omega) (x + 1) hmod

/-- **Exact Simons–de Weger 2-Circuit Diophantine Law & Double Divisibility Locks.**
    For ANY 2-circuit cycle with parity word `1^{o1} 0^{e1} 1^{o2} 0^{e2}` (`d = o1 + e1 + o2 + e2`,
    `T^d(x) = x`), the starting value `x` satisfies the exact closed-form Diophantine equation
    `x · (2^d - 3^{o1 + o2}) = 3^{o2} · (3^{o1} - 2^{o1}) + 2^{o1 + e1} · (3^{o2} - 2^{o2})`
    AND the double 2-adic divisibility locks `2^{o1} ∣ (x + 1)` and `2^{o2} ∣ (T^{o1 + e1}(x) + 1)`. -/
public theorem collatz_two_circuit_diophantine_equation (o1 e1 o2 e2 : Nat) (x : Int)
    (hcyc : iter T (o1 + e1 + o2 + e2) x = x)
    (hword : parityWord T (o1 + e1 + o2 + e2) x = twoCircuitWord o1 e1 o2 e2) :
    ((2 : Int) ^ (o1 + e1 + o2 + e2) - (3 : Int) ^ (o1 + o2)) * x =
      (3 : Int) ^ o2 * ((3 : Int) ^ o1 - (2 : Int) ^ o1) +
      (2 : Int) ^ (o1 + e1) * ((3 : Int) ^ o2 - (2 : Int) ^ o2) ∧
    (x + 1) % ((2 : Int) ^ o1) = 0 ∧
    (iter T (o1 + e1) x + 1) % ((2 : Int) ^ o2) = 0 := by
  have hce := collatz_cycle_equation (o1 + e1 + o2 + e2) x hcyc
  have hoc : oddCount T (o1 + e1 + o2 + e2) x = o1 + o2 := by
    unfold oddCount; rw [hword]; unfold twoCircuitWord
    simp only [fc_wordOddCount_append, fc_wordOddCount_rep_true, fc_wordOddCount_rep_false]
    omega
  have hint : wordIntercept (twoCircuitWord o1 e1 o2 e2) =
      (3 : Int) ^ o2 * ((3 : Int) ^ o1 - (2 : Int) ^ o1) +
      (2 : Int) ^ (o1 + e1) * ((3 : Int) ^ o2 - (2 : Int) ^ o2) := by
    unfold twoCircuitWord
    rw [List.append_assoc (List.replicate o1 true ++ List.replicate e1 false)]
    rw [fc_wordIntercept_append, fc_wordIntercept_append, fc_wordIntercept_append]
    simp only [fc_wordOddCount_append, fc_wordOddCount_rep_true, fc_wordOddCount_rep_false,
      fc_wordIntercept_rep_true, fc_wordIntercept_rep_false, List.length_append, List.length_replicate]
    simp only [Nat.add_zero, Int.pow_zero, Int.one_mul, Int.mul_zero, Int.add_zero]
  rw [hoc, hword, hint] at hce
  have hsplit1 : parityWord T (o1 + (e1 + o2 + e2)) x =
      parityWord T o1 x ++ parityWord T (e1 + o2 + e2) (iter T o1 x) :=
    collatz_parity_word_append T o1 (e1 + o2 + e2) x
  have hlen1 : o1 + (e1 + o2 + e2) = o1 + e1 + o2 + e2 := by omega
  rw [hlen1, hword] at hsplit1
  have htc1 : twoCircuitWord o1 e1 o2 e2 =
      List.replicate o1 true ++ (List.replicate e1 false ++ List.replicate o2 true ++ List.replicate e2 false) := by
    unfold twoCircuitWord; simp only [List.append_assoc]
  rw [htc1] at hsplit1
  have hw1 : parityWord T o1 x = List.replicate o1 true :=
    (fc_list_append_inj (by simp [collatz_parity_word_length]) hsplit1.symm).1
  have hsplit2 : parityWord T ((o1 + e1) + (o2 + e2)) x =
      parityWord T (o1 + e1) x ++ parityWord T (o2 + e2) (iter T (o1 + e1) x) :=
    collatz_parity_word_append T (o1 + e1) (o2 + e2) x
  have hlen2 : (o1 + e1) + (o2 + e2) = o1 + e1 + o2 + e2 := by omega
  rw [hlen2, hword] at hsplit2
  have htc2 : twoCircuitWord o1 e1 o2 e2 =
      (List.replicate o1 true ++ List.replicate e1 false) ++ (List.replicate o2 true ++ List.replicate e2 false) := by
    unfold twoCircuitWord; simp only [List.append_assoc]
  rw [htc2] at hsplit2
  have hw_tail : parityWord T (o2 + e2) (iter T (o1 + e1) x) =
      List.replicate o2 true ++ List.replicate e2 false :=
    (fc_list_append_inj (by simp [collatz_parity_word_length]) hsplit2.symm).2
  have hsplit3 := collatz_parity_word_append T o2 e2 (iter T (o1 + e1) x)
  rw [hw_tail] at hsplit3
  have hw2 : parityWord T o2 (iter T (o1 + e1) x) = List.replicate o2 true :=
    (fc_list_append_inj (by simp [collatz_parity_word_length]) hsplit3.symm).1
  exact ⟨hce, fc_odd_block_dvd o1 x hw1, fc_odd_block_dvd o2 (iter T (o1 + e1) x) hw2⟩

/-- **Symmetric 2-Circuit Collapse.** Any symmetric 2-circuit (`o1 = o2 = m`, `e1 = e2 = e`)
    satisfies `x · (2^{m + e} - 3^m) = 3^m - 2^m`, collapsing algebraically to the exact 1-circuit
    equation of half period `m + e` (and closing identically in half period `T^{m+e}(x) = x`). -/
public theorem collatz_two_circuit_symmetric_collapse (m e : Nat) (x : Int)
    (hcyc : iter T (m + e + m + e) x = x)
    (hword : parityWord T (m + e + m + e) x = twoCircuitWord m e m e) :
    ((2 : Int) ^ (m + e) - (3 : Int) ^ m) * x = (3 : Int) ^ m - (2 : Int) ^ m ∧
    iter T (m + e) x = x := by
  have heq := (collatz_two_circuit_diophantine_equation m e m e x hcyc hword).1
  have hpow2 : (2 : Int) ^ (m + e + m + e) = (2 : Int) ^ (m + e) * (2 : Int) ^ (m + e) := by
    have : m + e + m + e = (m + e) + (m + e) := by omega
    rw [this, Int.pow_add]
  have hpow3 : (3 : Int) ^ (m + m) = (3 : Int) ^ m * (3 : Int) ^ m := Int.pow_add 3 m m
  have hA : (0 : Int) < (2 : Int) ^ (m + e) := by exact_mod_cast Nat.pow_pos (show 0 < 2 by omega)
  have hB : (0 : Int) < (3 : Int) ^ m := by exact_mod_cast Nat.pow_pos (show 0 < 3 by omega)
  let A : Int := (2 : Int) ^ (m + e)
  let B : Int := (3 : Int) ^ m
  have hpos_sum : 0 < A + B := by omega
  have hlhs : (A * A - B * B) * x = (A + B) * ((A - B) * x) := by
    have hdiff : A * A - B * B = (A + B) * (A - B) := by
      rw [Int.add_mul, Int.mul_sub, Int.mul_sub, Int.mul_comm B A]; omega
    rw [hdiff, Int.mul_assoc]
  have hrhs : B * ((3 : Int) ^ m - (2 : Int) ^ m) + A * ((3 : Int) ^ m - (2 : Int) ^ m) =
      (A + B) * ((3 : Int) ^ m - (2 : Int) ^ m) := by
    rw [Int.add_mul, Int.add_comm]
  rw [hpow2, hpow3] at heq
  change (A * A - B * B) * x = B * ((3 : Int) ^ m - (2 : Int) ^ m) + A * ((3 : Int) ^ m - (2 : Int) ^ m) at heq
  rw [hlhs, hrhs] at heq
  have hcol : (A - B) * x = (3 : Int) ^ m - (2 : Int) ^ m :=
    Int.eq_of_mul_eq_mul_left (by omega) heq
  have hsplit := collatz_parity_word_append T (m + e) (m + e) x
  have hlen : (m + e) + (m + e) = m + e + m + e := by omega
  rw [hlen, hword] at hsplit
  have htc : twoCircuitWord m e m e =
      (List.replicate m true ++ List.replicate e false) ++ (List.replicate m true ++ List.replicate e false) := by
    unfold twoCircuitWord; simp only [List.append_assoc]
  rw [htc] at hsplit
  have hw1 : parityWord T (m + e) x = List.replicate m true ++ List.replicate e false :=
    (fc_list_append_inj (by simp [collatz_parity_word_length]) hsplit.symm).1
  have hlaw := collatz_exact_intercept_law (m + e) x
  have hoc1 : oddCount T (m + e) x = m := by
    unfold oddCount; rw [hw1, fc_wordOddCount_append, fc_wordOddCount_rep_true, fc_wordOddCount_rep_false]
    omega
  have hint1 : wordIntercept (List.replicate m true ++ List.replicate e false) = (3 : Int) ^ m - (2 : Int) ^ m := by
    rw [fc_wordIntercept_append, fc_wordOddCount_rep_false, fc_wordIntercept_rep_true,
      fc_wordIntercept_rep_false, Int.pow_zero, Int.one_mul, Int.mul_zero, Int.add_zero]
  rw [hoc1, hw1, hint1] at hlaw
  have hAx : A * iter T (m + e) x = A * x := by
    have hsub : (A - B) * x = A * x - B * x := Int.sub_mul A B x
    change A * iter T (m + e) x = B * x + ((3 : Int) ^ m - (2 : Int) ^ m) at hlaw
    omega
  exact ⟨hcol, Int.eq_of_mul_eq_mul_left (by omega) hAx⟩

-- ============================================================================
-- LINK 5: Accelerated Syracuse Map S(x) & Exact 2-Adic Valuation Cocycle Conjugacy
-- ============================================================================

private theorem fc_v2Aux_eq (fuel n : Nat) (hn : 1 ≤ n) (hf : n ≤ fuel) :
    n = 2 ^ (v2Aux fuel n) * (n / 2 ^ (v2Aux fuel n)) ∧
    (n / 2 ^ (v2Aux fuel n)) % 2 = 1 := by
  induction fuel generalizing n with
  | zero => omega
  | succ f ih =>
    unfold v2Aux
    by_cases he : n % 2 = 0
    · have hcond : (n == 0 || n % 2 != 0) = false := by
        have h1 : (n == 0) = false := beq_false_of_ne (by omega)
        have h2 : (n % 2 != 0) = false := by simp [bne, he]
        simp [h1, h2]
      simp only [hcond, Bool.false_eq_true, ↓reduceIte]
      have hn2 : 1 ≤ n / 2 := by omega
      have hf2 : n / 2 ≤ f := by omega
      have ⟨heq, hodd⟩ := ih (n / 2) hn2 hf2
      have hdiv : n / 2 ^ (1 + v2Aux f (n / 2)) = (n / 2) / 2 ^ (v2Aux f (n / 2)) := by
        rw [Nat.add_comm, Nat.pow_succ, Nat.mul_comm, ← Nat.div_div_eq_div_mul]
      rw [hdiv]
      refine ⟨?_, hodd⟩
      rw [Nat.add_comm, Nat.pow_succ, Nat.mul_comm _ 2, Nat.mul_assoc, ← heq]
      omega
    · have hcond : (n == 0 || n % 2 != 0) = true := by
        have h2 : (n % 2 != 0) = true := by simp [bne]; omega
        simp [h2]
      simp only [hcond, ↓reduceIte, Nat.pow_zero, Nat.one_mul, Nat.div_one]
      exact ⟨trivial, by omega⟩

private theorem fc_v2Nat_pos_of_even (n : Nat) (hn : 1 ≤ n) (he : n % 2 = 0) :
    1 ≤ v2Nat n := by
  unfold v2Nat
  cases n with
  | zero => omega
  | succ m =>
    unfold v2Aux
    have hcond : ((m + 1 == 0) || ((m + 1) % 2 != 0)) = false := by
      have h1 : (m + 1 == 0) = false := beq_false_of_ne (by omega)
      have h2 : ((m + 1) % 2 != 0) = false := by simp [bne, he]
      simp [h1, h2]
    simp only [hcond, Bool.false_eq_true, ↓reduceIte]
    omega

/-- **Accelerated Syracuse Odd-Positivity & Exact Factorization.**
    For every odd `x ≥ 1`, `v₂(3x + 1) ≥ 1`, `syracuseStep x` is odd and positive, and
    `2^{v₂(3x + 1)} · syracuseStep x = 3x + 1`. -/
public theorem collatz_syracuse_preserves_odd_pos (x : Nat) (hx : 1 ≤ x) (hodd : x % 2 = 1) :
    1 ≤ v2Nat (3 * x + 1) ∧
    1 ≤ syracuseStep x ∧
    syracuseStep x % 2 = 1 ∧
    2 ^ (v2Nat (3 * x + 1)) * syracuseStep x = 3 * x + 1 := by
  have hev : (3 * x + 1) % 2 = 0 := by omega
  have hv1 := fc_v2Nat_pos_of_even (3 * x + 1) (by omega) hev
  have ⟨hfac, hso⟩ := fc_v2Aux_eq (3 * x + 1) (3 * x + 1) (by omega) (Nat.le_refl _)
  have hfac' : 2 ^ v2Nat (3 * x + 1) * syracuseStep x = 3 * x + 1 := by
    unfold syracuseStep v2Nat; exact hfac.symm
  have hso' : syracuseStep x % 2 = 1 := by unfold syracuseStep v2Nat; exact hso
  have hs1 : 1 ≤ syracuseStep x := by omega
  exact ⟨hv1, hs1, hso', hfac'⟩

private theorem fc_iter_T_halving_block (k y : Nat) :
    iter T k (((2 ^ k * y : Nat) : Int)) = (y : Int) ∧
    oddCount T k (((2 ^ k * y : Nat) : Int)) = 0 := by
  induction k with
  | zero => simp [iter, oddCount, parityWord, wordOddCount]
  | succ k ih =>
    have hmul2 : 2 ^ (k + 1) * y = 2 * (2 ^ k * y) := by
      rw [Nat.pow_succ]; simp only [Nat.mul_comm, Nat.mul_left_comm]
    have hmul2I : (((2 ^ (k + 1) * y : Nat) : Int)) = 2 * (((2 ^ k * y : Nat) : Int)) := by
      rw [hmul2]; simp
    have hev : (((2 ^ (k + 1) * y : Nat) : Int)) % 2 = 0 := by omega
    have hstep : T (((2 ^ (k + 1) * y : Nat) : Int)) = ((2 ^ k * y : Nat) : Int) := by
      rw [fc_T_even _ hev]; omega
    have hpb : parityBit (((2 ^ (k + 1) * y : Nat) : Int)) = false := by
      unfold parityBit; rw [hev]; rfl
    constructor
    · show iter T k (T (((2 ^ (k + 1) * y : Nat) : Int))) = (y : Int)
      rw [hstep]; exact ih.1
    · rw [fc_oddCount_succ, hpb, hstep, ih.2]; rfl

/-- **Exact Single-Step Syracuse–Shortcut Conjugacy.**
    For every odd `x ≥ 1`, one Syracuse step `S(x)` equals EXACTLY `v₂(3x + 1)` shortcut `T`-steps
    with exactly `1` odd step. -/
public theorem collatz_syracuse_exact_shortcut_conjugacy (x : Nat) (hx : 1 ≤ x) (hodd : x % 2 = 1) :
    iter T (v2Nat (3 * x + 1)) (x : Int) = (syracuseStep x : Int) ∧
    oddCount T (v2Nat (3 * x + 1)) (x : Int) = 1 := by
  have ⟨hv1, _, _, hfac⟩ := collatz_syracuse_preserves_odd_pos x hx hodd
  obtain ⟨m, hm⟩ : ∃ m, v2Nat (3 * x + 1) = m + 1 := ⟨v2Nat (3 * x + 1) - 1, by omega⟩
  rw [hm]
  have hxodd : (x : Int) % 2 ≠ 0 := by omega
  have hpb : parityBit (x : Int) = true := by unfold parityBit; simp [bne]; omega
  have hTx : T (x : Int) = ((2 ^ m * syracuseStep x : Nat) : Int) := by
    rw [fc_T_odd (x : Int) hxodd]
    rw [hm, Nat.pow_succ] at hfac
    have hfac2 : 2 * (2 ^ m * syracuseStep x) = 3 * x + 1 := by
      calc 2 * (2 ^ m * syracuseStep x) = 2 ^ m * 2 * syracuseStep x := by
            simp only [Nat.mul_comm, Nat.mul_left_comm]
      _ = 3 * x + 1 := hfac
    omega
  have ⟨hiter, hoc⟩ := fc_iter_T_halving_block m (syracuseStep x)
  constructor
  · show iter T m (T (x : Int)) = (syracuseStep x : Int)
    rw [hTx]; exact hiter
  · rw [fc_oddCount_succ, hpb, hTx, hoc]; rfl

private theorem fc_oddCount_add (d1 d2 : Nat) (x : Int) :
    oddCount T (d1 + d2) x = oddCount T d1 x + oddCount T d2 (iter T d1 x) := by
  unfold oddCount
  rw [collatz_parity_word_append T d1 d2 x, fc_wordOddCount_append]

/-- **Exact `k`-Step Syracuse Valuation-Cocycle Conjugacy.**
    For every `k : Nat` and every odd `x ≥ 1`, iterating the shortcut map `T` by the cumulative
    2-adic valuation cocycle `V_k(x) = ∑_{j < k} v₂(3 S^j(x) + 1)` lands identically on `S^k(x)`
    after traversing EXACTLY `k` odd steps. -/
public theorem collatz_syracuse_k_step_cocycle_law (k x : Nat) (hx : 1 ≤ x) (hodd : x % 2 = 1) :
    iter T (syracuseCocycle k x) (x : Int) = (syracuseIter k x : Int) ∧
    oddCount T (syracuseCocycle k x) (x : Int) = k := by
  induction k generalizing x with
  | zero => simp [syracuseCocycle, syracuseIter, iter, oddCount, parityWord, wordOddCount]
  | succ k ih =>
    simp only [syracuseCocycle, syracuseIter]
    have ⟨_, hs1, hsodd, _⟩ := collatz_syracuse_preserves_odd_pos x hx hodd
    have ⟨h1_iter, h1_odd⟩ := collatz_syracuse_exact_shortcut_conjugacy x hx hodd
    have ⟨hr_iter, hr_odd⟩ := ih (syracuseStep x) hs1 hsodd
    constructor
    · rw [fc_iter_add, h1_iter, hr_iter]
    · rw [fc_oddCount_add, h1_iter, h1_odd, hr_odd]; omega

-- ============================================================================
-- LINK 6: Generalized (3x+c) & (qx+1) Obstructions & Constructive Countermodels
-- ============================================================================

private theorem fc_tshift_div3_pres (c x : Int) (hc : c % 2 ≠ 0) (hc3 : c % 3 = 0) (hx3 : x % 3 = 0) :
    TShift c x % 3 = 0 := by
  by_cases hx : x % 2 = 0
  · rw [fc_tshift_even c x hx]; omega
  · rw [fc_tshift_odd c x hx]
    have h2 : 2 * ((3 * x + c) / 2) = 3 * x + c := by omega
    omega

private theorem fc_tshift_iter_div3_pres (c : Int) (hc : c % 2 ≠ 0) (hc3 : c % 3 = 0) (j : Nat) (x : Int)
    (hx3 : x % 3 = 0) : iter (TShift c) j x % 3 = 0 := by
  induction j generalizing x with
  | zero => exact hx3
  | succ j ih => exact ih (TShift c x) (fc_tshift_div3_pres c x hc hc3 hx3)

private theorem fc_tshift_odd_forces_div3 (c x : Int) (hc : c % 2 ≠ 0) (hc3 : c % 3 = 0) (hodd : x % 2 ≠ 0) :
    TShift c x % 3 = 0 := by
  rw [fc_tshift_odd c x hodd]
  have h2 : 2 * ((3 * x + c) / 2) = 3 * x + c := by omega
  omega

private theorem fc_tshift_has_odd_forces_div3 (c : Int) (hc : c % 2 ≠ 0) (hc3 : c % 3 = 0) (d : Nat) (x : Int)
    (hodd : 1 ≤ oddCount (TShift c) d x) :
    iter (TShift c) d x % 3 = 0 := by
  induction d generalizing x with
  | zero => simp [oddCount, parityWord, wordOddCount] at hodd
  | succ d ih =>
    by_cases hx : x % 2 = 0
    · have hpb : parityBit x = false := by unfold parityBit; simp [bne, hx]
      have hodd' : 1 ≤ oddCount (TShift c) d (TShift c x) := by
        unfold oddCount parityWord at hodd
        rw [hpb] at hodd
        simp only [wordOddCount, Bool.false_eq_true, ↓reduceIte, Nat.zero_add] at hodd
        exact hodd
      exact ih (TShift c x) hodd'
    · exact fc_tshift_iter_div3_pres c hc hc3 d (TShift c x) (fc_tshift_odd_forces_div3 c x hc hc3 hx)

/-- **Universal `3 ∣ c` 3-Adic Cycle Collapse Obstruction.**
    Whenever `3 ∣ c` (odd `c`), EVERY cycle of `TShift c` having at least one odd step consists
    100% of multiples of 3 (`3 ∣ T_c^i(x)` for all `i`), and dividing by 3 yields a cycle of
    `TShift (c / 3)` (exact opposite of the `3 ∤ c` exclusion theorem). -/
public theorem collatz_tshift_div3_collapse_obstruction (c : Int) (hc : c % 2 ≠ 0) (hc3 : c % 3 = 0)
    (d : Nat) (x : Int) (hcyc : iter (TShift c) d x = x) (ho : 1 ≤ oddCount (TShift c) d x) :
    (∀ i : Nat, iter (TShift c) i x % 3 = 0) ∧
    iter (TShift (c / 3)) d (x / 3) = x / 3 := by
  have hx3 : x % 3 = 0 := by
    rw [← hcyc]; exact fc_tshift_has_odd_forces_div3 c hc hc3 d x ho
  refine ⟨fun i => fc_tshift_iter_div3_pres c hc hc3 i x hx3, ?_⟩
  have hc_eq : 3 * (c / 3) = c := by omega
  have hx_eq : 3 * (x / 3) = x := by omega
  have hc'_odd : (c / 3) % 2 ≠ 0 := by omega
  have hsc := (collatz_tshift_scaling_homomorphism 3 (c / 3) (by decide) hc'_odd d (x / 3)).1
  rw [hc_eq, hx_eq, hcyc] at hsc
  omega

-- ---- Universal q-Adic Exclusion for ALL Generalized (qx + 1) Maps (odd q ≥ 3) ----

private theorem fc_tmul_even (q x : Int) (h : x % 2 = 0) : TMul q x = x / 2 := by
  unfold TMul; simp [h]

private theorem fc_tmul_odd (q x : Int) (h : x % 2 ≠ 0) : TMul q x = (q * x + 1) / 2 := by
  unfold TMul
  have hb : (x % 2 == 0) = false := by
    cases hbeq : (x % 2 == 0)
    · rfl
    · exfalso; exact h (beq_iff_eq.mp hbeq)
  simp [hb]

private theorem fc_tmul_exact_intercept_law (q : Int) (hq : q % 2 ≠ 0) (d : Nat) (x : Int) :
    (2 : Int) ^ d * iter (TMul q) d x =
      q ^ (oddCount (TMul q) d x) * x + wordInterceptMul q (parityWord (TMul q) d x) := by
  induction d generalizing x with
  | zero => simp [iter, oddCount, parityWord, wordOddCount, wordInterceptMul]
  | succ d ih =>
    have hrec := ih (TMul q x)
    by_cases hx : x % 2 = 0
    · have hpb : parityBit x = false := by unfold parityBit; simp [bne, hx]
      have hT : TMul q x = x / 2 := fc_tmul_even q x hx
      have h2T : 2 * TMul q x = x := by omega
      have hpw : parityWord (TMul q) (d + 1) x = false :: parityWord (TMul q) d (TMul q x) := by
        simp [parityWord, hpb]
      have hoc : oddCount (TMul q) (d + 1) x = oddCount (TMul q) d (TMul q x) := by
        unfold oddCount; rw [hpw]; simp [wordOddCount]
      rw [hoc, hpw, wordInterceptMul]
      show (2 : Int) ^ (d + 1) * iter (TMul q) d (TMul q x) = _
      rw [Int.pow_succ, Int.mul_comm ((2 : Int) ^ d) 2, Int.mul_assoc, hrec, Int.mul_add]
      have hmul : 2 * (q ^ oddCount (TMul q) d (TMul q x) * TMul q x) =
          q ^ oddCount (TMul q) d (TMul q x) * (2 * TMul q x) := by
        rw [Int.mul_left_comm]
      rw [hmul, h2T]
    · have hpb : parityBit x = true := by unfold parityBit; simp [bne]; omega
      have hT : TMul q x = (q * x + 1) / 2 := fc_tmul_odd q x hx
      have h2T : 2 * TMul q x = q * x + 1 := by
        have : (q * x + 1) % 2 = 0 := by
          have hq1 : q % 2 = 1 := by omega
          have hx1 : x % 2 = 1 := by omega
          have hmul : (q * x) % 2 = 1 := by rw [Int.mul_emod, hq1, hx1]; decide
          omega
        omega
      have hpw : parityWord (TMul q) (d + 1) x = true :: parityWord (TMul q) d (TMul q x) := by
        simp [parityWord, hpb]
      have hoc : oddCount (TMul q) (d + 1) x = oddCount (TMul q) d (TMul q x) + 1 := by
        unfold oddCount; rw [hpw]; simp [wordOddCount]; omega
      rw [hoc, hpw, wordInterceptMul]
      show (2 : Int) ^ (d + 1) * iter (TMul q) d (TMul q x) = _
      rw [Int.pow_succ, Int.mul_comm ((2 : Int) ^ d) 2, Int.mul_assoc, hrec, Int.mul_add]
      have hmul : 2 * (q ^ oddCount (TMul q) d (TMul q x) * TMul q x) =
          q ^ oddCount (TMul q) d (TMul q x) * (2 * TMul q x) := by
        rw [Int.mul_left_comm]
      rw [hmul, h2T, Int.mul_add, Int.mul_one, Int.pow_succ]
      have hc : q ^ oddCount (TMul q) d (TMul q x) * (q * x) =
          q ^ oddCount (TMul q) d (TMul q x) * q * x := by
        rw [← Int.mul_assoc]
      have ho_eq : wordOddCount (parityWord (TMul q) d (TMul q x)) = oddCount (TMul q) d (TMul q x) := rfl
      rw [hc, ho_eq]; omega

private theorem fc_wordInterceptMul_not_dvd_q (q : Int) (hq3 : 3 ≤ q) (hq : q % 2 ≠ 0)
    (w : List Bool) (ho : 1 ≤ wordOddCount w) :
    wordInterceptMul q w % q ≠ 0 := by
  induction w with
  | nil => simp [wordOddCount] at ho
  | cons b ws ih =>
    cases b with
    | false =>
      simp only [wordOddCount, Bool.false_eq_true, ↓reduceIte, Nat.zero_add] at ho
      have hih := ih ho
      simp only [wordInterceptMul]
      intro hdiv
      have h2r : (2 * wordInterceptMul q ws) % q = 0 := hdiv
      have ⟨k, hk⟩ := Int.dvd_of_emod_eq_zero h2r
      have hkq : k % 2 = 0 := by
        have hq1 : q % 2 = 1 := by omega
        have hm : (q * k) % 2 = 0 := by omega
        rw [Int.mul_emod, hq1, Int.one_mul] at hm
        omega
      have ha : wordInterceptMul q ws = q * (k / 2) := by
        have hk2 : k = 2 * (k / 2) := by omega
        have : 2 * wordInterceptMul q ws = 2 * (q * (k / 2)) := by
          calc 2 * wordInterceptMul q ws = q * k := hk
          _ = q * (2 * (k / 2)) := by rw [← hk2]
          _ = 2 * (q * (k / 2)) := by rw [Int.mul_left_comm]
        omega
      exact hih (Int.emod_eq_zero_of_dvd ⟨k / 2, ha⟩)
    | true =>
      by_cases hws : wordOddCount ws = 0
      · have h0 : wordInterceptMul q ws = 0 := by
          clear ih ho
          induction ws with
          | nil => rfl
          | cons c cs ihc =>
            cases c with
            | false =>
              simp only [wordOddCount, Bool.false_eq_true, ↓reduceIte, Nat.zero_add] at hws
              simp [wordInterceptMul, ihc hws]
            | true => simp [wordOddCount] at hws
        simp only [wordInterceptMul, hws, Int.pow_zero, h0, Int.mul_zero, Int.add_zero]
        rw [Int.emod_eq_of_lt (by omega) (by omega)]
        omega
      · have hih := ih (by omega)
        simp only [wordInterceptMul]
        obtain ⟨m, hm⟩ : ∃ m, wordOddCount ws = m + 1 := ⟨wordOddCount ws - 1, by omega⟩
        rw [hm, Int.pow_succ]
        have hqm : (q ^ m * q) % q = 0 := Int.emod_eq_zero_of_dvd ⟨q ^ m, Int.mul_comm _ _⟩
        intro hdiv
        have hsum : (q ^ m * q + 2 * wordInterceptMul q ws) % q = (2 * wordInterceptMul q ws) % q := by
          rw [Int.add_emod, hqm, Int.zero_add, Int.emod_emod]
        rw [hsum] at hdiv
        have ⟨k, hk⟩ := Int.dvd_of_emod_eq_zero hdiv
        have hkq : k % 2 = 0 := by
          have hq1 : q % 2 = 1 := by omega
          have hm2 : (q * k) % 2 = 0 := by omega
          rw [Int.mul_emod, hq1, Int.one_mul] at hm2
          omega
        have ha : wordInterceptMul q ws = q * (k / 2) := by
          have hk2 : k = 2 * (k / 2) := by omega
          have : 2 * wordInterceptMul q ws = 2 * (q * (k / 2)) := by
            calc 2 * wordInterceptMul q ws = q * k := hk
            _ = q * (2 * (k / 2)) := by rw [← hk2]
            _ = 2 * (q * (k / 2)) := by rw [Int.mul_left_comm]
          omega
        exact hih (Int.emod_eq_zero_of_dvd ⟨k / 2, ha⟩)

/-- **Universal `q`-Adic Cycle Exclusion for ALL Generalized `(qx + 1)` Maps (`q ≥ 3` odd).**
    Generalizes our 3-adic Collatz exclusion theorem to EVERY odd multiplier `q ≥ 3`:
    `2^d (TMul q)^d(x) = q^o x + c_q(w)`, `q ∤ c_q(w)` whenever `o ≥ 1`, and consequently NO
    multiple of `q` can EVER lie on any cycle of `TMul q` having at least one odd step. -/
public theorem collatz_qmul_universal_q_adic_exclusion (q : Int) (hq3 : 3 ≤ q) (hq : q % 2 ≠ 0)
    (d : Nat) (x : Int) (hcyc : iter (TMul q) d x = x) (ho : 1 ≤ oddCount (TMul q) d x) :
    x % q ≠ 0 := by
  have hlaw := fc_tmul_exact_intercept_law q hq d x
  rw [hcyc] at hlaw
  intro hx0
  have ⟨k, hk⟩ := Int.dvd_of_emod_eq_zero hx0
  have hnot := fc_wordInterceptMul_not_dvd_q q hq3 hq (parityWord (TMul q) d x) ho
  have hc_eq : wordInterceptMul q (parityWord (TMul q) d x) =
      q * (((2 : Int) ^ d - q ^ oddCount (TMul q) d x) * k) := by
    have h1 : ((2 : Int) ^ d - q ^ oddCount (TMul q) d x) * x =
        wordInterceptMul q (parityWord (TMul q) d x) := by
      rw [Int.sub_mul]; omega
    rw [← h1, hk]
    simp only [Int.mul_assoc, Int.mul_comm]
  exact hnot (Int.emod_eq_zero_of_dvd ⟨((2 : Int) ^ d - q ^ oddCount (TMul q) d x) * k, hc_eq⟩)

/-- **Constructive Disproof & Chiral Countermodel Atlas (`3x+5`, `3x+7`, `3x-1`, `5x+1`, `7x+1`).**
    Disproves naive cycle-uniqueness generalizations across both `(3x + c)` and `(qx + 1)` families
    by constructing explicit kernel-verified distinct positive cycles:
    - `3x + 5`: 4 distinct positive cycles (`1`, `5`, `19`, `23` of shortcut periods `3, 2, 5, 5`);
    - `3x + 7`: 2 distinct positive cycles (`5`, `7` of shortcut periods `4, 2`);
    - `3x - 1`: 3 distinct positive cycles (`1`, `5`, `17` of shortcut periods `1, 3, 11`);
    - `5x + 1`: 3 distinct positive cycles (`1`, `13`, `17` of shortcut periods `5, 7, 7`);
    - `7x + 1`: positive cycle `{1, 4, 2}` of shortcut period `3`. -/
public theorem collatz_generalized_chiral_countermodel_atlas :
    (iter (TShift 5) 3 1 = 1 ∧ iter (TShift 5) 2 5 = 5 ∧
      iter (TShift 5) 5 19 = 19 ∧ iter (TShift 5) 5 23 = 23) ∧
    (iter (TShift 7) 4 5 = 5 ∧ iter (TShift 7) 2 7 = 7) ∧
    (iter (TShift (-1)) 1 1 = 1 ∧ iter (TShift (-1)) 3 5 = 5 ∧ iter (TShift (-1)) 11 17 = 17) ∧
    (iter (TMul 5) 5 1 = 1 ∧ iter (TMul 5) 7 13 = 13 ∧ iter (TMul 5) 7 17 = 17) ∧
    (iter (TMul 7) 3 1 = 1) := by
  decide

end FormalAtlas
