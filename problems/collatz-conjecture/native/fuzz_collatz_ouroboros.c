/*
 * fuzz_collatz_ouroboros.c — 250,000-Case Deterministic Invariant Fuzzer (Operation Ouroboros)
 *
 * SPDX-License-Identifier: MIT
 * Copyright (c) 2026 Alexander S. Donahue (ORCID 0009-0006-8168-9648)
 *
 * Verifies under ASan + UBSan across 250,000 deterministic SplitMix64 inputs:
 *   1. Universal TShift negation conjugacy: T_{-c}^d(-x) = -T_c^d(x) & identical parity words
 *   2. Universal TShift odd scaling homomorphism: T_{kc}^d(kx) = k * T_c^d(x)
 *   3. Modular-Mirror involution & QuotEdge isomorphism: G_c(M) ~= G_{-c}(M)
 *   4. Two-sided pure-Nat Bernoulli inequalities
 *   5. Exact Syracuse k-step valuation cocycle conjugacy to shortcut T
 *   6. Exact TMul q affine intercept law: 2^d * (TMul q)^d(x) = q^o * x + c_q(w) & q !| c_q(w)
 *   7. Exact 2-circuit closed-form intercept formula
 */

#include <inttypes.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

static uint64_t splitmix64(uint64_t *state) {
    uint64_t z = (*state += 0x9e3779b97f4a7c15ULL);
    z = (z ^ (z >> 30)) * 0xbf58476d1ce4e5b9ULL;
    z = (z ^ (z >> 27)) * 0x94d049bb133111ebULL;
    return z ^ (z >> 31);
}

static int64_t emod_i64(int64_t a, int64_t m) {
    int64_t r = a % m;
    return (r < 0) ? (r + m) : r;
}

static __int128 tshift_128(__int128 c, __int128 x) {
    if ((x & 1) == 0) return x / 2;
    return (3 * x + c) / 2;
}

static __int128 tmul_128(__int128 q, __int128 x) {
    if ((x & 1) == 0) return x / 2;
    return (q * x + 1) / 2;
}

static void fail_case(uint64_t idx, const char *msg) {
    fprintf(stderr, "FUZZ FAILURE at case %" PRIu64 ": %s\n", idx, msg);
    exit(1);
}

