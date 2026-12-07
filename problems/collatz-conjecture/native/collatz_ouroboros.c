/*
 * collatz_ouroboros.c — Operation Ouroboros 5-Vector Collatz Frontier Engine (C17 + x86-64 ASM)
 *
 * SPDX-License-Identifier: MIT
 * Copyright (c) 2026 Alexander S. Donahue (ORCID 0009-0006-8168-9648)
 *
 * Epistemic Scope:
 *   Exact finite verification, convergent-tower certification, modular-mirror isomorphism
 *   auditing, 1-/2-circuit Diophantine scanning, accelerated Syracuse cocycle verification
 *   (cross-checked bit-for-bit against hand-written x86-64 assembly), and generalized
 *   (3x+c)/(qx+1) countermodel enumeration. Proves zero part of the overarching Collatz
 *   Conjecture (status: OPEN). Every mathematical reduction corresponds to machine-checked
 *   Lean 4.35.0 theorems in `lean/FormalAtlas/CollatzFrontierChain.lean`.
 *
 * Portable across LP64 Linux/macOS and LLP64 Windows (GCC, Clang, Zig cc, ASan/UBSan).
 */

#include <inttypes.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#if defined(COLLATZ_USE_X64_ASM) && (defined(__x86_64__) || defined(_M_X64))
extern int collatz_syracuse_orbit_x64(
    uint64_t x,
    uint64_t *out_steps,
    uint64_t *out_v2_cocycle,
    uint64_t *out_peak);
#define HAVE_X64_ASM 1
#endif

static double wall_seconds(void) {
    struct timespec ts;
    timespec_get(&ts, TIME_UTC);
    return (double)ts.tv_sec + (double)ts.tv_nsec * 1e-9;
}

static uint64_t fnv1a_u64(uint64_t h, uint64_t v) {
    for (int i = 0; i < 8; ++i) {
        h ^= (v >> (i * 8)) & 0xFFu;
        h *= 1099511628211ULL;
    }
    return h;
}

static const uint64_t FNV_OFFSET = 14695981039346656037ULL;

/* ============================================================================
 * Minimal Exact 512-bit Unsigned Integer (8 x uint64_t limbs, little-endian)
 * Zero UB, zero external GMP/OpenSSL dependency, portable across all C17 targets.
 * ============================================================================ */

typedef struct {
    uint64_t w[8];
} u512_t;

static u512_t u512_zero(void) {
    u512_t r = {{0, 0, 0, 0, 0, 0, 0, 0}};
    return r;
}

static u512_t u512_from_u64(uint64_t v) {
    u512_t r = {{v, 0, 0, 0, 0, 0, 0, 0}};
    return r;
}

static int u512_cmp(u512_t a, u512_t b) {
    for (int i = 7; i >= 0; --i) {
        if (a.w[i] < b.w[i]) return -1;
        if (a.w[i] > b.w[i]) return 1;
    }
    return 0;
}

static u512_t u512_add(u512_t a, u512_t b) {
    u512_t r = u512_zero();
    unsigned __int128 carry = 0;
    for (int i = 0; i < 8; ++i) {
        unsigned __int128 s = (unsigned __int128)a.w[i] + b.w[i] + carry;
        r.w[i] = (uint64_t)s;
        carry = s >> 64;
    }
    return r;
}

static u512_t u512_sub(u512_t a, u512_t b) {
    u512_t r = u512_zero();
    uint64_t borrow = 0;
    for (int i = 0; i < 8; ++i) {
        uint64_t bi = b.w[i] + borrow;
        uint64_t next_borrow = (bi < b.w[i]) ? 1u : 0u;
        if (a.w[i] < bi) {
            next_borrow = 1u;
        }
        r.w[i] = a.w[i] - bi;
        borrow = next_borrow;
    }
    return r;
}

static u512_t u512_mul(u512_t a, u512_t b) {
    u512_t r = u512_zero();
    for (int i = 0; i < 8; ++i) {
        if (a.w[i] == 0) continue;
        unsigned __int128 carry = 0;
        for (int j = 0; j < 8 - i; ++j) {
            unsigned __int128 cur =
                (unsigned __int128)a.w[i] * b.w[j] + r.w[i + j] + carry;
            r.w[i + j] = (uint64_t)cur;
            carry = cur >> 64;
        }
    }
    return r;
}

static u512_t u512_shl(u512_t a, unsigned shift) {
    u512_t r = u512_zero();
    unsigned word_shift = shift / 64u;
    unsigned bit_shift = shift % 64u;
    if (word_shift >= 8u) return r;
    for (int i = 7; i >= (int)word_shift; --i) {
        uint64_t lo = a.w[i - (int)word_shift];
        uint64_t hi = (bit_shift != 0 && (i - (int)word_shift - 1) >= 0)
                          ? (a.w[i - (int)word_shift - 1] >> (64u - bit_shift))
                          : 0u;
        r.w[i] = (lo << bit_shift) | hi;
    }
    return r;
}

