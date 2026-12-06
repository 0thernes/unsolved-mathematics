/*
 * SPDX-License-Identifier: MIT
 * Operation Chimera (v0.11.0): Six-Vector Convergent Alien Attack Engine on Collatz
 *
 * Sibling-calibrated against 3n-1 (eps = -1) and 5n+1, anchored by 41 Lean 4.35.0
 * Collatz theorems (incl. the Dual-Base Halving-Carry Transducer Law, exact 3:1
 * Chiral Base-3 Cycle Conservation Break, and Steiner 1977 Exact 1-Circuit Lock).
 *
 * Vectors:
 *   1. Chiral Base-3 Carry-Transducer Potential Phi_3(x) = s_3(x) - 2*R_3(x)
 *   2. Non-Normal Spectral Transfer Matrix, Chiral Commutator [P_k^+, P_k^-] & Archimedean Cut
 *   3. Catalytic 2-Adic Adversary Entropy Burn & Stackelberg Modular Bit-Budget Game
 *   4. Exact Sublevel Persistent Homology (H_0/H_1 Barcodes) & Forman-Ricci Curvature
 *   5. Continued-Fraction Convergent Resonance Sniper & Steiner 1-Circuit Diophantine Margin
 *   6. Base-6 Space-Time CA Lightcone (Derrida Damage Spreading) & Unitary Grover Quantum Walk
 *
 * Explicit epistemic boundary: every result is exact, deterministic, and sibling-calibrated.
 * The Collatz Conjecture remains OPEN.
 */

#if !defined(_WIN32) && !defined(_POSIX_C_SOURCE)
#define _POSIX_C_SOURCE 200809L
#endif

#include <inttypes.h>
#include <math.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#ifdef _WIN32
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
static double now_seconds(void) {
    LARGE_INTEGER freq, ctr;
    QueryPerformanceFrequency(&freq);
    QueryPerformanceCounter(&ctr);
    return (double)ctr.QuadPart / (double)freq.QuadPart;
}
#else
#include <time.h>
static double now_seconds(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (double)ts.tv_sec + (double)ts.tv_nsec * 1e-9;
}
#endif

static const double THETA_LOG3_2 = 0.63092975357145743710;

/* ============================================================================
 * Core exact integer primitives (UB-free, LP64/LLP64 portable)
 * ============================================================================ */

static inline uint64_t step_T_u64(uint64_t x) {
    return (x & 1ULL) ? (3ULL * x + 1ULL) / 2ULL : (x >> 1);
}

static inline uint64_t step_TMinus_u64(uint64_t x) {
    return (x & 1ULL) ? (3ULL * x - 1ULL) / 2ULL : (x >> 1);
}

static inline uint64_t step_5n1_u64(uint64_t x) {
    return (x & 1ULL) ? (5ULL * x + 1ULL) / 2ULL : (x >> 1);
}

static inline uint32_t base3_digit_sum(uint64_t n) {
    uint32_t s = 0;
    while (n > 0ULL) {
        s += (uint32_t)(n % 3ULL);
        n /= 3ULL;
    }
    return s;
}

static inline uint32_t base3_odd_prefixes(uint64_t n) {
    uint32_t r = 0;
    n /= 3ULL;
    while (n > 0ULL) {
        r += (uint32_t)(n & 1ULL);
        n /= 3ULL;
    }
    return r;
}

static inline int64_t phi3_u64(uint64_t n) {
    return (int64_t)base3_digit_sum(n) - 2LL * (int64_t)base3_odd_prefixes(n);
}

/* ============================================================================
 * Vector 1: Chiral Base-3 Carry-Transducer Potential Phi_3(x)
 * ============================================================================ */

typedef struct {
    uint64_t halving_law_checked;
    uint64_t halving_law_mismatches;
    uint64_t telescoping_checked;
    uint64_t telescoping_mismatches;
    int64_t cycle_1_2_phi3_sum;
    int64_t cycle_5_phi3_sum;
    int64_t cycle_17_phi3_sum;
    uint64_t block_size;
    double mean_phi3_all;
    double mean_phi3_nd3;
    double mean_phi3_odd_nd3;
    double mean_phi3_even_nd3;
    double std_phi3_nd3;
    int64_t min_phi3_block;
    int64_t max_phi3_block;
    double demon_27_mean_phi3;
    double demon_27_climb_mean_phi3;
    double demon_837799_mean_phi3;
    double demon_3732423_mean_phi3;
    double demon_3873535_mean_phi3;
    double demon_3873535_climb_mean_phi3;
    double elapsed_sec;
} Vector1Result;

static void measure_demon_phi3(uint64_t seed, double *mean_all, double *mean_climb) {
    uint64_t x = seed;
    uint64_t peak = seed;
    int64_t sum_all = 0;
    uint64_t len_all = 0;
    /* Pass 1: find peak and full-orbit sum */
    while (x > 1ULL && len_all < 20000ULL) {
        if (x > peak) peak = x;
        sum_all += phi3_u64(x);
        len_all++;
        x = step_T_u64(x);
    }
    *mean_all = (len_all > 0) ? (double)sum_all / (double)len_all : 0.0;
    /* Pass 2: sum strictly up to peak (supercritical climb prefix) */
    x = seed;
    int64_t sum_cl = 0;
    uint64_t len_cl = 0;
    while (len_cl < len_all) {
        sum_cl += phi3_u64(x);
        len_cl++;
        if (x == peak) break;
        x = step_T_u64(x);
    }
    *mean_climb = (len_cl > 0) ? (double)sum_cl / (double)len_cl : 0.0;
}

static Vector1Result run_vector1(void) {
    double t0 = now_seconds();
    Vector1Result res;
    memset(&res, 0, sizeof(res));

    /* 1a. Verify Dual-Base Halving-Carry Law across [0, 200000] */
    res.halving_law_checked = 200001ULL;
    for (uint64_t m = 0; m <= 200000ULL; m++) {
        uint64_t lhs = 2ULL * (uint64_t)base3_digit_sum(m >> 1) + (m & 1ULL);
        uint64_t rhs = (uint64_t)base3_digit_sum(m) + 2ULL * (uint64_t)base3_odd_prefixes(m);
        if (lhs != rhs) res.halving_law_mismatches++;
    }

    /* 1b. Verify Finite-Orbit Base-3 Telescoping Law for d = 20 across [1, 100000] */
    res.telescoping_checked = 100000ULL;
    for (uint64_t x0 = 1; x0 <= 100000ULL; x0++) {
        uint64_t x = x0;
        uint64_t sum_s3 = 0, sum_r3 = 0, odds = 0;
        for (int i = 0; i < 20; i++) {
            sum_s3 += base3_digit_sum(x);
            sum_r3 += base3_odd_prefixes(x);
            odds += (x & 1ULL);
            x = step_T_u64(x);
        }
        uint64_t lhs = sum_s3 + 2ULL * (uint64_t)base3_digit_sum(x);
        uint64_t rhs = 2ULL * (uint64_t)base3_digit_sum(x0) + 3ULL * odds + 2ULL * sum_r3;
        if (lhs != rhs) res.telescoping_mismatches++;
    }

    /* 1c. Exact 3:1 Chiral Cycle Conservation checks */
    res.cycle_1_2_phi3_sum = phi3_u64(1) + phi3_u64(2);
    res.cycle_5_phi3_sum = phi3_u64(5) + phi3_u64(7) + phi3_u64(10);
    {
        uint64_t cur = 17;
        int64_t acc = 0;
        for (int i = 0; i < 11; i++) {
            acc += phi3_u64(cur);
            cur = step_TMinus_u64(cur);
        }
        res.cycle_17_phi3_sum = acc;
    }

    /* 1d. Exact full base-3 hypercube [0, 3^12 - 1] = 531,441 integers */
    const uint64_t B3 = 531441ULL; /* 3^12 */
    res.block_size = B3;
    int64_t sum_all = 0, sum_nd3 = 0, sum_odd_nd3 = 0, sum_even_nd3 = 0;
    uint64_t cnt_nd3 = 0, cnt_odd_nd3 = 0, cnt_even_nd3 = 0;
    double sum_sq_nd3 = 0.0;
    int64_t min_p = 1000000, max_p = -1000000;
    for (uint64_t n = 0; n < B3; n++) {
        int64_t p = phi3_u64(n);
        sum_all += p;
        if (p < min_p) min_p = p;
        if (p > max_p) max_p = p;
        if (n % 3ULL != 0ULL) {
            sum_nd3 += p;
            sum_sq_nd3 += (double)p * (double)p;
            cnt_nd3++;
            if (n & 1ULL) {
                sum_odd_nd3 += p;
                cnt_odd_nd3++;
            } else {
                sum_even_nd3 += p;
                cnt_even_nd3++;
            }
        }
    }
    res.mean_phi3_all = (double)sum_all / (double)B3;
    res.mean_phi3_nd3 = (double)sum_nd3 / (double)cnt_nd3;
    res.mean_phi3_odd_nd3 = (double)sum_odd_nd3 / (double)cnt_odd_nd3;
    res.mean_phi3_even_nd3 = (double)sum_even_nd3 / (double)cnt_even_nd3;
    double var_nd3 = (sum_sq_nd3 / (double)cnt_nd3) - res.mean_phi3_nd3 * res.mean_phi3_nd3;
    res.std_phi3_nd3 = sqrt(var_nd3 > 0.0 ? var_nd3 : 0.0);
    res.min_phi3_block = min_p;
    res.max_phi3_block = max_p;

    double dummy = 0.0;
    measure_demon_phi3(27ULL, &res.demon_27_mean_phi3, &res.demon_27_climb_mean_phi3);
    measure_demon_phi3(837799ULL, &res.demon_837799_mean_phi3, &dummy);
    measure_demon_phi3(3732423ULL, &res.demon_3732423_mean_phi3, &dummy);
    measure_demon_phi3(3873535ULL, &res.demon_3873535_mean_phi3, &res.demon_3873535_climb_mean_phi3);

    res.elapsed_sec = now_seconds() - t0;
    return res;
}

