# Catalytic Native Collatz Accelerator (`native/`)

> **Epistemic Scope:** Exact finite computational acceleration and verification instruments for the Collatz research frontier (`problems/collatz-conjecture/`). **Proves zero part of the Collatz Conjecture** (status: `open`). Every mathematical reduction used here is machine-checked in [`lean/FormalAtlas/Collatz.lean`](../../../lean/FormalAtlas/Collatz.lean) (`thm_collatz_odd_unit_lock_valuation_isometry`, `thm_collatz_fine_wilf_spine_ceiling`, `thm_collatz_cylinder_affine_law`, `thm_collatz_catalytic_reversible_cylinder`) and differentially cross-verified bit-for-bit against exact Python `Fraction` and safe Rust oracles.

## Why This Exists (Solving the Laptop Speed & RAM Bottleneck)

The pure-Python experimental labs (`odd_unit_lock_target_tail_lab.py` and `collatz_residue_lab.py`) incurred severe single-core CPU and RAM overhead:
1. `odd_unit_lock_target_tail_lab.py` evaluated exact multi-precision `Fraction` subtractions `v2(rho_t - eta)` over all $|P| \times |T|$ pairs (and stored every `e` in a giant `e_values` list), requiring `~38.7 s` at tiny `s <= 10, t <= 18` and hours / gigabytes of RAM at `t >= 24`.
2. `collatz_residue_lab.py` stored the entire open frontier in a BFS `deque`, consuming hundreds of megabytes of RAM at depth 28 while recomputing `affine_for_low_bits` from scratch at every node.

By combining our **Lean-proved Terras 2-adic valuation isometry** ($v_2(\rho_w - \rho_v) = \operatorname{lcp}(w^\infty, v^\infty)$), our **Lean-proved Fine–Wilf spine ceiling** ($v_2 \le |w| + |v| - \gcd(|w|, |v|) - 1 \le 63$ for depths $\le 32$), **FKM supercritical Lyndon-word generation**, **catalytic in-place bit-reversed prefix slicing** ($O(|T|\log|T| + |P|\cdot 64\log|T|)$), and **catalytic fixed-stack DFS** (`4,096 B` fixed stack, $O(1)$ incremental cylinder lift), `collatz_catalytic.c` achieves **1,683×–7,137× measured 3-run median wall-clock speedups** (`123.134 s → 0.0173 s` on `s<=12, t<=20`) with constant/flat memory (`< 16 MiB` for `884.4M` pairs; `4,096 B` stack through $d=34$) and **zero accuracy or dynamic degradation**.

## Files