static u512_t u512_shr(u512_t a, unsigned shift) {
    u512_t r = u512_zero();
    unsigned word_shift = shift / 64u;
    unsigned bit_shift = shift % 64u;
    if (word_shift >= 8u) return r;
    for (unsigned i = 0; i + word_shift < 8u; ++i) {
        uint64_t lo = a.w[i + word_shift] >> bit_shift;
        uint64_t hi = (bit_shift != 0 && (i + word_shift + 1u) < 8u)
                          ? (a.w[i + word_shift + 1u] << (64u - bit_shift))
                          : 0u;
        r.w[i] = lo | hi;
    }
    return r;
}

static u512_t u512_div_u64(u512_t a, uint64_t d) {
    u512_t q = u512_zero();
    unsigned __int128 rem = 0;
    for (int i = 7; i >= 0; --i) {
        unsigned __int128 cur = (rem << 64) | a.w[i];
        q.w[i] = (uint64_t)(cur / d);
        rem = cur % d;
    }
    return q;
}

static unsigned u512_bitlen(u512_t a) {
    for (int i = 7; i >= 0; --i) {
        if (a.w[i] != 0) {
            unsigned lz = (unsigned)__builtin_clzll(a.w[i]);
            return (unsigned)i * 64u + (64u - lz);
        }
    }
    return 0;
}

static u512_t u512_pow2(unsigned e) {
    return u512_shl(u512_from_u64(1), e);
}

static u512_t u512_pow3(unsigned e) {
    u512_t r = u512_from_u64(1);
    u512_t base = u512_from_u64(3);
    while (e > 0) {
        if (e & 1u) r = u512_mul(r, base);
        e >>= 1u;
        if (e > 0) base = u512_mul(base, base);
    }
    return r;
}

static uint64_t fnv1a_u512(uint64_t h, u512_t a) {
    for (int i = 0; i < 4; ++i) {
        h = fnv1a_u64(h, a.w[i]);
    }
    return h;
}

/* ============================================================================
 * Vector 1: 160-Bit Dyadic Rational-Bracket Continued-Fraction Engine (k=0..24)
 * ============================================================================ */

typedef struct {
    uint64_t p;
    uint64_t q;
    u512_t L;
    u512_t U;
} bracket_t;

static bracket_t bracket_mul_step(bracket_t a, bracket_t b) {
    u512_t S = u512_pow2(160);
    u512_t Sm1 = u512_sub(S, u512_from_u64(1));
    u512_t prodL = u512_mul(a.L, b.L);
    u512_t prodU = u512_mul(a.U, b.U);
    u512_t Lp = u512_shr(prodL, 160);
    u512_t Up = u512_shr(u512_add(prodU, Sm1), 160);
    /* Verify exact cleared-denominator bracket invariants */
    if (u512_cmp(u512_shl(Lp, 160), prodL) > 0 ||
        u512_cmp(prodU, u512_shl(Up, 160)) > 0 ||
        u512_cmp(Lp, Up) >= 0) {
        fprintf(stderr, "FATAL: bracket_mul invariant violated!\n");
        exit(2);
    }
    bracket_t res = {a.p + b.p, a.q + b.q, Lp, Up};
    return res;
}

static bracket_t bracket_pow_step(bracket_t b, unsigned e) {
    bracket_t cur = b;
    bracket_t res = {0, 0, u512_zero(), u512_zero()};
    bool has_res = false;
    while (e > 0) {
        if (e & 1u) {
            res = has_res ? bracket_mul_step(res, cur) : cur;
            has_res = true;
        }
        e >>= 1u;
        if (e > 0) cur = bracket_mul_step(cur, cur);
    }
    return res;
}

typedef struct {
    bool all_brackets_ok;
    bool eliahou_2pow40_ok;
    bool barina_2pow71_ok;
    bool barina_2pow71_sharp_ok;
    bool future_2pow72_jump_ok;
    bool one_circuit_uncond_ok;
    uint64_t p24;
    uint64_t q24;
    uint64_t s23_24_p;
    uint64_t s23_24_q;
    uint64_t digest;
} vec1_result_t;

static bool check_linear_gap(bracket_t upper, u512_t M) {
    /* (3M + 1) * S <= (3M + 1 - q) * L */
    u512_t S = u512_pow2(160);
    u512_t threeM1 = u512_add(u512_mul(u512_from_u64(3), M), u512_from_u64(1));
    u512_t qv = u512_from_u64(upper.q);
    if (u512_cmp(threeM1, qv) <= 0) return false;
    u512_t lhs = u512_mul(threeM1, S);
    u512_t rhs = u512_mul(u512_sub(threeM1, qv), upper.L);
    return u512_cmp(lhs, rhs) <= 0;
}