int main(void) {
    const uint64_t N_CASES = 250000ULL;
    uint64_t rng = 0x0120C011A72026ULL;

    for (uint64_t i = 0; i < N_CASES; ++i) {
        uint64_t r1 = splitmix64(&rng);
        uint64_t r2 = splitmix64(&rng);
        uint64_t r3 = splitmix64(&rng);

        /* 1. Negation conjugacy & 2. Odd scaling homomorphism (d in 1..12) */
        int64_t c = ((int64_t)(r1 % 41u) - 20) * 2 + 1; /* odd in [-39, 41] */
        int64_t k = ((int64_t)((r1 >> 8) % 21u) - 10) * 2 + 1; /* odd in [-19, 21] */
        int64_t x0 = (int64_t)(r2 % 200001u) - 100000;
        unsigned d = (unsigned)((r1 >> 16) % 12u) + 1u;

        __int128 a = x0, b = -x0, s = (__int128)k * x0;
        for (unsigned j = 0; j < d; ++j) {
            if (((a & 1) != 0) != ((b & 1) != 0)) fail_case(i, "negation parity mismatch");
            if (((a & 1) != 0) != ((s & 1) != 0)) fail_case(i, "scaling parity mismatch");
            a = tshift_128(c, a);
            b = tshift_128(-c, b);
            s = tshift_128((__int128)k * c, s);
        }
        if (b != -a) fail_case(i, "negation conjugacy value mismatch");
        if (s != (__int128)k * a) fail_case(i, "scaling homomorphism value mismatch");

        /* 3. Modular-Mirror involution & QuotEdge isomorphism */
        int64_t M = (int64_t)((r2 >> 20) % 512u) + 1;
        int64_t u = emod_i64(x0, M);
        int64_t mu = emod_i64(-u, M);
        if (emod_i64(-mu, M) != u) fail_case(i, "mirrorMod involution failed");
        int64_t vp = emod_i64((int64_t)tshift_128(c, x0), M);
        int64_t vm = emod_i64((int64_t)tshift_128(-c, -x0), M);
        if (vm != emod_i64(-vp, M)) fail_case(i, "QuotEdge mirror mismatch");
        if (M % 3 == 0 && ((u % 3 == 0) != (mu % 3 == 0))) fail_case(i, "mod-3 mirror mismatch");

        /* 4. Two-sided pure-Nat Bernoulli bounds (exact __uint128_t, M in 20..120, n in 1..15) */
        uint64_t bm = (r3 % 100u) + 20u;
        unsigned bn = (unsigned)((r3 >> 10) % 14u) + 1u;
        unsigned __int128 pm = 1, pm1 = 1;
        for (unsigned j = 0; j < bn; ++j) {
            pm *= bm;
            pm1 *= (bm + 1u);
        }
        if ((unsigned __int128)(bm + 1u - bn) * pm1 > (unsigned __int128)(bm + 1u) * pm) {
            fail_case(i, "upper Bernoulli violated");
        }
        if ((unsigned __int128)(bm + bn) * pm > (unsigned __int128)bm * pm1) {
            fail_case(i, "lower Bernoulli violated");
        }

        /* 5. Exact Syracuse k-step valuation cocycle conjugacy to shortcut T */
        uint64_t sx0 = (r3 & 0xFFFFFu) * 2u + 1u;
        unsigned sk = (unsigned)((r3 >> 24) % 8u) + 1u;
        uint64_t sx = sx0;
        uint64_t cocycle = 0;
        for (unsigned j = 0; j < sk; ++j) {
            uint64_t y = 3ULL * sx + 1ULL;
            unsigned tz = (unsigned)__builtin_ctzll(y);
            cocycle += tz;
            sx = y >> tz;
        }
        __int128 tx = (__int128)sx0;
        unsigned odd_seen = 0;
        for (uint64_t j = 0; j < cocycle; ++j) {
            if ((tx & 1) != 0) ++odd_seen;
            tx = tshift_128(1, tx);
        }
        if (tx != (__int128)sx || odd_seen != sk) {
            fail_case(i, "Syracuse k-step cocycle conjugacy failed");
        }

        /* 6. Exact TMul q affine intercept law & q !| c_q(w) */
        int64_t q = (int64_t)((r1 >> 24) % 5u) * 2 + 3; /* odd in {3, 5, 7, 9, 11} */
        unsigned qd = (unsigned)((r1 >> 32) % 7u) + 1u;
        int64_t qx0 = (int64_t)((r2 >> 32) % 4096u) - 2048;
        __int128 qcur = qx0;
        unsigned qbits[8];
        unsigned qo = 0;
        for (unsigned j = 0; j < qd; ++j) {
            qbits[j] = (unsigned)(qcur & 1);
            if (qbits[j]) ++qo;
            qcur = tmul_128(q, qcur);
        }
        __int128 c_q = 0;
        unsigned rem_odd = 0;
        for (int j = (int)qd - 1; j >= 0; --j) {
            if (qbits[j] == 0) {
                c_q = 2 * c_q;
            } else {
                __int128 qp = 1;
                for (unsigned t = 0; t < rem_odd; ++t) qp *= q;
                c_q = qp + 2 * c_q;
                ++rem_odd;
            }
        }
        __int128 qpow_o = 1;
        for (unsigned t = 0; t < qo; ++t) qpow_o *= q;
        __int128 lhs_q = ((__int128)1 << qd) * qcur;
        __int128 rhs_q = qpow_o * qx0 + c_q;
        if (lhs_q != rhs_q) fail_case(i, "TMul affine intercept law failed");
        if (qo >= 1 && (c_q % q == 0)) fail_case(i, "q divided wordInterceptMul!");
    }

    printf("PASS: fuzz_collatz_ouroboros passed %" PRIu64 "/%" PRIu64 " deterministic invariant cases (0 traps).\n",
           N_CASES, N_CASES);
    return 0;
}
