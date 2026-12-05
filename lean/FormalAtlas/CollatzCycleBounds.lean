module

-- SPDX-License-Identifier: MIT
public import FormalAtlas.Defs
public import FormalAtlas.Collatz

/-!
# FormalAtlas.CollatzCycleBounds — Eliahou-Style Odd-Step Lower Bound for Collatz Cycles

Kernel-checked, zero-Mathlib, zero-`sorry`, zero-`native_decide` pipeline:

  1. `collatz_cycle_product_identity` — for every positive cycle `T^d(x) = x`,
     `2^d · ∏_{odd steps} x_i = ∏_{odd steps} (3 x_i + 1)` (exact integer identity).
  2. `collatz_cycle_ratio_sandwich` — if every odd element of the cycle is `≥ L ≥ 1`, then
     `3^o < 2^d` and `2^d · L^o ≤ (3L + 1)^o` (cleared-denominator Eliahou sandwich
     `o·log₂3 < d ≤ o·log₂(3 + 1/L)`).
  3. `collatz_descent_verified_le_2pow18` — every integer `3 ≤ n ≤ 2^18` has an iterate `T^j(n) < n`
     with `j ≥ 1` (finite stopping-time verification, checked by the Lean kernel via
     `decide +kernel`: GMP-accelerated kernel `Nat` arithmetic, no `native_decide`, no
     `Lean.ofReduceBool`).
  4. `collatz_nontrivial_cycle_elements_gt_2pow18` — every element of a nontrivial positive cycle
     exceeds `2^18`.
  5. `collatz_nontrivial_cycle_odd_steps_ge_971` — every nontrivial positive cycle of the shortcut map
     has at least `971` odd steps and period `d ≥ 1539`.

Method: Eliahou (1993) style reduction (product identity + finite verification bound +
exhaustive check of the rational approximation window); the numerical bound is far weaker than the
published state of the art and is stated only because it is now kernel-checked.

Explicit non-claim: proves NO part of the Collatz Conjecture (status: OPEN). Nontrivial cycles are
not excluded; only cycles with fewer than 971 odd steps are.
-/

namespace FormalAtlas

-- ============================================================================
-- 0. Basic iteration lemmas
-- ============================================================================

theorem cb_iter_add (f : Int → Int) (a b : Nat) (x : Int) :
    iter f (a + b) x = iter f b (iter f a x) := by
  induction a generalizing x with
  | zero => simp [iter]
  | succ a ih =>
    have h : a + 1 + b = (a + b) + 1 := by omega
    rw [h]
    show iter f (a + b) (f x) = iter f b (iter f a (f x))
    exact ih (f x)

theorem cb_iter_succ_right (f : Int → Int) (d : Nat) (x : Int) :
    iter f (d + 1) x = f (iter f d x) := by
  rw [cb_iter_add]; rfl

theorem cb_T_even (x : Int) (h : x % 2 = 0) : T x = x / 2 := by
  unfold T; simp [h]

theorem cb_T_odd (x : Int) (h : x % 2 ≠ 0) : T x = (3 * x + 1) / 2 := by
  unfold T
  have hb : (x % 2 == 0) = false := by
    cases hbeq : (x % 2 == 0)
    · rfl
    · exfalso; exact h (beq_iff_eq.mp hbeq)
  simp [hb]

theorem cb_parityBit_true (x : Int) (h : parityBit x = true) : x % 2 ≠ 0 := by
  unfold parityBit at h; simpa [bne] using h

theorem cb_parityBit_false (x : Int) (h : parityBit x = false) : x % 2 = 0 := by
  unfold parityBit at h; simpa [bne] using h

theorem cb_T_step_twice (x : Int) :
    2 * T x = if parityBit x then 3 * x + 1 else x := by
  cases hb : parityBit x
  · have := cb_parityBit_false x hb; rw [cb_T_even x this]; simp; omega
  · have := cb_parityBit_true x hb; rw [cb_T_odd x this]; simp; omega