static vec1_result_t run_vector1_brackets(void) {
    static const unsigned a_terms[25] = {
        1, 1, 1, 2, 2, 3, 1, 5, 2, 23, 2, 2, 1, 1, 55, 1, 4, 3, 1, 1, 15, 1, 9, 2, 5
    };
    u512_t S = u512_pow2(160);
    u512_t twoS = u512_shl(S, 1);

    bracket_t br[25];
    u512_t L0 = u512_div_u64(u512_sub(u512_shl(S, 1), u512_from_u64(1)), 3);
    u512_t U0 = u512_add(u512_div_u64(u512_shl(S, 1), 3), u512_from_u64(1));
    u512_t L1 = u512_div_u64(u512_sub(u512_shl(S, 2), u512_from_u64(1)), 3);
    u512_t U1 = u512_add(u512_div_u64(u512_shl(S, 2), 3), u512_from_u64(1));
    br[0] = (bracket_t){1, 1, L0, U0};
    br[1] = (bracket_t){2, 1, L1, U1};

    bool ok = true;
    for (int k = 2; k < 25; ++k) {
        bracket_t pw = bracket_pow_step(br[k - 1], a_terms[k]);
        br[k] = bracket_mul_step(pw, br[k - 2]);
        if ((k % 2) == 1) {
            if (u512_cmp(S, br[k].L) > 0) ok = false;
        } else {
            if (u512_cmp(br[k].U, S) > 0) ok = false;
        }
    }

    bracket_t s7_8 = bracket_mul_step(br[8], br[7]);
    bracket_t s13_14 = bracket_mul_step(br[14], br[13]);
    bracket_t s21_22 = bracket_mul_step(br[22], br[21]);
    bracket_t s23_24 = bracket_mul_step(br[24], br[23]);

    /* Verify unimodular determinants using __uint128_t */
    ok = ok && ((unsigned __int128)br[7].p * br[8].q == (unsigned __int128)br[8].p * br[7].q + 1);
    ok = ok && ((unsigned __int128)br[13].p * br[14].q == (unsigned __int128)br[14].p * br[13].q + 1);
    ok = ok && ((unsigned __int128)br[21].p * br[22].q == (unsigned __int128)br[22].p * br[21].q + 1);
    ok = ok && ((unsigned __int128)br[23].p * br[24].q == (unsigned __int128)br[24].p * br[23].q + 1);
    ok = ok && (u512_cmp(s21_22.U, twoS) <= 0) && (u512_cmp(s23_24.U, twoS) <= 0);

    bool el40 = check_linear_gap(br[13], u512_add(u512_pow2(40), u512_from_u64(1)));
    bool bar71 = check_linear_gap(br[21], u512_add(u512_pow2(71), u512_from_u64(1)));
    bool fut72 = check_linear_gap(s21_22, u512_add(u512_pow2(72), u512_from_u64(1)));
    bool uncond1c = check_linear_gap(br[23], u512_sub(u512_pow2(80), u512_from_u64(1)));

    /* Sharpness at B = 2^71: M * U_s <= (M + Q1) * S where M = 3*(2^71 + 1) */
    u512_t B71 = u512_pow2(71);
    u512_t M71 = u512_mul(u512_from_u64(3), u512_add(B71, u512_from_u64(1)));
    u512_t sharp_lhs = u512_mul(M71, s21_22.U);
    u512_t sharp_rhs = u512_mul(u512_add(M71, u512_from_u64(s21_22.q)), S);
    bool bar71_sharp = (u512_cmp(S, s21_22.L) <= 0) && (u512_cmp(sharp_lhs, sharp_rhs) <= 0);

    uint64_t h = FNV_OFFSET;
    for (int k = 0; k < 25; ++k) {
        h = fnv1a_u64(h, br[k].p);
        h = fnv1a_u64(h, br[k].q);
        h = fnv1a_u512(h, br[k].L);
        h = fnv1a_u512(h, br[k].U);
    }
    bracket_t semis[4] = {s7_8, s13_14, s21_22, s23_24};
    for (int i = 0; i < 4; ++i) {
        h = fnv1a_u64(h, semis[i].p);
        h = fnv1a_u64(h, semis[i].q);
        h = fnv1a_u512(h, semis[i].L);
        h = fnv1a_u512(h, semis[i].U);
    }

    vec1_result_t r = {
        ok, el40, bar71, bar71_sharp, fut72, uncond1c,
        br[24].p, br[24].q, s23_24.p, s23_24.q, h
    };
    return r;
}

/* ============================================================================
 * Vector 2: Modular-Mirror Automaton Isomorphism Verifier (M = 1..256)
 * ============================================================================ */

static int64_t emod_i64(int64_t a, int64_t m) {
    int64_t r = a % m;
    return (r < 0) ? (r + m) : r;
}

