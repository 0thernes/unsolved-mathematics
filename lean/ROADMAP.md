# Formalization Roadmap (`lean/ROADMAP.md`)

> **Status (`v0.12.0`, 2026-12-07; Collatz domain moved out 2026-12-08, 38 headline theorems / 61 audited declarations remain):** Phases 1, 2A, 2B, 3, 4, 5, and **6 (Operation Ouroboros)** are **complete and 6-kernel verified** in pure Lean 4.35.0 Core (`autoImplicit = false`, commit `eb6cafb7290e8bd5f2937522d8d804f58f02bafc`, zero Mathlib, zero `sorry`/`admit`/`native_decide`/custom `axiom` in all proof modules — `Challenge.lean` intentionally holds the 106 `sorry`-stated comparator specifications; axioms strictly within `{propext, Classical.choice, Quot.sound}`). **106 headline theorems + 31 non-vacuity witnesses + 36 adversarial false-variant refutations = 173 audited declarations across 8 open-problem domains** (18 zero-axiom, 58 choice-free), plus live negative kernel rejection (`scripts/test_lean_negative.py`). See [`STATEMENT_FIDELITY.md`](STATEMENT_FIDELITY.md), [`Challenge.lean`](Challenge.lean), [`Solution.lean`](Solution.lean), [`NonVacuity.lean`](NonVacuity.lean), [`Adversarial.lean`](Adversarial.lean), and [`VerifyAxioms.lean`](VerifyAxioms.lean).
>
> **Scope:** Trust infrastructure for The Unsolved Mathematics Atlas. This roadmap claims **no solution** to any open conjecture.

## Completed & 6-Kernel Verified (`v0.3.0` – `v0.12.0`)

### Domain I — Collatz (moved 2026-12-08)
Items 1–16 (68 headline theorems, v0.3.0–v0.12.0) moved with `FormalAtlas/Collatz.lean`, `CollatzCycleBounds.lean` and `CollatzFrontierChain.lean` to [https://github.com/0thernes/collatz-conjecture](https://github.com/0thernes/collatz-conjecture) (namespace `CollatzLean`). Their history stays in [`../CHANGELOG.md`](../CHANGELOG.md).

### Domains II–IV — Erdős–Straus, Complete Lonely Runner ($n \le 3$) & Brocard (`v0.3.0` – `v0.6.0`) — 20 Headline Theorems
12. [x] **Erdős–Straus Conjecture** ([`FormalAtlas/ErdosStraus.lean`](FormalAtlas/ErdosStraus.lean), 5 thms): Mordell mod-840 reduction (`834/840 = 99.286%`), multiplicative closure, 6 smallest exceptional squares, cyclic symmetry, and all $2 \le n \le 30$.
13. [x] **Lonely Runner Conjecture** ([`FormalAtlas/LonelyRunner.lean`](FormalAtlas/LonelyRunner.lean), 8 thms): All-$n$ rational sharpness $\delta \le 1/(n+1)$, base cases $n \in \{1, 2\}$, symmetry group (speed scaling, period shift, time reversal), non-div-4 family, and **complete constructive `thm_lonely_runner_n3` for ALL positive integer speed triples** (`v0.6.0`).
14. [x] **Brocard's Problem** ([`FormalAtlas/Brocard.lean`](FormalAtlas/Brocard.lean), 7 thms): Brown solutions `(4,5), (5,11), (7,71)`, mod-3/4/10 invariants, and exhaustive classification through $n \le 20$ ($20!+1 = 2{,}432{,}902{,}008{,}176{,}640{,}001$).

### Domains V–VIII — Primes/Twins, Goldbach, Complete Euclid–Euler / Mersenne & Ramsey $R(3,3)=6$, $R(3,4)=9$ (`v0.5.0` – `v0.7.0`) — 18 Headline Theorems
15. [x] **Primes & Twin Primes** ([`FormalAtlas/Primes.lean`](FormalAtlas/Primes.lean), 4 thms): Euclid's infinitude of primes, arbitrary prime gaps via $(k+1)!+2$, oddness of primes $\ge 3$, and twin-prime mod-6 rigidity ($p \equiv 5 \pmod 6$ for $p \ge 4$).
16. [x] **Goldbach's Conjecture** ([`FormalAtlas/Goldbach.lean`](FormalAtlas/Goldbach.lean), 3 thms): Exhaustive verified decomposition for all even $4 \le n \le 100$, odd binary prime-sum obstruction ($p=2 \lor q=2$), and binary Goldbach failure at $11$.
17. [x] **Odd Perfect Numbers & Mersenne Primes** ([`FormalAtlas/PerfectNumbers.lean`](FormalAtlas/PerfectNumbers.lean), 7 thms): Unconditionally exact `isqrt_spec` and `divSum_eq_divSumLin`, algebraic Mersenne exponent primality, $\{6, 28, 496, 8128\}$, odd-perfect exclusion $n \le 100$, **Euclid's Even Perfect Theorem** (`v0.6.0`), **Euler's 1747 Converse & Complete Euclid–Euler Biconditional Theorem** (`thm_euler_even_perfect_converse`, `thm_euclid_euler_even_perfect_iff`, `v0.7.0`), and **Euler's 1750 Mersenne Prime Divisor Congruence** (`thm_mersenne_prime_divisor_congruence`: $2p \mid q - 1$ via Fermat's Little Theorem, `v0.7.0`).
18. [x] **Ramsey Theory** ([`FormalAtlas/Ramsey.lean`](FormalAtlas/Ramsey.lean), 4 thms): Exact first-principles determinations of **$R(3,3) = 6$** and **$R(3,4) = 9$**.
19. [x] **Non-Vacuity, Adversarial & Live Negative Rejection Suites** ([`NonVacuity.lean`](NonVacuity.lean), [`Adversarial.lean`](Adversarial.lean), `scripts/test_lean_negative.py`): 31 concrete witnesses + 36 false-variant refutations + 3 live negative kernel/axiom-gate rejections guarding every domain.