theorem cb_T_pos (x : Int) (hx : 0 < x) : 0 < T x := by
  by_cases h : x % 2 = 0
  · rw [cb_T_even x h]; omega
  · rw [cb_T_odd x h]; omega

theorem cb_iter_T_pos (j : Nat) (x : Int) (hx : 0 < x) : 0 < iter T j x := by
  induction j generalizing x with
  | zero => exact hx
  | succ j ih => exact ih (T x) (cb_T_pos x hx)

theorem cb_iter_cycle_mul (d k : Nat) (x : Int) (hcyc : iter T d x = x) :
    iter T (d * k) x = x := by
  induction k with
  | zero => rfl
  | succ k ih =>
    rw [Nat.mul_succ, cb_iter_add, ih, hcyc]

/-- Every iterate of a cycle element lies on the same cycle. -/
theorem cb_iter_on_cycle (d i : Nat) (x : Int) (hcyc : iter T d x = x) :
    iter T d (iter T i x) = iter T i x := by
  rw [← cb_iter_add, Nat.add_comm, cb_iter_add, hcyc]

/-- The cycle start is reachable from any of its iterates. -/
theorem cb_cycle_reach_back (d i : Nat) (x : Int) (hd : 1 ≤ d) (hcyc : iter T d x = x) :
    ∃ m : Nat, iter T m (iter T i x) = x := by
  refine ⟨d * (i + 1) - i, ?_⟩
  have hle : i ≤ d * (i + 1) := by
    have : 1 * (i + 1) ≤ d * (i + 1) := Nat.mul_le_mul_right _ hd
    omega
  rw [← cb_iter_add]
  have : i + (d * (i + 1) - i) = d * (i + 1) := by omega
  rw [this, cb_iter_cycle_mul d (i + 1) x hcyc]

theorem cb_trivial_orbit (m : Nat) (y : Int) (hy : y = 1 ∨ y = 2) :
    iter T m y = 1 ∨ iter T m y = 2 := by
  have hk : m = 2 * (m / 2) ∨ m = 2 * (m / 2) + 1 := by omega
  have h := collatz_trivial_cycle_orbit (m / 2)
  rcases hy with rfl | rfl <;> rcases hk with hk | hk <;> rw [hk]
  · exact Or.inl h.1
  · exact Or.inr h.2.1
  · exact Or.inr h.2.2.1
  · exact Or.inl h.2.2.2

-- ============================================================================
-- 1. Orbit products and the exact cycle product identity
-- ============================================================================

theorem cb_oddCount_succ (d : Nat) (x : Int) :
    oddCount T (d + 1) x = (if parityBit x then 1 else 0) + oddCount T d (T x) := by
  simp [oddCount, parityWord, wordOddCount]

theorem cb_orbitProd_split (d : Nat) (x : Int) :
    orbitProd d x = evenOrbitProd d x * oddOrbitProd d x := by
  induction d generalizing x with
  | zero => rfl
  | succ d ih =>
    simp only [orbitProd, evenOrbitProd, oddOrbitProd, ih (T x)]
    cases parityBit x <;> simp [Int.mul_assoc, Int.mul_left_comm]

theorem cb_orbitProd_snoc (d : Nat) (x : Int) :
    orbitProd (d + 1) x = orbitProd d x * iter T d x := by
  induction d generalizing x with
  | zero => simp [orbitProd, iter]
  | succ d ih =>
    show x * orbitProd (d + 1) (T x) = x * orbitProd d (T x) * iter T d (T x)
    rw [ih (T x), Int.mul_assoc]