static int64_t tshift_i64(int64_t c, int64_t x) {
    if ((x & 1LL) == 0) return x >> 1;
    return (3LL * x + c) >> 1;
}

typedef struct {
    uint64_t moduli_checked;
    uint64_t total_vertices;
    uint64_t total_labeled_edges;
    uint64_t mismatches;
    uint64_t digest;
} vec2_result_t;

static vec2_result_t run_vector2_modular_mirror(void) {
    uint64_t total_v = 0;
    uint64_t total_e = 0;
    uint64_t mismatches = 0;
    uint64_t h = FNV_OFFSET;

    /* Max M = 256 -> adjacency bitmap per parity: 2 * 256 * 256 bytes = 128 KiB */
    uint8_t *g_plus = (uint8_t *)calloc(2u * 256u * 256u, 1u);
    uint8_t *g_minus = (uint8_t *)calloc(2u * 256u * 256u, 1u);
    if (!g_plus || !g_minus) {
        fprintf(stderr, "OOM in vector 2\n");
        exit(2);
    }

    for (int64_t M = 1; M <= 256; ++M) {
        total_v += (uint64_t)M;
        size_t sz = (size_t)(2 * M * M);
        memset(g_plus, 0, sz);
        memset(g_minus, 0, sz);

        for (int64_t x = 0; x < 2 * M; ++x) {
            int64_t b = x & 1LL;
            int64_t u = emod_i64(x, M);
            int64_t vp = emod_i64(tshift_i64(1, x), M);
            int64_t vm = emod_i64(tshift_i64(-1, x), M);
            g_plus[(size_t)((b * M + u) * M + vp)] = 1u;
            g_minus[(size_t)((b * M + u) * M + vm)] = 1u;
        }

        for (int64_t b = 0; b < 2; ++b) {
            for (int64_t u = 0; u < M; ++u) {
                int64_t mu = emod_i64(-u, M);
                if (M % 3 == 0 && ((u % 3 == 0) != (mu % 3 == 0))) {
                    ++mismatches;
                }
                for (int64_t v = 0; v < M; ++v) {
                    int64_t mv = emod_i64(-v, M);
                    uint8_t ep = g_plus[(size_t)((b * M + u) * M + v)];
                    uint8_t em = g_minus[(size_t)((b * M + mu) * M + mv)];
                    if (ep != em) ++mismatches;
                    if (ep) {
                        ++total_e;
                        h = fnv1a_u64(h, ((uint64_t)M << 20) | ((uint64_t)b << 16) |
                                             ((uint64_t)u << 8) | (uint64_t)v);
                    }
                }
            }
        }
    }

    free(g_plus);
    free(g_minus);
    vec2_result_t r = {256u, total_v, total_e, mismatches, h};
    return r;
}

/* ============================================================================
 * Vector 3: 1-Circuit Sniper (2 <= o <= 80) & 2-Circuit Diophantine Scanner
 * ============================================================================ */

typedef struct {
    uint64_t one_circuit_checked;
    uint64_t one_circuit_hits;
    uint64_t two_circuit_templates;
    uint64_t two_circuit_divisible;
    uint64_t two_circuit_nontrivial;
    uint64_t digest;
} vec3_result_t;

