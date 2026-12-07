module

-- SPDX-License-Identifier: MIT

/-!
# FormalAtlas.Defs — Minimal Trusted Definitions

Pure Lean 4 definitions (no Mathlib dependency) for the eight open-problem
structural cores formalized in The Unsolved Mathematics Atlas (`v0.12.0`):
  1. Collatz Conjecture & 3n-1 Sibling Control
  2. Erdős–Straus Conjecture (4/n = 1/x + 1/y + 1/z)
  3. Lonely Runner Conjecture (exact rational circular distance)
  4. Brocard's Problem (n! + 1 = m²)
  5. Prime Infinitude, Prime Gaps & Twin Primes (`IsPrime`)
  6. Goldbach's Conjecture (binary prime sums)
  7. Odd Perfect Numbers & Mersenne Primes (`divSum`, `IsPerfect`)
  8. Ramsey Theory (`HasMonoTriangle`, `HasColorTriangle`, `HasColorK4` on `K_k`)

Every definition is intentionally elementary and `@[expose]`d so a mathematician
can audit statement fidelity against the published literature in under two minutes.
-/

namespace FormalAtlas

-- ============================================================================
-- 1. Collatz shortcut map T and sibling 3n-1 shortcut map TMinus
-- ============================================================================

/-- Shortcut Collatz map on `Int`: `x / 2` if even, `(3x + 1) / 2` if odd. -/
@[expose] public def T (x : Int) : Int :=
  if x % 2 == 0 then x / 2 else (3 * x + 1) / 2

/-- Sibling `3n - 1` shortcut map on `Int`: `x / 2` if even, `(3x - 1) / 2` if odd. -/
@[expose] public def TMinus (x : Int) : Int :=
  if x % 2 == 0 then x / 2 else (3 * x - 1) / 2

/-- `d`-fold iteration of a map `f : Int → Int`. -/
@[expose] public def iter (f : Int → Int) : Nat → Int → Int
  | 0, x => x
  | d + 1, x => iter f d (f x)

/-- Parity bit of an integer: `false` (0) if even, `true` (1) if odd. -/
@[expose] public def parityBit (x : Int) : Bool :=
  x % 2 != 0

/-- Length-`d` parity word of `x` under `f`: bit `i` is `parityBit (iter f i x)`. -/
@[expose] public def parityWord (f : Int → Int) : Nat → Int → List Bool
  | 0, _ => []
  | d + 1, x => parityBit x :: parityWord f d (f x)

/-- Count of odd steps (`true` bits) in a parity word. -/
@[expose] public def wordOddCount : List Bool → Nat
  | [] => 0
  | b :: bs => (if b then 1 else 0) + wordOddCount bs

/-- Number of odd steps in the first `d` iterates of `x` under `f`. -/
@[expose] public def oddCount (f : Int → Int) (d : Nat) (x : Int) : Nat :=
  wordOddCount (parityWord f d x)

/-- Exact affine intercept `c(w)` for a parity word `w` under `T`:
    satisfies `2^|w| · T^|w|(x) = 3^(wordOddCount w) · x + wordIntercept w`. -/
@[expose] public def wordIntercept : List Bool → Int
  | [] => 0
  | false :: ws => 2 * wordIntercept ws
  | true :: ws => (3 : Int) ^ (wordOddCount ws) + 2 * wordIntercept ws

/-! ### Orbit products (v0.11.0, Eliahou-style cycle bounds) -/

/-- Product of the odd elements among the first `d` iterates `x, T x, …, T^{d-1} x`. -/
@[expose] public def oddOrbitProd : Nat → Int → Int
  | 0, _ => 1
  | d + 1, x => (if parityBit x then x else 1) * oddOrbitProd d (T x)

/-- Product of `3 x_i + 1` over the odd elements among the first `d` iterates. -/
@[expose] public def oddOrbitLiftProd : Nat → Int → Int
  | 0, _ => 1
  | d + 1, x => (if parityBit x then 3 * x + 1 else 1) * oddOrbitLiftProd d (T x)

/-- Product of the even elements among the first `d` iterates. -/
@[expose] public def evenOrbitProd : Nat → Int → Int
  | 0, _ => 1
  | d + 1, x => (if parityBit x then 1 else x) * evenOrbitProd d (T x)

/-- Product of all of the first `d` iterates. -/
@[expose] public def orbitProd : Nat → Int → Int
  | 0, _ => 1
  | d + 1, x => x * orbitProd d (T x)