theorem cb_shift_product (d : Nat) (x : Int) :
    (2 : Int) ^ d * orbitProd d (T x) = evenOrbitProd d x * oddOrbitLiftProd d x := by
  induction d generalizing x with
  | zero => simp [orbitProd, evenOrbitProd, oddOrbitLiftProd]
  | succ d ih =>
    have h2 := cb_T_step_twice x
    show (2 : Int) ^ (d + 1) * (T x * orbitProd d (T (T x))) =
      ((if parityBit x then 1 else x) * evenOrbitProd d (T x)) *
      ((if parityBit x then 3 * x + 1 else 1) * oddOrbitLiftProd d (T x))
    have e : (2 : Int) ^ (d + 1) * (T x * orbitProd d (T (T x))) =
        (2 * T x) * ((2 : Int) ^ d * orbitProd d (T (T x))) := by
      rw [Int.pow_succ]; simp only [Int.mul_assoc, Int.mul_comm, Int.mul_left_comm]
    rw [e, ih (T x), h2]
    cases parityBit x <;> simp [Int.mul_assoc, Int.mul_comm, Int.mul_left_comm]

theorem cb_orbit_nonzero (d : Nat) (x : Int) (hx : 0 < x) :
    0 < orbitProd d x ∧ 0 < evenOrbitProd d x ∧ 0 < oddOrbitProd d x := by
  induction d generalizing x with
  | zero => simp [orbitProd, evenOrbitProd, oddOrbitProd]
  | succ d ih =>
    have ⟨h1, h2, h3⟩ := ih (T x) (cb_T_pos x hx)
    refine ⟨Int.mul_pos hx h1, ?_, ?_⟩
    · simp only [evenOrbitProd]; cases parityBit x <;> simp <;> first | exact h2 | exact Int.mul_pos hx h2
    · simp only [oddOrbitProd]; cases parityBit x <;> simp <;> first | exact h3 | exact Int.mul_pos hx h3

/-- **Exact Cycle Product Identity.** For every positive Collatz cycle `T^d(x) = x`,
    `2^d · ∏_{odd i<d} T^i(x) = ∏_{odd i<d} (3 T^i(x) + 1)`. -/
public theorem collatz_cycle_product_identity (d : Nat) (x : Int)
    (hx : 0 < x) (hcyc : iter T d x = x) :
    (2 : Int) ^ d * oddOrbitProd d x = oddOrbitLiftProd d x := by
  have hshift := cb_shift_product d x
  -- orbitProd d (T x) = orbitProd d x on a cycle
  have hsame : orbitProd d (T x) = orbitProd d x := by
    have h1 : orbitProd (d + 1) x = x * orbitProd d (T x) := rfl
    rw [cb_orbitProd_snoc, hcyc] at h1
    have : x * orbitProd d (T x) = x * orbitProd d x := by rw [← h1, Int.mul_comm]
    exact Int.eq_of_mul_eq_mul_left (by omega) this
  rw [hsame, cb_orbitProd_split] at hshift
  have ⟨_, hE, _⟩ := cb_orbit_nonzero d x hx
  have : evenOrbitProd d x * ((2 : Int) ^ d * oddOrbitProd d x) =
      evenOrbitProd d x * oddOrbitLiftProd d x := by
    rw [← hshift]; simp only [Int.mul_assoc, Int.mul_comm, Int.mul_left_comm]
  exact Int.eq_of_mul_eq_mul_left (by omega) this

-- ============================================================================
-- 2. Cleared-denominator ratio sandwich
-- ============================================================================

theorem cb_lift_pos (k : Nat) (y : Int) (hy : 0 < y) : 0 < oddOrbitLiftProd k y := by
  induction k generalizing y with
  | zero => simp [oddOrbitLiftProd]
  | succ k ihk =>
    simp only [oddOrbitLiftProd]
    have := ihk (T y) (cb_T_pos y hy)
    cases parityBit y
    · simpa using this
    · simp only [ite_true]; exact Int.mul_pos (by omega) this