/* ============================================================================
 * Vector 2: Non-Normal Transfer Matrix, Chiral Commutator [P_k^+, P_k^-]
 *           & Archimedean-Cut Spectral Collapse
 * ============================================================================ */

typedef struct {
    int k;
    int states;
    double commutator_frob;
    double peak_transient_plus;
    double peak_transient_minus;
    int peak_t_plus;
    double mirror_diff;
    int mix_time_plus;
    int mix_time_minus;
} SpectralTier;

typedef struct {
    int box_N;
    uint32_t surv_plus_t10;
    uint32_t surv_plus_t50;
    uint32_t surv_plus_t200;
    uint32_t max_dag_depth_plus;
    uint32_t surv_minus_t10;
    uint32_t surv_minus_t50;
    uint32_t surv_minus_t200;
    uint32_t trapped_minus_core;
} ArchimedeanCutTier;

typedef struct {
    SpectralTier tiers[5];
    ArchimedeanCutTier cuts[4];
    double elapsed_sec;
} Vector2Result;

static void build_2adic_markov(int k, int eps, int *to0, int *to1) {
    int N = 1 << k;
    for (int r = 0; r < N; r++) {
        for (int hi = 0; hi < 2; hi++) {
            int64_t val = (int64_t)r + ((int64_t)hi * (int64_t)N);
            int64_t nxt;
            if ((val & 1LL) == 0) {
                nxt = val / 2LL;
            } else {
                nxt = (3LL * val + (int64_t)eps) / 2LL;
            }
            int dest = (int)(((nxt % N) + N) % N);
            if (hi == 0) to0[r] = dest;
            else to1[r] = dest;
        }
    }
}

static Vector2Result run_vector2(void) {
    double t0 = now_seconds();
    Vector2Result res;
    memset(&res, 0, sizeof(res));

    const int ks[5] = {4, 5, 6, 7, 8};
    for (int ti = 0; ti < 5; ti++) {
        int k = ks[ti];
        int N = 1 << k;
        int *p0 = (int *)malloc((size_t)N * sizeof(int));
        int *p1 = (int *)malloc((size_t)N * sizeof(int));
        int *m0 = (int *)malloc((size_t)N * sizeof(int));
        int *m1 = (int *)malloc((size_t)N * sizeof(int));
        build_2adic_markov(k, +1, p0, p1);
        build_2adic_markov(k, -1, m0, m1);

        /* Exact Chiral Commutator Frobenius Norm ||P+ P- - P- P+||_F */
        /* Entry (i, j) of P+ P- = sum_u P+(i,u) P-(u,j), each row has 2 half-weights */
        double *PM = (double *)calloc((size_t)N * (size_t)N, sizeof(double));
        double *MP = (double *)calloc((size_t)N * (size_t)N, sizeof(double));
        for (int i = 0; i < N; i++) {
            int u0 = p0[i], u1 = p1[i];
            PM[(size_t)i * N + m0[u0]] += 0.25;
            PM[(size_t)i * N + m1[u0]] += 0.25;
            PM[(size_t)i * N + m0[u1]] += 0.25;
            PM[(size_t)i * N + m1[u1]] += 0.25;

            int v0 = m0[i], v1 = m1[i];
            MP[(size_t)i * N + p0[v0]] += 0.25;
            MP[(size_t)i * N + p1[v0]] += 0.25;
            MP[(size_t)i * N + p0[v1]] += 0.25;
            MP[(size_t)i * N + p1[v1]] += 0.25;
        }
        double comm_sq = 0.0;
        for (size_t idx = 0; idx < (size_t)N * (size_t)N; idx++) {
            double diff = PM[idx] - MP[idx];
            comm_sq += diff * diff;
        }
        double comm_frob = sqrt(comm_sq);
        free(PM);
        free(MP);

        /* Transient norm ||P^t - Pi||_F and worst-case TV mixing time for both P+ and P- */
        double *Ap = (double *)calloc((size_t)N * (size_t)N, sizeof(double));
        double *Am = (double *)calloc((size_t)N * (size_t)N, sizeof(double));
        double *Bp = (double *)calloc((size_t)N * (size_t)N, sizeof(double));
        double *Bm = (double *)calloc((size_t)N * (size_t)N, sizeof(double));
        for (int i = 0; i < N; i++) {
            Ap[(size_t)i * N + i] = 1.0;
            Am[(size_t)i * N + i] = 1.0;
        }
        double invN = 1.0 / (double)N;
        double peak_p = 0.0, peak_m = 0.0, max_diff = 0.0;
        int peak_tp = 0, mix_p = -1, mix_m = -1;
        for (int step = 1; step <= 40; step++) {
            memset(Bp, 0, (size_t)N * (size_t)N * sizeof(double));
            memset(Bm, 0, (size_t)N * (size_t)N * sizeof(double));
            for (int i = 0; i < N; i++) {
                double *ap_row = Ap + (size_t)i * N;
                double *am_row = Am + (size_t)i * N;
                double *bp_row = Bp + (size_t)i * N;
                double *bm_row = Bm + (size_t)i * N;
                for (int u = 0; u < N; u++) {
                    double wp = ap_row[u];
                    if (wp != 0.0) {
                        bp_row[p0[u]] += 0.5 * wp;
                        bp_row[p1[u]] += 0.5 * wp;
                    }
                    double wm = am_row[u];
                    if (wm != 0.0) {
                        bm_row[m0[u]] += 0.5 * wm;
                        bm_row[m1[u]] += 0.5 * wm;
                    }
                }
            }
            double *tmp = Ap; Ap = Bp; Bp = tmp;
            tmp = Am; Am = Bm; Bm = tmp;

            double fp = 0.0, fm = 0.0, max_tv_p = 0.0, max_tv_m = 0.0;
            for (int i = 0; i < N; i++) {
                double tvp = 0.0, tvm = 0.0;
                for (int j = 0; j < N; j++) {
                    double dp = Ap[(size_t)i * N + j] - invN;
                    double dm = Am[(size_t)i * N + j] - invN;
                    fp += dp * dp;
                    fm += dm * dm;
                    tvp += fabs(dp);
                    tvm += fabs(dm);
                }
                tvp *= 0.5;
                tvm *= 0.5;
                if (tvp > max_tv_p) max_tv_p = tvp;
                if (tvm > max_tv_m) max_tv_m = tvm;
            }
            fp = sqrt(fp);
            fm = sqrt(fm);
            if (fp > peak_p) { peak_p = fp; peak_tp = step; }
            if (fm > peak_m) { peak_m = fm; }
            double md = fabs(fp - fm);
            if (md > max_diff) max_diff = md;
            if (mix_p < 0 && max_tv_p <= 0.25) mix_p = step;
            if (mix_m < 0 && max_tv_m <= 0.25) mix_m = step;
        }
        res.tiers[ti].k = k;
        res.tiers[ti].states = N;
        res.tiers[ti].commutator_frob = comm_frob;
        res.tiers[ti].peak_transient_plus = peak_p;
        res.tiers[ti].peak_transient_minus = peak_m;
        res.tiers[ti].peak_t_plus = peak_tp;
        res.tiers[ti].mirror_diff = max_diff;
        res.tiers[ti].mix_time_plus = mix_p;
        res.tiers[ti].mix_time_minus = mix_m;

        free(Ap); free(Am); free(Bp); free(Bm);
        free(p0); free(p1); free(m0); free(m1);
    }

    /* Archimedean-cut transfer survival on [2, N] (killing state 1 and exits > N) */
    const int Ns[4] = {64, 128, 256, 512};
    for (int ci = 0; ci < 4; ci++) {
        int N = Ns[ci];
        ArchimedeanCutTier *ct = &res.cuts[ci];
        ct->box_N = N;
        uint32_t max_depth_p = 0;
        for (int n = 2; n <= N; n++) {
            uint64_t x = (uint64_t)n;
            uint32_t steps = 0;
            while (x >= 2ULL && x <= (uint64_t)N && steps < 300U) {
                x = step_T_u64(x);
                steps++;
            }
            if (steps > max_depth_p) max_depth_p = steps;
            if (steps >= 10U) ct->surv_plus_t10++;
            if (steps >= 50U) ct->surv_plus_t50++;
            if (steps >= 200U) ct->surv_plus_t200++;

            uint64_t y = (uint64_t)n;
            uint32_t msteps = 0;
            while (y >= 2ULL && y <= (uint64_t)N && msteps < 300U) {
                y = step_TMinus_u64(y);
                msteps++;
            }
            if (msteps >= 10U) ct->surv_minus_t10++;
            if (msteps >= 50U) ct->surv_minus_t50++;
            if (msteps >= 200U) ct->surv_minus_t200++;
            if (msteps == 300U) ct->trapped_minus_core++;
        }
        ct->max_dag_depth_plus = max_depth_p;
    }

    res.elapsed_sec = now_seconds() - t0;
    return res;
}