static vec3_result_t run_vector3_circuits(void) {
    uint64_t oc_checked = 0;
    uint64_t oc_hits = 0;
    uint64_t h = FNV_OFFSET;

    /* Part A: exact 1-circuit exclusion 2 <= o <= 80 via u512 */
    for (unsigned o = 2; o <= 80; ++o) {
        ++oc_checked;
        u512_t p3 = u512_pow3(o);
        u512_t p2o = u512_pow2(o);
        unsigned d = u512_bitlen(p3); /* floor(log2(3^o)) + 1 */
        u512_t p2d = u512_pow2(d);
        u512_t lhs = u512_sub(p3, p2o);
        u512_t rhs = u512_mul(u512_sub(p2o, u512_from_u64(1)), u512_sub(p2d, p3));
        if (u512_cmp(lhs, rhs) >= 0) {
            ++oc_hits;
        }
        h = fnv1a_u64(h, ((uint64_t)o << 16) | (uint64_t)d);
    }

    /* Part B: exact Simons-de Weger 2-circuit scan:
       1 <= o1, o2 <= 12, 1 <= e1, e2 <= 16, d = o1+e1+o2+e2 <= 40, 3^(o1+o2) < 2^d */
    uint64_t pow3_u64[25];
    pow3_u64[0] = 1;
    for (int i = 1; i <= 24; ++i) pow3_u64[i] = pow3_u64[i - 1] * 3ULL;

    uint64_t tc_templates = 0;
    uint64_t tc_div = 0;
    uint64_t tc_nontrivial = 0;

    for (unsigned o1 = 1; o1 <= 12; ++o1) {
        for (unsigned e1 = 1; e1 <= 16; ++e1) {
            for (unsigned o2 = 1; o2 <= 12; ++o2) {
                for (unsigned e2 = 1; e2 <= 16; ++e2) {
                    unsigned d = o1 + e1 + o2 + e2;
                    if (d > 40u) continue;
                    unsigned __int128 p2d = (unsigned __int128)1u << d;
                    unsigned __int128 p3o = (unsigned __int128)pow3_u64[o1 + o2];
                    if (p2d <= p3o) continue;
                    ++tc_templates;
                    unsigned __int128 D = p2d - p3o;
                    unsigned __int128 term1 =
                        (unsigned __int128)pow3_u64[o2] * (pow3_u64[o1] - (1ULL << o1));
                    unsigned __int128 term2 =
                        ((unsigned __int128)1u << (o1 + e1)) * (pow3_u64[o2] - (1ULL << o2));
                    unsigned __int128 N = term1 + term2;
                    if (N % D == 0) {
                        ++tc_div;
                        unsigned __int128 x = N / D;
                        /* Verify double divisibility lock and nontriviality x > 1 */
                        if (x > 1 && ((x + 1u) % ((unsigned __int128)1u << o1) == 0)) {
                            /* Check actual parity word matches twoCircuitWord */
                            unsigned __int128 cur = x;
                            bool match = true;
                            for (unsigned i = 0; i < o1 && match; ++i) {
                                if ((cur & 1u) == 0) match = false;
                                cur = (3u * cur + 1u) >> 1;
                            }
                            for (unsigned i = 0; i < e1 && match; ++i) {
                                if ((cur & 1u) != 0) match = false;
                                cur >>= 1;
                            }
                            for (unsigned i = 0; i < o2 && match; ++i) {
                                if ((cur & 1u) == 0) match = false;
                                cur = (3u * cur + 1u) >> 1;
                            }
                            for (unsigned i = 0; i < e2 && match; ++i) {
                                if ((cur & 1u) != 0) match = false;
                                cur >>= 1;
                            }
                            if (match && cur == x) {
                                ++tc_nontrivial;
                            }
                        }
                        h = fnv1a_u64(h, (uint64_t)x ^ ((uint64_t)o1 << 48) ^ ((uint64_t)e1 << 32) ^
                                             ((uint64_t)o2 << 16) ^ (uint64_t)e2);
                    }
                }
            }
        }
    }

    vec3_result_t r = {oc_checked, oc_hits, tc_templates, tc_div, tc_nontrivial, h};
    return r;
}

/* ============================================================================
 * Vector 4: Accelerated Syracuse Cocycle Engine (1,000,000 Odd Seeds, C17 + ASM)
 * ============================================================================ */

static int syracuse_orbit_c17(
    uint64_t x,
    uint64_t *out_steps,
    uint64_t *out_v2,
    uint64_t *out_peak) {
    if ((x & 1ULL) == 0) return 0;
    uint64_t steps = 0;
    uint64_t v2_sum = 0;
    uint64_t peak = x;
    while (x > 1ULL) {
        if (x > 0x5555555555555554ULL) return 0;
        uint64_t y = 3ULL * x + 1ULL;
        uint64_t tz = (uint64_t)__builtin_ctzll(y);
        v2_sum += tz;
        x = y >> tz;
        ++steps;
        if (x > peak) peak = x;
    }
    *out_steps = steps;
    *out_v2 = v2_sum;
    *out_peak = peak;
    return 1;
}

typedef struct {
    uint64_t odd_seeds;
    uint64_t total_steps;
    uint64_t total_v2;
    uint64_t max_steps;
    uint64_t argmax_steps;
    uint64_t max_v2;
    uint64_t argmax_v2;
    uint64_t max_peak;
    uint64_t argmax_peak;
    uint64_t asm_enabled;
    uint64_t asm_mismatches;
    double c17_seconds;
    double asm_seconds;
    uint64_t digest;
} vec4_result_t;

