# Statement Fidelity Audit — `FormalAtlas` (Lean 4.35.0, `v0.12.0`)

> **Purpose:** Machine-checked Lean proofs fail in the real world not because the kernel is wrong, but because a formal definition silently diverges from the mathematical literature (**representational mismatch**). This table maps every definition, headline theorem, non-vacuity witness, and adversarial refutation in [`FormalAtlas/Defs.lean`](FormalAtlas/Defs.lean), [`Challenge.lean`](Challenge.lean), [`NonVacuity.lean`](NonVacuity.lean), and [`Adversarial.lean`](Adversarial.lean) line-by-line to its primary mathematical source and exact epistemic boundary. Package compilation enforces `autoImplicit = false` in [`lakefile.toml`](lakefile.toml) on Lean 4.35.0 commit `eb6cafb7290e8bd5f2937522d8d804f58f02bafc`.

## 1. Trusted Definition Audit (`FormalAtlas/Defs.lean`, 120 LOC, Zero Mathlib)

| Lean Declaration | Informal Mathematical Object | Literature Anchor | Exactness / Fidelity Notes |
|---|---|---|---|
| `IsErdosStrausSol n x y z` | Positive integers $x,y,z > 0$ solving $\frac{4}{n} = \frac{1}{x} + \frac{1}{y} + \frac{1}{z}$ | Erdős (1950); Mordell (1967) | Exact denominator-cleared integer equation $4xyz = n(yz + xz + xy)$ with $x,y,z > 0$; equivalent over $\mathbb{Q}$ since $n,x,y,z > 0$. |
| `FarEnough m p q v` / `WithinDist m p q v` | Circular distance $\|(p/q)\cdot v\| \ge 1/m$ (resp. $\le 1/m$) on $\mathbb{R}/\mathbb{Z}$ | Wills (1967), Betke–Wills (1972), Cusick (1973) | Exact integer arithmetic via $r = (pv) \bmod q \in [0,q)$: $\min(r, q-r)/q \ge 1/m \iff q \le m r \land q \le m(q-r)$. Zero floating-point error. |
| `IsBrocardSol n m` | $n! + 1 = m^2$ over $\mathbb{N}$ | Brocard (1876), Ramanujan (1913) | Exact `Nat` equality `fact n + 1 = m * m`. |
| `IsPrime p` | Textbook prime: $p \ge 2 \land \forall d \mid p,\ d = 1 \lor d = p$ | Euclid (*Elements* VII, IX) | Literal divisibility definition over $\mathbb{N}$; computable `isPrimeBool` proved sound in `FormalAtlas/Primes.lean`. |
| `isqrt n`, `divSum n`, `IsPerfect n` | Exact floor square root $\lfloor\sqrt{n}\rfloor$, divisor sum $\sigma(n) = \sum_{d \mid n} d$, and $\sigma(n) = 2n$ ($n > 0$) | Euclid (*Elements* IX.36), Euler (1747) | `isqrt` binary search with fuel `n` is **proved unconditionally exact** for all $n \in \mathbb{N}$ (`isqrt_spec`), and `divSum n` is proved equal to direct linear divisor sum `divSumLin n n` for ALL $n \in \mathbb{N}$ (`divSum_eq_divSumLin` in `PerfectNumbers.lean`). |
| `HasMonoTriangle c`, `HasColorTriangle c col`, `HasColorK4 c col` | Monochromatic $K_3$, color-`col` $K_3$, and color-`col` $K_4$ in a 2-coloring of $K_k$ | Ramsey (1930); Greenwood–Gleason (1955) | Strict ascending vertex tuples (`a < b < d` or `a < b < d < e` in `Fin k`) with all pairwise edges equal to `col`. |

## 2. Headline Theorem Fidelity & Non-Vacuity Audit (`Challenge.lean` ↔ `Solution.lean`, 38 Theorems across 7 Domains)

### Domain I: Collatz Conjecture — moved

