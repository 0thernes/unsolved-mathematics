# Owner-proposed bridges: Hodge conjecture and catalytic computation

These three problems sit beside [the Hodge conjecture](README.md) (atlas rank 6, CSS 79.967). They are **not** ranked, they are **not** rows of `data/problems.yaml`, and they do **not** change the Composite Severity Score order.

No direct bridge is claimed. The nearest shared practice in this repository is formal-methods work already used on the Lean kernel: kernel audits, multi-kernel non-vacuity checks, and the formal-polynomial model. The Lean names in `lean/sketches/HodgeCatalyticBridge.lean` are stubs. That file is not imported by the audited kernel, it contains no `sorry`, and it is not part of the 74-theorem count.

Citations below were resolved on 2026-12-03 against Crossref or arXiv. The log is `candidate-bridges-citations.json` in this folder.

## 1. Lead: catalytic search for algebraic cycles

Find space-efficient catalytic algorithms that search for algebraic cycles, or test coniveau, on explicit varieties. The intended computational engine is a catalytic register program for matrix powering and for polynomial evaluation over period rings.

This is the strongest concrete bridge of the three, and it is still a proposal. Buhrman, Cleve, Koucký, Loff, and Speelman introduced catalytic space and register programs (`10.1145/2591796.2591874`). Vinciguerra (`arXiv:2609.18692`) studies how many registers and input accesses those programs need to compute powers.

## 2. Decidability implications, with catalytic space bounds

Formalize what the Hodge conjecture would imply for decidability of Hodge loci and algebraicity, and attach catalytic space bounds to that formalization.

An arXiv API query on 2026-12-03 (`all:Hodge AND all:decidab AND au:Simpson`) returned **zero** results. The verified Simpson paper used here is *The Hodge filtration on nonabelian cohomology* (1997, `10.1090/pspum/062.2/1492538`). It is the nearest verified Simpson source, not a decidability theorem. Cook and Mertz, *Tree Evaluation Is in Space O(log n · log log n)* (`10.1145/3618260.3649664`), is the verified space bound cited as the catalytic-side comparison, together with Buhrman et al.

## 3. Optimality of 3-register powering exponents

Determine which powering exponents a 3-register catalytic program can achieve, and what that bound would say about geometric invariants attached to Hodge classes.

Verified neighbors, none of which answers the geometric question:

- Ben-Or and Cleve, *Computing Algebraic Formulas Using a Constant Number of Registers* (SIAM Journal on Computing, 1992, `10.1137/0221006`).
- Buhrman et al., catalytic register programs (`10.1145/2591796.2591874`).
- Cook and Mertz, *Catalytic approaches to the tree evaluation problem* (`10.1145/3357713.3384316`).
- Vinciguerra (`arXiv:2609.18692`): for each `t ≥ 2`, a program for `x^(2t-1)` with `t` registers and four input accesses, and a two-register degree-call tradeoff. The paper shows that the earlier register bound is not optimal. It does not apply the exponent question to Hodge classes.

## What this file does not do

- It does not add a rank, a CSS score, or a dossier to the 120-problem catalog.
- It does not assert that any of the three problems has been solved.
- It does not count `lean/sketches/HodgeCatalyticBridge.lean` among the audited declarations.