/-- Rotate a parity word one step left: `b :: ws ↦ ws ++ [b]`. -/
@[expose] public def rotateWord : List Bool → List Bool
  | [] => []
  | b :: ws => ws ++ [b]

/-- `k`-fold rotation of a parity word. -/
@[expose] public def rotateWordN : Nat → List Bool → List Bool
  | 0, w => w
  | k + 1, w => rotateWordN k (rotateWord w)

/-- `i`-th bit of the infinite periodic extension `w^∞` (`false` fallback if `w = []`). -/
@[expose] public def periodicBit (w : List Bool) (i : Nat) : Bool :=
  w.getD (i % w.length) false

/-- Length-`k` slice of the infinite periodic word `w^∞` starting at offset `start`. -/
@[expose] public def periodicPrefixFrom (w : List Bool) (start : Nat) : Nat → List Bool
  | 0 => []
  | k + 1 => periodicBit w start :: periodicPrefixFrom w (start + 1) k

/-- Length-`k` prefix of the infinite periodic parity word `w^∞`. -/
@[expose] public def periodicPrefix (w : List Bool) (k : Nat) : List Bool :=
  periodicPrefixFrom w 0 k

/-- Exact cleared-denominator periodic spine denominator `D(w) = 2^|w| - 3^(o(w))`
    (strictly odd whenever `|w| ≥ 1`). -/
@[expose] public def spineDenom (w : List Bool) : Int :=
  (2 : Int) ^ w.length - (3 : Int) ^ (wordOddCount w)

/-- Zero-workspace reversible catalytic register evaluation of the Collatz cylinder affine law:
    borrows an arbitrary pre-filled catalyst `cat`, accumulates `T^d(2^d q + r)` into `acc`,
    and uncomputes `cat` identically back to its initial value. -/
@[expose] public def catCollatzStep (d : Nat) (q r acc cat : Int) : Int × Int :=
  let c1 := cat + (3 : Int) ^ (oddCount T d r) * q
  let c2 := c1 + iter T d r
  let acc1 := acc + c2
  let acc2 := acc1 - cat
  let c3 := c2 - iter T d r
  let c4 := c3 - (3 : Int) ^ (oddCount T d r) * q
  (acc2, c4)

/-- Structurally recursive fuel-bounded base-3 digit sum helper. -/
@[expose] public def base3DigitSumAux : Nat → Nat → Nat
  | 0, _ => 0
  | fuel + 1, n => if n == 0 then 0 else n % 3 + base3DigitSumAux fuel (n / 3)

/-- Exact base-3 digit sum `s₃(n) = ∑_k (⌊n / 3^k⌋ mod 3)`. -/
@[expose] public def base3DigitSum (n : Nat) : Nat :=
  base3DigitSumAux n n

/-- Structurally recursive fuel-bounded sum of base-3 prefix parities `∑_{k ≥ 0} (⌊n / 3^k⌋ mod 2)`. -/
@[expose] public def base3PrefixParitiesAux : Nat → Nat → Nat
  | 0, _ => 0
  | fuel + 1, n => if n == 0 then 0 else n % 2 + base3PrefixParitiesAux fuel (n / 3)

/-- Exact base-3 halving-carry transducer weight `R₃(n) = ∑_{k ≥ 1} (⌊n / 3^k⌋ mod 2)`. -/
@[expose] public def base3OddPrefixes (n : Nat) : Nat :=
  base3PrefixParitiesAux n (n / 3)

/-- Sum of a natural observable `g : Nat → Nat` along the first `d` iterates of `f : Int → Int`. -/
@[expose] public def orbitSumNat (g : Nat → Nat) (f : Int → Int) : Nat → Int → Nat
  | 0, _ => 0
  | d + 1, x => g x.toNat + orbitSumNat g f d (f x)

/-! ### Collatz Frontier Chain definitions (v0.12.0, Operation Ouroboros) -/

/-- Generalized `3x + c` shortcut map on `Int`: `x / 2` if even, `(3x + c) / 2` if odd.
    Recovers `T` at `c = 1` and `TMinus` at `c = -1`. -/
@[expose] public def TShift (c x : Int) : Int :=
  if x % 2 == 0 then x / 2 else (3 * x + c) / 2

/-- Generalized `qx + 1` shortcut map on `Int`: `x / 2` if even, `(q * x + 1) / 2` if odd.
    Recovers `T` at `q = 3`. -/
@[expose] public def TMul (q x : Int) : Int :=
  if x % 2 == 0 then x / 2 else (q * x + 1) / 2