theorem cb_lift_bound (L : Int) (hL : 1 ≤ L) (d : Nat) (x : Int) (hx : 0 < x)
    (hodd : ∀ i, i < d → parityBit (iter T i x) = true → L ≤ iter T i x) :
    oddOrbitLiftProd d x * L ^ (oddCount T d x) ≤
      (3 * L + 1) ^ (oddCount T d x) * oddOrbitProd d x := by
  induction d generalizing x with
  | zero => simp [oddOrbitLiftProd, oddOrbitProd, oddCount, parityWord, wordOddCount]
  | succ d ih =>
    have hih := ih (T x) (cb_T_pos x hx) (fun i hi hb => hodd (i + 1) (by omega) hb)
    have ⟨_, _, hA⟩ := cb_orbit_nonzero d (T x) (cb_T_pos x hx)
    rw [cb_oddCount_succ]
    simp only [oddOrbitLiftProd, oddOrbitProd]
    cases hb : parityBit x
    · simpa using hih
    · have hLx : L ≤ x := hodd 0 (by omega) (by simpa [iter] using hb)
      simp only [ite_true]
      rw [Nat.add_comm 1, Int.pow_succ, Int.pow_succ]
      have hkey : (3 * x + 1) * L ≤ (3 * L + 1) * x := by
        have e1 : (3 * x + 1) * L = 3 * (x * L) + L := by
          rw [Int.add_mul, Int.mul_assoc, Int.one_mul]
        have e2 : (3 * L + 1) * x = 3 * (x * L) + x := by
          rw [Int.add_mul, Int.mul_assoc, Int.one_mul, Int.mul_comm L x]
        rw [e1, e2]; omega
      have hBnn : 0 ≤ oddOrbitLiftProd d (T x) * L ^ oddCount T d (T x) := by
        have : 0 ≤ L ^ oddCount T d (T x) := Int.pow_nonneg (by omega)
        have hB : 0 ≤ oddOrbitLiftProd d (T x) := Int.le_of_lt (cb_lift_pos d (T x) (cb_T_pos x hx))
        exact Int.mul_nonneg hB this
      calc (3 * x + 1) * oddOrbitLiftProd d (T x) * (L ^ oddCount T d (T x) * L)
          = ((3 * x + 1) * L) * (oddOrbitLiftProd d (T x) * L ^ oddCount T d (T x)) := by
            simp only [Int.mul_assoc, Int.mul_comm, Int.mul_left_comm]
        _ ≤ ((3 * L + 1) * x) * (oddOrbitLiftProd d (T x) * L ^ oddCount T d (T x)) :=
            Int.mul_le_mul_of_nonneg_right hkey hBnn
        _ ≤ ((3 * L + 1) * x) * ((3 * L + 1) ^ oddCount T d (T x) * oddOrbitProd d (T x)) :=
            Int.mul_le_mul_of_nonneg_left hih
              (Int.mul_nonneg (by omega) (by omega))
        _ = (3 * L + 1) ^ oddCount T d (T x) * (3 * L + 1) * (x * oddOrbitProd d (T x)) := by
            simp only [Int.mul_assoc, Int.mul_comm, Int.mul_left_comm]

/-- **Cleared-Denominator Eliahou Sandwich.** If `T^d(x) = x` with `d ≥ 1`, `x > 0`, and every odd
    element of the cycle is at least `L ≥ 1`, then with `o = oddCount T d x`:
    `3^o < 2^d` and `2^d · L^o ≤ (3L + 1)^o`. -/
public theorem collatz_cycle_ratio_sandwich (d : Nat) (x L : Int)
    (hd : 1 ≤ d) (hx : 0 < x) (hL : 1 ≤ L) (hcyc : iter T d x = x)
    (hodd : ∀ i, i < d → parityBit (iter T i x) = true → L ≤ iter T i x) :
    (3 : Int) ^ (oddCount T d x) < (2 : Int) ^ d ∧
    (2 : Int) ^ d * L ^ (oddCount T d x) ≤ (3 * L + 1) ^ (oddCount T d x) := by
  refine ⟨(collatz_positive_cycle_subcritical d x hd hx hcyc).1, ?_⟩
  have hid := collatz_cycle_product_identity d x hx hcyc
  have hb := cb_lift_bound L hL d x hx hodd
  have ⟨_, _, hA⟩ := cb_orbit_nonzero d x hx
  rw [← hid] at hb
  have : oddOrbitProd d x * ((2 : Int) ^ d * L ^ (oddCount T d x)) ≤
      oddOrbitProd d x * (3 * L + 1) ^ (oddCount T d x) := by
    have e1 : (2 : Int) ^ d * oddOrbitProd d x * L ^ oddCount T d x =
        oddOrbitProd d x * ((2 : Int) ^ d * L ^ (oddCount T d x)) := by
      simp only [Int.mul_assoc, Int.mul_comm, Int.mul_left_comm]
    rw [← e1, Int.mul_comm (oddOrbitProd d x)]; exact hb
  exact Int.le_of_mul_le_mul_left this hA

