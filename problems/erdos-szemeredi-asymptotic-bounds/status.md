# Status & Frontier — Erdős Problem 142 (Asymptotic Density of $k$-AP-Free Sets)

_Where the problem stands and what a resolution would require._

**Overall status: `active-progress` (OPEN; \$10,000 Erdős Prize unclaimed).**

## What is known (through November 2026)

- **Case $k = 3$:** Behrend (1946; refined by Elkin 2010 / Green–Wolf 2010 / O'Bryant 2011; EHPS natural-log constant $2.220$, base-2 constant $2.667$) gives $r_3(N) \ge N \exp(-(2.220 + o(1)) \sqrt{\log N})$. On the upper-bound side, Kelley–Meka (2023, `arXiv:2302.05537`) and Bloom–Sisask (2023, `arXiv:2302.07211`, exponent $1/9$) were **superseded by Raghavan (2026, `arXiv:2603.27045v3`)**, proving $r_3(N) \le N \exp(-c (\log N / \log\log N)^{1/6})$ (Kıral 2026, Zenodo `24643030`, claims removal of the $\log\log N$ loss — AI-generated, unverified). Writing the defect $G_3(N) = \log(N / r_3(N))$, the unconditional **window** is
  $$1/6 \le \liminf_{N \to \infty} \frac{\log G_3(N)}{\log\log N} \le \limsup_{N \to \infty} \frac{\log G_3(N)}{\log\log N} \le 1/2,$$
  which does not even guarantee that a single limiting exponent exists — let alone pin down an asymptotic formula for $r_3(N)$.
- **Case $k = 4$:** Green and Tao (2017) proved $r_4(N) \ll N / (\log N)^{c}$ (breaking Gowers's doubly logarithmic barrier for $k=4$), still exponentially far from Rankin's lower bound $N \exp(-c (\log N)^{1/2})$ (for general $k \ge 3$, Rankin–O'Bryant gives $N \exp(-c_k (\log N)^{1/\lceil\log_2 k\rceil})$).
- **General $k \ge 5$:** Leng, Sah, and Sawhney (2024, `arXiv:2402.17995`) proved the strongest human-refereed bound $r_k(N) \le N \exp(-(\log\log N)^{c_k})$. In September 2026, OpenAI (`openai/math`) released an AI-generated 198-page preprint claiming $r_k(N) \le N \exp(-c_k (\log N)^{\varepsilon_k})$ (paper-only, not yet human-digested) together with a Lean 4 formalization of a weaker bound $r_k(N) \le N \exp(-c_k (\log\log N)^{1+\eta_k})$ that suffices for Erdős #3's reciprocal-sum implication (`FormalConjectures/ErdosProblems/3.lean` marks `erdos_3` solved, while Erdős #3 remains informally open pending human verification). Even if fully verified, Erdős #142 remains completely open for every $k \ge 3$.
- **Exact finite values & bounded-difference frontier:** Exact values terminate at $r_3(211)=43$ ($r_3(212) \in \{43,44\}$ open), $r_4(142)=58$, $r_5(115)=67$, $r_6(147)=95$ (OEIS A003002–A003005). For bounded-difference densities $\beta_k(D)$, dual-certified exact computation gives $\beta_3(19..26) = 8/27$, $\beta_4(7..10) = 6/11$, $\beta_5(6) = 11/17$, and $\beta_6(1..4) = 5/6, 4/5, 4/5, 4/5$; the opposite saturation problem $s_3(N)$ is resolved to $\Theta(\sqrt{N})$ ($\sqrt{2N/3} \le s_3(N) \le 2\sqrt{N}$ for all $N \ge 1$, Lean 4.35.0 kernel-checked in [`0thernes/erdos-142-frontier-dossier`](https://github.com/0thernes/erdos-142-frontier-dossier)).
- **Formal tracking & audit:** Formalized in Lean 4 in `google-deepmind/formal-conjectures` as `Erdos142.erdos_142` (`kind: open`, prize `$10,000`). Independent formal audits (`0thernes/erdos-142-frontier-dossier`, `0thernes/erdos-142-atlas`) note four statement defects in upstream `142.lean`: `erdos_142.answer := sorry` allows tautological fill `answer := r` without a syntactic formula-class guard, `erdos_142` and `variants.isTheta` omit `3 ≤ k`, `~[atTop]` omits eventual positivity, and `erdos_142.variants.lower` remains tagged `open` despite `3.lean` accepting `openai/math`'s stronger Lean bound.

## What a resolution requires

1. Establishing whether a limiting defect exponent $\alpha_k = \lim_{N \to \infty} \frac{\log G_k(N)}{\log\log N}$ exists at all (ruling out scale oscillation across the $[1/6, 1/2]$ window for $k=3$), or discovering denser $k$-AP-free constructions beating Behrend–Rankin.
2. Overcoming the degree-2 Sum-of-Squares / Sherali-Adams blindness barrier ($\mathrm{SA}_2 \equiv 2N/3$, $\mathrm{SoS}_2 \ge N/2$) and lifting physical-space sifting to higher-order $U^{k-1}$ norms / nilmanifolds without losing double-exponential or quasipolynomial factors.
3. Fixing a non-vacuous syntactic formula class (such as Hardy logarithmico-exponential terms $\mathcal{F}_1$ or polylog-time computable functions $\mathcal{F}_3$) for any formal resolution of the asymptotic-formula question.

## Related problems

- [The Sunflower Conjecture](../sunflower-conjecture/README.md)
- [The Erdős–Turán Conjecture on Additive Bases](../erdos-turan-additive-bases/README.md)
- [The Erdős–Turán Sidon Set Conjecture (Erdős Problem 30)](../erdos-sidon-sets-problem-30/README.md)
- [The Furstenberg ×2 ×3 Conjecture](../furstenberg-conjecture/README.md)