static vec4_result_t run_vector4_syracuse(void) {
    const uint64_t N_ODD = 1000000ULL;
    uint64_t total_steps = 0, total_v2 = 0;
    uint64_t max_steps = 0, argmax_steps = 1;
    uint64_t max_v2 = 0, argmax_v2 = 1;
    uint64_t max_peak = 1, argmax_peak = 1;
    uint64_t h = FNV_OFFSET;

    double t0 = wall_seconds();
    for (uint64_t k = 0; k < N_ODD; ++k) {
        uint64_t x = 2ULL * k + 1ULL;
        uint64_t st = 0, v2 = 0, pk = 0;
        if (!syracuse_orbit_c17(x, &st, &v2, &pk)) {
            fprintf(stderr, "FATAL: C17 Syracuse overflow at x=%" PRIu64 "\n", x);
            exit(2);
        }
        total_steps += st;
        total_v2 += v2;
        if (st > max_steps) { max_steps = st; argmax_steps = x; }
        if (v2 > max_v2) { max_v2 = v2; argmax_v2 = x; }
        if (pk > max_peak) { max_peak = pk; argmax_peak = x; }
        h = fnv1a_u64(h, x ^ (st << 32) ^ (v2 << 16) ^ pk);
    }
    double t_c17 = wall_seconds() - t0;

    uint64_t asm_enabled = 0;
    uint64_t asm_mismatches = 0;
    double t_asm = 0.0;
#ifdef HAVE_X64_ASM
    asm_enabled = 1;
    uint64_t asm_total_steps = 0, asm_total_v2 = 0;
    uint64_t asm_h = FNV_OFFSET;
    double ta0 = wall_seconds();
    for (uint64_t k = 0; k < N_ODD; ++k) {
        uint64_t x = 2ULL * k + 1ULL;
        uint64_t st = 0, v2 = 0, pk = 0;
        if (!collatz_syracuse_orbit_x64(x, &st, &v2, &pk)) {
            ++asm_mismatches;
            continue;
        }
        asm_total_steps += st;
        asm_total_v2 += v2;
        asm_h = fnv1a_u64(asm_h, x ^ (st << 32) ^ (v2 << 16) ^ pk);
    }
    t_asm = wall_seconds() - ta0;
    if (asm_total_steps != total_steps || asm_total_v2 != total_v2 || asm_h != h) {
        ++asm_mismatches;
    }
#endif

    vec4_result_t r = {
        N_ODD, total_steps, total_v2, max_steps, argmax_steps,
        max_v2, argmax_v2, max_peak, argmax_peak,
        asm_enabled, asm_mismatches, t_c17, t_asm, h
    };
    return r;
}

/* ============================================================================
 * Vector 5: Generalized (3x+c) & (qx+1) Chiral Countermodel & q-Adic Census
 * ============================================================================ */

static int64_t tmul_i64(int64_t q, int64_t x) {
    if ((x & 1LL) == 0) return x >> 1;
    return (q * x + 1LL) >> 1;
}

typedef struct {
    uint64_t tshift_cycles_total;
    uint64_t tshift_c5_cycles;
    uint64_t tshift_c7_cycles;
    uint64_t tshift_cm1_cycles;
    uint64_t tmul_q5_cycles;
    uint64_t tmul_q7_cycles;
    uint64_t div3_collapse_violations;
    uint64_t div3_exclusion_violations;
    uint64_t q_adic_violations;
    uint64_t digest;
} vec5_result_t;

static vec5_result_t run_vector5_countermodels(void) {
    static const int64_t shifts[12] = {-11, -9, -7, -5, -3, -1, 1, 3, 5, 7, 9, 11};
    static const int64_t mults[4] = {3, 5, 7, 9};
    uint64_t total_tshift = 0, c5 = 0, c7 = 0, cm1 = 0, q5 = 0, q7 = 0;
    uint64_t v_div3_col = 0, v_div3_excl = 0, v_qadic = 0;
    uint64_t h = FNV_OFFSET;

    /* TShift c scan for positive cycles with min element in [1, 500] */
    for (int si = 0; si < 12; ++si) {
        int64_t c = shifts[si];
        int64_t found_mins[64];
        int n_found = 0;
        for (int64_t start = 1; start <= 500; ++start) {
            int64_t path[1024];
            int64_t cur = start;
            bool ok = true;
            for (int step = 0; step < 1024; ++step) {
                path[step] = cur;
                int64_t nxt = tshift_i64(c, cur);
                if (nxt <= 0 || nxt > 1000000000000LL) { ok = false; break; }
                for (int prev = 0; prev <= step; ++prev) {
                    if (path[prev] == nxt) {
                        int64_t cmin = nxt;
                        int odd_cnt = 0;
                        int period = step - prev + 1;
                        for (int k = prev; k <= step; ++k) {
                            if (path[k] < cmin) cmin = path[k];
                            if ((path[k] & 1LL) != 0) ++odd_cnt;
                        }
                        if (cmin <= 500 && odd_cnt >= 1) {
                            bool dup = false;
                            for (int f = 0; f < n_found; ++f) {
                                if (found_mins[f] == cmin) { dup = true; break; }
                            }
                            if (!dup && n_found < 64) {
                                found_mins[n_found++] = cmin;
                                for (int k = prev; k <= step; ++k) {
                                    if (c % 3 == 0) {
                                        if (path[k] % 3 != 0) ++v_div3_col;
                                    } else {
                                        if (path[k] % 3 == 0) ++v_div3_excl;
                                    }
                                }
                                h = fnv1a_u64(h, (uint64_t)(c + 100) ^ ((uint64_t)cmin << 16) ^
                                                     ((uint64_t)period << 32));
                            }
                        }
                        ok = false;
                        break;
                    }
                }
                if (!ok) break;
                cur = nxt;
            }
        }
        total_tshift += (uint64_t)n_found;
        if (c == 5) c5 = (uint64_t)n_found;
        if (c == 7) c7 = (uint64_t)n_found;
        if (c == -1) cm1 = (uint64_t)n_found;
    }

    /* TMul q scan for positive cycles with min element in [1, 500] */
    for (int qi = 0; qi < 4; ++qi) {
        int64_t q = mults[qi];
        int64_t found_mins[64];
        int n_found = 0;
        for (int64_t start = 1; start <= 500; ++start) {
            int64_t path[512];
            int64_t cur = start;
            bool ok = true;
            for (int step = 0; step < 512; ++step) {
                path[step] = cur;
                int64_t nxt = tmul_i64(q, cur);
                if (nxt <= 0 || nxt > 1000000000000LL) { ok = false; break; }
                for (int prev = 0; prev <= step; ++prev) {
                    if (path[prev] == nxt) {
                        int64_t cmin = nxt;
                        int odd_cnt = 0;
                        int period = step - prev + 1;
                        for (int k = prev; k <= step; ++k) {
                            if (path[k] < cmin) cmin = path[k];
                            if ((path[k] & 1LL) != 0) ++odd_cnt;
                        }
                        if (cmin <= 500 && odd_cnt >= 1) {
                            bool dup = false;
                            for (int f = 0; f < n_found; ++f) {
                                if (found_mins[f] == cmin) { dup = true; break; }
                            }
                            if (!dup && n_found < 64) {
                                found_mins[n_found++] = cmin;
                                for (int k = prev; k <= step; ++k) {
                                    if (path[k] % q == 0) ++v_qadic;
                                }
                                h = fnv1a_u64(h, 0x9E3779B97F4A7C15ULL ^ (uint64_t)q ^
                                                     ((uint64_t)cmin << 16) ^
                                                     ((uint64_t)period << 32));
                            }
                        }
                        ok = false;
                        break;
                    }
                }
                if (!ok) break;
                cur = nxt;
            }
        }
        if (q == 5) q5 = (uint64_t)n_found;
        if (q == 7) q7 = (uint64_t)n_found;
    }

    vec5_result_t r = {
        total_tshift, c5, c7, cm1, q5, q7, v_div3_col, v_div3_excl, v_qadic, h
    };
    return r;
}