-- ============================================================================
-- 3. Finite stopping-time verification below 2^18 (kernel `decide`)
-- ============================================================================

/-- Shortcut Collatz map on `Nat` (computational mirror of `T`). -/
@[expose] public def collatzNatT (n : Nat) : Nat := if n % 2 = 0 then n / 2 else (3 * n + 1) / 2

/-- `true` iff some iterate `collatzNatT^j(y)`, `1 ≤ j ≤ fuel`, falls strictly below `n`. -/
@[expose] public def descendsWithin : Nat → Nat → Nat → Bool
  | 0, _, _ => false
  | f + 1, n, y => if collatzNatT y < n then true else descendsWithin f n (collatzNatT y)

/-- Checks `descendsWithin 1000 (4s+3) (4s+3)` for `s = s₀, …, s₀ + c - 1`. -/
@[expose] public def descentChunkCheck : Nat → Nat → Bool
  | _, 0 => true
  | s, c + 1 => descendsWithin 1000 (4 * s + 3) (4 * s + 3) && descentChunkCheck (s + 1) c

theorem cb_T_natCast (n : Nat) : T (n : Int) = ((collatzNatT n : Nat) : Int) := by
  unfold T collatzNatT
  by_cases h : n % 2 = 0
  · have : (n : Int) % 2 = 0 := by omega
    simp [h, this] <;> omega
  · have : ((n : Int) % 2 == 0) = false := by
      cases hb : ((n : Int) % 2 == 0)
      · rfl
      · exfalso; have := beq_iff_eq.mp hb; omega
    simp [h, this] <;> omega

theorem cb_descendsWithin_sound (f n y : Nat) (h : descendsWithin f n y = true) :
    ∃ j, 1 ≤ j ∧ iter T j (y : Int) < (n : Int) := by
  induction f generalizing y with
  | zero => simp [descendsWithin] at h
  | succ f ih =>
    simp only [descendsWithin] at h
    by_cases hlt : collatzNatT y < n
    · exact ⟨1, by omega, by show T (y : Int) < n; rw [cb_T_natCast]; omega⟩
    · simp only [hlt, ite_false] at h
      have ⟨j, _, hj⟩ := ih (collatzNatT y) h
      refine ⟨j + 1, by omega, ?_⟩
      show iter T j (T (y : Int)) < n
      rw [cb_T_natCast]; exact hj

theorem cb_chunk_sound (s c : Nat) (h : descentChunkCheck s c = true) :
    ∀ t, s ≤ t → t < s + c → descendsWithin 1000 (4 * t + 3) (4 * t + 3) = true := by
  induction c generalizing s with
  | zero => intro t h1 h2; omega
  | succ c ih =>
    simp only [descentChunkCheck, Bool.and_eq_true] at h
    intro t h1 h2
    by_cases ht : t = s
    · subst ht; exact h.1
    · exact ih (s + 1) h.2 t (by omega) (by omega)

theorem cb_chunk0 : descentChunkCheck 0 16384 = true := by decide +kernel
theorem cb_chunk1 : descentChunkCheck 16384 16384 = true := by decide +kernel
theorem cb_chunk2 : descentChunkCheck 32768 16384 = true := by decide +kernel
theorem cb_chunk3 : descentChunkCheck 49152 16384 = true := by decide +kernel

/-- **Finite Stopping-Time Verification to `2^18`.** Every integer `3 ≤ n ≤ 2^18 = 262144` has an
    iterate `T^j(n) < n` with `j ≥ 1` (kernel-checked; residues `n ≡ 3 (mod 4)` by `decide +kernel`,
    the other residues by direct algebra). -/