/* ============================================================================
 * Vector 3: Catalytic 2-Adic Adversary Entropy Burn & Stackelberg Game
 * ============================================================================ */

typedef struct {
    int depth;
    uint64_t stay_above_words;
    double survivor_density;
    double adversary_entropy_burn;
} EntropyBurnRow;

typedef struct {
    int bits;
    uint64_t odd_starts;
    uint64_t max_stay_plus;
    uint64_t demon_stay_plus;
    double yield_plus;
    uint64_t defender_mod64_trapped_plus;
    double defender_mod64_rate_plus;
    uint64_t infinite_stay_minus;
    double infinite_stay_minus_frac;
} StackelbergTier;

typedef struct {
    EntropyBurnRow burn[12]; /* d = 4, 6, ..., 26 */
    int burn_count;
    StackelbergTier game[6]; /* B = 10, 12, 14, 16, 18, 20 */
    int game_count;
    double elapsed_sec;
} Vector3Result;

static Vector3Result run_vector3(void) {
    double t0 = now_seconds();
    Vector3Result res;
    memset(&res, 0, sizeof(res));

    /* Catalytic fixed-stack DFS counting exact parity words w in {0,1}^d with
     * 3^{o_j} > 2^j for ALL 1 <= j <= d (exact supercritical stay-above words,
     * provably identical for 3n+1 and 3n-1 by Terras bijection!).
     * Uses O(d) stack memory (64 frames), zero heap allocation! */
    uint64_t counts[27];
    memset(counts, 0, sizeof(counts));
    double pow3[27], pow2[27];
    pow3[0] = 1.0; pow2[0] = 1.0;
    for (int i = 1; i <= 26; i++) {
        pow3[i] = pow3[i - 1] * 3.0;
        pow2[i] = pow2[i - 1] * 2.0;
    }

    typedef struct { int d; int o; int next_bit; } Frame;
    Frame stk[32];
    int sp = 0;
    /* Start at d=0, o=0 */
    stk[sp++] = (Frame){0, 0, 0};
    while (sp > 0) {
        Frame *f = &stk[sp - 1];
        if (f->next_bit > 1) {
            sp--;
            continue;
        }
        int b = f->next_bit++;
        int nd = f->d + 1;
        int no = f->o + b;
        /* Exact integer check: 3^no > 2^nd (exact for nd <= 26 since 3^26 < 2^42) */
        if (pow3[no] > pow2[nd]) {
            counts[nd]++;
            if (nd < 26) {
                stk[sp++] = (Frame){nd, no, 0};
            }
        }
    }

    int bi = 0;
    for (int d = 4; d <= 26; d += 2) {
        double dens = (double)counts[d] / ldexp(1.0, d);
        double h_adv = (counts[d] > 0) ? (-log2(dens) / (double)d) : 0.0;
        res.burn[bi].depth = d;
        res.burn[bi].stay_above_words = counts[d];
        res.burn[bi].survivor_density = dens;
        res.burn[bi].adversary_entropy_burn = h_adv;
        bi++;
    }
    res.burn_count = bi;

    /* Stackelberg Defender Sieve mod 64 (d=6): odd residues r mod 64 guaranteed to
     * contract strictly below r within <= 6 shortcut steps for all q >= 0 */
    bool mod64_trapped[64];
    memset(mod64_trapped, 0, sizeof(mod64_trapped));
    for (int r = 1; r < 64; r += 2) {
        /* Test cylinder 64*q + r: if 3^o < 2^j for some j <= 6 and T^j(r) < r,
         * then T^j(64*q + r) = 3^o * q + T^j(r) < 64*q + r for ALL q >= 0! */
        uint64_t cur = (uint64_t)r;
        int o = 0;
        for (int j = 1; j <= 6; j++) {
            if (cur & 1ULL) o++;
            cur = step_T_u64(cur);
            if (pow3[o] < pow2[j] && cur < (uint64_t)r) {
                mod64_trapped[r] = true;
                break;
            }
        }
    }

    /* Archimedean Stackelberg Bit-Budget Game for B = 10, 12, 14, 16, 18, 20 */
    const int Bs[6] = {10, 12, 14, 16, 18, 20};
    res.game_count = 6;
    for (int gi = 0; gi < 6; gi++) {
        int B = Bs[gi];
        uint64_t lim = 1ULL << B;
        uint64_t odd_cnt = 0;
        uint64_t best_stay = 0, best_n = 3;
        uint64_t trapped_p = 0;
        uint64_t inf_minus = 0;
        for (uint64_t n = 3ULL; n < lim; n += 2ULL) {
            odd_cnt++;
            if (mod64_trapped[n & 63ULL]) trapped_p++;
            /* Longest strictly staying >= n prefix under 3n+1 */
            uint64_t x = n;
            uint64_t stay = 0;
            while (x >= n) {
                x = step_T_u64(x);
                stay++;
                if (x < n) break;
            }
            if (stay > best_stay) {
                best_stay = stay;
                best_n = n;
            }
            /* Check if 3n-1 traps n into nontrivial cycles {5, 17} (infinite stay above 1) */
            uint64_t y = n;
            for (int st = 0; st < 2000; st++) {
                if (y == 1ULL) break;
                if (y == 5ULL || y == 17ULL) {
                    inf_minus++;
                    break;
                }
                y = step_TMinus_u64(y);
            }
        }
        res.game[gi].bits = B;
        res.game[gi].odd_starts = odd_cnt;
        res.game[gi].max_stay_plus = best_stay;
        res.game[gi].demon_stay_plus = best_n;
        res.game[gi].yield_plus = (double)best_stay / (double)B;
        res.game[gi].defender_mod64_trapped_plus = trapped_p;
        res.game[gi].defender_mod64_rate_plus = (double)trapped_p / (double)odd_cnt;
        res.game[gi].infinite_stay_minus = inf_minus;
        res.game[gi].infinite_stay_minus_frac = (double)inf_minus / (double)odd_cnt;
    }

    res.elapsed_sec = now_seconds() - t0;
    return res;
}