The 68 Collatz headline theorems (`FormalAtlas/Collatz.lean`, `CollatzCycleBounds.lean`, `CollatzFrontierChain.lean`), their 21 witnesses and 23 adversarial refutations moved to [https://github.com/0thernes/collatz-conjecture](https://github.com/0thernes/collatz-conjecture) on 2026-12-08 (namespace `CollatzLean`); see its `lean/STATEMENT_FIDELITY.md`.

### Domain II: Erdős–Straus Conjecture (`FormalAtlas/ErdosStraus.lean`, 5 Theorems)

| # | Challenge Theorem | Mathematical Claim | Literature Anchor | Non-Vacuity / Adversarial Guard | Status |
|---|---|---|---|---|---|
| 42 | `thm_erdos_straus_mordell_840` | $\forall n \ge 2$ with $n \bmod 840 \notin \{1,121,169,289,361,529\}$, `HasErdosStraus n` | Mordell (1967), ch. 30 | `witness_erdos_straus_hypotheses`; `adv_erdos_straus_zero_denom_blocked`; `adv_erdos_straus_wrong_witness_refuted` | **Exact match (834/840 = 99.29%)** |
| 43 | `thm_erdos_straus_multiplicative_closure` | `HasErdosStraus m → 0 < k → HasErdosStraus (m * k)` | Erdős (1950); Mordell (1967) | Used to prove Theorem 42 | **Exact match** |
| 44 | `thm_erdos_straus_mordell_exceptions_small` | `HasErdosStraus n` for all 6 smallest exceptional squares $\{121,169,289,361,529,841\}$ | Mordell (1967) | Concrete prime-square resolutions | **Exact match** |
| 45 | `thm_erdos_straus_symmetry` | `IsErdosStrausSol n x y z → IsErdosStrausSol n y z x` | Elementary cyclic symmetry | Unconditional ($\forall n, x, y, z$) | **Exact match** |
| 46 | `thm_erdos_straus_all_le_30` | $\forall n,\ 2 \le n \le 30 \implies \mathrm{HasErdosStraus}\ n$ | Finite base-range verification | Covers all $n \in [2, 30]$ | **Exact match** |

### Domain III: Lonely Runner Conjecture (`FormalAtlas/LonelyRunner.lean`, 8 Theorems — Complete Through $n = 3$)

| # | Challenge Theorem | Mathematical Claim | Literature Anchor | Non-Vacuity / Adversarial Guard | Status |
|---|---|---|---|---|---|
| 47 | `thm_lonely_runner_sharpness_all_n` | $\forall n \ge 1, t = p/q$, speeds $\{1,\dots,n\}$ admit $i$ with $\|t\cdot i\| \le \frac{1}{n+1}$ | Wills (1967) sharpness | `witness_lonely_runner_concrete`; `adv_lonely_runner_strict_threshold_fails` | **Exact match (over $\mathbb{Q}$)** |
| 48 | `thm_lonely_runner_n1` | Lonely Runner holds for $n = 1$ (2 runners) | Wills (1967) | Explicit time $t = 1/(2v)$ | **Exact match** |
| 49 | `thm_lonely_runner_n2` | Lonely Runner holds for $n = 2$ (3 runners) | Wills (1967) | `witness_lonely_runner_concrete` ($v_1=3, v_2=10, t=1/6$) | **Exact match** |
| 50 | `thm_lonely_runner_speed_scaling` | `FarEnough m p q v → FarEnough m p (q * k) (v * k)` ($q, k > 0$) | Standard GCD reduction | `adv_lonely_runner_bad_time_refuted` | **Exact match** |
| 51 | `thm_lonely_runner_period_shift` | `FarEnough m p q v → FarEnough m (p + q) q v` ($q > 0$) | $\mathbb{R}/\mathbb{Z}$ periodicity | Unconditional ($\forall m, p, q > 0, v$) | **Exact match** |
| 52 | `thm_lonely_runner_neg_time` | `FarEnough m p q v → FarEnough m (-p) q v` ($q > 0$) | Time-reversal symmetry | Unconditional ($\forall m, p, q > 0, v$) | **Exact match** |
| 53 | `thm_lonely_runner_n3_nondiv4` | $n=3$ (4 runners): $\forall v_1, v_2, v_3$ with $4 \nmid v_i$, $t = 1/4$ achieves gap $\ge 1/4$ | 27 of 64 speed-triple residue classes mod 4 (no speed divisible by 4), witness $t = 1/4$ | `witness_lonely_runner_n3_concrete` ($v = (1, 2, 3), t = 1/4$) | **Exact match** |
| 54 | `thm_lonely_runner_n3` | **Complete $n = 3$ (4 runners):** $\forall v_1, v_2, v_3 > 0,\ \exists t = p/q,\ \min_i \|t v_i\| \ge 1/4$ | Betke–Wills (1972); Cusick (1973) | `witness_lonely_runner_n3_div4` ($v=(3,5,60), t=61/480$) | **Exact match (complete for ALL positive triples)** |

### Domain IV: Brocard's Problem (`FormalAtlas/Brocard.lean`, 7 Theorems)

| # | Challenge Theorem | Mathematical Claim | Literature Anchor | Non-Vacuity / Adversarial Guard | Status |
|---|---|---|---|---|---|
| 55 | `thm_brocard_brown_solutions` | $(4,5), (5,11), (7,71)$ solve $n!+1 = m^2$ | Brocard (1876), Ramanujan (1913) | Concrete Brown pairs | **Exact match** |
| 56 | `thm_brocard_exhaustive_le_12` | Sole solutions for $n \le 12$ are $(4,5), (5,11), (7,71)$ | Finite exhaustion | `witness_brocard_non_solution` ($6!+1 = 721$) | **Exact match** |
| 57 | `thm_brocard_mod4_ge_4` | $\forall n \ge 4,\ (n! + 1) \equiv 1 \pmod 4$ | Elementary modular constraint | Forces $m$ odd for $n \ge 4$ | **Exact match** |
| 58 | `thm_brocard_exhaustive_le_15` | Sole solutions for $n \le 15$ are $(4,5), (5,11), (7,71)$ | Finite exhaustion | `adv_brocard_false_candidates_refuted` | **Exact match** |
| 59 | `thm_brocard_not_div3_ge_3` | $\forall n \ge 3,\ (n! + 1) \equiv 1 \pmod 3$ | Elementary modular constraint | Excludes $3 \mid m$ for $n \ge 3$ | **Exact match** |
| 60 | `thm_brocard_mod10_ge_5` | $\forall n \ge 5,\ (n! + 1) \equiv 1 \pmod{10}$ | Elementary decimal-digit invariant | Forces $m \equiv \pm 1 \pmod{10}$ for $n \ge 5$ | **Exact match** |
| 61 | `thm_brocard_exhaustive_le_20` | Sole solutions for $n \le 20$ are $(4,5), (5,11), (7,71)$ ($20!+1 = 2.43\times 10^{18}$) | Finite exhaustion (square bracketing) | `adv_brocard_false_candidates_refuted` ($n \in \{6,8,13,16\}$) | **Exact match** |

### Domain V: Primes & Twin Prime Conjecture (`FormalAtlas/Primes.lean`, 4 Theorems)

| # | Challenge Theorem | Mathematical Claim | Literature Anchor | Non-Vacuity / Adversarial Guard | Status |
|---|---|---|---|---|---|
| 62 | `thm_euclid_infinitely_many_primes` | $\forall N,\ \exists p > N,\ \mathrm{IsPrime}(p)$ | Euclid (*Elements* IX.20) | `adv_non_primes_refuted` ($0, 1, 9$) | **Exact match** |
| 63 | `thm_arbitrary_prime_gaps` | $\forall k \ge 1,\ \exists m \ge 2,\ \forall i < k,\ \neg\mathrm{IsPrime}(m+i)$ | Elementary $(k+1)! + 2$ construction | Unconditional ($\forall k \ge 1$) | **Exact match** |
| 64 | `thm_prime_odd_ge_3` | $\forall p \ge 3,\ \mathrm{IsPrime}(p) \implies p \equiv 1 \pmod 2$ | Elementary prime parity | `adv_non_primes_refuted` | **Exact match** |
| 65 | `thm_twin_prime_mod6` | $\forall p \ge 4,\ \mathrm{IsPrime}(p) \land \mathrm{IsPrime}(p+2) \implies p \equiv 5 \pmod 6$ | Elementary modular rigidity | `witness_twin_primes_concrete`; `adv_twin_prime_mod6_needs_ge_4` | **Exact match** |

### Domain VI: Goldbach's Conjecture (`FormalAtlas/Goldbach.lean`, 3 Theorems)

| # | Challenge Theorem | Mathematical Claim | Literature Anchor | Non-Vacuity / Adversarial Guard | Status |
|---|---|---|---|---|---|
| 66 | `thm_goldbach_even_le_100` | Every even $4 \le n \le 100$ is a sum of two certified primes | Goldbach (1742) finite verification | `witness_goldbach_100` ($100 = 3 + 97$) | **Exact match** |
| 67 | `thm_goldbach_odd_binary_obstruction` | Any odd $n = p + q$ with $p, q$ prime satisfies $p = 2 \lor q = 2$ | Elementary parity obstruction | Paired with Theorem 68 | **Exact match** |
| 68 | `thm_goldbach_binary_fails_at_11` | $\neg \exists p, q,\ \mathrm{IsPrime}(p) \land \mathrm{IsPrime}(q) \land p + q = 11$ | Why Goldbach requires even $n$ | `adv_goldbach_requires_even` | **Exact match** |

### Domain VII: Odd Perfect Numbers & Mersenne Primes (`FormalAtlas/PerfectNumbers.lean`, 7 Theorems — Complete Euclid–Euler + Euler $2p \mid (q-1)$)

| # | Challenge Theorem | Mathematical Claim | Literature Anchor | Non-Vacuity / Adversarial Guard | Status |
|---|---|---|---|---|---|
| 69 | `thm_mersenne_exponent_prime` | $\forall n \ge 2,\ \mathrm{IsPrime}(2^n - 1) \implies \mathrm{IsPrime}(n)$ | Cataldi / Mersenne (1644) | `witness_mersenne_31`; `adv_mersenne_converse_false` ($2^{11}-1 = 23\times 89$) | **Exact match** |
| 70 | `thm_perfect_numbers_first_four` | $6, 28, 496, 8128$ are all perfect ($\sigma(n) = 2n$) | Euclid / Nicomachus | `adv_non_perfect_refuted` ($12, 15$) | **Exact match** |
| 71 | `thm_no_odd_perfect_le_100` | $\forall n \le 100,\ n \equiv 1 \pmod 2 \implies \neg\mathrm{IsPerfect}(n)$ | Finite odd-perfect exclusion | Exhaustive kernel check $1 \le n \le 100$ | **Exact match** |
| 72 | `thm_euclid_even_perfect` | $\forall p \ge 2,\ \mathrm{IsPrime}(2^p - 1) \implies \mathrm{IsPerfect}(2^{p-1}(2^p - 1))$ | Euclid (*Elements* IX.36) | `witness_euclid_perfect_28` | **Exact match (all $p \ge 2$)** |
| 73 | `thm_euler_even_perfect_converse` | $\forall n,\ 2 \mid n \land \mathrm{IsPerfect}(n) \implies \exists p \ge 2,\ \mathrm{IsPrime}(2^p - 1) \land n = 2^{p-1}(2^p - 1)$ | Euler (1747) even-perfect converse | `adv_even_non_mersenne_not_perfect` ($8 \cdot 15 = 120$ refuted via converse) | **Exact match (all even $n$)** |
| 74 | `thm_euclid_euler_even_perfect_iff` | $\forall n,\ 2 \mid n \implies (\mathrm{IsPerfect}(n) \iff \exists p \ge 2,\ \mathrm{IsPrime}(2^p - 1) \land n = 2^{p-1}(2^p - 1))$ | Complete Euclid–Euler Theorem | Biconditional combining Euclid IX.36 + Euler 1747 | **Exact match (complete iff)** |
| 75 | `thm_mersenne_prime_divisor_congruence` | $\forall p, q,\ \mathrm{IsPrime}(p) \land p \ge 3 \land \mathrm{IsPrime}(q) \land q \mid (2^p - 1) \implies 2p \mid (q - 1)$ | Euler (1750) Mersenne prime divisor theorem | `witness_mersenne_divisor_23_of_M11` ($23 \mid 2^{11}-1,\ 22 \mid 22$); proved via Fermat's Little Theorem + Euclidean exponent descent | **Exact match (all odd primes $p$)** |

### Domain VIII: Ramsey Theory — Exact $R(3,3) = 6$ and $R(3,4) = 9$ (`FormalAtlas/Ramsey.lean`, 4 Theorems)

| # | Challenge Theorem | Mathematical Claim | Literature Anchor | Non-Vacuity / Adversarial Guard | Status |
|---|---|---|---|---|---|
| 76 | `thm_ramsey_R33_upper` | Every 2-coloring of $K_6$ contains a monochromatic triangle | Ramsey (1930); Greenwood–Gleason (1955) | Exact $K_6$ pigeonhole upper bound $R(3,3) \le 6$ | **Exact match** |
| 77 | `thm_ramsey_R33_lower` | Explicit symmetric $C_5$ coloring of $K_5$ has zero monochromatic triangles | Greenwood–Gleason (1955) | `adv_ramsey_R33_not_le_5` — establishes exact $R(3,3) = 6$ | **Exact match** |
| 78 | `thm_ramsey_R34_upper` | Every symmetric 2-coloring of $K_9$ has a red $K_3$ or a blue $K_4$ | Greenwood–Gleason (1955) | Handshaking Lemma ($9 \times 3 = 27$ odd) — proves $R(3,4) \le 9$ | **Exact match** |
| 79 | `thm_ramsey_R34_lower` | Explicit symmetric circulant $C_8(1,4,7)$ coloring of $K_8$ has no red $K_3$ and no blue $K_4$ | Greenwood–Gleason (1955) | `adv_ramsey_R34_not_le_8` — establishes exact $R(3,4) = 9$ | **Exact match** |

## 3. Explicitly NOT Proved (Hard Epistemic Boundary)

- **Collatz Conjecture (`OPEN`):** No Collatz declarations remain in this atlas; the partial results and their non-claims are in [https://github.com/0thernes/collatz-conjecture](https://github.com/0thernes/collatz-conjecture).
- **Erdős–Straus Conjecture (`OPEN` / `active-progress`):** The six quadratic-residue classes $\{1, 121, 169, 289, 361, 529\} \pmod{840}$ remain uncovered for general primes; the full conjecture is NOT proved.
- **Lonely Runner Conjecture (`active-progress`):** Complete proofs through $n \le 3$ (2, 3, and 4 runners — classical: Betke–Wills 1972; Cusick 1973), global sharpness (all $n$), and the symmetry group are formalized here; not formalized here for $n \ge 4$; proved in the literature for up to 13 runners in recent preprints (`arXiv:2509.14111`, `arXiv:2511.22427`, `arXiv:2604.23906`); open in general.
- **Brocard's Problem (`OPEN`):** Only $n \le 20$ and mod-3/4/10 constraints are proved here; finiteness for all $n$ remains OPEN.
- **Twin Prime Conjecture (`active-progress`):** Infinitely many primes, arbitrary prime gaps, and mod-6 rigidity are classical; infinitely many twin primes remains OPEN.
- **Goldbach's Conjecture (`OPEN`):** Only even $4 \le n \le 100$ and the odd binary obstruction are proved here; Goldbach for all even $n \ge 4$ remains OPEN.
- **Odd Perfect Numbers & Infinitude of Mersenne Primes (`OPEN`):** Complete Euclid–Euler characterization of even perfect numbers, Euler's $2p \mid (q - 1)$ Mersenne divisor congruence, Mersenne exponent necessity, $\{6, 28, 496, 8128\}$, and odd-perfect exclusion $n \le 100$ are proved here; existence of odd perfect numbers and infinitude of Mersenne primes remain OPEN.
- **Ramsey Theory (`OPEN`):** Exact $R(3,3) = 6$ and $R(3,4) = 9$ are classical; $R(5,5)$ and diagonal asymptotics remain OPEN.

## 4. Exact Verbatim `#print axioms` Output (`VerifyAxioms.lean`, Lean 4.35.0)

Every one of the **61 audited declarations** (38 headline theorems, 10 non-vacuity witnesses, 13 adversarial false-variant refutations) depends strictly on subsets of `{propext, Classical.choice, Quot.sound}` (**11 declarations require zero axioms; 47 are choice-free**):

```text
'FormalAtlas.Challenge.thm_erdos_straus_mordell_840' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Challenge.thm_erdos_straus_multiplicative_closure' depends on axioms: [propext]
'FormalAtlas.Challenge.thm_erdos_straus_mordell_exceptions_small' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Challenge.thm_erdos_straus_symmetry' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Challenge.thm_erdos_straus_all_le_30' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Challenge.thm_lonely_runner_sharpness_all_n' depends on axioms: [propext, Classical.choice, Quot.sound]
'FormalAtlas.Challenge.thm_lonely_runner_n1' depends on axioms: [propext, Classical.choice, Quot.sound]
'FormalAtlas.Challenge.thm_lonely_runner_n2' depends on axioms: [propext, Classical.choice, Quot.sound]
'FormalAtlas.Challenge.thm_lonely_runner_speed_scaling' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Challenge.thm_lonely_runner_period_shift' depends on axioms: [propext]
'FormalAtlas.Challenge.thm_lonely_runner_neg_time' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Challenge.thm_lonely_runner_n3_nondiv4' depends on axioms: [propext, Classical.choice, Quot.sound]
'FormalAtlas.Challenge.thm_lonely_runner_n3' depends on axioms: [propext, Classical.choice, Quot.sound]
'FormalAtlas.Challenge.thm_brocard_brown_solutions' does not depend on any axioms
'FormalAtlas.Challenge.thm_brocard_exhaustive_le_12' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Challenge.thm_brocard_mod4_ge_4' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Challenge.thm_brocard_exhaustive_le_15' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Challenge.thm_brocard_not_div3_ge_3' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Challenge.thm_brocard_mod10_ge_5' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Challenge.thm_brocard_exhaustive_le_20' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Challenge.thm_euclid_infinitely_many_primes' depends on axioms: [propext, Classical.choice, Quot.sound]
'FormalAtlas.Challenge.thm_arbitrary_prime_gaps' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Challenge.thm_prime_odd_ge_3' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Challenge.thm_twin_prime_mod6' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Challenge.thm_goldbach_even_le_100' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Challenge.thm_goldbach_odd_binary_obstruction' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Challenge.thm_goldbach_binary_fails_at_11' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Challenge.thm_mersenne_exponent_prime' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Challenge.thm_perfect_numbers_first_four' does not depend on any axioms
'FormalAtlas.Challenge.thm_no_odd_perfect_le_100' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Challenge.thm_euclid_even_perfect' depends on axioms: [propext, Classical.choice, Quot.sound]
'FormalAtlas.Challenge.thm_euler_even_perfect_converse' depends on axioms: [propext, Classical.choice, Quot.sound]
'FormalAtlas.Challenge.thm_euclid_euler_even_perfect_iff' depends on axioms: [propext, Classical.choice, Quot.sound]
'FormalAtlas.Challenge.thm_mersenne_prime_divisor_congruence' depends on axioms: [propext, Classical.choice, Quot.sound]
'FormalAtlas.Challenge.thm_ramsey_R33_upper' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Challenge.thm_ramsey_R33_lower' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Challenge.thm_ramsey_R34_upper' depends on axioms: [propext, Classical.choice, Quot.sound]
'FormalAtlas.Challenge.thm_ramsey_R34_lower' depends on axioms: [propext, Quot.sound]
'FormalAtlas.NonVacuity.witness_erdos_straus_hypotheses' does not depend on any axioms
'FormalAtlas.NonVacuity.witness_lonely_runner_concrete' does not depend on any axioms
'FormalAtlas.NonVacuity.witness_brocard_non_solution' does not depend on any axioms
'FormalAtlas.NonVacuity.witness_twin_primes_concrete' depends on axioms: [propext, Quot.sound]
'FormalAtlas.NonVacuity.witness_goldbach_100' depends on axioms: [propext, Quot.sound]
'FormalAtlas.NonVacuity.witness_mersenne_31' depends on axioms: [propext, Quot.sound]
'FormalAtlas.NonVacuity.witness_lonely_runner_n3_concrete' does not depend on any axioms
'FormalAtlas.NonVacuity.witness_lonely_runner_n3_div4' does not depend on any axioms
'FormalAtlas.NonVacuity.witness_euclid_perfect_28' depends on axioms: [propext, Classical.choice, Quot.sound]
'FormalAtlas.NonVacuity.witness_mersenne_divisor_23_of_M11' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Adversarial.adv_erdos_straus_zero_denom_blocked' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Adversarial.adv_erdos_straus_wrong_witness_refuted' does not depend on any axioms
'FormalAtlas.Adversarial.adv_lonely_runner_strict_threshold_fails' depends on axioms: [propext, Classical.choice, Quot.sound]
'FormalAtlas.Adversarial.adv_lonely_runner_bad_time_refuted' does not depend on any axioms
'FormalAtlas.Adversarial.adv_brocard_false_candidates_refuted' does not depend on any axioms
'FormalAtlas.Adversarial.adv_non_primes_refuted' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Adversarial.adv_mersenne_converse_false' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Adversarial.adv_non_perfect_refuted' does not depend on any axioms
'FormalAtlas.Adversarial.adv_twin_prime_mod6_needs_ge_4' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Adversarial.adv_ramsey_R33_not_le_5' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Adversarial.adv_goldbach_requires_even' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Adversarial.adv_ramsey_R34_not_le_8' depends on axioms: [propext, Quot.sound]
'FormalAtlas.Adversarial.adv_even_non_mersenne_not_perfect' depends on axioms: [propext, Classical.choice, Quot.sound]
```

## 5. Multi-Kernel Replay Verdict (6/6 Independent Kernels + Live Negative Rejection)

**Recorded for `v0.12.0`, before the Collatz move:** all 106 challenge/solution theorem signatures, 31 non-vacuity witnesses, and 36 adversarial refutations (**173 declarations total**, including the 112 Collatz declarations now in https://github.com/0thernes/collatz-conjecture) passed all six independent Lean 4.35.0 kernels. The remaining 61 declarations are a subset; the six-kernel replay has not been re-run since the move (2026-12-08). The original verdict: (full replay log in [`six_kernel_audit.txt`](six_kernel_audit.txt), plus `bubblewrap`-sandboxed `lake check --paranoid`, `lake comparator --config comparator.json --paranoid`, and live negative kernel rejection via `scripts/test_lean_negative.py` in Ubuntu GitHub Actions CI):
1. `lean` (C++ reference kernel, `autoImplicit = false`, commit `eb6cafb7`) — **ACCEPT (0 proof-module warnings)**
2. `leanchecker-paranoid --fresh` — **ACCEPT**
3. `lean4lean --import` (Lean-in-Lean verified kernel; `4,809 / 2,106 / 3,228` cone declarations) — **ACCEPT**
4. `nanoda_bin` (Rust independent kernel, strict `{propext, Classical.choice, Quot.sound}` whitelist; zero `sorryAx` even declared in minimal proof cones) — **ACCEPT**
5. `con-leche --verified` (verified Lean kernel; `4,812 / 2,109 / 3,231` cone declarations) — **ACCEPT**
6. `con-ron --verified` (Rust arena checker; `4,812 / 2,109 / 3,231` cone declarations) — **ACCEPT**
7. `scripts/test_lean_negative.py` (live negative kernel & axiom-gate test) — **PASS (3/3)**: actively rejects false Brocard `6!+1 = 27^2`, false Lonely Runner `1/9 >= 1/3`, and `sorry`-tampered `sorryAx` probes.