| File | Language | Role (Build Standard v1.2.0) |
|---|---|---|
| `collatz_catalytic.c` | C17 + BMI2 intrinsics | Primary exact Odd-Unit-Lock target-tail + catalytic DFS residue-certificate accelerator (`A37`, `B26`) |
| `collatz_catalytic_oracle.rs` | Safe Rust (zero `unsafe`) | Independent second-language cross-verifier (`B11`, `B12`, `B16`) |
| `fuzz_collatz_catalytic.c` | C17 (`libFuzzer` + standalone corpus) | 250,000-case deterministic & libFuzzer invariant fuzzer (`B15`, `B16`) |
| `collatz_asymmetric_hydra.c` | C17 (`-lm`, LP64/LLP64 portable) | Five-Vector Convergent Asymmetric Hydra engine (Adelic Pincer, Minimax Carry-Adversary Game through $2^{22}$, Binary Carry-Avalanche Shockwave, Tropical Karp Mixed-Base Quotients + Positive Boxes, Symbolic LZ76) |
| `collatz_hydra_oracle.rs` | Safe Rust (zero `unsafe`) | Independent second-language bit-exact cross-verifier across all 5 Hydra vectors (`B11`, `B12`, `B16`) |
| `fuzz_collatz_hydra.c` | C17 (`libFuzzer` + standalone corpus) | 250,000-case deterministic & libFuzzer invariant fuzzer verifying sign conjugacy, mod-3 chiral asymmetry, 3-adic intercept units, carry avalanches & LZ76 (`B15`, `B16`) |
| `collatz_chimera.c` | C17 (`-lm`, LP64/LLP64 portable) | Six-Vector Operation Chimera engine (`0.188 s`): Chiral Base-3 $\Phi_3$ Transducer, Non-Normal Commutator $[P_k^+,P_k^-]$ & Archimedean Cut, Catalytic Stackelberg Entropy Game, Sublevel Persistent Homology ($H_0/H_1$) & Forman–Ricci Curvature, Continued-Fraction Steiner Sniper, Base-6 CA Lightcone & Unitary Grover Quantum Walk |
| `collatz_chimera_oracle.rs` | Safe Rust (`#![forbid(unsafe_code)]`) | Independent second-language bit-exact cross-verifier across all 6 Chimera vectors (`B11`, `B12`, `B16`) |
| `fuzz_collatz_chimera.c` | C17 (`libFuzzer` + standalone corpus) | 250,000-case deterministic & libFuzzer invariant fuzzer verifying Dual-Base Halving-Carry Law, Finite-Orbit Base-3 Telescoping Law, $3n-1$ Base-3 Step Law & Steiner Odd-Run Algebra (`B15`, `B16`) |
| `collatz_ouroboros.c` | C17 (exact `u512`, LP64/LLP64) | Five-Vector **Operation Ouroboros** engine (`v0.12.0`): 160-bit dyadic convergent tower ($k \le 24$, Bařina $2^{71}$ sharpness barrier & unconditional $2.302\text{T}$ 1-circuit check), Modular-Mirror isomorphism audit ($M \le 256$), 1-/2-circuit Diophantine sniper (`29,326` templates), `1,000,000`-seed Syracuse cocycle scanner, and $(3x+c)/(qx+1)$ countermodel census |
| `collatz_syracuse_x64.S` | Hand-written x86-64 GAS Assembly | Dual-ABI (Microsoft x64 & System V AMD64) overflow-guarded, branchless-`cmova` Syracuse cocycle kernel (`0.150 s` for `1M` odd seeds / `322.5M` steps/s, **1.24×** over GCC 16.1 `-O3`, `0` mismatches) |
| `collatz_ouroboros.cpp` | C++20 (`std::bit`, `-Wall -Wextra -Werror`) | Independent third-language polyglot oracle achieving 23/23 bit-exact parity (`0.358 s`) |
| `collatz_ouroboros_oracle.rs` | Safe Rust (`#![forbid(unsafe_code)]`) | Independent fourth-language zero-`unsafe` polyglot oracle achieving 23/23 bit-exact parity (`0.447 s`) |
| `collatz_ouroboros_oracle.zig` | Zig 0.17 Native `u512` (`-OReleaseSafe`) | Independent fifth-language polyglot oracle with native `u512` & runtime safety checks achieving 23/23 bit-exact parity (`0.428 s`) |
| `fuzz_collatz_ouroboros.c` | C17 (`libFuzzer` + standalone corpus) | 250,000-case deterministic invariant fuzzer covering all 6 Operation Ouroboros links (raises total repo Collatz fuzzing to **1,000,000 cases**) |

## Build, Sanitize, Fuzz & Verify

