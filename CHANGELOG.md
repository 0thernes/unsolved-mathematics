# Changelog

All notable changes to The Unsolved Mathematics Atlas are documented here.
Format follows [Keep a Changelog](https://keepachangelog.com/); versions follow
[SemVer](https://semver.org/) on the *structure/schema* (content grows
continuously between structural versions).

## [Unreleased]

### Added
- **Unranked Discovered Materials annex (5 grand challenges, outside the CSS ranking).** Catalogued the five materials-science prize challenges opened November 2026 by Discovered Materials (Matforge, Inc.), maximum prize pool USD 1,000,000, in `data/external/discovered-materials/` and `docs/external/DISCOVERED_MATERIALS.md`. They are not rows of `data/problems.yaml` and do not change the audited order of the 120 mathematical problems. Each entry states its mathematical core (many-body theory, reaction-diffusion process models, electronic structure, nonequilibrium dynamics, interfacial transport). Thirty identifiers linked from the challenge pages were resolved against Crossref and arXiv on 2026-12-03 (0 retractions; one publisher erratum, DOI `10.1126/science.adz0178`). Submissions go to `grandchallenges@discoveredmaterials.com`. The annex is a curated snapshot, not a daily Left to Solve-style API mirror. Claim **C-15**.
- **Three unranked Hodge–catalytic candidate bridges**, filed beside the Hodge conjecture (rank 6, CSS 79.967) in `problems/hodge-conjecture/candidate-bridges.md`. No direct bridge is claimed. Six neighboring works were resolved on 2026-12-03 (Buhrman et al. 2014, Ben-Or–Cleve 1992, Cook–Mertz 2020 and 2024, Simpson 1997, Vinciguerra arXiv:2609.18692). An arXiv query for Simpson plus decidability plus Hodge returned zero hits, so the decidability reading is the proposed target rather than a verified Simpson theorem. Lean names live in `lean/sketches/HodgeCatalyticBridge.lean` and are outside the 74-theorem audit.

## [0.10.0] — 2026-11-27

### Added (Operation Asymmetric Hydra · 5 New Unconditional Collatz Lean 4.35.0 Theorems · Interactive Hydra Dashboard · 3-Cycle `/goal` Hardening)
- **Expanded Collatz Lean 4.35.0 Formal Core (`lean/FormalAtlas/Collatz.lean`, `69 → 74` Headline Theorems, `109 → 118` Audited Declarations, 6/6 Independent Kernels):** Proved 5 new unconditional asymmetric & cycle-exclusion Collatz theorems from first principles with zero Mathlib and `autoImplicit = false`:
  - `thm_collatz_sign_conjugacy`: $\forall d, x,\ T^d(-x) = -T_-^d(x) \land o(T,d,-x) = o(T_-,d,x)$ (exact chiral mirror involution between $3n+1$ on $\mathbb{Z}_{<0}$ and $3n-1$ on $\mathbb{Z}_{>0}$).
  - `thm_collatz_mod3_chiral_asymmetry`: $\forall x,\ 2 \nmid x \implies T(x) \equiv 2 \pmod 3 \land T_-(x) \equiv 1 \pmod 3$ (exact $\varepsilon$-sensitive mod-3 phase-lock asymmetry).
  - `thm_collatz_intercept_not_div3`: $\forall w,\ o(w) \ge 1 \implies 3 \nmid c(w)$ (universal 3-adic unit law for all affine intercepts & rational spines).
  - `thm_collatz_cycle_no_div3`: $\forall d \ge 1, x \ne 0,\ T^d(x) = x \implies 3 \nmid x$ (global 3-adic exclusion: no nonzero multiple of $3$ can ever lie on any positive or negative Collatz cycle).
  - `thm_collatz_positive_cycle_four_odd`: $\forall d \ge 1, x > 0,\ T^d(x) = x \land o = 4 \implies d = 8 \land x \in \{1, 2\}$ (unconditional 4-odd-step positive-cycle exclusion for ALL periods $d \ge 1$, proved via odd-quotient parity elimination, 3-adic obstruction at $d=8, q=3$, and exact 2-adic valuation cascade mod $128$).
  - Paired with 2 new non-vacuity witnesses (`witness_collatz_mod3_chiral_asymmetry`, `witness_collatz_four_odd_trivial_cycle` → `20` witnesses), 2 new adversarial false-variant refutations (`adv_collatz_no_mult3_nonzero_cycle`, `adv_collatz_no_nontrivial_four_odd_cycle` → `24` refutations), verbatim 118-line `#print axioms` parity (**16 zero-axiom**), full 6-kernel replay (`lean/six_kernel_audit.txt`), and 3/3 live negative kernel rejection.
- **Operation Asymmetric Hydra Native Lab (`problems/collatz-conjecture/native/{collatz_asymmetric_hydra.c,collatz_hydra_oracle.rs,fuzz_collatz_hydra.c}`):**
  - Built five independent, sibling-calibrated computational attack vectors running in **`1.12 s`** total on a laptop, cross-verified 100% bit-for-bit against an independent zero-`unsafe` Rust oracle and fuzzed across **250,000 Zig UBSan cases** (`500,000` combined native fuzz cases, `0` traps):
    1. *Vector A (Dual-Prime Adelic Pincer):* `500k/500k` mod-3 chiral lock, `0/491` div-3 intercepts, chiral mod-9 pile-up inversion (`208/491 = 42.4%` at $c \equiv 5 \pmod 9$ for $3n+1$ vs $4 \pmod 9$ for $3n-1$), and joint $(v_2, v_3, v_5, v_7, \log_2|\Delta|_\infty)$ valuation profile across 6,860 spine pairs (`-1.80`-bit Archimedean drop on $v_2 \ge 10$ collisions).
    2. *Vector B (Two-Player Zero-Sum Minimax Carry-Adversary Game):* Exact optimal Demon Integer frontier across all `2,097,151` odd starts $< 2^{22}$ (`demon_stop = 1,126,015`, `demon_total = 3,732,423`, `demon_excess = 3,873,535` at $+10.573$ excess & $2^{16.76}$ altitude ratio; `0.00%` cycle escape) vs `3n-1` sibling control (**67.23%** escape into $\{5, 17\}$ cycles, $V_-(B) = +\infty$ for all $B \ge 3$).
    3. *Vector C (Binary Carry-Avalanche Shockwave):* Exact `+3.000` extra carry bits/step (`12.833` vs `9.833`) and chiral trailing-1 $v_2$-swap separating $3n+1$ from $3n-1$, while honestly rejecting $\varepsilon$-blind Hamming drift ($\Delta H = -1/3$ for both).
    4. *Vector D (Tropical / Max-Plus Karp Cycle-Mean Attack):* Exact cleared-denominator Karp algorithm on mixed-base adelic quotients $\mathbb{Z}/(2^a 3^b)\mathbb{Z}$ ($M \le 576$), uncovering the exact **Tropical Modular Mirror Law** $\mu^*(G_\pm^{\text{pruned}}(2^a 3^b)) = \frac{a+b-1}{a+b} \to 1 > \theta$ (proving why purely modular tropical quotients cannot break $\varepsilon$-symmetry via $u \mapsto -u \bmod M$) alongside the exact **Archimedean Positive Box Break** ($\mu^*_{\text{box}, +}([1,N]) = 1/2 < \theta < 2/3 = \mu^*_{\text{box}, -}([2,N])$).
    5. *Vector E (Symbolic LZ76 Complexity & Autocorrelation):* Minimax $3n+1$ Demons remain pseudorandom (`LZ76_norm = 1.045–1.226`, $|r_1| < 0.02$) vs collapsed periodic $3n-1$ attractors (`0.094–0.156`).
  - Documented in [`problems/collatz-conjecture/experiments/COLLATZ-ASYMMETRIC-HYDRA-2026-11-27.md`](problems/collatz-conjecture/experiments/COLLATZ-ASYMMETRIC-HYDRA-2026-11-27.md) and [`problems/collatz-conjecture/experiments/results/collatz_asymmetric_hydra_20261127.json`](problems/collatz-conjecture/experiments/results/collatz_asymmetric_hydra_20261127.json).
- **Interactive Asymmetric Hydra Dashboard (`_site/collatz-hydra.html`):** Extended `scripts/build_site.py` with zero-dependency inline SVG visual charts (Minimax Demon vs $3n-1$ escape, Tropical Karp mirror vs positive box break, Mod-9 chiral inversion) and interactive LZ76 filter tables, linked across `_site/{index,blueprint}.html`.

### Fixed (LP64 Portability · Sanitizer UB · 3-Cycle Hardening)
- **`V100-BUG-01` (`problems/collatz-conjecture/native/collatz_catalytic.c`, Ubuntu CI Run `46101938762`):** Added `#define _POSIX_C_SOURCE 200809L` before `<time.h>` so `clock_gettime(CLOCK_MONOTONIC, ...)` compiles cleanly under strict `-std=c17 -Wall -Wextra -Werror` on Ubuntu LP64 glibc (verified via `zig cc -target x86_64-linux-gnu` and guarded permanently by `test_regression_v0100_c17_posix_feature_macro_portability`).
- **`V100-BUG-02` (`fuzz_collatz_hydra.c` & `collatz_asymmetric_hydra.c`):** Zig UBSan caught negative signed left-shift UB in the Hydra fuzzer (`((int64_t)sx << 1) | 1LL`); replaced with ISO-C17 UB-free `2LL * (int64_t)sx + 1LL` and replaced signed `>> 1` in `step_T_i64`/`step_TMinus_i64` with exact `/ 2LL`.
- **Full `v0.10.0` Sync:** Expanded verification ladder to **104 passing tests**, extended `native-catalytic-audit` CI job to build/ASan-UBSan-fuzz/Rust-cross-check BOTH native engines (500k fuzz cases), expanded `data/MANIFEST.sha256` from `47 → 52` tracked files, updated AMS-LaTeX white paper (`0` warnings / `0` overfull + byte-identical clean-room `arxiv_submission.tar.gz`), and minted fresh DigiCert RFC 3161 (`.tsr`) + Bitcoin OpenTimestamps (`.ots`) proofs.

## [0.9.0] — 2026-11-27

### Added (Collatz Frontier Expansion · Catalytic C17/BMI2 + Safe Rust Native Accelerator · 3-Cycle Ten-Class `/goal` Hardening)
- **Expanded Collatz Lean 4.35.0 Formal Core (`lean/FormalAtlas/Collatz.lean`, `66 → 69` Headline Theorems, `102 → 109` Audited Declarations, 6/6 Independent Kernels):** Proved 3 new unconditional Collatz theorems from first principles with zero Mathlib and `autoImplicit = false`:
  - `thm_collatz_positive_cycle_three_odd`: unconditional 3-odd-step positive-cycle exclusion across ALL periods $d \ge 1$ (`o = 3 → d = 6 ∧ x ∈ {1, 2}`).
  - `thm_collatz_intercept_upper_bound`: sharp universal affine intercept ceiling $c(w) \le 2^{|w| - o(w)}(3^{o(w)} - 2^{o(w)})$ for ALL parity words $w$.
  - `thm_collatz_cycle_amplitude_ceiling`: global Eliahou–Steiner Diophantine positive-cycle amplitude bound $(2^d - 3^o)x \le 2^{d-o}(3^o - 2^o)$.
  - Paired with 2 new non-vacuity witnesses (`witness_collatz_three_odd_trivial_cycle`, `witness_collatz_intercept_bound_sharp`), 2 new adversarial false-variant refutations (`adv_collatz_no_nontrivial_three_odd_cycle`, `adv_collatz_intercept_bound_strict_false`), verbatim 109-line `#print axioms` parity (**16 zero-axiom**), full 6-kernel replay (`lean/six_kernel_audit.txt`), and 3/3 live negative kernel rejection (`scripts/test_lean_negative.py`).
- **Catalytic Native Collatz Accelerator, Sanitizer/Fuzz Suite & Uncharted Frontier Measurements (`problems/collatz-conjecture/native/`):**
  - Built zero-workspace C17/BMI2 engine (`collatz_catalytic.c`, verified via `objdump -d` to emit hardware `tzcnt`/`bswap`/`shlx`/`shrx`/`mulx`), independent zero-`unsafe` Rust cross-oracle (`collatz_catalytic_oracle.rs`), and 250,000-case deterministic + `libFuzzer` harness (`fuzz_collatz_catalytic.c`, 0 traps under Zig CC UBSan and Linux CI ASan+UBSan).
  - Measured 3-run median wall-clock speedups of **1,683×–7,137×** on Odd-Unit-Lock target-tail (`123.134 s → 0.0173 s` on `s<=12, t<=20`) and **83.6×–95.3×** on catalytic fixed-stack DFS residue mining (`4,096 B` fixed stack, zero heap), verified 100% bit-for-bit identical across C17, Safe Rust, and Python `Fraction`.
  - Generated uncharted exact frontier datasets: Odd-Unit-Lock target-tail through **$t \le 26$** (`884,406,475` exact pairs in `0.133 s`; `max_e = 25`; 100% phase-0 echoes for $e \ge 18$; isolated the **unique Lyndon periodic wrap-around echo witness** `source=010101011111`, `phase_t=2`, `target=0101011111`, `e=16 > 10` strictly under Lean Fine–Wilf ceiling `20`) and catalytic DFS residue mining through **$d = 34$** (`22,475,498` certified leaves, `151,917,636` frontier leaves, `max_q = 1`, `4,096 B` stack).
- **Honest Performance Budgets, Benchmarks & Primary-Source Toolstack Audit:** Added [`docs/benchmarks.md`](docs/benchmarks.md), [`docs/COLLATZ-TOOLSTACK-AND-CATALYTIC-AUDIT.md`](docs/COLLATZ-TOOLSTACK-AND-CATALYTIC-AUDIT.md) (primary-source evaluation of `0thernes/catalytic-register-frontiers`, C17+BMI2, Rust, Zig, C++, Assembly, Eshkol, Moonlab, QGTL, and QRNG), [`docs/reviews/2026-11-27-v090-three-cycle-collatz-hardening-audit.md`](docs/reviews/2026-11-27-v090-three-cycle-collatz-hardening-audit.md), `native-catalytic-audit` CI job, and Build Standard `v1.2.0` `flags.native: true` + `flags.perf: true` promoting `A37`, `B15`, `B16`, `B26`, `B27` to `done` (`98.6%` `72/73`, sole flag historical `A23`).

### Fixed (3-Cycle Full-Tree Hardening)
- **`V90-BUG-01` (`problems/collatz-conjecture/experiments/odd_unit_lock_target_tail_lab.py`):** Eliminated $O(\text{pairs})$ `e_values: list[int]` RAM blowup, computing `max_valuation_e` and `avg_valuation_e` in $O(1)$ space with bit-exact parity.
- **`V90-ERR-01..03`:** Corrected stale `~58 MB` Collatz footprint to actual measured `16.8 MiB` (`17.6 MB`) in `LIMITATIONS.md`, `ROADMAP.md`, and the white paper; fixed stale `"All 25 · Daily"` link in `scripts/build_site.py`; synchronized `v0.7.0`/`106` headers across `lean/` and `docs/CROSS_ATLAS_AUDIT_2026-11-25.md`.
- **`V90-CONC-01`:** Added top-level **HISTORICAL LOG — WITHDRAWN / REFUTED** audit banners and fenced retracted July 2026 victory blocks across `FABLE5-ULTRACODE-COLLATZ-LOG.md`, `KICK-REPULSION-INSIGHT.md`, `RIGIDITY-LEMMA-CANDIDATE.md`, and `beyond_xai_reinforcement.md`.
- **`V90-HOLE-01` & `v0.9.0` White Paper / Manifest Sync:** Added 5 new `v0.9.0` pytest tests (**100/100 PASS**, **10/10 mutation kill**, **20/20 mypy**), expanded `data/MANIFEST.sha256` from `42 → 47` tracked files, recompiled 0-warning / 0-overfull `paper/Donahue_2026_unsolved_mathematics_atlas.{tex,pdf}` + byte-identical clean-room `paper/arxiv_submission.tar.gz`, and minted fresh DigiCert RFC 3161 (`.tsr`) + Bitcoin OpenTimestamps (`.ots`) proofs.

## [0.8.3] — 2026-11-27

### Added & Synchronized (Live 26-Program Left to Solve Mirror Integration · Epistemic Firewall Live Verification)
- **Live 26-Program Left to Solve Integration (`510dc64` merged cleanly with immutable `v0.8.2` commit `15530ff`):** Integrated the daily automated Left to Solve mirror expansion from **25 → 26 programs** (`59,396 → 62,790` targets across **27 `<4 MiB` JSONL shards**, adding `arXiv Abstracts (not formalized)` with `3,368` items, expanding the Atlas crosswalk from **`112/120 → 114/120`**).
- **Live Epistemic Firewall (`C-14`) Demonstration:** When `lefttosolve.com` flagged `326` `open` items as agent-solved (`solved_by_kind=(open: 326, known: 1,322, warmup: 161)`), raising **4 unverified third-party agent-claim review signals** in `docs/external/CROSSWALK.md` (`seymour-second-neighborhood-conjecture`, `kothe-conjecture`, `brennan-conjecture`, `beck-fiala-conjecture`), the Atlas firewall automatically quarantined all 4 as human-review signals while altering **0/120** Atlas statuses in `data/problems.yaml`.
- **Dynamic Program-Count Hygiene & `v0.8.3` White Paper / Manifest Sync:** Replaced hardcoded `"25 programs"` comments in `scripts/build_site.py`, `scripts/sync_external_programs.py`, and `.github/workflows/sync-external.yml` with dynamic wording; synchronized all 9 version-parity files, `README.md`, `CLAIMS.md`, `LIMITATIONS.md`, `AGENTS.md`, `REPLICATION.md`, `ROADMAP.md`, `HARDENING_INDEX.md`, `paper/Donahue_2026_unsolved_mathematics_atlas.{tex,pdf}`, clean-room `paper/arxiv_submission.tar.gz`, 42-file `data/MANIFEST.sha256`, and fresh DigiCert RFC 3161 (`.tsr`) + Bitcoin OpenTimestamps (`.ots`) proofs.

## [0.8.2] — 2026-11-27

### Fixed & Hardened (Three-Cycle Ten-Subsystem `/goal` Forensic Audit · Build Standard `v1.2.0` & Playbook `v1.3`)
- **Dossier Table, Math & Citation Bijection Hardening (`V82-C1-BUG-01..03`, `ERR-01`, `HOLE-01/02`):** Escaped LaTeX pipe bars `|...| → \lvert...\rvert` splitting Markdown tables across 6 dossiers (`hall`, `pillai`, `crouzeix`, `lehmer-tau`, `cohen-lenstra-heuristics`); converted all 14 `v0.8.0` `mathematicians.md` files from 3 columns to the canonical 5-column Atlas schema (`# | Name | Era | Role | Contribution`); fixed odd unescaped `$` math delimiters in 3 dossiers + `meta-analyses/beal-conjecture.md` and literal backticked `\$` in 5 Erdős dossiers; verified exact remaining Riesel candidates (**41** odd $k < 509{,}203$ per Wilfrid Keller / PrimeGrid); live-verified 11 additional Crossref/arXiv citations (resolved 4 duplicate IDs, 3 bare arXiv IDs, and 6 unlogged Collatz rows → **537 verified / 646 total** in exact 1-to-1 bijection with all 120 `papers.md` tables, **287 verified DOIs audited with 0 retractions**, `0` network errors); and hardened `scripts/check_dossiers.py --strict`, `scripts/check_papers.py`, and `scripts/verify_citations.py`.
- **Statement-Audit Parity, Search Boundary Bug, Schema & Strict Typing (`V82-C2-ERR-01..06`, `C2-BUG-03`, `C1-ERR-02/06`, `C1-CONF-01`):** Eliminated all 4 residual statement-audit wording drifts in `scripts/build_site.py`, `lean/{ROADMAP,STATEMENT_FIDELITY}.md`, and `tests/test_verification_ladder.py` (`3n-1` sibling comparison, `27/64 mod-4 speed-triple classes`, `0 sorry in proof modules`, `2,000 Mega-Atlas Problems`); fixed `--limit 0` returning 1 hit in `scripts/search_all_problems.py`; fixed `repo.yaml` `stack` (`lean4 → other`) so it passes `repo-standard.schema.json` with 0 errors; enabled `check_untyped_defs = true` in `pyproject.toml` and fully typed `scripts/build_indexes.py` (**20/20 modules, 0 mypy errors**); switched `.github/workflows/sync-external.yml` off `github-actions[bot]` to prevent future Build Standard `A23` flags; extended `scripts/validate.py` link checks to `meta-analyses/` and `lean/`; and expanded `data/MANIFEST.sha256` from `40 → 42` tracked artifacts (`lean/lake-manifest.json`, `HARDENING_INDEX.md`).
- **Master Hardening Index, Expanded Verification Ladder & `v0.8.2` White Paper (`V82-C2-GAP-01/02`):** Added root [`HARDENING_INDEX.md`](HARDENING_INDEX.md) (10-subsystem index & TOC + 10-class finding taxonomy); added 8 new `v0.8.2` regression & contract tests (**95 passing tests**) and 4 new targeted mutants (**10/10 = 100% mutant kill rate**); synchronized all active docs, Cross-Atlas audit (`unsolved-problems-mega-atlas v2.10.0`, 2,000 problems / 290 crosswalk / `0/2,000` retired across 56 archive entries), `paper/Donahue_2026_unsolved_mathematics_atlas.{tex,pdf}` (0 warnings, `13.7 KiB` `Challenge.lean`, byte-identical clean-room `arxiv_submission.tar.gz`), and fresh DigiCert RFC 3161 (`.tsr`) + Bitcoin OpenTimestamps (`.ots`) manifest proofs.

## [0.8.1] — 2026-11-27

### Fixed (CI Deterministic Rebuild Parity · RAG Corpus Token Sync)
- **Zero-Drift RAG Corpus Rebuild (`rag/corpus.jsonl`):** CI Run `45948024181` caught a single-chunk, 13-token drift (`821,721 → 821,708` tokens across `3,979` chunks) in `rag/corpus.jsonl` introduced when row #4 of `problems/beck-fiala-conjecture/papers.md` (unparseable Wiley 1998 SICI DOI) was cleaned up after the initial `rag/build_corpus.py` run. Rebuilt `rag/corpus.jsonl` cleanly, synchronized the exact token total (`821,708`) in `README.md` and the `v0.8.1` AMS-LaTeX white paper (`paper/Donahue_2026_unsolved_mathematics_atlas.{tex,pdf}` + clean-room `paper/arxiv_submission.tar.gz`), and re-minted `data/MANIFEST.sha256` with fresh DigiCert RFC 3161 (`.tsr`) and Bitcoin OpenTimestamps (`.ots`) proofs so the multi-OS CI zero-drift check (`git diff --exit-code -- RANKING.md data/problems.json rag/corpus.jsonl`) passes unconditionally.

## [0.8.0] — 2026-11-27

### Added (Full 59,396-Item Daily Mirror · Curated Core Expansion `106 → 120` · Unified Offline Search · Mega-Atlas 190-Problem Crosswalk)
- **Full Daily Left to Solve Mirror (All 25 Programs / All 59,396 Items, Schema v2):** Upgraded `scripts/sync_external_programs.py` and `.github/workflows/sync-external.yml` from mirroring 22 programs (4,777 items) to mirroring **all 25 programs and all ~59,396 items daily** via polite per-source crawling (`>= 99.5%` fail-closed completeness + `<= 20%` shrink guard), automatic `<= 4 MiB` JSONL sharding (strictly `< 5 MB` Build Standard A24), `solved_by_kind` disaggregation (proving `0` `open` conjectures are flagged solved), zero statement excerpts, and an explicit CC BY-SA 4.0 / third-party licensing carve-out in `LICENSE`, `THIRD_PARTY_NOTICES.md`, and `LIMITATIONS.md`. Raw Q&A streams (`MathOverflow`, `Mathematics Stack Exchange`, `OEIS conjectures (not formalized)`) are fully indexed for offline search while excluded from automatic crosswalk matching to eliminate false positives.
- **Unified Offline Search CLI (`scripts/search_all_problems.py`) & Upgraded `_site/programs.html`:** Zero-dependency CLI querying both the 120 curated Atlas dossiers and all 59,396 mirrored Left to Solve items (`--query`, `--program`, `--field`, `--kind`, `--prize-only`, `--solved-only`, `--layer`, `--json`); expanded `tests/test_external_programs.py` from `9 → 12` offline tests (**87 total passing tests**, `20/20` mypy-clean modules); upgraded `scripts/build_site.py` with dynamic problem counts, `solved_by_kind` summary cards, shard counts, CC BY-SA carve-out notice, and live client-side filtering on `_site/programs.html`.
- **Curated Core Expansion (`106 → 120` Seven-Section Research Dossiers + Meta-Analyses):** Added 14 flagship 100%-open mathematical problems drawn directly from `google-deepmind/formal-conjectures` / Left to Solve formal Lean targets (4 Erdős Prize problems, 9 Wikipedia formal targets, 1 OEIS formal target): *Erdős Problem 142 (Asymptotic Density of $k$-AP-Free Sets, \$10,000)*, *Erdős–Turán Conjecture on Additive Bases (\$500)*, *Erdős–Turán Sidon Set Conjecture (Erdős #30, \$1,000)*, *The Happy Ending Problem (Erdős–Szekeres, \$500)*, *The Dirichlet Divisor Problem*, *Cramér's Conjecture on Prime Gaps*, *The Bateman–Horn Conjecture*, *Resolution of Singularities in Positive Characteristic*, *Gauss's Class Number Problem for Real Quadratic Fields*, *The Cohen–Lenstra Heuristics*, *The Černý Conjecture*, *Conway's 99-Graph Problem (\$1,000)*, *The Beck–Fiala Conjecture*, and *The Riesel Problem* — expanding the RAG corpus to **3,979 unique chunks (`821,721` tokens)**, with all 14 new meta-analyses honestly marked `pending` across all four AI panels and human peer review (`0/120` peer-reviewed).
- **Live Citation & Retraction Audit Expansion (`445 → 531` Verified Citations, `220 → 282` Verified DOIs):** All **86/86 (100.0%)** DOI and arXiv identifiers across the 14 new dossiers resolved live via Crossref and arXiv REST APIs (`data/citation-verification-log.json`, 640 total records, 0 network errors), and all **282** primary-source-verified DOIs passed live Crossref/DataCite retraction auditing (`data/retraction-audit.json`, **0 retractions**, 3 publisher errata logged, 0 network errors).
- **Companion `unsolved-problems-mega-atlas` Crosswalk Upgrade:** Expanded companion `0thernes/unsolved-problems-mega-atlas` crosswalk from `34 → 190` verified problems via reviewed `crosswalk_overrides.json` + normalized base-title matching (zero false positives) and upgraded its daily sync workflow to Node 24 (`@v7`).
- **Updated `v0.8.0` White Paper, FAIR Descriptors & Dual Cryptographic Timestamps:** Synchronized `VERSION`, `CITATION.cff`, `pyproject.toml`, `ro-crate-metadata.json`, `croissant.json`, `.zenodo.json`, `lean/lakefile.toml`, `lean/formalization.yaml`, `paper/Donahue_2026_unsolved_mathematics_atlas.{tex,pdf}`, clean-room `paper/arxiv_submission.tar.gz`, `data/MANIFEST.sha256`, and fresh DigiCert RFC 3161 (`.tsr`) + Bitcoin OpenTimestamps (`.ots`) proofs.

## [0.7.0] — 2026-11-26

### Added (Three-Cycle `/goal` Hardening · Complete Euclid–Euler · Euler $2p \mid (q-1)$ · Collatz Fine–Wilf, $d \le 7$, 1-/2-Odd Exclusion & Catalytic Cylinder · Node 24 CI)
- **Expanded Zero-Mathlib Lean 4.35.0 Formal Core (`lean/`, `autoImplicit = false`, commit `eb6cafb7`, `81 → 102` Audited Declarations):** Added **13 major headline theorems**, **4 non-vacuity witnesses**, and **4 adversarial false-variant refutations** (**66 headline theorems + 16 witnesses + 20 adversarial refutations = 102 audited declarations**, 14 requiring zero axioms; zero `sorry`/`admit`/`native_decide`/custom `axiom`, axioms strictly within `{propext, Classical.choice, Quot.sound}`, all 102 accepted by all 6 independent kernels + `lake comparator`):
  - **Complete Euclid–Euler Theorem & Euler's 1750 Mersenne Divisor Congruence (+3 → 7 thms in `FormalAtlas/PerfectNumbers.lean`):** Proved exact equivalence `divSum_eq_divSumLin` ($\mathrm{divSum}(n) = \sum_{d \mid n} d$ for all $n \in \mathbb{N}$) and exact 2-part multiplicativity $\sigma(2^k m) = (2^{k+1}-1)\sigma(m)$ for odd $m$, yielding **Euler's 1747 Converse (`thm_euler_even_perfect_converse`)**, the **Complete Euclid–Euler Biconditional Theorem (`thm_euclid_euler_even_perfect_iff`)**, and **Euler's 1750 Mersenne Prime Divisor Congruence (`thm_mersenne_prime_divisor_congruence`: $2p \mid (q-1)$)** proved from first principles via Freshman's Dream Fermat's Little Theorem and Euclidean modular-exponent descent; plus `witness_mersenne_divisor_23_of_M11` and `adv_even_non_mersenne_not_perfect`.
  - **Collatz Deep Frontier: Fine–Wilf 2-Adic Valuation Ceilings, Unconditional 1-/2-Odd-Step & $d \le 7$ Cycle Exclusions, and Catalytic Reversible Cylinder (+10 → 28 thms in `FormalAtlas/Collatz.lean`):** Proved **unconditional 1- and 2-odd-step positive-cycle exclusion for ALL periods $d \ge 1$** (`thm_collatz_positive_cycle_one_odd`, `thm_collatz_positive_cycle_two_odd`), **2-adic cylinder isometry** (`thm_collatz_2adic_isometry`), **periodic spine congruence** (`thm_collatz_periodic_spine_congruence`), **Odd-Unit-Lock exact periodic-echo valuation isometry** (`thm_collatz_odd_unit_lock_valuation_isometry`), **unconditional Fine–Wilf Odd-Unit-Lock spine valuation ceiling** (`thm_collatz_fine_wilf_spine_ceiling`), **trivial cycle orbit & exhaustive $1 \le d \le 7$ positive-cycle classification + odd-period exclusion** (`thm_collatz_trivial_cycle_orbit`, `thm_collatz_no_nontrivial_positive_cycle_le_7`, `thm_collatz_no_positive_cycle_odd_le_7`), and **zero-workspace catalytic reversible cylinder evaluation** (`thm_collatz_catalytic_reversible_cylinder`); plus 3 witnesses and 3 adversarial refutations.
- **World-Class White Paper Upgrade (`paper/`):** Added 7 live-verified primary BibTeX references (`betkewills1972`, `cusick1973`, `eliahou1993`, `simonsdeweger2005`, `finewilf1965`, `buhrman2014catalytic`, `hercher2023`) plus 2 external catalog references (`formalconjectures2025`, `lefttosolve2026`) and 3 live-verified Lonely Runner 8–13 runner preprints (`rosenfeld2025lonely8`, `trakulthongchai2025lonely910`, `sungkawichai2026lonely1113` — 34 total BibTeX entries with clickable DOI/arXiv links), compact 1-to-1 numbered **Claims Ledger Table (`C-01..C-14`)**, Data & Code Availability (with verified Software Heritage SWHID `swh:1:snp:c11ec8263dd64b986c52bb400b8c3a85a3e6a254`), Literature Audit & 15 CFR §734.8 Export-Control Self-Screen, Section 6.1 Left to Solve mirror documentation, and exact Lean 4.35.0 commit hash; compiled with 0 warnings + byte-identical clean-room arXiv tarball.
- **Playbook `v1.3` & Build Standard `v1.2.0` Upgrades:** Added `.github/ISSUE_TEMPLATE/finding.yml` (10-class form), `docs/LITERATURE_AND_EXPORT_CONTROL.md`, Software Heritage `swh` identifier in `CITATION.cff`, SHA-256-pinned `gitleaks 8.30.1` + `osv-scanner 2.7.1` and report-only `continue-on-error: true` in `.github/workflows/ci.yml`, Node 24 action upgrades (`@v7`/`@v5`/`@v4`) across all 4 workflows, RO-Crate/Croissant version parity in `scripts/validate.py`, extended Playbook v1.3 forbidden-token/manifest/symlink checks in `scripts/check_readme_axioms.py`, and 5 new `v0.7.0` oracle & regression tests.
- **Daily External Research-Program Mirror (Left to Solve):** New `scripts/sync_external_programs.py` + `.github/workflows/sync-external.yml` mirror all 25 programs on [lefttosolve.com/programs](https://lefttosolve.com/programs) (59,396 targets; 4,777 formal-statement items indexed in `data/external/lefttosolve/items/`, counts-only for the 3 CC BY-SA Q&A/OEIS programs) once per day, committing straight to `main` only when the data changes and redeploying Pages (`_site/programs.html`). Adds a deterministic Atlas crosswalk (`docs/external/CROSSWALK.md`, normalized-title rule + reviewed `data/external/crosswalk-overrides.yaml`) with human-review status *signals* only — no Atlas status is ever changed automatically — an append-only `history.jsonl`, consistency/shrink guards, an offline `--check` (content SHA-256 + view freshness) wired into CI, claim **C-14**, and 9 offline tests (**84 passing tests**, `mypy` clean across **19/19** modules).

### Fixed (3-Cycle `/goal` Forensic Audit Across All 1,780+ Files)
- **C1-BUG-01 (`problems/collatz-conjecture/experiments/odd_unit_lock_target_tail_lab.py:288`):** Fixed real `B023` loop-variable closure capture; expanded `ruff` experiment guard to include `B023`.
- **C1-BUG-02 (`build.ps1`, `tests/test_properties.py`):** Fixed missing `-LiteralPath` on bracketed paths and stale 6-test subset in `build.ps1`; kept `Fraction(1, 2)` witness fix in `tests/test_properties.py` preventing false Hypothesis failures on odd pairs like `(1, 69)`.
- **C1-ERR-01..05 (Static typing & docs):** Fixed all **13 `mypy` errors** across 6 scripts so `mypy --explicit-package-bases scripts rag examples` passes with 0 errors across ALL 19/19 core Python modules; fixed mathematical typo `Bochner–Riesel` → `Bochner–Riesz` in `docs/glossary.md`; fixed stale `2025` worked Riemann CSS example (`89.87` → `89.933`) and R2-violating PR wording in `docs/methodology/RANKING.md`; tightened overstated `verified` definition in `docs/methodology/SOURCING.md` and premature Zenodo DOI wording in `docs/operations.md`; removed stale `formal/` and `"Ordering 40"` references in `CONTRIBUTING.md`, `THIRD_PARTY_NOTICES.md`, `PHILOSOPHY.md`, and `ARCHITECTURE.md`.
- **2026-11-26 Statement Audit Resolution (building on `22ace26` / `e56ac6e`):** Preserved all claim-document corrections from the independent statement audit of `v0.5.0` (`22ace26`: `3n-1` sibling comparison wording with no-go reading labelled a heuristic; Lonely Runner 27/64 mod-4 coverage + classical Betke–Wills/Cusick credit + 13-runner preprints `arXiv:2509.14111`, `2511.22427`, `2604.23906`; `"0 sorry in proof modules"` vs `Challenge.lean` comparator specs; separate comparator vs 6-kernel scope) and **resolved all six remaining audit items** in `v0.7.0`: proved `divSum_eq_divSumLin` unconditionally $\forall n \in \mathbb{N}$ in `PerfectNumbers.lean`, updated `Collatz.lean` docstrings, fixed `lean/STATEMENT_FIDELITY.md`, and updated the `v0.7.0` white paper + BibTeX (`34` entries total).

## [Unreleased] — 2026-11-26 statement audit corrections (`22ace26`, `e56ac6e` — incorporated into `v0.7.0` above)
- Corrected claim documents (`README.md`, `CLAIMS.md`, `LIMITATIONS.md`, `docs/faq.md`, `docs/glossary.md`, `docs/CROSS_ATLAS_AUDIT_2026-11-25.md`, `lean/formalization.yaml`) and logged all six items in `ERRATA.md` following the independent statement audit of `v0.5.0` ([audit log](https://github.com/0thernes/0thernes-research-archive/blob/main/docs/reviews/2026-11-26-statement-audit.md)).

## [0.6.0] — 2026-11-26

### Added (Cycle 5 Bleeding-Edge Milestone · Complete Lonely Runner $n\le 3$ · Euclid Even-Perfect · Exact Ramsey $R(3,4)=9$ · Dual Cryptographic Timestamps)
- **Expanded Zero-Mathlib Lean 4.35.0 Formal Core (`lean/`, `autoImplicit = false`, `69 → 81` Audited Declarations):** Added **8 major headline theorems**, **2 non-vacuity witnesses**, and **2 adversarial refutations** (**53 headline theorems + 12 witnesses + 16 adversarial refutations = 81 audited declarations**, 13 requiring zero axioms; zero `sorry`/`admit`/`native_decide`/custom `axiom`, axioms strictly within `{propext, Classical.choice, Quot.sound}`, all 81 accepted by all 6 independent kernels + `lake comparator`):
  - **Collatz Positive-Cycle Obstructions (+4 → 18 thms):** `thm_collatz_positive_cycle_has_odd_step`, `thm_collatz_positive_cycle_intercept_pos`, `thm_collatz_positive_cycle_subcritical` ($3^o < 2^d \land 2^d - 3^o \le c(w)$), and `thm_collatz_no_positive_cycle_d1` ($\forall x > 0,\ T(x) \ne x$) + adversarial refutation `adv_collatz_no_d1_positive_fixed_point`.
  - **COMPLETE Lonely Runner Conjecture for $n = 3$ (+1 → 8 thms):** `thm_lonely_runner_n3` proved constructively for **ALL** positive integer speed triples $(v_1, v_2, v_3) \in \mathbb{Z}_{>0}^3$ in pure zero-Mathlib Lean Core via 2-adic strong induction, quarter-shift counting, self-contained Bézout congruence, and rational nudging + concrete witness `witness_lonely_runner_n3_div4` for `(3, 5, 60)` at `t = 61/480`.
  - **Euclid's General Even Perfect Number Theorem (+1 → 4 thms):** `thm_euclid_even_perfect` ($\forall p \ge 2,\ \mathrm{IsPrime}(2^p - 1) \implies \mathrm{IsPerfect}(2^{p-1}(2^p - 1))$) proved directly against `divSum` + witness `witness_euclid_perfect_28`.
  - **Exact Ramsey Number $R(3,4) = 9$ (+2 → 4 thms):** `thm_ramsey_R34_upper` (complete Handshaking Lemma $9 \times 3 = 27$ odd contradiction on $K_9$ reusing `ramsey_R33_upper`) and `thm_ramsey_R34_lower` (explicit symmetric circulant $C_8(1,4,7)$ coloring on $K_8$) + adversarial refutation `adv_ramsey_R34_not_le_8`.
- **Live Negative Lean 4.35.0 Kernel & Axiom-Gate Rejection (`scripts/test_lean_negative.py`):** Proves empirically on every CI run (3/3 checks) that our active Lean 4.35.0 kernel rejects false Brocard (`6!+1 = 27^2`) and false Lonely Runner (`1/9 >= 1/3`) claims and that our axiom allowlist gate actively catches `sorryAx`.
- **Dual Third-Party Cryptographic Timestamps (`scripts/timestamp_manifest.py`):** Mints and verifies offline both a **DigiCert RFC 3161 TSA reply** (`data/MANIFEST.sha256.tsr`) and a **3-calendar Bitcoin OpenTimestamps proof** (`data/MANIFEST.sha256.ots`) bound to `data/MANIFEST.sha256`, attached to GitHub Releases & SLSA provenance attestations, and registered in `ro-crate-metadata.json`.
- **Mega-Atlas `v2.7.0` Cross-Atlas Sync & Upgraded White Paper (`paper/`):** Synchronized `docs/CROSS_ATLAS_AUDIT_2026-11-25.md` and white paper Table 6 to `unsolved-problems-mega-atlas v2.7.0` (`541f093`, 1,900 macro problems, 103 Lean invariants, 16 archive entries across 76 public repos, strictly `0/1,900` retired); recompiled `Donahue_2026_unsolved_mathematics_atlas.pdf` with 0 warnings / 0 overfull hboxes, byte-identical clean-room arXiv tarball, and visual PDF verification; expanded pytest verification ladder to **70 passing tests**.

### Fixed (Cycle 5 Audit)
- **C5-HOLE-01 (`lean/FormalAtlas/Defs.lean`, `lean/lakefile.toml`):** Lifted `isqrt` binary-search fuel from fixed `32` (which silently capped exactness at $2^{32}$) to `n` and proved `isqrt_spec` unconditionally for ALL $n \in \mathbb{N}$; enabled strict `autoImplicit = false` in `lean/lakefile.toml`.

## [0.5.0] — 2026-11-25

### Added (Cycle 4 Deep Refinement · 8-Domain Lean Core · FAIR Metadata · 10-Page Monograph)
- **Eight-Domain, 69-Declaration Zero-Mathlib Lean 4.35.0 Formal Core (`lean/`):** Doubled headline theorems from `22 → 45` (+ `10` non-vacuity witnesses + `14` adversarial false-variant refutations = **69 audited declarations**, zero `sorry`/`admit`/`native_decide`/custom `axiom`, axioms strictly within `{propext, Classical.choice, Quot.sound}`, 12 requiring zero axioms; all 69 pass 6 independent Lean 4.35.0 kernels + `lake comparator`):
  - **Collatz (+3 → 14 thms):** `thm_collatz_zero_fixed_point`, `thm_collatz_intercept_nonneg`, `thm_collatz_parity_word_length`.
  - **Erdős–Straus (+2 → 5 thms):** `thm_erdos_straus_symmetry` and `thm_erdos_straus_all_le_30`.
  - **Lonely Runner (+3 → 7 thms):** `thm_lonely_runner_period_shift`, `thm_lonely_runner_neg_time`, and `thm_lonely_runner_n3_nondiv4` (4 runners across all `7/8` mod-4 residue combinations with $4 \nmid v_i$).
  - **Brocard (+3 → 7 thms):** `thm_brocard_not_div3_ge_3`, `thm_brocard_mod10_ge_5`, and `thm_brocard_exhaustive_le_20` (through $20!+1 = 2{,}432{,}902{,}008{,}176{,}640{,}001$).
  - **NEW `FormalAtlas/Primes.lean` (4 thms):** Euclid's infinitude of primes, arbitrary prime gaps via $(k+1)!+2$, oddness of primes $\ge 3$, and twin-prime mod-6 rigidity ($p \equiv 5 \pmod 6$ for $p \ge 4$).
  - **NEW `FormalAtlas/Goldbach.lean` (3 thms):** Certified prime-pair decomposition for all even $4 \le n \le 100$, odd binary prime-sum obstruction ($p=2 \lor q=2$), and binary Goldbach failure at $11$.
  - **NEW `FormalAtlas/PerfectNumbers.lean` (3 thms):** Pure algebraic factorization proof of Mersenne prime exponent necessity ($2^a - 1 \mid 2^{ab} - 1$), first four even perfect numbers $\{6, 28, 496, 8128\}$, and exhaustive odd-perfect exclusion $n \le 100$.
  - **NEW `FormalAtlas/Ramsey.lean` (2 thms):** Exact first-principles determination of $R(3,3) = 6$ ($K_6$ pigeonhole upper bound + explicit symmetric $C_5$ coloring on $K_5$).
- **Expanded 10-Page Publication-Grade AMS-LaTeX White Paper (`paper/`):** Upgraded `Donahue_2026_unsolved_mathematics_atlas.tex` (+4 verified references in `references.bib`) with the Top-15 ranked CSS table, 15-field empirical citation-corruption table + TikZ horizontal bar chart, 8-domain 6-kernel TikZ architecture DAG, all 45 formal theorems, Definition & Kernel tables, synchronized `unsolved-problems-mega-atlas v2.4.0` Table 6, and 10-class hardening Table 7 — compiled with **0 warnings / 0 overfull hboxes**, byte-identical clean-room arXiv tarball compile, and full page-by-page visual PDF inspection.
- **FAIR Dataset Descriptors (`ro-crate-metadata.json`, `croissant.json`):** Added RO-Crate 1.1 and MLCommons Croissant 1.0 JSON-LD descriptors, tracked in `data/MANIFEST.sha256` (40 tracked files) and validated in pytest.
- **Live GitHub Pages Auto-Deploy (`.github/workflows/pages.yml`):** Enabled automatic deployment of `_site/index.html` and the upgraded 8-domain, 45-theorem `_site/blueprint.html` on every push to `main`.
- **Cross-Atlas Synchronization (`docs/CROSS_ATLAS_AUDIT_2026-11-25.md`):** Synchronized verbatim with `unsolved-problems-mega-atlas v2.4.0` (1,900 macro problems, 92 Lean invariants, `0/1,900` macro retirements across all 7 companion `0TH-2026-004..012` preprints).

### Fixed (Cycle 4 Hostile Sweep)
- **C4-BUG-01 (`problems/collatz-conjecture/experiments/odd_unit_lock_bridge_refinement.py`):** Fixed real Python `NameError` (`all_die` undefined in `classify_refinement()`, `interpretation` undefined in `run()`); added permanent `ruff --select E9,F63,F7,F82` guard in CI and pytest.
- **C4-ERR-01 (`README.md`, `SECURITY.md`, `docs/{operations,threat-model,glossary}.md`, `docs/adr/0002-multi-kernel-lean-core.md`):** Eliminated all 18 stale pre-migration `formal/` and `Build Standard v1.1.0` references; added permanent stale-reference regression test in pytest.

## [0.4.0] — 2026-11-25

### Added (Three-Cycle Hardening Audit · Build Standard v1.2.0 · Playbook v1.3)
- **Expanded Lean 4.35.0 Multi-Kernel Formal Core (`formal/` → `lean/`):** Migrated package cleanly to `lean/` (retaining redirect stub `formal/ROADMAP.md`) and expanded from 14 → **22 headline theorems** (+ **6 non-vacuity witnesses** + **8 explicit adversarial false-variant refutations** in `lean/Adversarial.lean` = **36 audited declarations**, zero `sorry`/`admit`/`native_decide`/custom `axiom`, axioms strictly within `{propext, Classical.choice, Quot.sound}`, 10 requiring zero axioms):
  - Collatz (+3): Böhm–Sontacchi exact cycle equation (`thm_collatz_cycle_equation`), parity-word cocycle (`thm_collatz_parity_word_append`), and negative integer cycles `-5` & `-17` of true $3n+1$ (`thm_collatz_negative_cycles`).
  - Erdős–Straus (+2): multiplicative closure / prime reduction (`thm_erdos_straus_multiplicative_closure`) and resolution of all 6 smallest Mordell exceptional squares `{121, 169, 289, 361, 529, 841}` (`thm_erdos_straus_mordell_exceptions_small`).
  - Lonely Runner (+1): exact rational speed-scaling invariance (`thm_lonely_runner_speed_scaling`).
  - Brocard (+2): mod-4 parity constraint $n \ge 4 \Rightarrow n!+1 \equiv 1 \pmod 4$ (`thm_brocard_mod4_ge_4`) and exhaustive classification extended to $n \le 15$ (`thm_brocard_exhaustive_le_15`, through $15!+1 = 1{,}307{,}674{,}368{,}001$).
- **Publication-Grade AMS-LaTeX White Paper & arXiv Bundle (`paper/`):** Authored and compiled `paper/Donahue_2026_unsolved_mathematics_atlas.tex` + 100% live-verified `paper/references.bib` via Tectonic 0.17.0 with **0 warnings / 0 overfull hboxes** (`paper/Donahue_2026_unsolved_mathematics_atlas.pdf`, 135.5 KiB) plus clean-room-compiled `paper/arxiv_submission.tar.gz`, bundled into GitHub Release & SLSA provenance attestations.
- **Interactive Lean Proof Blueprint (`_site/blueprint.html`):** Upgraded `scripts/build_site.py` to emit a standalone interactive Proof Blueprint with SVG dependency DAG and filterable 22-theorem explorer alongside `_site/index.html`.
- **Live Crossref + DataCite Retraction Audit (`scripts/check_retractions.py` → `data/retraction-audit.json`):** Audited all **220 primary-source-verified DOIs** (`0` retractions, `3` publisher errata/corrections transparently recorded, `0` network errors).
- **Verbatim `#print axioms` Parity & Palomar Gate (`scripts/check_readme_axioms.py`):** Pasted exact 36-declaration `#print axioms` output into `README.md` (`<!-- AXIOMS:START/END -->`) and wired CI drift & Palomar limit enforcement.
- **Cross-Atlas Resolution Audit (`docs/CROSS_ATLAS_AUDIT_2026-11-25.md`):** Primary-evidence reconciliation of `0thernes/unsolved-problems-mega-atlas` (1,900 problems) ↔ `unsolved-mathematics` (106 problems) ↔ all 11 sibling `0thernes` research repositories (honest verdict: `0/1,900` macro closures, 3 specific 2026 sub-conjecture preprints, 11 partial-progress frontiers).
- **Post-Release Governance & Licensing (`ERRATA.md`, SPDX headers):** Added `ERRATA.md` with append-only correction & withdrawal policy and `SPDX-License-Identifier: MIT` / `CC-BY-4.0` headers across core Python, Lean, and TeX sources.
- **Three-Cycle 10-Class Hardening Report (`docs/reviews/2026-11-25-three-cycle-hardening-audit.md`):** Upgraded to **Build Standard `v1.2.0`** (all 10 finding classes synced live on GitHub labels; `scripts/audit-checks.tsv`, `audit-repo.sh`, `Audit-Repo.ps1` upgraded; **100.0% core and 98.5%+ / 100.0% applicable structure score**).

### Fixed
- **C1-BUG-01 (`scripts/Audit-Repo.ps1`):** Added `[System.IO.Directory]::SetCurrentDirectory($Root)` after `Set-Location` so `.NET` `OpenRead` resolves paths accurately when invoked from another working directory.
- **C1-BUG-02 (`scripts/build_indexes.py`, `scripts/build_review_register.py`) & `C1-ISS-01`:** Enforced `newline="\n"` and normalized 89 tracked CRLF files to LF.
- **C1-CONC-01 (Machine-path privacy leak):** Sanitized local Windows paths (`C:\Users\...`, `Z:\[Vibe...`) across 9 historical July 2026 Collatz experiment files and added a permanent pytest negative guard.
- **C1-CONF-01 (`docs/faq.md`, `CLAIMS.md`, `AUTHORS.md`):** Reconciled historical June 14, 2026 self-review session label (`claude-opus-4-8`) consistently across all documentation.
- **C1-GAP-01 (`.gitignore`):** Added `.hypothesis/`, `lean/.lake/`, `lean/build/`, and `paper/build/`.
- **C1-ERR-01 (`README.md`, `llms-full.txt`, `CLAIMS.md`, `scripts/validate.py`):** Removed stale PR-template mention in `README.md`, corrected `HasErdosStraus` & `schema/problem.schema.json` references, and extended `VERSION` parity checking to `lean/lakefile.toml` and `lean/formalization.yaml`.

## [0.3.1] — 2026-11-23

### Fixed (Hostile Adversarial Second-Pass Audit — Pass 11)
- **Mathematical prose accuracy (`CLAIMS.md` C-03):** Corrected a prose sign inversion in C-03 so it faithfully matches `formal/FormalAtlas/Collatz.lean` (`thm_collatz_positivity_localization`: every **supercritical** word $3^{o(w)} > 2^{|w|}$ satisfies $c(w) \ge 3^{o(w)} - 2^{|w|}$, forcing its rational periodic fixed point $\rho_w \le -1$, while the sibling $3n-1$ barrier admits positive supercritical cycles at $5$ and $17$).
- **Meta-analyses consistency & residual errata (`meta-analyses/`):** Fixed residual inverted Goldbach exponent ($\delta \approx 0.7 \to E(X) \ll X^{0.72}$, $\delta \approx 0.28$) in `meta-analyses/goldbach-conjecture.md`; corrected Escauriaza–Seregin–Šverák year (`2001 → 2003`) in `meta-analyses/navier-stokes-smoothness.md`; resolved body-vs-frontmatter contradiction in `meta-analyses/unit-distance-problem.md` with the May 20, 2026 disproof (`arXiv:2605.20695`); added dated `2026-11-23` Frontier Addenda to 9 additional updated meta-analyses (`lonely-runner`, `hadwiger`, `riemann`, `grand-riemann`, `moving-sofa`, `sunflower`, `union-closed`, `crouzeix`, `sendov`).
- **Linux case-sensitivity parity (`A44`):** Renamed `docs/GLOSSARY.md` → `docs/glossary.md` via `git mv` and updated references in `README.md` and `SUPPORT.md` so Ubuntu CI (`audit-repo.sh`) matches Windows (`Audit-Repo.ps1`) at **98.5% (67/68) overall / 100.0% (28/28) core**.
- **Formal docs & verbatim axiom transparency (`formal/`):** Updated stale `formal/ROADMAP.md` (marking Phase 1 items 1–13 done and 6-kernel verified), cleaned scratch-pad comments in `formal/NonVacuity.lean`, and appended verbatim `#print axioms` output and 6/6 kernel verdicts to `formal/STATEMENT_FIDELITY.md`.
- **Honest outward disclosure (`SUBMISSIONS.md`, `meta-analyses/README.md`, `AUTHORS.md`):** Removed misleading `"put it through a four-model AI review panel"` line in the academic outreach cover-letter template and added ORCID `0009-0006-8168-9648`.
- **Static HTML Atlas builder (`scripts/build_site.py`, `.github/workflows/pages.yml`):** Replaced the placeholder Pages script with a zero-dependency searchable static HTML Atlas generator (`_site/index.html`) + regression test.
- **Additional verified DOIs & live GitHub labels:** Verified Gerver (1992, `10.1007/bf02414066`) and Kallus–Romik (2018, `10.1016/j.aim.2018.10.022`) against Crossref (`443 → 445` API-verified citations); synced all 6 Build Standard finding-class labels (`bug`, `error`, `issue`, `problem`, `dilemma`, `conflict`) + domain labels live on GitHub; added 5 Pass #2 regression tests (**45/45 pytest**, **6/6 mutation kill**).

## [0.3.0] — 2026-11-23

### Added
- **Standalone Lean 4.35.0 Multi-Kernel Formal Core (`formal/`):** Zero-Mathlib formalization proving **14 headline theorems** across 4 open problems (Collatz 8 theorems including Terras parity-word bijection, unconditional Positivity Localization $\rho_w \le -1$, and the $\varepsilon$-invariance $3n-1$ barrier; Erdős–Straus Mordell mod-840 covering 834/840 classes; Lonely Runner all-$n$ sharpness + $n \in \{1, 2\}$; Brocard Brown solutions + exhaustive $n \le 12$), plus `Challenge.lean` + `comparator.json`, `NonVacuity.lean` (6 computable witnesses), `VerifyAxioms.lean` (strictly $\subseteq \{\text{propext}, \text{Classical.choice}, \text{Quot.sound}\}$), and `STATEMENT_FIDELITY.md`. Verified across Lean 4.35.0's bundled independent kernels (`lean`, `leanchecker-paranoid`, `nanoda_bin`, `con-leche`, `con-ron`, plus full `bwrap`-sandboxed 6-kernel `lake check --paranoid` and `lake comparator --paranoid` in Ubuntu CI).
- **Automated Primary-Source Citation Verification (`scripts/verify_citations.py` + `data/citation-verification-log.json`):** Queried all 552 identifier-bearing rows across 106 `papers.md` dossiers against live `export.arxiv.org` and `api.crossref.org` APIs (`network_error: 0`): promoted **443 live-verified rows** to `verified`, and caught & stripped **109 invalid/hallucinated/404 identifiers** (downgraded honestly to `—` / `needs-verification`).
- **Build Standard v1.1.0 & Playbook Governance Suite:** `VERSION`, `CLAIMS.md` (falsification matrix), `LIMITATIONS.md`, `REPLICATION.md`, `ROADMAP.md`, `SECURITY.md`, `SUPPORT.md`, `UPGRADING.md`, `THIRD_PARTY_NOTICES.md`, `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.cursor/rules/build-standard.mdc`, `llms.txt`, `llms-full.txt`, `.editorconfig`, `.env.example`, `.github/labels.tsv`, `pyproject.toml`, `requirements-lock.txt`, `justfile`, `repo.yaml`, `docs/adr/0001–0003`, `docs/configuration.md`, `docs/operations.md`, `docs/threat-model.md`, `docs/faq.md`, `docs/glossary.md`, `docs/run-log.md`, `docs/media/social-preview.svg`, `examples/query_atlas.py`, `scripts/build_data_manifest.py` + `data/MANIFEST.sha256`, and `docs/reviews/2026-11-23-forensic-philosophical-audit.md` (6-class taxonomy + 5W1H + Deductive/Inductive/Abductive & Philosophy of Mathematics analysis + 10-pass review log).
- **Verification Test Ladder (`tests/`):** Added `tests/test_verification_ladder.py` (negative tests, bug-regression tests, golden determinism, schema contracts, Python differential reference oracles for Lean theorems, metamorphic tests), `tests/test_properties.py` (Hypothesis property-based testing), and `tests/mutation_check.py` (100% mutant kill rate across targeted core invariants).
- **Cross-Platform CI & SLSA Provenance Releases:** Upgraded `.github/workflows/ci.yml` (`ubuntu-latest` + `windows-latest`, pytest/Hypothesis/mutation/ruff/mypy/security-hygiene + sandboxed 6-kernel Lean 4.35.0 verification) and added `.github/workflows/release.yml` (`SHA256SUMS` + `actions/attest-build-provenance@v2`).

### Changed
- **Consolidated `codex/collatz-catalog-qa-routing` (PR #2, 30 commits) + July 2–5 tree straight onto `main`** and removed banned `.github/PULL_REQUEST_TEMPLATE.md` (Build Standard R2/R4).
- **2024–2026 Mathematical Frontier Updates (live-verified via arXiv API):** Updated 11 problem dossiers including Erdős Unit Distance (`recently-resolved`, May 20, 2026 disproof `arXiv:2605.20695`), 3D Kakeya (Wang–Zahl `2502.17655`, Guth–Wang–Zahl `2601.14411`, Hong Wang Fields Medal July 2026), Riemann & Grand Riemann (Guth–Maynard `2405.20552` + conservative Nov 2026 Lean frontier watch), Navier–Stokes (Nov 2026 frontier watch), Lonely Runner (`n = 8..13`), Moving Sofa (Baek & Trela), Linear Hadwiger, Sunflower, Union-Closed Sets, Crouzeix, and Sendov.
- **Canonical Identity & Honest Provenance:** Added verified ORCID `0009-0006-8168-9648` and CRediT roles to `CITATION.cff` and `.zenodo.json`; replaced misleading "four-model review panel" wording in `README.md` with transparent `1/4` Claude self-review / `0/106` human peer-review disclosure.
- **Lossless Storage Hygiene:** Losslessly gzip-compressed the 38.6 MB `odd_unit_lock_transition_microscope_d13_R12_N50000_20260705.json` file to 0.64 MB (`.json.gz`), removing the sole file > 5 MB in the working tree.

### Fixed
- **BUG-01:** Fixed silent RAG chunk-ID collisions in `rag/build_corpus.py` (all 3,763 chunks now have globally unique `(slug, section, chunk_idx)` IDs).
- **BUG-02 & BUG-03:** Fixed `scripts/generate.py` to refresh all 106 per-dossier `README.md` rank headers (81 were stale), added deterministic `(-css, slug)` tie-breaking, and pinned `CURRENT_YEAR = 2026`.
- **BUG-04 & BUG-05:** Made `jsonschema` mandatory in `scripts/validate.py` & `scripts/check_papers.py`, added real freshness / `VERSION` parity / relative-link / chunk-uniqueness checks, fixed multi-table `count_table_rows` in `scripts/check_dossiers.py`, and removed environment-dependent `tiktoken` branching in `rag/build_corpus.py`.
- **BUG-06:** Replaced Windows-only `2>NUL` in `Makefile` with POSIX `2>/dev/null` and wired full `pytest` coverage.
- **BUG-07:** Tightened `scripts/proof_claim_sweep.py` to eliminate single-word hedge bypasses (`candidate`/`heuristic`), catching and adding an explicit **WITHDRAWN / REFUTED** retraction banner to `problems/collatz-conjecture/experiments/PROOF-SKETCH-AFFINE-COCYCLE-RIGIDITY-2026.md`.
- **ERR-02 & ERR-03:** Fixed inverted Goldbach exceptional-set exponent ($E(X) \ll X^{0.72}$) and corrected Navier–Stokes Escauriaza–Seregin–Šverák publication year from `2001` to `2003`.

## [0.2.0] — 2026-06-14
### Added
- **Authorship & accreditation to Alexander Donahue** (human-in-the-loop):
  copyright holder on CC BY 4.0 content + MIT code, `CITATION.cff`, `AUTHORS.md`,
  and README credit.
- **AI-Reviewed Meta-Analysis framework**: a four-model AI review panel (Grok,
  Gemini, GPT, Claude) with an honest process spec
  ([docs/review/AI-META-REVIEW.md](docs/review/AI-META-REVIEW.md)), review record
  schema, panel prompt/record template, and an auto-generated review register.
- **Academic-review option**: how-to and responsible-outreach protocol
  ([docs/review/ACADEMIC-REVIEW.md](docs/review/ACADEMIC-REVIEW.md)), an
  academic-review issue template, and an outreach tracker (`SUBMISSIONS.md`).
- **`meta-analyses/`**: AI-assisted meta-analysis write-ups (one per problem),
  each accredited to the author, AI-reviewed in-house by Claude with pending
  slots for GPT/Gemini/Grok, and clearly labeled AI-generated / not peer-reviewed.
- **Integrity gate** `scripts/check_papers.py` (CI-enforced): rejects any
  meta-analysis lacking the honesty banner, accreditation, or review block, or
  containing a "solved" overclaim. Repository made **public**.

## [Unreleased]
### Added
- **Expanded to 106 problems** (wave 4 — crossed 100): added 21 spanning harmonic
  analysis (restriction, Bochner–Riesz), ergodic theory (Furstenberg ×2×3),
  dynamics (Palis, Arnold diffusion), model theory (Cherlin–Zilber),
  combinatorics (Ryser), discrete geometry (Hadwiger covering, Kelvin),
  probability/statistical mechanics (self-avoiding walk, KPZ universality),
  number theory (Carmichael totient, Giuga, Pillai), complex analysis (Brennan),
  algebra (Dixmier), Diophantine geometry (Zilber–Pink), anabelian geometry
  (Grothendieck's section conjecture), Galois representations (Fontaine–Mazur),
  Iwasawa theory (Greenberg), and chromatic homotopy (the telescope conjecture,
  disproved 2023) — each fully authored. RAG corpus now **3,754 chunks
  (~765k tokens)**; **~2,650 flagged citations** (968 high-confidence,
  1,406 needs-verification, 271 ai-suggested, 0 yet human-verified).
- **Expanded to 85 problems** (wave 3): added 25 spanning analytic number theory
  (Grand RH, Elliott–Halberstam, Chowla, Sarnak–Möbius), Diophantine geometry
  (Vojta, Bombieri–Lang, Hall), complex dynamics (MLC), dynamical systems
  (Birkhoff billiards), symplectic/contact (Weinstein), 4-manifolds (smooth
  Poincaré), geometric topology (Borel, Zeeman, Eilenberg–Ganea), knot theory
  (volume, slice–ribbon), graph theory (Erdős–Hajnal, Seymour 2nd neighborhood,
  total coloring), order theory (1/3–2/3), algebraic geometry (Zariski
  cancellation), ring theory (Köthe), model theory (Vaught), modular forms
  (Lehmer τ), and aliquot sequences (Catalan–Dickson) — each fully authored.
  RAG corpus now **3,027 chunks (~617k tokens)**; **~2,120 flagged citations**
  (776 high-confidence, 1,113 needs-verification, 231 ai-suggested, 0 yet human-verified).
- **Expanded to 60 problems** (wave 2): added 20 spanning set theory (Continuum
  Hypothesis, with a new `independent` status), arithmetic geometry (Tate),
  topology / K-theory (Novikov, Baum–Connes, Whitehead, Hilbert–Smith),
  complexity (Unique Games), graph theory (reconstruction, cycle double cover,
  graceful trees, Caccetta–Häggkvist), geometry (moving sofa, unit distance,
  Falconer), algebra (inverse Galois), and number theory (Schinzel H, Artin
  primitive root, Lehmer–Mahler, four exponentials) — each fully authored.
  RAG corpus now **2,106 chunks (~434k tokens)**; **~1,500 flagged citations**
  (525 high-confidence, 760 needs-verification, 210 ai-suggested, 0 yet human-verified).
- **Full dossiers authored for all 40 problems** (EPIC-1): every problem now has
  history, originator biography, attack strategies, notable attempts, **25 key
  papers** and **10 key mathematicians** (each citation verification-flagged),
  and a live-frontier status with cross-links.
- Cross-cutting indexes (`docs/indexes/`): by field, by status, by era,
  originators index, and a **verification dashboard** (1,000 citations:
  357 high-confidence, 501 needs-verification, 142 ai-suggested, 0 yet human-verified).
- Glossary of recurring concepts (`docs/GLOSSARY.md`).
- RAG corpus expanded to **1,403 chunks (~289k tokens)** of real content.
- `scripts/build_indexes.py` and `scripts/check_dossiers.py`; `Makefile` + `build.ps1`.
- Initial repository architecture and single-source-of-truth registry
  (`data/problems.yaml`) with 40 ranked open problems.
- Deterministic ranking engine (`scripts/generate.py`) computing the Composite
  Severity Score (CSS) and scaffolding per-problem dossiers.
- JSON Schemas for problems, papers, and people.
- RAG pipeline: heading/token-aware chunker, zero-dependency BM25 retriever,
  optional sentence-transformers dense index.
- Documentation suite: README, ARCHITECTURE, PHILOSOPHY, ranking methodology,
  sourcing standard, ER model, data model, and the research Kanban board.
- CI/CD workflows (validation, ranking freshness, corpus build) and
  issue/PR templates.

### Pending
- Verification pass on all paper/person citations (EPIC-2) — promote
  `needs-verification` / `ai-suggested` flags to `verified` against primary sources.
- Dense index productionization + optional MCP retrieval server (EPIC-3).
- Breadth expansion to 100+ problems (EPIC-4).

## [0.1.0] — 2026-06-14
- Project genesis. Scaffold, registry, ranking engine, RAG layer, and docs.