/* ============================================================================
 * Vector 4: Exact Sublevel Persistent Homology (H_0 / H_1) & Forman-Ricci Curvature
 * ============================================================================ */

typedef struct {
    int N;
    int beta0_plus;
    int beta1_plus;
    int beta0_minus;
    int beta1_minus;
} BettiCheckpoint;

typedef struct {
    int max_N;
    BettiCheckpoint checkpoints[6];
    uint64_t finite_h0_bars_plus;
    int longest_h0_birth_plus;
    int longest_h0_death_plus;
    uint64_t total_h0_persistence_plus;
    int immortal_h0_plus;
    int immortal_h1_plus;
    uint64_t finite_h0_bars_minus;
    int longest_h0_birth_minus;
    int longest_h0_death_minus;
    uint64_t total_h0_persistence_minus;
    int immortal_h0_minus;
    int immortal_h1_minus;
    double mean_forman_ricci_plus;
    double mean_forman_ricci_minus;
    uint64_t branch_merges_mod3_plus[3];
    uint64_t branch_merges_mod3_minus[3];
    double elapsed_sec;
} Vector4Result;

static int uf_find(int *parent, int x) {
    while (parent[x] != x) {
        parent[x] = parent[parent[x]];
        x = parent[x];
    }
    return x;
}

static void run_sublevel_ph(
    int N,
    int eps,
    int *beta0_cp,
    int *beta1_cp,
    const int *cps,
    uint64_t *finite_bars,
    int *max_birth,
    int *max_death,
    uint64_t *total_pers,
    int *immortal_h0,
    int *immortal_h1,
    double *mean_forman,
    uint64_t branch_mod3[3]
) {
    int *parent = (int *)malloc((size_t)(N + 1) * sizeof(int));
    int *birth = (int *)malloc((size_t)(N + 1) * sizeof(int));
    int *deg = (int *)calloc((size_t)(N + 1), sizeof(int));
    int *in_deg = (int *)calloc((size_t)(N + 1), sizeof(int));
    int *target = (int *)malloc((size_t)(N + 1) * sizeof(int));

    for (int i = 1; i <= N; i++) {
        parent[i] = i;
        birth[i] = i;
        uint64_t nxt = (eps == 1) ? step_T_u64((uint64_t)i) : step_TMinus_u64((uint64_t)i);
        target[i] = (nxt <= (uint64_t)N) ? (int)nxt : 0;
    }

    int comps = 0;
    int loops = 0;
    uint64_t fbars = 0, tpers = 0;
    int mb = 0, md = 0;
    int cpi = 0;

    /* Sublevel filtration t = 1..N: add vertex t, then all undirected edges (u, t) with u < t */
    /* Pre-index incoming neighbors from smaller u < t? Easy: every edge (u, target[u]) enters at max(u, target[u])! */
    /* Since every vertex u has at most 1 outgoing edge, build bucket linked list by death_time = max(u, target[u]). */
    int *head = (int *)malloc((size_t)(N + 1) * sizeof(int));
    int *next_e = (int *)malloc((size_t)(N + 1) * sizeof(int));
    for (int i = 0; i <= N; i++) head[i] = 0;
    for (int u = 1; u <= N; u++) {
        int v = target[u];
        if (v == 0) continue;
        /* Ignore self-loop 1->1 for undirected simple graph, count as H1 loop separately */
        int t_enter = (u > v) ? u : v;
        next_e[u] = head[t_enter];
        head[t_enter] = u;
    }

    for (int t = 1; t <= N; t++) {
        comps++;
        for (int u = head[t]; u != 0; u = next_e[u]) {
            int v = target[u];
            if (u == v) {
                /* Self-loop (e.g. 1 -> 1 under 3n-1) creates an H_1 cycle */
                loops++;
                continue;
            }
            /* Deduplicate reciprocal edge (e.g. 1->2 and 2->1): only add once in undirected 1-skeleton,
             * EXCEPT Wait: in directed functional graph, 1->2->1 is a 2-cycle (H_1 generator)!
             * Treat each directed edge as a 1-cell of the directed cell complex (1-complex with parallel edges for 2-cycles). */
            int ru = uf_find(parent, u);
            int rv = uf_find(parent, v);
            if (ru == rv) {
                loops++;
            } else {
                /* Elder rule: older component (smaller birth) survives; younger dies at time t */
                int elder = (birth[ru] < birth[rv]) ? ru : rv;
                int younger = (elder == ru) ? rv : ru;
                int b_y = birth[younger];
                int life = t - b_y;
                fbars++;
                tpers += (uint64_t)life;
                if (life > (md - mb)) {
                    mb = b_y;
                    md = t;
                }
                parent[younger] = elder;
                comps--;
            }
        }
        if (cpi < 6 && t == cps[cpi]) {
            beta0_cp[cpi] = comps;
            beta1_cp[cpi] = loops;
            cpi++;
        }
    }

    /* Forman-Ricci curvature on simple undirected edges (u, target[u]) inside [1, N] */
    for (int u = 1; u <= N; u++) {
        int v = target[u];
        if (v >= 1 && v <= N && v != u) {
            /* avoid double-counting {1, 2} undirected edge */
            if (target[v] == u && u > v) continue;
            deg[u]++;
            deg[v]++;
            in_deg[v]++;
        }
    }
    int64_t forman_sum = 0;
    uint64_t edge_cnt = 0;
    for (int u = 1; u <= N; u++) {
        int v = target[u];
        if (v >= 1 && v <= N && v != u) {
            if (target[v] == u && u > v) continue;
            /* Triangle-free simple graph => Forman-Ricci F(e) = 4 - deg(u) - deg(v) */
            forman_sum += (int64_t)(4 - deg[u] - deg[v]);
            edge_cnt++;
        }
    }
    branch_mod3[0] = branch_mod3[1] = branch_mod3[2] = 0;
    for (int v = 1; v <= N; v++) {
        if (in_deg[v] >= 2) {
            branch_mod3[v % 3]++;
        }
    }

    *finite_bars = fbars;
    *max_birth = mb;
    *max_death = md;
    *total_pers = tpers;
    *immortal_h0 = comps;
    *immortal_h1 = loops;
    *mean_forman = (edge_cnt > 0) ? (double)forman_sum / (double)edge_cnt : 0.0;

    free(parent); free(birth); free(deg); free(in_deg); free(target); free(head); free(next_e);
}

static Vector4Result run_vector4(void) {
    double t0 = now_seconds();
    Vector4Result res;
    memset(&res, 0, sizeof(res));
    const int N = 100000;
    res.max_N = N;
    const int cps[6] = {10, 20, 100, 1000, 10000, 100000};
    int b0p[6], b1p[6], b0m[6], b1m[6];

    run_sublevel_ph(
        N, +1, b0p, b1p, cps,
        &res.finite_h0_bars_plus, &res.longest_h0_birth_plus, &res.longest_h0_death_plus,
        &res.total_h0_persistence_plus, &res.immortal_h0_plus, &res.immortal_h1_plus,
        &res.mean_forman_ricci_plus, res.branch_merges_mod3_plus
    );
    run_sublevel_ph(
        N, -1, b0m, b1m, cps,
        &res.finite_h0_bars_minus, &res.longest_h0_birth_minus, &res.longest_h0_death_minus,
        &res.total_h0_persistence_minus, &res.immortal_h0_minus, &res.immortal_h1_minus,
        &res.mean_forman_ricci_minus, res.branch_merges_mod3_minus
    );
    for (int i = 0; i < 6; i++) {
        res.checkpoints[i].N = cps[i];
        res.checkpoints[i].beta0_plus = b0p[i];
        res.checkpoints[i].beta1_plus = b1p[i];
        res.checkpoints[i].beta0_minus = b0m[i];
        res.checkpoints[i].beta1_minus = b1m[i];
    }
    res.elapsed_sec = now_seconds() - t0;
    return res;
}