int main(int argc, char **argv) {
    bool self_test = (argc > 1 && (strcmp(argv[1], "self-test") == 0 || strcmp(argv[1], "--self-test") == 0));
    double t_start = wall_seconds();

    vec1_result_t v1 = run_vector1_brackets();
    vec2_result_t v2 = run_vector2_modular_mirror();
    vec3_result_t v3 = run_vector3_circuits();
    vec4_result_t v4 = run_vector4_syracuse();
    vec5_result_t v5 = run_vector5_countermodels();

    double elapsed = wall_seconds() - t_start;

    bool all_ok =
        v1.all_brackets_ok && v1.eliahou_2pow40_ok && v1.barina_2pow71_ok &&
        v1.barina_2pow71_sharp_ok && v1.future_2pow72_jump_ok && v1.one_circuit_uncond_ok &&
        (v2.mismatches == 0) &&
        (v3.one_circuit_hits == 0) && (v3.two_circuit_nontrivial == 0) &&
        (v4.asm_mismatches == 0) &&
        (v5.div3_collapse_violations == 0) && (v5.div3_exclusion_violations == 0) &&
        (v5.q_adic_violations == 0) &&
        (v5.tshift_c5_cycles >= 4) && (v5.tshift_c7_cycles >= 2) &&
        (v5.tshift_cm1_cycles == 3) && (v5.tmul_q5_cycles == 3);

    if (self_test) {
        if (!all_ok) {
            fprintf(stderr, "FAIL: Operation Ouroboros self-test failed!\n");
            return 1;
        }
        printf("PASS: Operation Ouroboros C17+x64-ASM self-test OK (%.4fs, asm=%" PRIu64 ")\n",
               elapsed, v4.asm_enabled);
        return 0;
    }

    printf("{\n");
    printf("  \"engine\": \"collatz_ouroboros_c17_x64asm\",\n");
    printf("  \"version\": \"0.12.0\",\n");
    printf("  \"wall_seconds\": %.6f,\n", elapsed);
    printf("  \"all_invariants_ok\": %s,\n", all_ok ? "true" : "false");
    printf("  \"vector1_bracket_tower\": {\n");
    printf("    \"all_brackets_ok\": %s,\n", v1.all_brackets_ok ? "true" : "false");
    printf("    \"eliahou_2pow40_ok\": %s,\n", v1.eliahou_2pow40_ok ? "true" : "false");
    printf("    \"barina_2pow71_ok\": %s,\n", v1.barina_2pow71_ok ? "true" : "false");
    printf("    \"barina_2pow71_sharp_ok\": %s,\n", v1.barina_2pow71_sharp_ok ? "true" : "false");
    printf("    \"future_2pow72_jump_ok\": %s,\n", v1.future_2pow72_jump_ok ? "true" : "false");
    printf("    \"one_circuit_uncond_ok\": %s,\n", v1.one_circuit_uncond_ok ? "true" : "false");
    printf("    \"p24\": %" PRIu64 ",\n", v1.p24);
    printf("    \"q24\": %" PRIu64 ",\n", v1.q24);
    printf("    \"uncond_1circuit_min_d\": %" PRIu64 ",\n", v1.s23_24_p);
    printf("    \"uncond_1circuit_min_o\": %" PRIu64 ",\n", v1.s23_24_q);
    printf("    \"digest\": \"%016" PRIx64 "\"\n", v1.digest);
    printf("  },\n");
    printf("  \"vector2_modular_mirror\": {\n");
    printf("    \"moduli_checked\": %" PRIu64 ",\n", v2.moduli_checked);
    printf("    \"total_vertices\": %" PRIu64 ",\n", v2.total_vertices);
    printf("    \"total_labeled_edges\": %" PRIu64 ",\n", v2.total_labeled_edges);
    printf("    \"mismatches\": %" PRIu64 ",\n", v2.mismatches);
    printf("    \"digest\": \"%016" PRIx64 "\"\n", v2.digest);
    printf("  },\n");
    printf("  \"vector3_circuit_sniper\": {\n");
    printf("    \"one_circuit_checked\": %" PRIu64 ",\n", v3.one_circuit_checked);
    printf("    \"one_circuit_hits\": %" PRIu64 ",\n", v3.one_circuit_hits);
    printf("    \"two_circuit_templates\": %" PRIu64 ",\n", v3.two_circuit_templates);
    printf("    \"two_circuit_divisible\": %" PRIu64 ",\n", v3.two_circuit_divisible);
    printf("    \"two_circuit_nontrivial\": %" PRIu64 ",\n", v3.two_circuit_nontrivial);
    printf("    \"digest\": \"%016" PRIx64 "\"\n", v3.digest);
    printf("  },\n");
    printf("  \"vector4_syracuse_1m\": {\n");
    printf("    \"odd_seeds\": %" PRIu64 ",\n", v4.odd_seeds);
    printf("    \"total_syracuse_steps\": %" PRIu64 ",\n", v4.total_steps);
    printf("    \"total_v2_cocycle\": %" PRIu64 ",\n", v4.total_v2);
    printf("    \"max_steps\": %" PRIu64 ",\n", v4.max_steps);
    printf("    \"argmax_steps\": %" PRIu64 ",\n", v4.argmax_steps);
    printf("    \"max_v2\": %" PRIu64 ",\n", v4.max_v2);
    printf("    \"argmax_v2\": %" PRIu64 ",\n", v4.argmax_v2);
    printf("    \"max_peak\": %" PRIu64 ",\n", v4.max_peak);
    printf("    \"argmax_peak\": %" PRIu64 ",\n", v4.argmax_peak);
    printf("    \"asm_enabled\": %" PRIu64 ",\n", v4.asm_enabled);
    printf("    \"asm_mismatches\": %" PRIu64 ",\n", v4.asm_mismatches);
    printf("    \"c17_seconds\": %.6f,\n", v4.c17_seconds);
    printf("    \"asm_seconds\": %.6f,\n", v4.asm_seconds);
    printf("    \"digest\": \"%016" PRIx64 "\"\n", v4.digest);
    printf("  },\n");
    printf("  \"vector5_countermodel_atlas\": {\n");
    printf("    \"tshift_cycles_total\": %" PRIu64 ",\n", v5.tshift_cycles_total);
    printf("    \"tshift_c5_cycles\": %" PRIu64 ",\n", v5.tshift_c5_cycles);
    printf("    \"tshift_c7_cycles\": %" PRIu64 ",\n", v5.tshift_c7_cycles);
    printf("    \"tshift_cm1_cycles\": %" PRIu64 ",\n", v5.tshift_cm1_cycles);
    printf("    \"tmul_q5_cycles\": %" PRIu64 ",\n", v5.tmul_q5_cycles);
    printf("    \"tmul_q7_cycles\": %" PRIu64 ",\n", v5.tmul_q7_cycles);
    printf("    \"div3_collapse_violations\": %" PRIu64 ",\n", v5.div3_collapse_violations);
    printf("    \"div3_exclusion_violations\": %" PRIu64 ",\n", v5.div3_exclusion_violations);
    printf("    \"q_adic_violations\": %" PRIu64 ",\n", v5.q_adic_violations);
    printf("    \"digest\": \"%016" PRIx64 "\"\n", v5.digest);
    printf("  }\n");
    printf("}\n");
    return all_ok ? 0 : 1;
}