public theorem collatz_descent_verified_le_2pow18 (n : Int) (h3 : 3 ≤ n) (hn : n ≤ 262144) :
    ∃ j, 1 ≤ j ∧ iter T j n < n := by
  by_cases he : n % 2 = 0
  · refine ⟨1, by omega, ?_⟩
    show T n < n
    unfold T; simp [he]; omega
  · by_cases h1 : n % 4 = 1
    · refine ⟨2, by omega, ?_⟩
      show T (T n) < n
      have hT : T n = (3 * n + 1) / 2 := by
        unfold T
        have : (n % 2 == 0) = false := by
          cases hb : (n % 2 == 0)
          · rfl
          · exfalso; exact he (beq_iff_eq.mp hb)
        simp [this]
      have hev : ((3 * n + 1) / 2) % 2 = 0 := by omega
      rw [hT]; unfold T; simp [hev]; omega
    · have h3m : n % 4 = 3 := by omega
      obtain ⟨t, ht⟩ : ∃ t : Nat, n = 4 * (t : Int) + 3 := ⟨(n / 4).toNat, by omega⟩
      have htb : t < 65536 := by omega
      have hc : descendsWithin 1000 (4 * t + 3) (4 * t + 3) = true := by
        rcases (show t < 16384 ∨ (16384 ≤ t ∧ t < 32768) ∨ (32768 ≤ t ∧ t < 49152) ∨
            49152 ≤ t by omega) with h | h | h | h
        · exact cb_chunk_sound 0 16384 cb_chunk0 t (by omega) (by omega)
        · exact cb_chunk_sound 16384 16384 cb_chunk1 t h.1 (by omega)
        · exact cb_chunk_sound 32768 16384 cb_chunk2 t h.1 (by omega)
        · exact cb_chunk_sound 49152 16384 cb_chunk3 t h (by omega)
      have ⟨j, hj1, hj⟩ := cb_descendsWithin_sound 1000 (4 * t + 3) (4 * t + 3) hc
      refine ⟨j, hj1, ?_⟩
      have hcast : ((4 * t + 3 : Nat) : Int) = n := by omega
      rw [← hcast]; exact hj

-- ============================================================================
-- 4. Nontrivial positive cycles live entirely above 2^18
-- ============================================================================

theorem cb_small_cycle_element_trivial (n : Nat) :
    ∀ y : Int, y = n → 0 < y → y ≤ 262144 →
      (∃ d, 1 ≤ d ∧ iter T d y = y) → y = 1 ∨ y = 2 := by
  induction n using Nat.strongRecOn with
  | _ n ih =>
    intro y hyn hy hyB ⟨d, hd, hcyc⟩
    by_cases hsmall : y ≤ 2
    · omega
    · have ⟨j, _, hj⟩ := collatz_descent_verified_le_2pow18 y (by omega) hyB
      have hzpos := cb_iter_T_pos j y hy
      have hz : iter T j y = 1 ∨ iter T j y = 2 :=
        ih (iter T j y).toNat (by omega) (iter T j y) (by omega) hzpos (by omega)
          ⟨d, hd, cb_iter_on_cycle d j y hcyc⟩
      have ⟨m, hm⟩ := cb_cycle_reach_back d j y hd hcyc
      rw [← hm]; exact cb_trivial_orbit m _ hz

/-- **Nontrivial positive cycles lie above `2^18`.** If `T^d(x) = x` with `d ≥ 1`, `x > 0`, and
    `x ∉ {1, 2}`, then every iterate `T^i(x)` exceeds `262144`. -/