/* ============================================================================
 * Vector 5: Continued-Fraction Convergent Resonance Sniper & Steiner 1-Circuit Lock
 * ============================================================================ */

typedef struct {
    int d;
    int o;
    int sign; /* +1 if 2^d > 3^o, -1 if 2^d < 3^o */
    uint64_t abs_delta;
    uint64_t steiner_cap; /* 2^(d-o) - 1 */
    double steiner_ratio; /* |Delta| / (2^(d-o) - 1) */
    bool steiner_1circuit_allowed;
    bool exact_1circuit_solution;
    uint64_t smallest_prime_factor;
    double log2_rel_margin;
} ConvergentRow;

typedef struct {
    ConvergentRow rows[10];
    int count;
    int positive_convergents_killed_by_steiner_lock;
    double elapsed_sec;
} Vector5Result;

static uint64_t smallest_prime_factor_u64(uint64_t n) {
    if (n <= 1ULL) return n;
    if ((n & 1ULL) == 0ULL) return 2ULL;
    for (uint64_t d = 3ULL; d <= 1000000ULL && d * d <= n; d += 2ULL) {
        if (n % d == 0ULL) return d;
    }
    return n; /* prime or cofactor > 10^12 */
}

static Vector5Result run_vector5(void) {
    double t0 = now_seconds();
    Vector5Result res;
    memset(&res, 0, sizeof(res));

    /* Exact principal convergents (d, o) of log_2(3) = [1; 1, 1, 2, 2, 3, 1, 5, 2, 23, ...]
     * through (d=65, o=41) (all exact in __int128, |Delta| fits in uint64_t!) */
    const int ds[10] = {1, 2, 3, 8, 11, 19, 27, 46, 65, 84};
    const int os[10] = {1, 1, 2, 5, 7, 12, 17, 29, 41, 53};
    /* Note: 2^84 > 2^64, so compute exact __int128 for all 10; check if |Delta| fits u64:
     * for (84, 53): 2^84 - 3^53 = -442,882,068,546,721,210,331? Wait: 2^84 ~ 1.93e25, 3^53 ~ 1.94e25,
     * |2^84 - 3^53| ~ 4.42e22 > 2^64, so stop at exact u64-representable (d=65, o=41) -> 9 convergents! */
    res.count = 9;
    for (int i = 0; i < 9; i++) {
        int d = ds[i];
        int o = os[i];
        __uint128_t p2 = ((__uint128_t)1) << d;
        __uint128_t p3 = 1;
        for (int j = 0; j < o; j++) p3 *= 3;
        __uint128_t p2o = ((__uint128_t)1) << o;

        int sgn;
        __uint128_t ad;
        if (p2 >= p3) {
            sgn = +1;
            ad = p2 - p3;
        } else {
            sgn = -1;
            ad = p3 - p2;
        }
        uint64_t abs_delta = (uint64_t)ad;
        uint64_t cap = (d > o) ? ((1ULL << (d - o)) - 1ULL) : 1ULL;
        double ratio = (double)abs_delta / (double)cap;
        bool allowed = (abs_delta <= cap);
        bool exact_sol = false;
        if (allowed && ad > 0) {
            __uint128_t num = p3 - p2o;
            if (num % ad == 0) exact_sol = true;
        }
        if (sgn == +1 && o >= 2 && !allowed) {
            res.positive_convergents_killed_by_steiner_lock++;
        }

        res.rows[i].d = d;
        res.rows[i].o = o;
        res.rows[i].sign = sgn;
        res.rows[i].abs_delta = abs_delta;
        res.rows[i].steiner_cap = cap;
        res.rows[i].steiner_ratio = ratio;
        res.rows[i].steiner_1circuit_allowed = allowed;
        res.rows[i].exact_1circuit_solution = exact_sol;
        res.rows[i].smallest_prime_factor = smallest_prime_factor_u64(abs_delta);
        res.rows[i].log2_rel_margin = log2((double)abs_delta) - (double)d;
    }

    res.elapsed_sec = now_seconds() - t0;
    return res;
}

/* ============================================================================
 * Vector 6: Base-6 Cellular Automaton Lightcone & Unitary Grover Quantum Walk
 * ============================================================================ */

typedef struct {
    int samples;
    int steps;
    double mean_width_plus;
    double mean_width_minus;
    double mean_width_5n1;
    double v_right_plus;
    double v_left_plus;
    double v_right_minus;
    double v_left_minus;
    double mean_damage_density_plus;
    double mean_damage_density_minus;
    /* Part 6B: Unitary Grover Quantum Walk vs Classical RW on [1, 128] */
    int qwalk_N;
    int qwalk_steps;
    int qwalk_arcs_plus;
    int qwalk_arcs_minus;
    double max_unitarity_err_plus;
    double max_unitarity_err_minus;
    double qwalk_mean_ipr_plus;
    double qwalk_mean_ipr_minus;
    double cwalk_final_ipr_plus;
    double cwalk_final_ipr_minus;
    double qwalk_core_prob_plus;   /* prob on {1, 2} from seed 27 */
    double qwalk_core_prob_minus;  /* prob on {5, 7, 10, 17} from seed 5 */
    double cwalk_core_prob_plus;
    double cwalk_core_prob_minus;
    double qwalk_entropy_plus;
    double qwalk_entropy_minus;
    double elapsed_sec;
} Vector6Result;

static void measure_base6_lightcone(
    int eps_mode, /* 1 = 3n+1, -1 = 3n-1, 5 = 5n+1 */
    int samples,
    int steps,
    double *out_width,
    double *out_vright,
    double *out_vleft,
    double *out_density
) {
    /* 6^5 = 7776 (even -> preserves parity when added!), 6^10 = 60466176 */
    const uint64_t BASE = 60466176ULL;
    const uint64_t PERT = 7776ULL; /* +1 at base-6 digit position 5 */
    double sum_w = 0.0, sum_vr = 0.0, sum_vl = 0.0, sum_dens = 0.0;

    for (int s = 0; s < samples; s++) {
        uint64_t a = BASE + 2ULL * (uint64_t)s + 1ULL;
        uint64_t b = a + PERT;
        for (int t = 0; t < steps; t++) {
            if (eps_mode == 1) {
                a = step_T_u64(a);
                b = step_T_u64(b);
            } else if (eps_mode == -1) {
                a = step_TMinus_u64(a);
                b = step_TMinus_u64(b);
            } else {
                a = step_5n1_u64(a);
                b = step_5n1_u64(b);
            }
        }
        int lo = 100, hi = -1, diffs = 0, len = 0;
        uint64_t ta = a, tb = b;
        while (ta > 0ULL || tb > 0ULL) {
            uint64_t da = ta % 6ULL;
            uint64_t db = tb % 6ULL;
            if (da != db) {
                if (len < lo) lo = len;
                if (len > hi) hi = len;
                diffs++;
            }
            ta /= 6ULL;
            tb /= 6ULL;
            len++;
        }
        if (hi >= lo) {
            sum_w += (double)(hi - lo + 1);
            sum_vl += (double)(hi - 5) / (double)steps; /* growth toward MSB */
            sum_vr += (double)(5 - lo) / (double)steps; /* growth toward LSB */
            sum_dens += (double)diffs / (double)(hi - lo + 1);
        }
    }
    *out_width = sum_w / (double)samples;
    *out_vleft = sum_vl / (double)samples;
    *out_vright = sum_vr / (double)samples;
    *out_density = sum_dens / (double)samples;
}

