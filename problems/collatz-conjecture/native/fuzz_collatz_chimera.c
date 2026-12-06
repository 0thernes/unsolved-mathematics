/*
 * SPDX-License-Identifier: MIT
 * Deterministic 250,000-case UBSan/ASan & libFuzzer Harness for Operation Chimera (v0.11.0).
 * Fuzzes Dual-Base Halving-Carry Transducer Law, Finite-Orbit Base-3 Telescoping Law,
 * 3n-1 Chiral Step Law (3 not dividing x), and Steiner 1-Circuit Odd/Even Run Algebra.
 */

#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

static inline uint64_t step_T(uint64_t x) {
    return (x & 1ULL) ? (3ULL * x + 1ULL) / 2ULL : (x >> 1);
}

static inline uint64_t step_TMinus(uint64_t x) {
    return (x & 1ULL) ? (3ULL * x - 1ULL) / 2ULL : (x >> 1);
}

static inline uint32_t s3(uint64_t n) {
    uint32_t acc = 0;
    while (n > 0ULL) {
        acc += (uint32_t)(n % 3ULL);
        n /= 3ULL;
    }
    return acc;
}

static inline uint32_t r3(uint64_t n) {
    uint32_t acc = 0;
    n /= 3ULL;
    while (n > 0ULL) {
        acc += (uint32_t)(n & 1ULL);
        n /= 3ULL;
    }
    return acc;
}

static void check_chimera_invariants(uint64_t raw, uint32_t depth) {
    /* Bound input to 40 bits so 20 steps of 3n+1 never overflow u64 */
    uint64_t x0 = (raw & ((1ULL << 38) - 1ULL)) + 1ULL;
    uint32_t d = (depth % 18U) + 1U;

    /* 1. Dual-Base Halving-Carry Transducer Law */
    uint64_t lhs_h = 2ULL * (uint64_t)s3(x0 >> 1) + (x0 & 1ULL);
    uint64_t rhs_h = (uint64_t)s3(x0) + 2ULL * (uint64_t)r3(x0);
    if (lhs_h != rhs_h) {
        fprintf(stderr, "FUZZ FAIL: halving carry law x0=%" PRIu64 "\n", x0);
        abort();
    }

    /* 2. Exact Finite-Orbit Base-3 Telescoping Law for 3n+1 */
    uint64_t x = x0;
    uint64_t sum_s3 = 0, sum_r3 = 0, odds = 0;
    for (uint32_t i = 0; i < d; i++) {
        sum_s3 += s3(x);
        sum_r3 += r3(x);
        odds += (x & 1ULL);
        x = step_T(x);
    }
    uint64_t lhs_t = sum_s3 + 2ULL * (uint64_t)s3(x);
    uint64_t rhs_t = 2ULL * (uint64_t)s3(x0) + 3ULL * odds + 2ULL * sum_r3;
    if (lhs_t != rhs_t) {
        fprintf(stderr, "FUZZ FAIL: telescoping law x0=%" PRIu64 " d=%u\n", x0, d);
        abort();
    }

    /* 3. Exact 3n-1 single-step base-3 law whenever 3 does not divide x0 */
    if (x0 % 3ULL != 0ULL) {
        uint64_t txm = step_TMinus(x0);
        uint64_t lhs_m = 2ULL * (uint64_t)s3(txm);
        uint64_t rhs_m = (uint64_t)s3(x0) + (x0 & 1ULL) + 2ULL * (uint64_t)r3(x0);
        if (lhs_m != rhs_m) {
            fprintf(stderr, "FUZZ FAIL: 3n-1 base3 step law x0=%" PRIu64 "\n", x0);
            abort();
        }
    }

    /* 4. Exact Steiner odd-run identity: x = 2^o * k - 1 => T^o(x) = 3^o * k - 1 */
    uint32_t o = (depth % 12U) + 1U;
    uint64_t k = (raw % 100000ULL) + 1ULL;
    uint64_t sx = (k << o) - 1ULL;
    uint64_t cur = sx;
    for (uint32_t i = 0; i < o; i++) {
        if ((cur & 1ULL) == 0ULL) {
            fprintf(stderr, "FUZZ FAIL: Steiner odd run parity at i=%u\n", i);
            abort();
        }
        cur = step_T(cur);
    }
    uint64_t p3 = 1ULL;
    for (uint32_t i = 0; i < o; i++) p3 *= 3ULL;
    if (cur != p3 * k - 1ULL) {
        fprintf(stderr, "FUZZ FAIL: Steiner odd run target\n");
        abort();
    }
}

#ifdef FUZZING_BUILD_MODE_UNSAFE_FOR_PRODUCTION
int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size) {
    if (size < 12) return 0;
    uint64_t raw = 0;
    uint32_t depth = 0;
    for (int i = 0; i < 8; i++) raw = (raw << 8) | (uint64_t)data[i];
    for (int i = 0; i < 4; i++) depth = (depth << 8) | (uint32_t)data[8 + i];
    check_chimera_invariants(raw, depth);
    return 0;
}
#else
static uint64_t splitmix64(uint64_t *state) {
    uint64_t z = (*state += 0x9e3779b97f4a7c15ULL);
    z = (z ^ (z >> 30)) * 0xbf58476d1ce4e5b9ULL;
    z = (z ^ (z >> 27)) * 0x94d049bb133111ebULL;
    return z ^ (z >> 31);
}

int main(void) {
    uint64_t state = 0xC413E7A20261206ULL;
    for (uint32_t i = 0; i < 250000U; i++) {
        uint64_t r1 = splitmix64(&state);
        uint32_t r2 = (uint32_t)splitmix64(&state);
        check_chimera_invariants(r1, r2);
    }
    printf("FUZZ PASS: 250000 deterministic Chimera cases (0 UB/invariant traps)\n");
    return 0;
}
#endif