public theorem collatz_nontrivial_cycle_elements_gt_2pow18 (d : Nat) (x : Int)
    (hd : 1 ≤ d) (hx : 0 < x) (hcyc : iter T d x = x) (h1 : x ≠ 1) (h2 : x ≠ 2) :
    ∀ i, 262144 < iter T i x := by
  intro i
  by_cases hle : iter T i x ≤ 262144
  · exfalso
    have hy := cb_small_cycle_element_trivial (iter T i x).toNat (iter T i x)
      (by have := cb_iter_T_pos i x hx; omega) (cb_iter_T_pos i x hx) hle
      ⟨d, hd, cb_iter_on_cycle d i x hcyc⟩
    have ⟨m, hm⟩ := cb_cycle_reach_back d i x hd hcyc
    have := cb_trivial_orbit m _ hy
    rw [hm] at this; omega
  · omega

-- ============================================================================
-- 5. Exhaustive rational-window check and the odd-step lower bound
-- ============================================================================

/-- `true` iff for every `o < K`: `(3L+1)^o < 2^(log₂(3^o)+1) · L^o`, i.e. no admissible period
    `d` with `3^o < 2^d` satisfies the sandwich `2^d L^o ≤ (3L+1)^o`. -/
@[expose] public def windowCheck (L : Nat) : Nat → Bool
  | 0 => true
  | o + 1 => decide ((3 * L + 1) ^ o < 2 ^ (Nat.log2 (3 ^ o) + 1) * L ^ o) && windowCheck L o

theorem cb_window_sound (L K : Nat) (h : windowCheck L K = true) :
    ∀ o, o < K → (3 * L + 1) ^ o < 2 ^ (Nat.log2 (3 ^ o) + 1) * L ^ o := by
  induction K with
  | zero => intro o ho; omega
  | succ K ih =>
    simp only [windowCheck, Bool.and_eq_true, decide_eq_true_eq] at h
    intro o ho
    by_cases hoK : o = K
    · subst hoK; exact h.1
    · exact ih h.2 o (by omega)

theorem cb_window_971 : windowCheck 262145 971 = true := by decide +kernel

set_option exponentiation.threshold 2000 in
theorem cb_log2_3pow971 : Nat.log2 (3 ^ 971) = 1538 := by decide +kernel

theorem cb_nat_transfer (o d L : Nat) (h1 : (3 : Int) ^ o < (2 : Int) ^ d)
    (h2 : (2 : Int) ^ d * (L : Int) ^ o ≤ (3 * (L : Int) + 1) ^ o) :
    3 ^ o < 2 ^ d ∧ 2 ^ d * L ^ o ≤ (3 * L + 1) ^ o := by
  constructor
  · exact_mod_cast h1
  · exact_mod_cast h2

set_option exponentiation.threshold 2000 in
/-- **Odd-Step Lower Bound for Nontrivial Collatz Cycles.** Every positive cycle `T^d(x) = x`
    (`d ≥ 1`, `x > 0`, `x ∉ {1, 2}`) of the shortcut map has at least `971` odd steps and
    period `d ≥ 1539`. -/
public theorem collatz_nontrivial_cycle_odd_steps_ge_971 (d : Nat) (x : Int)
    (hd : 1 ≤ d) (hx : 0 < x) (hcyc : iter T d x = x) (h1 : x ≠ 1) (h2 : x ≠ 2) :
    971 ≤ oddCount T d x ∧ 1539 ≤ d := by
  have hgt := collatz_nontrivial_cycle_elements_gt_2pow18 d x hd hx hcyc h1 h2
  have ⟨hsub, hsand⟩ := collatz_cycle_ratio_sandwich d x ((262145 : Nat) : Int) hd hx
    (by omega) hcyc (fun i _ _ => by have := hgt i; omega)
  -- transfer to Nat
  have ⟨hsubN, hsandN⟩ := cb_nat_transfer (oddCount T d x) d 262145 hsub hsand
  have hlog : ∀ o, 3 ^ o < 2 ^ d → Nat.log2 (3 ^ o) + 1 ≤ d := by
    intro o ho
    have hle : 2 ^ Nat.log2 (3 ^ o) ≤ 3 ^ o := Nat.log2_self_le (Nat.pos_iff_ne_zero.mp (Nat.pow_pos (show 0 < 3 by omega)))
    have : 2 ^ Nat.log2 (3 ^ o) < 2 ^ d := Nat.lt_of_le_of_lt hle ho
    exact (Nat.pow_lt_pow_iff_right (by omega)).mp this
  have hodd : 971 ≤ oddCount T d x := by
    by_cases hlt : oddCount T d x < 971
    · exfalso
      have hw := cb_window_sound 262145 971 cb_window_971 (oddCount T d x) hlt
      have hd0 := hlog (oddCount T d x) hsubN
      have hp : 2 ^ (Nat.log2 (3 ^ oddCount T d x) + 1) ≤ 2 ^ d := Nat.pow_le_pow_right (by omega) hd0
      have : 2 ^ (Nat.log2 (3 ^ oddCount T d x) + 1) * 262145 ^ oddCount T d x ≤
          2 ^ d * 262145 ^ oddCount T d x := Nat.mul_le_mul_right _ hp
      omega
    · omega
  refine ⟨hodd, ?_⟩
  have h3 : 3 ^ 971 ≤ 3 ^ (oddCount T d x) := Nat.pow_le_pow_right (by omega) hodd
  have := hlog 971 (Nat.lt_of_le_of_lt h3 hsubN)
  rw [cb_log2_3pow971] at this
  exact this