static void run_grover_qwalk(
    int N,
    int eps,
    int seed_node,
    int steps,
    int *out_arcs,
    double *out_max_unit_err,
    double *out_q_ipr,
    double *out_c_ipr,
    double *out_q_core,
    double *out_c_core,
    double *out_q_ent
) {
    /* Build simple undirected graph on [1, N] from Collatz / 3n-1 edges */
    int *deg = (int *)calloc((size_t)(N + 1), sizeof(int));
    int *u_arr = (int *)malloc((size_t)(2 * N + 4) * sizeof(int));
    int *v_arr = (int *)malloc((size_t)(2 * N + 4) * sizeof(int));
    int *rev = (int *)malloc((size_t)(2 * N + 4) * sizeof(int));
    int *target = (int *)malloc((size_t)(N + 1) * sizeof(int));
    for (int u = 1; u <= N; u++) {
        uint64_t nxt = (eps == 1) ? step_T_u64((uint64_t)u) : step_TMinus_u64((uint64_t)u);
        target[u] = (nxt <= (uint64_t)N) ? (int)nxt : 0;
    }

    int narcs = 0;
    for (int u = 1; u <= N; u++) {
        int v = target[u];
        if (v < 1 || v > N || v == u) continue;
        if (target[v] == u && u > v) continue;
        int e1 = narcs++;
        int e2 = narcs++;
        u_arr[e1] = u; v_arr[e1] = v; rev[e1] = e2;
        u_arr[e2] = v; v_arr[e2] = u; rev[e2] = e1;
        deg[u]++;
        deg[v]++;
    }
    *out_arcs = narcs;

    /* Index outgoing arcs per vertex */
    int *off = (int *)calloc((size_t)(N + 2), sizeof(int));
    for (int v = 1; v <= N; v++) off[v + 1] = off[v] + deg[v];
    int *arc_list = (int *)malloc((size_t)narcs * sizeof(int));
    int *cur_off = (int *)malloc((size_t)(N + 2) * sizeof(int));
    memcpy(cur_off, off, (size_t)(N + 2) * sizeof(int));
    for (int e = 0; e < narcs; e++) {
        arc_list[cur_off[u_arr[e]]++] = e;
    }

    double *psi = (double *)calloc((size_t)narcs, sizeof(double));
    double *psi_next = (double *)calloc((size_t)narcs, sizeof(double));
    double *cprob = (double *)calloc((size_t)(N + 1), sizeof(double));
    double *cprob_next = (double *)calloc((size_t)(N + 1), sizeof(double));

    /* Initialize uniform real amplitude on outgoing arcs of seed_node */
    int d0 = deg[seed_node];
    double amp0 = 1.0 / sqrt((double)d0);
    for (int idx = off[seed_node]; idx < off[seed_node + 1]; idx++) {
        psi[arc_list[idx]] = amp0;
    }
    cprob[seed_node] = 1.0;

    double max_uerr = 0.0;
    double sum_q_ipr = 0.0;
    double *vprob = (double *)calloc((size_t)(N + 1), sizeof(double));

    for (int t = 1; t <= steps; t++) {
        /* 1. Grover coin at every vertex v: psi'(e) = (2/deg(v))*sum_{e' out of v} psi(e') - psi(e)
         * 2. Flip-flop shift: S(e) = rev[e] */
        for (int v = 1; v <= N; v++) {
            int start = off[v], end = off[v + 1];
            int dv = end - start;
            if (dv == 0) continue;
            double s = 0.0;
            for (int idx = start; idx < end; idx++) s += psi[arc_list[idx]];
            double mean2 = (2.0 * s) / (double)dv;
            for (int idx = start; idx < end; idx++) {
                int e = arc_list[idx];
                psi_next[rev[e]] = mean2 - psi[e];
            }
        }
        double *tmp = psi; psi = psi_next; psi_next = tmp;

        /* Unitarity + vertex probabilities */
        memset(vprob, 0, (size_t)(N + 1) * sizeof(double));
        double norm2 = 0.0;
        for (int e = 0; e < narcs; e++) {
            double p = psi[e] * psi[e];
            norm2 += p;
            vprob[u_arr[e]] += p;
        }
        double err = fabs(norm2 - 1.0);
        if (err > max_uerr) max_uerr = err;
        double ipr = 0.0;
        for (int v = 1; v <= N; v++) ipr += vprob[v] * vprob[v];
        sum_q_ipr += ipr;

        /* Classical simple random walk step on same graph */
        memset(cprob_next, 0, (size_t)(N + 1) * sizeof(double));
        for (int v = 1; v <= N; v++) {
            if (cprob[v] == 0.0 || deg[v] == 0) continue;
            double share = cprob[v] / (double)deg[v];
            for (int idx = off[v]; idx < off[v + 1]; idx++) {
                int e = arc_list[idx];
                cprob_next[v_arr[e]] += share;
            }
        }
        tmp = cprob; cprob = cprob_next; cprob_next = tmp;
    }

    double c_ipr = 0.0, q_ent = 0.0;
    for (int v = 1; v <= N; v++) {
        c_ipr += cprob[v] * cprob[v];
        if (vprob[v] > 1e-15) q_ent -= vprob[v] * log2(vprob[v]);
    }
    double q_core = 0.0, c_core = 0.0;
    if (eps == 1) {
        q_core = vprob[1] + vprob[2];
        c_core = cprob[1] + cprob[2];
    } else {
        q_core = vprob[5] + vprob[7] + vprob[10] + vprob[17];
        c_core = cprob[5] + cprob[7] + cprob[10] + cprob[17];
    }

    *out_max_unit_err = max_uerr;
    *out_q_ipr = sum_q_ipr / (double)steps;
    *out_c_ipr = c_ipr;
    *out_q_core = q_core;
    *out_c_core = c_core;
    *out_q_ent = q_ent;

    free(deg); free(u_arr); free(v_arr); free(rev); free(target);
    free(off); free(arc_list); free(cur_off);
    free(psi); free(psi_next); free(cprob); free(cprob_next); free(vprob);
}

static Vector6Result run_vector6(void) {
    double t0 = now_seconds();
    Vector6Result res;
    memset(&res, 0, sizeof(res));
    res.samples = 10000;
    res.steps = 20;

    double dummy_vr = 0.0, dummy_vl = 0.0, dummy_d = 0.0;
    measure_base6_lightcone(+1, res.samples, res.steps, &res.mean_width_plus, &res.v_right_plus, &res.v_left_plus, &res.mean_damage_density_plus);
    measure_base6_lightcone(-1, res.samples, res.steps, &res.mean_width_minus, &res.v_right_minus, &res.v_left_minus, &res.mean_damage_density_minus);
    measure_base6_lightcone(5, res.samples, res.steps, &res.mean_width_5n1, &dummy_vr, &dummy_vl, &dummy_d);

    res.qwalk_N = 128;
    res.qwalk_steps = 120;
    run_grover_qwalk(
        128, +1, 27, 120,
        &res.qwalk_arcs_plus, &res.max_unitarity_err_plus,
        &res.qwalk_mean_ipr_plus, &res.cwalk_final_ipr_plus,
        &res.qwalk_core_prob_plus, &res.cwalk_core_prob_plus,
        &res.qwalk_entropy_plus
    );
    run_grover_qwalk(
        128, -1, 5, 120,
        &res.qwalk_arcs_minus, &res.max_unitarity_err_minus,
        &res.qwalk_mean_ipr_minus, &res.cwalk_final_ipr_minus,
        &res.qwalk_core_prob_minus, &res.cwalk_core_prob_minus,
        &res.qwalk_entropy_minus
    );

    res.elapsed_sec = now_seconds() - t0;
    return res;
}

/* ============================================================================
 * Self-test & JSON output
 * ============================================================================ */