/-- Exact affine intercept `c_q(w)` for a parity word `w` under `TMul q`:
    satisfies `2^|w| · (TMul q)^|w|(x) = q^(wordOddCount w) · x + wordInterceptMul q w`. -/
@[expose] public def wordInterceptMul (q : Int) : List Bool → Int
  | [] => 0
  | false :: ws => 2 * wordInterceptMul q ws
  | true :: ws => q ^ (wordOddCount ws) + 2 * wordInterceptMul q ws

/-- Negation involution on residues modulo `M`: `u ↦ (-u) mod M`. -/
@[expose] public def mirrorMod (M u : Int) : Int :=
  (-u) % M

/-- Exact parity-labeled directed transition edge in the quotient automaton `G_c(M)` on `ℤ/Mℤ`:
    there exists an integer witness `x ≡ u (mod M)` with parity bit `b` whose `TShift c` image
    satisfies `TShift c x ≡ v (mod M)`. -/
@[expose] public def QuotEdge (c M : Int) (b : Bool) (u v : Int) : Prop :=
  0 ≤ u ∧ u < M ∧ 0 ≤ v ∧ v < M ∧
  ∃ x : Int, x % M = u ∧ parityBit x = b ∧ TShift c x % M = v

/-- Parity-labeled directed walk in the quotient automaton `G_c(M)` from `u` to `v`. -/
@[expose] public def QuotWalk (c M : Int) : List Bool → Int → Int → Prop
  | [], u, v => 0 ≤ u ∧ u < M ∧ u = v
  | b :: bs, u, v => ∃ w : Int, QuotEdge c M b u w ∧ QuotWalk c M bs w v

/-- Fixed-point dyadic scale `S = 2^160` for exact rational-bracket certification of `2^p / 3^q`. -/
@[expose] public def bracketScale : Nat :=
  1461501637330902918203684832716283019655932542976

/-- Cleared-denominator 160-bit rational bracket `L / 2^160 < 2^p / 3^q < U / 2^160`. -/
@[expose] public def HasLog23Bracket (p q L U : Nat) : Prop :=
  L * 3 ^ q < bracketScale * 2 ^ p ∧ bracketScale * 2 ^ p < U * 3 ^ q

/-- Explicit 2-circuit parity word `1^{o1} 0^{e1} 1^{o2} 0^{e2}` (Simons–de Weger 2005). -/
@[expose] public def twoCircuitWord (o1 e1 o2 e2 : Nat) : List Bool :=
  List.replicate o1 true ++ List.replicate e1 false ++
  List.replicate o2 true ++ List.replicate e2 false

/-- Structurally recursive fuel-bounded 2-adic valuation helper for `n : Nat`. -/
@[expose] public def v2Aux : Nat → Nat → Nat
  | 0, _ => 0
  | fuel + 1, n => if n == 0 || n % 2 != 0 then 0 else 1 + v2Aux fuel (n / 2)

/-- Exact 2-adic valuation `v₂(n)` for positive `n : Nat` (0 when `n = 0`). -/
@[expose] public def v2Nat (n : Nat) : Nat :=
  v2Aux n n

/-- Accelerated Syracuse map on odd positive integers: `S(x) = (3x + 1) / 2^{v₂(3x + 1)}`. -/
@[expose] public def syracuseStep (x : Nat) : Nat :=
  (3 * x + 1) / (2 ^ v2Nat (3 * x + 1))

/-- `k`-fold iteration of the accelerated Syracuse map `S`. -/
@[expose] public def syracuseIter : Nat → Nat → Nat
  | 0, x => x
  | k + 1, x => syracuseIter k (syracuseStep x)

/-- Cumulative 2-adic valuation cocycle `V_k(x) = ∑_{j < k} v₂(3 S^j(x) + 1)`. -/
@[expose] public def syracuseCocycle : Nat → Nat → Nat
  | 0, _ => 0
  | k + 1, x => v2Nat (3 * x + 1) + syracuseCocycle k (syracuseStep x)

-- ============================================================================
-- 2. Erdős–Straus Conjecture (exact denominator-cleared form)
-- ============================================================================

/-- Exact positive-integer witness for `4 / n = 1 / x + 1 / y + 1 / z`. -/
@[expose] public def IsErdosStrausSol (n x y z : Nat) : Prop :=
  0 < x ∧ 0 < y ∧ 0 < z ∧ 4 * x * y * z = n * (y * z + x * z + x * y)