## Planned Next Targets (`v0.13.0+`)

1. [ ] **Baker-style unconditional $m$-circuit lower bounds ($m \ge 2$):** extend our `v0.12.0` 160-bit dyadic convergent tower (which already yields conditional Bařina $2^{71}$ $o \ge 72.057\text{B}$, predictive $2^{72}$ $o \ge 137.528\text{B}$, and unconditional 1-circuit $d+o \ge 2.302\text{T}$) to unconditional $m \ge 2$ circuits via Laurent–Mignotte–Nesterenko linear forms in two logarithms.
2. [ ] **Lonely Runner $n = 4$** constructive proof and **Ramsey $R(3,5) = 14$ / $R(4,4) = 18$** (Paley graph $P_{17}$ lower bound) in pure Lean Core.
3. [ ] **Odd Perfect Number Euler Structure Theorem:** prove Euler's $N = p^\alpha m^2$ ($p \equiv \alpha \equiv 1 \pmod 4$) structural constraint for any odd perfect number in pure Lean Core.
4. [ ] **Optional Mathlib bridge package (`lean-mathlib/`):** Separate opt-in Lean sub-package (keeping `lean/` zero-Mathlib) for analytic/geometric definitions (Riemann $\zeta$ zero-free regions, Kakeya Besicovitch sets, Navier–Stokes scaling invariance).

## Non-Goals

- No formal proof of Collatz, Erdős–Straus, uniform Lonely Runner, Brocard finiteness, Twin Primes, Goldbach, Odd Perfect Numbers, Mersenne Infinitude, or higher Ramsey numbers is implied.
- No infinite regeneration theorem is formalized.
- No stochastic or fitted-model heuristic counts as proof.

## Artifact Requirements (Enforced in CI)

Every formal artifact in `lean/` must ship with:
- Strict `autoImplicit = false` in `lakefile.toml` and tracked `lake-manifest.json` with zero `.lean` symlinks;
- Isolated theorem specification in `Challenge.lean` matching `comparator.json` ($\le 1{,}000$ lines, $\le 100$ KiB, `module` header);
- Zero-`sorry`, zero-`admit`, zero-`native_decide`, zero-custom-`axiom`, zero-`implemented_by`/`@[extern]`/`@[csimp]` proof in `Solution.lean`;
- Concrete non-vacuity witnesses in `NonVacuity.lean`, adversarial refutations in `Adversarial.lean`, and live negative kernel rejection via `scripts/test_lean_negative.py`;
- `#print axioms` audit in `VerifyAxioms.lean` strictly within `{propext, Classical.choice, Quot.sound}` and mirrored verbatim in `README.md` (`scripts/check_readme_axioms.py`);
- Definition-by-definition correspondence in `STATEMENT_FIDELITY.md`;
- Full `bwrap`-sandboxed 6-kernel replay (`lake check --paranoid` + `lake comparator --config comparator.json --paranoid`).