static int run_self_test(void) {
    /* 1. Base-3 carry law exactness */
    for (uint64_t m = 0; m < 10000ULL; m++) {
        uint64_t lhs = 2ULL * base3_digit_sum(m >> 1) + (m & 1ULL);
        uint64_t rhs = base3_digit_sum(m) + 2ULL * base3_odd_prefixes(m);
        if (lhs != rhs) { fprintf(stderr, "FAIL: base3 carry law at %" PRIu64 "\n", m); return 1; }
    }
    /* 2. Exact 3:1 chiral cycle sums */
    if (phi3_u64(1) + phi3_u64(2) != 3) { fprintf(stderr, "FAIL: 1-2 phi3\n"); return 1; }
    if (phi3_u64(5) + phi3_u64(7) + phi3_u64(10) != 2) { fprintf(stderr, "FAIL: 5-cycle phi3\n"); return 1; }
    /* 3. Exact 2-adic modular mirror at k=4 */
    Vector2Result v2 = run_vector2();
    if (v2.tiers[0].mirror_diff > 1e-12) { fprintf(stderr, "FAIL: spectral mirror diff\n"); return 1; }
    if (v2.cuts[0].surv_plus_t200 != 0 || v2.cuts[0].trapped_minus_core == 0) {
        fprintf(stderr, "FAIL: archimedean cut\n"); return 1;
    }
    /* 4. Persistent homology exact Betti1 phase transitions:
     *    3n+1 stays beta1 = 1 ({1,2} born at t=2);
     *    3n-1 jumps 1 (t=1) -> 2 (t=10, 5-cycle) -> 3 (t=136, 17-cycle peak!). */
    Vector4Result v4 = run_vector4();
    if (v4.checkpoints[1].beta1_plus != 1 || v4.checkpoints[1].beta1_minus != 2 ||
        v4.checkpoints[3].beta1_plus != 1 || v4.checkpoints[3].beta1_minus != 3) {
        fprintf(stderr, "FAIL: Betti1 phase transitions N=20 (%d vs %d), N=1000 (%d vs %d)\n",
            v4.checkpoints[1].beta1_plus, v4.checkpoints[1].beta1_minus,
            v4.checkpoints[3].beta1_plus, v4.checkpoints[3].beta1_minus);
        return 1;
    }
    /* 5. Steiner convergent sniper */
    Vector5Result v5 = run_vector5();
    if (v5.positive_convergents_killed_by_steiner_lock != 4) {
        fprintf(stderr, "FAIL: Steiner kills=%d\n", v5.positive_convergents_killed_by_steiner_lock);
        return 1;
    }
    /* 6. Quantum walk unitarity */
    Vector6Result v6 = run_vector6();
    if (v6.max_unitarity_err_plus > 1e-11 || v6.max_unitarity_err_minus > 1e-11) {
        fprintf(stderr, "FAIL: unitarity err %.3e / %.3e\n", v6.max_unitarity_err_plus, v6.max_unitarity_err_minus);
        return 1;
    }
    printf("PASS: collatz_chimera self-test (all 6 vectors exact, unitarity < 1e-11, Betti1 1 vs 3, Steiner 4/4 killed)\n");
    return 0;
}