-- ============================================================================
-- 6. Parametric form: any convergence-verification bound `B` (e.g. Barina 2025, `B = 2^71`)
-- ============================================================================

/-- **Verification-bound transfer.** If every `1 ≤ n ≤ B` reaches `1` (hypothesis `hver`, e.g. a
    published computer verification supplied as an explicit assumption), then every element of a
    nontrivial positive cycle exceeds `B`. -/
public theorem collatz_nontrivial_cycle_elements_gt_of_verified (B : Int)
    (hver : ∀ n : Int, 1 ≤ n → n ≤ B → ∃ k : Nat, iter T k n = 1)
    (d : Nat) (x : Int) (hd : 1 ≤ d) (hx : 0 < x) (hcyc : iter T d x = x)
    (h1 : x ≠ 1) (h2 : x ≠ 2) :
    ∀ i, B < iter T i x := by
  intro i
  by_cases hle : iter T i x ≤ B
  · exfalso
    have hpos := cb_iter_T_pos i x hx
    have ⟨k, hk⟩ := hver (iter T i x) (by omega) hle
    -- x is reachable from T^k(T^i x) = 1
    have ⟨m, hm⟩ := cb_cycle_reach_back d (i + k) x hd hcyc
    rw [cb_iter_add, hk] at hm
    have := cb_trivial_orbit m 1 (Or.inl rfl)
    rw [hm] at this; omega
  · omega

/-- **Conditional Eliahou sandwich.** Under a verification hypothesis up to `B ≥ 0`, every
    nontrivial positive cycle with `o` odd steps and period `d` satisfies
    `3^o < 2^d` and `2^d · (B+1)^o ≤ (3B + 4)^o`. -/
public theorem collatz_cycle_sandwich_of_verified (B : Int) (hB : 0 ≤ B)
    (hver : ∀ n : Int, 1 ≤ n → n ≤ B → ∃ k : Nat, iter T k n = 1)
    (d : Nat) (x : Int) (hd : 1 ≤ d) (hx : 0 < x) (hcyc : iter T d x = x)
    (h1 : x ≠ 1) (h2 : x ≠ 2) :
    (3 : Int) ^ (oddCount T d x) < (2 : Int) ^ d ∧
    (2 : Int) ^ d * (B + 1) ^ (oddCount T d x) ≤ (3 * B + 4) ^ (oddCount T d x) := by
  have hgt := collatz_nontrivial_cycle_elements_gt_of_verified B hver d x hd hx hcyc h1 h2
  have h := collatz_cycle_ratio_sandwich d x (B + 1) hd hx (by omega) hcyc
    (fun i _ _ => by have := hgt i; omega)
  have e : 3 * (B + 1) + 1 = 3 * B + 4 := by omega
  rw [e] at h
  exact h

end FormalAtlas