```bash
# Release builds (GCC / Clang, LP64 Linux & LLP64 Windows)
gcc -O3 -std=c17 -mbmi2 -Wall -Wextra -Werror collatz_catalytic.c -o collatz_catalytic
./collatz_catalytic self-test
gcc -O3 -std=c17 -Wall -Wextra -Werror collatz_asymmetric_hydra.c -lm -o collatz_hydra
./collatz_hydra self-test
./collatz_hydra run --max-bits 22 --output ../experiments/results/collatz_asymmetric_hydra_20261127.json
gcc -O3 -std=c17 -Wall -Wextra -Werror collatz_chimera.c -lm -o collatz_chimera
./collatz_chimera self-test
./collatz_chimera > ../experiments/results/collatz_chimera_20261206.json
# Operation Ouroboros 5-Language Polyglot Suite (C17+x64-ASM, C++20, Safe Rust, Zig u512)
gcc -O3 -std=c17 -Wall -Wextra -Werror -DCOLLATZ_USE_X64_ASM collatz_ouroboros.c collatz_syracuse_x64.S -o collatz_ouroboros
./collatz_ouroboros --self-test
./collatz_ouroboros --json
g++ -O3 -std=c++20 -Wall -Wextra -Werror collatz_ouroboros.cpp -o collatz_ouroboros_cpp
./collatz_ouroboros_cpp --json
rustc -O collatz_ouroboros_oracle.rs -o collatz_ouroboros_rs && ./collatz_ouroboros_rs
zig build-exe -OReleaseSafe -lc collatz_ouroboros_oracle.zig && ./collatz_ouroboros_oracle

# Sanitizer verification (Linux GCC/Clang ASan+UBSan, or Windows `zig cc -fsanitize=undefined`)
gcc -O1 -g -std=c17 -fsanitize=address,undefined -fno-sanitize-recover=all -Wall -Wextra -Werror collatz_catalytic.c -o collatz_catalytic_san
./collatz_catalytic_san self-test
gcc -O1 -g -std=c17 -fsanitize=address,undefined -fno-sanitize-recover=all -Wall -Wextra -Werror collatz_asymmetric_hydra.c -lm -o collatz_hydra_san
./collatz_hydra_san self-test
gcc -O1 -g -std=c17 -fsanitize=address,undefined -fno-sanitize-recover=all -Wall -Wextra -Werror collatz_chimera.c -lm -o collatz_chimera_san
./collatz_chimera_san self-test

# Fuzz harnesses (1,000,000 combined deterministic cases under ASan + UBSan)
gcc -O2 -std=c17 -DSTANDALONE_FUZZ_MAIN -fsanitize=address,undefined -fno-sanitize-recover=all -Wall -Wextra -Werror fuzz_collatz_catalytic.c -o fuzz_collatz
./fuzz_collatz
gcc -O2 -std=c17 -DSTANDALONE_FUZZ_MAIN -fsanitize=address,undefined -fno-sanitize-recover=all -Wall -Wextra -Werror fuzz_collatz_hydra.c -lm -o fuzz_hydra
./fuzz_hydra
gcc -O2 -std=c17 -fsanitize=address,undefined -fno-sanitize-recover=all -Wall -Wextra -Werror fuzz_collatz_chimera.c -o fuzz_chimera
./fuzz_chimera
gcc -O2 -std=c17 -fsanitize=address,undefined -fno-sanitize-recover=all -Wall -Wextra -Werror fuzz_collatz_ouroboros.c -o fuzz_ouroboros
./fuzz_ouroboros

# Independent safe-Rust cross-oracles (zero unsafe)
rustc -O collatz_catalytic_oracle.rs -o collatz_catalytic_oracle
./collatz_catalytic_oracle target-tail 3 10 1 18
./collatz_catalytic_oracle residue-mine 20
rustc -O collatz_hydra_oracle.rs -o collatz_hydra_oracle
./collatz_hydra_oracle 16
rustc -O collatz_chimera_oracle.rs -o collatz_chimera_oracle
./collatz_chimera_oracle
```

See [`docs/benchmarks.md`](../../../docs/benchmarks.md) and [`docs/COLLATZ-TOOLSTACK-AND-CATALYTIC-AUDIT.md`](../../../docs/COLLATZ-TOOLSTACK-AND-CATALYTIC-AUDIT.md) for measured timings, RAM budgets, differential oracle parity checks, and honest multi-language toolstack evaluation.