/-- `n` admits an Erdős–Straus Egyptian-fraction decomposition. -/
@[expose] public def HasErdosStraus (n : Nat) : Prop :=
  ∃ x y z : Nat, IsErdosStrausSol n x y z

-- ============================================================================
-- 3. Lonely Runner Conjecture (exact rational circular distance)
-- ============================================================================

/-- Exact integer test that `‖ (p / q) · v ‖ ≥ 1 / m`, where `‖u‖ = min_{k∈ℤ} |u - k|`
    is distance to the nearest integer. -/
@[expose] public def FarEnough (m p q v : Int) : Prop :=
  let r := (p * v) % q
  q ≤ m * r ∧ q ≤ m * (q - r)

/-- Exact integer test that `‖ (p / q) · v ‖ ≤ 1 / m`. -/
@[expose] public def WithinDist (m p q v : Int) : Prop :=
  let r := (p * v) % q
  m * r ≤ q ∨ m * (q - r) ≤ q

-- ============================================================================
-- 4. Brocard's Problem (n! + 1 = m²)
-- ============================================================================

/-- Standard factorial `n!`. -/
@[expose] public def fact : Nat → Nat
  | 0 => 1
  | n + 1 => (n + 1) * fact n

/-- `(n, m)` is a Brown-number solution to Brocard's equation `n! + 1 = m²`. -/
@[expose] public def IsBrocardSol (n m : Nat) : Prop :=
  fact n + 1 = m * m

-- ============================================================================
-- 5. Primality, Divisors, Perfect Numbers & Graph Ramsey Colorings
-- ============================================================================

/-- Textbook primality: `p ≥ 2` and its only natural divisors are `1` and `p`. -/
@[expose] public def IsPrime (p : Nat) : Prop :=
  2 ≤ p ∧ ∀ d : Nat, d ∣ p → d = 1 ∨ d = p

/-- Structurally recursive binary-search integer square root `⌊√n⌋`, exact for all `n : Nat`. -/
@[expose] public def isqrtAux (n lo hi : Nat) : Nat → Nat
  | 0 => lo
  | fuel + 1 =>
    if hi ≤ lo + 1 then lo
    else
      let mid := (lo + hi) / 2
      if mid * mid ≤ n then isqrtAux n mid hi fuel
      else isqrtAux n lo mid fuel

@[expose] public def isqrt (n : Nat) : Nat :=
  if n == 0 then 0 else isqrtAux n 1 (n + 1) n

/-- Sum of all positive divisors `σ(n) = ∑_{d ∣ n} d`, computed over divisor pairs
    `1 ≤ d ≤ ⌊√n⌋` (`d` and `n / d`, counting `d` once when `d * d = n`). -/
@[expose] public def divSumPairs (n : Nat) : Nat → Nat
  | 0 => 0
  | d + 1 =>
    let k := d + 1
    let contrib :=
      if n % k == 0 then
        if k * k == n then k else k + n / k
      else 0
    contrib + divSumPairs n d

@[expose] public def divSum (n : Nat) : Nat :=
  divSumPairs n (isqrt n)

/-- Textbook perfect number: `n > 0` and `σ(n) = 2n`. -/
@[expose] public def IsPerfect (n : Nat) : Prop :=
  0 < n ∧ divSum n = 2 * n

/-- A 2-coloring `c : Fin k → Fin k → Bool` of `K_k` contains a monochromatic triangle. -/
@[expose] public def HasMonoTriangle {k : Nat} (c : Fin k → Fin k → Bool) : Prop :=
  ∃ a b d : Fin k, a.val < b.val ∧ b.val < d.val ∧ c a b = c b d ∧ c a b = c a d

/-- A 2-coloring `c` of `K_k` contains a triangle (`K_3`) of specific color `col`. -/
@[expose] public def HasColorTriangle {k : Nat} (c : Fin k → Fin k → Bool) (col : Bool) : Prop :=
  ∃ a b d : Fin k, a.val < b.val ∧ b.val < d.val ∧
    c a b = col ∧ c b d = col ∧ c a d = col

/-- A 2-coloring `c` of `K_k` contains a monochromatic `K_4` of specific color `col`. -/
@[expose] public def HasColorK4 {k : Nat} (c : Fin k → Fin k → Bool) (col : Bool) : Prop :=
  ∃ a b d e : Fin k, a.val < b.val ∧ b.val < d.val ∧ d.val < e.val ∧
    c a b = col ∧ c a d = col ∧ c a e = col ∧
    c b d = col ∧ c b e = col ∧ c d e = col

end FormalAtlas