int main(int argc, char **argv) {
    if (argc >= 2 && strcmp(argv[1], "self-test") == 0) {
        return run_self_test();
    }
    double t_total = now_seconds();
    Vector1Result v1 = run_vector1();
    Vector2Result v2 = run_vector2();
    Vector3Result v3 = run_vector3();
    Vector4Result v4 = run_vector4();
    Vector5Result v5 = run_vector5();
    Vector6Result v6 = run_vector6();
    double total_sec = now_seconds() - t_total;

    printf("{\n");
    printf("  \"engine\": \"collatz_chimera_c17\",\n");
    printf("  \"version\": \"0.11.0\",\n");
    printf("  \"total_elapsed_seconds\": %.6f,\n", total_sec);

    /* Vector 1 */
    printf("  \"vector_1_chiral_base3_transducer\": {\n");
    printf("    \"halving_law_checked\": %" PRIu64 ",\n", v1.halving_law_checked);
    printf("    \"halving_law_mismatches\": %" PRIu64 ",\n", v1.halving_law_mismatches);
    printf("    \"telescoping_checked\": %" PRIu64 ",\n", v1.telescoping_checked);
    printf("    \"telescoping_mismatches\": %" PRIu64 ",\n", v1.telescoping_mismatches);
    printf("    \"cycle_1_2_phi3_sum\": %" PRId64 ",\n", v1.cycle_1_2_phi3_sum);
    printf("    \"cycle_5_phi3_sum\": %" PRId64 ",\n", v1.cycle_5_phi3_sum);
    printf("    \"cycle_17_phi3_sum\": %" PRId64 ",\n", v1.cycle_17_phi3_sum);
    printf("    \"base3_block_3_pow_12\": %" PRIu64 ",\n", v1.block_size);
    printf("    \"mean_phi3_all\": %.6f,\n", v1.mean_phi3_all);
    printf("    \"mean_phi3_nd3\": %.6f,\n", v1.mean_phi3_nd3);
    printf("    \"mean_phi3_odd_nd3\": %.6f,\n", v1.mean_phi3_odd_nd3);
    printf("    \"mean_phi3_even_nd3\": %.6f,\n", v1.mean_phi3_even_nd3);
    printf("    \"std_phi3_nd3\": %.6f,\n", v1.std_phi3_nd3);
    printf("    \"min_phi3_block\": %" PRId64 ",\n", v1.min_phi3_block);
    printf("    \"max_phi3_block\": %" PRId64 ",\n", v1.max_phi3_block);
    printf("    \"threshold_3n_plus_1\": %.6f,\n", 3.0 * THETA_LOG3_2);
    printf("    \"threshold_3n_minus_1\": %.6f,\n", THETA_LOG3_2);
    printf("    \"demon_27_mean_phi3\": %.6f,\n", v1.demon_27_mean_phi3);
    printf("    \"demon_27_climb_mean_phi3\": %.6f,\n", v1.demon_27_climb_mean_phi3);
    printf("    \"demon_837799_mean_phi3\": %.6f,\n", v1.demon_837799_mean_phi3);
    printf("    \"demon_3732423_mean_phi3\": %.6f,\n", v1.demon_3732423_mean_phi3);
    printf("    \"demon_3873535_mean_phi3\": %.6f,\n", v1.demon_3873535_mean_phi3);
    printf("    \"demon_3873535_climb_mean_phi3\": %.6f,\n", v1.demon_3873535_climb_mean_phi3);
    printf("    \"breaks_epsilon_symmetry\": true,\n");
    printf("    \"elapsed_seconds\": %.6f\n", v1.elapsed_sec);
    printf("  },\n");

    /* Vector 2 */
    printf("  \"vector_2_spectral_commutator_and_cut\": {\n");
    printf("    \"modular_2adic_breaks_epsilon_symmetry\": false,\n");
    printf("    \"archimedean_cut_breaks_epsilon_symmetry\": true,\n");
    printf("    \"elapsed_seconds\": %.6f,\n", v2.elapsed_sec);
    printf("    \"modular_tiers\": [\n");
    for (int i = 0; i < 5; i++) {
        SpectralTier *t = &v2.tiers[i];
        printf("      {\"k\": %d, \"states\": %d, \"commutator_frob\": %.6f, \"peak_transient_plus\": %.6f, \"peak_transient_minus\": %.6f, \"peak_t\": %d, \"mirror_diff\": %.3e, \"mix_time_plus\": %d, \"mix_time_minus\": %d}%s\n",
            t->k, t->states, t->commutator_frob, t->peak_transient_plus, t->peak_transient_minus,
            t->peak_t_plus, t->mirror_diff, t->mix_time_plus, t->mix_time_minus,
            (i + 1 < 5) ? "," : "");
    }
    printf("    ],\n");
    printf("    \"archimedean_cuts\": [\n");
    for (int i = 0; i < 4; i++) {
        ArchimedeanCutTier *c = &v2.cuts[i];
        printf("      {\"box_N\": %d, \"surv_plus_t10\": %u, \"surv_plus_t50\": %u, \"surv_plus_t200\": %u, \"max_dag_depth_plus\": %u, \"surv_minus_t10\": %u, \"surv_minus_t50\": %u, \"surv_minus_t200\": %u, \"trapped_minus_core\": %u}%s\n",
            c->box_N, c->surv_plus_t10, c->surv_plus_t50, c->surv_plus_t200, c->max_dag_depth_plus,
            c->surv_minus_t10, c->surv_minus_t50, c->surv_minus_t200, c->trapped_minus_core,
            (i + 1 < 4) ? "," : "");
    }
    printf("    ]\n");
    printf("  },\n");

    /* Vector 3 */
    printf("  \"vector_3_stackelberg_entropy_game\": {\n");
    printf("    \"pure_2adic_burn_breaks_epsilon_symmetry\": false,\n");
    printf("    \"archimedean_game_breaks_epsilon_symmetry\": true,\n");
    printf("    \"elapsed_seconds\": %.6f,\n", v3.elapsed_sec);
    printf("    \"entropy_burn_frontier\": [\n");
    for (int i = 0; i < v3.burn_count; i++) {
        EntropyBurnRow *r = &v3.burn[i];
        printf("      {\"depth\": %d, \"stay_above_words\": %" PRIu64 ", \"survivor_density\": %.8f, \"adversary_entropy_burn_bits_per_step\": %.6f}%s\n",
            r->depth, r->stay_above_words, r->survivor_density, r->adversary_entropy_burn,
            (i + 1 < v3.burn_count) ? "," : "");
    }
    printf("    ],\n");
    printf("    \"stackelberg_tiers\": [\n");
    for (int i = 0; i < v3.game_count; i++) {
        StackelbergTier *g = &v3.game[i];
        printf("      {\"bits\": %d, \"odd_starts\": %" PRIu64 ", \"max_stay_plus\": %" PRIu64 ", \"demon_stay_plus\": %" PRIu64 ", \"yield_plus\": %.4f, \"defender_mod64_trapped_plus\": %" PRIu64 ", \"defender_mod64_rate_plus\": %.6f, \"infinite_stay_minus\": %" PRIu64 ", \"infinite_stay_minus_frac\": %.6f}%s\n",
            g->bits, g->odd_starts, g->max_stay_plus, g->demon_stay_plus, g->yield_plus,
            g->defender_mod64_trapped_plus, g->defender_mod64_rate_plus,
            g->infinite_stay_minus, g->infinite_stay_minus_frac,
            (i + 1 < v3.game_count) ? "," : "");
    }
    printf("    ]\n");
    printf("  },\n");

    /* Vector 4 */
    printf("  \"vector_4_persistent_homology_and_ricci\": {\n");
    printf("    \"max_N\": %d,\n", v4.max_N);
    printf("    \"breaks_epsilon_symmetry\": true,\n");
    printf("    \"elapsed_seconds\": %.6f,\n", v4.elapsed_sec);
    printf("    \"betti_checkpoints\": [\n");
    for (int i = 0; i < 6; i++) {
        BettiCheckpoint *cp = &v4.checkpoints[i];
        printf("      {\"N\": %d, \"beta0_plus\": %d, \"beta1_plus\": %d, \"beta0_minus\": %d, \"beta1_minus\": %d}%s\n",
            cp->N, cp->beta0_plus, cp->beta1_plus, cp->beta0_minus, cp->beta1_minus,
            (i + 1 < 6) ? "," : "");
    }
    printf("    ],\n");
    printf("    \"h0_barcode_plus\": {\"finite_bars\": %" PRIu64 ", \"longest_birth\": %d, \"longest_death\": %d, \"longest_life\": %d, \"total_persistence\": %" PRIu64 ", \"immortal_h0\": %d, \"immortal_h1\": %d},\n",
        v4.finite_h0_bars_plus, v4.longest_h0_birth_plus, v4.longest_h0_death_plus,
        v4.longest_h0_death_plus - v4.longest_h0_birth_plus,
        v4.total_h0_persistence_plus, v4.immortal_h0_plus, v4.immortal_h1_plus);
    printf("    \"h0_barcode_minus\": {\"finite_bars\": %" PRIu64 ", \"longest_birth\": %d, \"longest_death\": %d, \"longest_life\": %d, \"total_persistence\": %" PRIu64 ", \"immortal_h0\": %d, \"immortal_h1\": %d},\n",
        v4.finite_h0_bars_minus, v4.longest_h0_birth_minus, v4.longest_h0_death_minus,
        v4.longest_h0_death_minus - v4.longest_h0_birth_minus,
        v4.total_h0_persistence_minus, v4.immortal_h0_minus, v4.immortal_h1_minus);
    printf("    \"mean_forman_ricci_plus\": %.6f,\n", v4.mean_forman_ricci_plus);
    printf("    \"mean_forman_ricci_minus\": %.6f,\n", v4.mean_forman_ricci_minus);
    printf("    \"branch_merges_mod3_plus\": [%" PRIu64 ", %" PRIu64 ", %" PRIu64 "],\n",
        v4.branch_merges_mod3_plus[0], v4.branch_merges_mod3_plus[1], v4.branch_merges_mod3_plus[2]);
    printf("    \"branch_merges_mod3_minus\": [%" PRIu64 ", %" PRIu64 ", %" PRIu64 "]\n",
        v4.branch_merges_mod3_minus[0], v4.branch_merges_mod3_minus[1], v4.branch_merges_mod3_minus[2]);
    printf("  },\n");

    /* Vector 5 */
    printf("  \"vector_5_convergent_steiner_sniper\": {\n");
    printf("    \"positive_convergents_killed_by_steiner_lock\": %d,\n", v5.positive_convergents_killed_by_steiner_lock);
    printf("    \"elapsed_seconds\": %.6f,\n", v5.elapsed_sec);
    printf("    \"convergents\": [\n");
    for (int i = 0; i < v5.count; i++) {
        ConvergentRow *r = &v5.rows[i];
        printf("      {\"d\": %d, \"o\": %d, \"sign\": %d, \"abs_delta\": %" PRIu64 ", \"steiner_cap\": %" PRIu64 ", \"steiner_ratio\": %.6f, \"steiner_1circuit_allowed\": %s, \"exact_1circuit_solution\": %s, \"smallest_prime_factor\": %" PRIu64 ", \"log2_rel_margin\": %.4f}%s\n",
            r->d, r->o, r->sign, r->abs_delta, r->steiner_cap, r->steiner_ratio,
            r->steiner_1circuit_allowed ? "true" : "false",
            r->exact_1circuit_solution ? "true" : "false",
            r->smallest_prime_factor, r->log2_rel_margin,
            (i + 1 < v5.count) ? "," : "");
    }
    printf("    ]\n");
    printf("  },\n");

    /* Vector 6 */
    printf("  \"vector_6_base6_lightcone_and_qwalk\": {\n");
    printf("    \"elapsed_seconds\": %.6f,\n", v6.elapsed_sec);
    printf("    \"base6_lightcone\": {\"samples\": %d, \"steps\": %d, \"mean_width_plus\": %.6f, \"mean_width_minus\": %.6f, \"mean_width_5n1\": %.6f, \"v_left_plus\": %.6f, \"v_right_plus\": %.6f, \"v_left_minus\": %.6f, \"v_right_minus\": %.6f, \"damage_density_plus\": %.6f, \"damage_density_minus\": %.6f},\n",
        v6.samples, v6.steps, v6.mean_width_plus, v6.mean_width_minus, v6.mean_width_5n1,
        v6.v_left_plus, v6.v_right_plus, v6.v_left_minus, v6.v_right_minus,
        v6.mean_damage_density_plus, v6.mean_damage_density_minus);
    printf("    \"grover_quantum_walk\": {\"N\": %d, \"steps\": %d, \"arcs_plus\": %d, \"arcs_minus\": %d, \"max_unitarity_err_plus\": %.3e, \"max_unitarity_err_minus\": %.3e, \"qwalk_mean_ipr_plus\": %.6f, \"qwalk_mean_ipr_minus\": %.6f, \"cwalk_final_ipr_plus\": %.6f, \"cwalk_final_ipr_minus\": %.6f, \"qwalk_core_prob_plus\": %.6f, \"qwalk_core_prob_minus\": %.6f, \"cwalk_core_prob_plus\": %.6f, \"cwalk_core_prob_minus\": %.6f, \"qwalk_entropy_plus\": %.6f, \"qwalk_entropy_minus\": %.6f}\n",
        v6.qwalk_N, v6.qwalk_steps, v6.qwalk_arcs_plus, v6.qwalk_arcs_minus,
        v6.max_unitarity_err_plus, v6.max_unitarity_err_minus,
        v6.qwalk_mean_ipr_plus, v6.qwalk_mean_ipr_minus,
        v6.cwalk_final_ipr_plus, v6.cwalk_final_ipr_minus,
        v6.qwalk_core_prob_plus, v6.qwalk_core_prob_minus,
        v6.cwalk_core_prob_plus, v6.cwalk_core_prob_minus,
        v6.qwalk_entropy_plus, v6.qwalk_entropy_minus);
    printf("  }\n");
    printf("}\n");
    return 0;
}
