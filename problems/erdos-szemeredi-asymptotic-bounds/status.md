# Status & Frontier — Erdős Problem 142 (Asymptotic Density of $k$-AP-Free Sets)

_Where the problem stands and what a resolution would require._

**Overall status: `active-progress` (OPEN).** Erdős Problem 142 remains unsolved. [erdosproblems.com/142](https://www.erdosproblems.com/142) (last edited 27 November 2026; accessed 21 December 2026) still asks for an asymptotic formula for $r_k(N)$ and states that such a formula "is still far out of reach, even for $k=3$". The \$10,000 prize is unclaimed. No asymptotic formula, and no order of magnitude, is known for any $k \ge 3$.

## What is known (checked 21 December 2026)

- **Case $k = 3$, refereed upper bounds:** Kelley–Meka (2023, `arXiv:2302.05537`) proved $r_3(N) \le N \exp(-c (\log N)^{1/12})$. Bloom–Sisask (`arXiv:2302.07211`, published in *Essential Number Theory*) give a refereed exposition of that $1/12$ bound. The integer exponent $1/9$ is claimed in the separate Bloom–Sisask preprint `arXiv:2309.02353`; that preprint is not treated here as a refereed theorem.
- **Case $k = 3$, unrefereed 2026 preprint:** Raghavan, *Improved Bounds for 3-Progressions* (`arXiv:2603.27045v3`, last revised 15 May 2026) claims $|A| \le \exp(-(\log N)^{1/6-o(1)}) N$, and more specifically $|A| \le \exp(-\Omega((\log N)^{1/6} (\log\log N)^{-1})) N$. This is a preprint claim, not a refereed theorem. An earlier Atlas wording that wrote the saving as $(\log N / \log\log N)^{1/6}$ did not match Theorem 1.4 and has been withdrawn.
- **Case $k = 3$, lower bounds:** Behrend (1946) gives $r_3(N) \ge N \exp(-c\sqrt{\log N})$. Elsholtz–Hunter–Proske–Sauermann (2024, `arXiv:2406.12290`) improved the Behrend constant. Elsholtz–Roth (`arXiv:2611.40206v1`, 30 November 2026) is a further unrefereed preprint claiming $r_3(N) \ge N \cdot 2^{-(C+o(1))\sqrt{\log_2 N}}$ with $C < 2.60685$. Later December 2026 constant-optimisation notes exist; they are not treated here as refereed consensus.
- **Defect window for $k=3$:** Writing $G_3(N) = \log(N / r_3(N))$, Behrend-shape lower bounds give $G_3(N) \ll (\log N)^{1/2}$. The Raghavan preprint, if accepted, would give $G_3(N) \gg (\log N)^{1/6-o(1)}$. Even that window does not produce an asymptotic formula, and it does not prove that a limiting exponent exists.
- **Case $k = 4$:** Green and Tao (2017) proved $r_4(N) \ll N / (\log N)^{c}$ for some small $c>0$. That is still far from Rankin's lower bound $N \exp(-c (\log N)^{1/2})$.
- **General $k \ge 5$:** Leng, Sah, and Sawhney (2024, `arXiv:2402.17995`) proved the strongest widely cited refereed bound $r_k(N) \le N \exp(-(\log\log N)^{c_k})$.
- **OpenAI 2026 manuscripts (not a resolution of #142):** In September/October 2026, `openai/math` released AI-generated manuscripts, including family 159, *Quasipolynomial bounds for arithmetic progressions*. The repository itself describes the collection as raw research data at mixed verification stages. `google-deepmind/formal-conjectures` `FormalConjectures/ErdosProblems/3.lean` currently marks `erdos_3` as `research solved`, citing an internal OpenAI model in September 2026. That formal tag is **not** a human-refereed settlement of Erdős #3, and even a verified quasipolynomial upper bound on $r_k(N)$ would not give the asymptotic formula asked for by #142.
- **Exact finite values:** OEIS b-files, accessed 21 December 2026, give $r_3(211)=43$ (A003002, table through $n=211$), $r_4(142)=58$ (A003003), $r_5(115)=67$ (A003004), and $r_6(147)=95$ (A003005). Values beyond those tabulated ranges are not asserted here.
- **Formal tracking:** `google-deepmind/formal-conjectures` `FormalConjectures/ErdosProblems/142.lean` (accessed 21 December 2026) still tags `erdos_142`, `variants.isTheta`, `variants.three`, and `variants.lower` as `research open`, with `answer := sorry` placeholders. Left to Solve currently lists `Erdos142.erdos_142` as `kind: open`, `solved: false`. The same catalogue lists `variants.lower` as `kind: known`; that third-party tag is coarser than the Lean file and than the refereed literature, where $r_k(N)=o(N/\log N)$ is known for $k=3$ and remains open for $k \ge 4$. A Left to Solve page records a 28 November 2026 Lean acceptance of a mis-stated version of `erdos_142`; the site's own statement check says the open problem is not solved.

A previously cited Zenodo record `24643030` for a claimed removal of the $\log\log N$ loss returned HTTP 410 Gone on 21 December 2026 and is not used as a source.

## What a resolution requires

1. Establishing whether a limiting defect exponent exists at all, or discovering denser $k$-AP-free constructions beating the Behrend–Rankin shape.
2. Overcoming the remaining density-increment / higher-order uniformity barriers without losing the factors that currently separate the best upper and lower bounds.
3. Supplying a genuine asymptotic formula $f_k$ with $r_k(N)/f_k(N) \to 1$, not merely a better upper or lower bound, and not a tautological restatement of $r_k(N)$ itself.

## Related problems

- [The Sunflower Conjecture](../sunflower-conjecture/README.md)
- [The Erdős–Turán Conjecture on Additive Bases](../erdos-turan-additive-bases/README.md)
- [The Erdős–Turán Sidon Set Conjecture (Erdős Problem 30)](../erdos-sidon-sets-problem-30/README.md)
- [The Furstenberg ×2 ×3 Conjecture](../furstenberg-conjecture/README.md)
