/*
 * collatz_ouroboros.cpp — Independent C++20 Oracle for Operation Ouroboros (v0.12.0)
 *
 * SPDX-License-Identifier: MIT
 * Copyright (c) 2026 Alexander S. Donahue (ORCID 0009-0006-8168-9648)
 *
 * Independent C++20 implementation (std::array / constexpr / strong types) cross-verifying
 * all 5 Operation Ouroboros vectors bit-for-bit against C17+x86-64 ASM, Safe Rust, and Zig.
 * Proves zero part of the overarching Collatz Conjecture (status: OPEN).
 */

#include <algorithm>
#include <array>
#include <bit>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <vector>

namespace ouroboros {

inline constexpr uint64_t kFnvOffset = 14695981039346656037ULL;

constexpr uint64_t fnv1a_u64(uint64_t h, uint64_t v) noexcept {
    for (int i = 0; i < 8; ++i) {
        h ^= (v >> (i * 8)) & 0xFFu;
        h *= 1099511628211ULL;
    }
    return h;
}

struct U512 {
    std::array<uint64_t, 8> w{0, 0, 0, 0, 0, 0, 0, 0};

    static constexpr U512 from_u64(uint64_t v) noexcept {
        return U512{{v, 0, 0, 0, 0, 0, 0, 0}};
    }

    constexpr int cmp(const U512 &o) const noexcept {
        for (int i = 7; i >= 0; --i) {
            if (w[static_cast<size_t>(i)] < o.w[static_cast<size_t>(i)]) return -1;
            if (w[static_cast<size_t>(i)] > o.w[static_cast<size_t>(i)]) return 1;
        }
        return 0;
    }

    constexpr U512 operator+(const U512 &o) const noexcept {
        U512 r{};
        unsigned __int128 carry = 0;
        for (size_t i = 0; i < 8; ++i) {
            unsigned __int128 s = static_cast<unsigned __int128>(w[i]) + o.w[i] + carry;
            r.w[i] = static_cast<uint64_t>(s);
            carry = s >> 64;
        }
        return r;
    }

    constexpr U512 operator-(const U512 &o) const noexcept {
        U512 r{};
        uint64_t borrow = 0;
        for (size_t i = 0; i < 8; ++i) {
            uint64_t bi = o.w[i] + borrow;
            uint64_t nb = (bi < o.w[i] || w[i] < bi) ? 1u : 0u;
            r.w[i] = w[i] - bi;
            borrow = nb;
        }
        return r;
    }

    constexpr U512 operator*(const U512 &o) const noexcept {
        U512 r{};
        for (size_t i = 0; i < 8; ++i) {
            if (w[i] == 0) continue;
            unsigned __int128 carry = 0;
            for (size_t j = 0; j < 8 - i; ++j) {
                unsigned __int128 cur =
                    static_cast<unsigned __int128>(w[i]) * o.w[j] + r.w[i + j] + carry;
                r.w[i + j] = static_cast<uint64_t>(cur);
                carry = cur >> 64;
            }
        }
        return r;
    }

    constexpr U512 shl(unsigned shift) const noexcept {
        U512 r{};
        unsigned ws = shift / 64u;
        unsigned bs = shift % 64u;
        if (ws >= 8u) return r;
        for (int i = 7; i >= static_cast<int>(ws); --i) {
            size_t idx = static_cast<size_t>(i);
            uint64_t lo = w[idx - ws];
            uint64_t hi = (bs != 0 && idx > ws) ? (w[idx - ws - 1] >> (64u - bs)) : 0u;
            r.w[idx] = (lo << bs) | hi;
        }
        return r;
    }

    constexpr U512 shr(unsigned shift) const noexcept {
        U512 r{};
        unsigned ws = shift / 64u;
        unsigned bs = shift % 64u;
        if (ws >= 8u) return r;
        for (size_t i = 0; i + ws < 8u; ++i) {
            uint64_t lo = w[i + ws] >> bs;
            uint64_t hi = (bs != 0 && i + ws + 1u < 8u) ? (w[i + ws + 1u] << (64u - bs)) : 0u;
            r.w[i] = lo | hi;
        }
        return r;
    }

    constexpr U512 div_u64(uint64_t d) const noexcept {
        U512 q{};
        unsigned __int128 rem = 0;
        for (int i = 7; i >= 0; --i) {
            size_t idx = static_cast<size_t>(i);
            unsigned __int128 cur = (rem << 64) | w[idx];
            q.w[idx] = static_cast<uint64_t>(cur / d);
            rem = cur % d;
        }
        return q;
    }

    constexpr unsigned bitlen() const noexcept {
        for (int i = 7; i >= 0; --i) {
            uint64_t v = w[static_cast<size_t>(i)];
            if (v != 0) {
                return static_cast<unsigned>(i) * 64u + (64u - static_cast<unsigned>(std::countl_zero(v)));
            }
        }
        return 0;
    }

    static constexpr U512 pow2(unsigned e) noexcept { return from_u64(1).shl(e); }

    static constexpr U512 pow3(unsigned e) noexcept {
        U512 r = from_u64(1);
        U512 base = from_u64(3);
        while (e > 0) {
            if (e & 1u) r = r * base;
            e >>= 1u;
            if (e > 0) base = base * base;
        }
        return r;
    }

    constexpr uint64_t hash_fnv(uint64_t h) const noexcept {
        for (size_t i = 0; i < 4; ++i) h = fnv1a_u64(h, w[i]);
        return h;
    }
};

struct Bracket {
    uint64_t p{};
    uint64_t q{};
    U512 lo{};
    U512 hi{};
};

static Bracket bracket_mul(const Bracket &a, const Bracket &b) {
    const U512 s = U512::pow2(160);
    const U512 sm1 = s - U512::from_u64(1);
    const U512 prodL = a.lo * b.lo;
    const U512 prodU = a.hi * b.hi;
    const U512 Lp = prodL.shr(160);
    const U512 Up = (prodU + sm1).shr(160);
    if (Lp.shl(160).cmp(prodL) > 0 || prodU.cmp(Up.shl(160)) > 0 || Lp.cmp(Up) >= 0) {
        std::fprintf(stderr, "FATAL: C++20 bracket invariant failure\n");
        std::exit(2);
    }
    return Bracket{a.p + b.p, a.q + b.q, Lp, Up};
}

static Bracket bracket_pow(const Bracket &b, unsigned e) {
    Bracket cur = b;
    Bracket res{};
    bool init = false;
    while (e > 0) {
        if (e & 1u) {
            res = init ? bracket_mul(res, cur) : cur;
            init = true;
        }
        e >>= 1u;
        if (e > 0) cur = bracket_mul(cur, cur);
    }
    return res;
}

static bool check_linear_gap(const Bracket &upper, const U512 &M) {
    const U512 s = U512::pow2(160);
    const U512 threeM1 = U512::from_u64(3) * M + U512::from_u64(1);
    const U512 qv = U512::from_u64(upper.q);
    if (threeM1.cmp(qv) <= 0) return false;
    return (threeM1 * s).cmp((threeM1 - qv) * upper.lo) <= 0;
}

constexpr int64_t emod_i64(int64_t a, int64_t m) noexcept {
    int64_t r = a % m;
    return (r < 0) ? (r + m) : r;
}

constexpr int64_t tshift_i64(int64_t c, int64_t x) noexcept {
    return ((x & 1LL) == 0) ? (x >> 1) : ((3LL * x + c) >> 1);
}

constexpr int64_t tmul_i64(int64_t q, int64_t x) noexcept {
    return ((x & 1LL) == 0) ? (x >> 1) : ((q * x + 1LL) >> 1);
}

} // namespace ouroboros

int main() {
    using namespace ouroboros;

    // Vector 1
    constexpr std::array<unsigned, 25> a_terms = {
        1, 1, 1, 2, 2, 3, 1, 5, 2, 23, 2, 2, 1, 1, 55, 1, 4, 3, 1, 1, 15, 1, 9, 2, 5
    };
    const U512 S = U512::pow2(160);
    const U512 twoS = S.shl(1);
    std::array<Bracket, 25> br{};
    br[0] = {1, 1, (S.shl(1) - U512::from_u64(1)).div_u64(3), S.shl(1).div_u64(3) + U512::from_u64(1)};
    br[1] = {2, 1, (S.shl(2) - U512::from_u64(1)).div_u64(3), S.shl(2).div_u64(3) + U512::from_u64(1)};
    bool v1_ok = true;
    for (size_t k = 2; k < 25; ++k) {
        br[k] = bracket_mul(bracket_pow(br[k - 1], a_terms[k]), br[k - 2]);
        if ((k % 2) == 1) {
            if (S.cmp(br[k].lo) > 0) v1_ok = false;
        } else {
            if (br[k].hi.cmp(S) > 0) v1_ok = false;
        }
    }
    const Bracket s7_8 = bracket_mul(br[8], br[7]);
    const Bracket s13_14 = bracket_mul(br[14], br[13]);
    const Bracket s21_22 = bracket_mul(br[22], br[21]);
    const Bracket s23_24 = bracket_mul(br[24], br[23]);

    v1_ok = v1_ok &&
            (static_cast<unsigned __int128>(br[7].p) * br[8].q == static_cast<unsigned __int128>(br[8].p) * br[7].q + 1) &&
            (static_cast<unsigned __int128>(br[13].p) * br[14].q == static_cast<unsigned __int128>(br[14].p) * br[13].q + 1) &&
            (static_cast<unsigned __int128>(br[21].p) * br[22].q == static_cast<unsigned __int128>(br[22].p) * br[21].q + 1) &&
            (static_cast<unsigned __int128>(br[23].p) * br[24].q == static_cast<unsigned __int128>(br[24].p) * br[23].q + 1) &&
            (s21_22.hi.cmp(twoS) <= 0) && (s23_24.hi.cmp(twoS) <= 0);

    const bool el40 = check_linear_gap(br[13], U512::pow2(40) + U512::from_u64(1));
    const bool bar71 = check_linear_gap(br[21], U512::pow2(71) + U512::from_u64(1));
    const bool fut72 = check_linear_gap(s21_22, U512::pow2(72) + U512::from_u64(1));
    const bool uncond1c = check_linear_gap(br[23], U512::pow2(80) - U512::from_u64(1));
    const U512 m71 = U512::from_u64(3) * (U512::pow2(71) + U512::from_u64(1));
    const bool bar71_sharp =
        (S.cmp(s21_22.lo) <= 0) &&
        ((m71 * s21_22.hi).cmp((m71 + U512::from_u64(s21_22.q)) * S) <= 0);

    uint64_t v1_h = kFnvOffset;
    auto hash_br = [&](const Bracket &b) {
        v1_h = fnv1a_u64(v1_h, b.p);
        v1_h = fnv1a_u64(v1_h, b.q);
        v1_h = b.lo.hash_fnv(v1_h);
        v1_h = b.hi.hash_fnv(v1_h);
    };
    for (const auto &b : br) hash_br(b);
    for (const auto &b : {s7_8, s13_14, s21_22, s23_24}) hash_br(b);

    // Vector 2
    uint64_t v2_e = 0, v2_mis = 0, v2_h = kFnvOffset;
    std::vector<uint8_t> gp(2 * 256 * 256), gm(2 * 256 * 256);
    for (int64_t M = 1; M <= 256; ++M) {
        const size_t ms = static_cast<size_t>(M);
        std::fill_n(gp.begin(), 2 * ms * ms, uint8_t{0});
        std::fill_n(gm.begin(), 2 * ms * ms, uint8_t{0});
        for (int64_t x = 0; x < 2 * M; ++x) {
            const size_t b = static_cast<size_t>(x & 1LL);
            const size_t u = static_cast<size_t>(emod_i64(x, M));
            const size_t vp = static_cast<size_t>(emod_i64(tshift_i64(1, x), M));
            const size_t vm = static_cast<size_t>(emod_i64(tshift_i64(-1, x), M));
            gp[(b * ms + u) * ms + vp] = 1;
            gm[(b * ms + u) * ms + vm] = 1;
        }
        for (size_t b = 0; b < 2; ++b) {
            for (size_t u = 0; u < ms; ++u) {
                const size_t mu = static_cast<size_t>(emod_i64(-static_cast<int64_t>(u), M));
                if (M % 3 == 0 && ((u % 3 == 0) != (mu % 3 == 0))) ++v2_mis;
                for (size_t v = 0; v < ms; ++v) {
                    const size_t mv = static_cast<size_t>(emod_i64(-static_cast<int64_t>(v), M));
                    const uint8_t ep = gp[(b * ms + u) * ms + v];
                    const uint8_t em = gm[(b * ms + mu) * ms + mv];
                    if (ep != em) ++v2_mis;
                    if (ep) {
                        ++v2_e;
                        v2_h = fnv1a_u64(v2_h, (static_cast<uint64_t>(M) << 20) |
                                                   (static_cast<uint64_t>(b) << 16) |
                                                   (static_cast<uint64_t>(u) << 8) |
                                                   static_cast<uint64_t>(v));
                    }
                }
            }
        }
    }

    // Vector 3
    uint64_t oc_hits = 0, v3_h = kFnvOffset;
    for (unsigned o = 2; o <= 80; ++o) {
        const U512 p3 = U512::pow3(o);
        const U512 p2o = U512::pow2(o);
        const unsigned d = p3.bitlen();
        const U512 p2d = U512::pow2(d);
        if ((p3 - p2o).cmp((p2o - U512::from_u64(1)) * (p2d - p3)) >= 0) ++oc_hits;
        v3_h = fnv1a_u64(v3_h, (static_cast<uint64_t>(o) << 16) | static_cast<uint64_t>(d));
    }
    std::array<uint64_t, 25> pow3{};
    pow3[0] = 1;
    for (size_t i = 1; i <= 24; ++i) pow3[i] = pow3[i - 1] * 3ULL;
    uint64_t tc_templates = 0, tc_div = 0, tc_nontrivial = 0;
    for (unsigned o1 = 1; o1 <= 12; ++o1) {
        for (unsigned e1 = 1; e1 <= 16; ++e1) {
            for (unsigned o2 = 1; o2 <= 12; ++o2) {
                for (unsigned e2 = 1; e2 <= 16; ++e2) {
                    const unsigned d = o1 + e1 + o2 + e2;
                    if (d > 40u) continue;
                    const unsigned __int128 p2d = static_cast<unsigned __int128>(1u) << d;
                    const unsigned __int128 p3o = static_cast<unsigned __int128>(pow3[o1 + o2]);
                    if (p2d <= p3o) continue;
                    ++tc_templates;
                    const unsigned __int128 D = p2d - p3o;
                    const unsigned __int128 N =
                        static_cast<unsigned __int128>(pow3[o2]) * (pow3[o1] - (1ULL << o1)) +
                        (static_cast<unsigned __int128>(1u) << (o1 + e1)) * (pow3[o2] - (1ULL << o2));
                    if (N % D == 0) {
                        ++tc_div;
                        const unsigned __int128 x = N / D;
                        if (x > 1 && ((x + 1u) % (static_cast<unsigned __int128>(1u) << o1) == 0)) {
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
                            if (match && cur == x) ++tc_nontrivial;
                        }
                        v3_h = fnv1a_u64(v3_h, static_cast<uint64_t>(x) ^ (static_cast<uint64_t>(o1) << 48) ^
                                                   (static_cast<uint64_t>(e1) << 32) ^
                                                   (static_cast<uint64_t>(o2) << 16) ^
                                                   static_cast<uint64_t>(e2));
                    }
                }
            }
        }
    }

    // Vector 4: 1,000,000 odd Syracuse seeds
    uint64_t total_steps = 0, total_v2 = 0;
    uint64_t max_steps = 0, argmax_steps = 1, max_v2 = 0, argmax_v2 = 1, max_peak = 1, argmax_peak = 1;
    uint64_t v4_h = kFnvOffset;
    for (uint64_t k = 0; k < 1000000ULL; ++k) {
        const uint64_t x0 = 2ULL * k + 1ULL;
        uint64_t x = x0, st = 0, v2 = 0, pk = x0;
        while (x > 1ULL) {
            const uint64_t y = 3ULL * x + 1ULL;
            const uint64_t tz = static_cast<uint64_t>(std::countr_zero(y));
            v2 += tz;
            x = y >> tz;
            ++st;
            if (x > pk) pk = x;
        }
        total_steps += st;
        total_v2 += v2;
        if (st > max_steps) { max_steps = st; argmax_steps = x0; }
        if (v2 > max_v2) { max_v2 = v2; argmax_v2 = x0; }
        if (pk > max_peak) { max_peak = pk; argmax_peak = x0; }
        v4_h = fnv1a_u64(v4_h, x0 ^ (st << 32) ^ (v2 << 16) ^ pk);
    }

    // Vector 5: Countermodels
    constexpr std::array<int64_t, 12> shifts = {-11, -9, -7, -5, -3, -1, 1, 3, 5, 7, 9, 11};
    constexpr std::array<int64_t, 4> mults = {3, 5, 7, 9};
    uint64_t total_tshift = 0, c5 = 0, c7 = 0, cm1 = 0, q5 = 0, q7 = 0;
    uint64_t v_div3_col = 0, v_div3_excl = 0, v_qadic = 0, v5_h = kFnvOffset;
    for (int64_t c : shifts) {
        std::vector<int64_t> found_mins;
        for (int64_t start = 1; start <= 500; ++start) {
            std::array<int64_t, 1024> path{};
            int64_t cur = start;
            for (int step = 0; step < 1024; ++step) {
                path[static_cast<size_t>(step)] = cur;
                int64_t nxt = tshift_i64(c, cur);
                if (nxt <= 0 || nxt > 1000000000000LL) break;
                bool closed = false;
                for (int prev = 0; prev <= step; ++prev) {
                    if (path[static_cast<size_t>(prev)] == nxt) {
                        int64_t cmin = nxt;
                        int odd_cnt = 0;
                        int period = step - prev + 1;
                        for (int k = prev; k <= step; ++k) {
                            if (path[static_cast<size_t>(k)] < cmin) cmin = path[static_cast<size_t>(k)];
                            if ((path[static_cast<size_t>(k)] & 1LL) != 0) ++odd_cnt;
                        }
                        if (cmin <= 500 && odd_cnt >= 1 &&
                            std::find(found_mins.begin(), found_mins.end(), cmin) == found_mins.end()) {
                            found_mins.push_back(cmin);
                            for (int k = prev; k <= step; ++k) {
                                if (c % 3 == 0) {
                                    if (path[static_cast<size_t>(k)] % 3 != 0) ++v_div3_col;
                                } else if (path[static_cast<size_t>(k)] % 3 == 0) {
                                    ++v_div3_excl;
                                }
                            }
                            v5_h = fnv1a_u64(v5_h, static_cast<uint64_t>(c + 100) ^
                                                       (static_cast<uint64_t>(cmin) << 16) ^
                                                       (static_cast<uint64_t>(period) << 32));
                        }
                        closed = true;
                        break;
                    }
                }
                if (closed) break;
                cur = nxt;
            }
        }
        total_tshift += found_mins.size();
        if (c == 5) c5 = found_mins.size();
        if (c == 7) c7 = found_mins.size();
        if (c == -1) cm1 = found_mins.size();
    }
    for (int64_t q : mults) {
        std::vector<int64_t> found_mins;
        for (int64_t start = 1; start <= 500; ++start) {
            std::array<int64_t, 512> path{};
            int64_t cur = start;
            for (int step = 0; step < 512; ++step) {
                path[static_cast<size_t>(step)] = cur;
                int64_t nxt = tmul_i64(q, cur);
                if (nxt <= 0 || nxt > 1000000000000LL) break;
                bool closed = false;
                for (int prev = 0; prev <= step; ++prev) {
                    if (path[static_cast<size_t>(prev)] == nxt) {
                        int64_t cmin = nxt;
                        int odd_cnt = 0;
                        int period = step - prev + 1;
                        for (int k = prev; k <= step; ++k) {
                            if (path[static_cast<size_t>(k)] < cmin) cmin = path[static_cast<size_t>(k)];
                            if ((path[static_cast<size_t>(k)] & 1LL) != 0) ++odd_cnt;
                        }
                        if (cmin <= 500 && odd_cnt >= 1 &&
                            std::find(found_mins.begin(), found_mins.end(), cmin) == found_mins.end()) {
                            found_mins.push_back(cmin);
                            for (int k = prev; k <= step; ++k) {
                                if (path[static_cast<size_t>(k)] % q == 0) ++v_qadic;
                            }
                            v5_h = fnv1a_u64(v5_h, 0x9E3779B97F4A7C15ULL ^ static_cast<uint64_t>(q) ^
                                                       (static_cast<uint64_t>(cmin) << 16) ^
                                                       (static_cast<uint64_t>(period) << 32));
                        }
                        closed = true;
                        break;
                    }
                }
                if (closed) break;
                cur = nxt;
            }
        }
        if (q == 5) q5 = found_mins.size();
        if (q == 7) q7 = found_mins.size();
    }

    const bool all_ok = v1_ok && el40 && bar71 && bar71_sharp && fut72 && uncond1c &&
                        (v2_mis == 0) && (oc_hits == 0) && (tc_nontrivial == 0) &&
                        (v_div3_col == 0) && (v_div3_excl == 0) && (v_qadic == 0);

    std::printf("{\n");
    std::printf("  \"engine\": \"collatz_ouroboros_cpp20\",\n");
    std::printf("  \"all_invariants_ok\": %s,\n", all_ok ? "true" : "false");
    std::printf("  \"v1_digest\": \"%016llx\",\n", static_cast<unsigned long long>(v1_h));
    std::printf("  \"v2_edges\": %llu,\n", static_cast<unsigned long long>(v2_e));
    std::printf("  \"v2_digest\": \"%016llx\",\n", static_cast<unsigned long long>(v2_h));
    std::printf("  \"v3_templates\": %llu,\n", static_cast<unsigned long long>(tc_templates));
    std::printf("  \"v3_divisible\": %llu,\n", static_cast<unsigned long long>(tc_div));
    std::printf("  \"v3_digest\": \"%016llx\",\n", static_cast<unsigned long long>(v3_h));
    std::printf("  \"v4_total_steps\": %llu,\n", static_cast<unsigned long long>(total_steps));
    std::printf("  \"v4_total_v2\": %llu,\n", static_cast<unsigned long long>(total_v2));
    std::printf("  \"v4_max_steps\": %llu,\n", static_cast<unsigned long long>(max_steps));
    std::printf("  \"v4_argmax_steps\": %llu,\n", static_cast<unsigned long long>(argmax_steps));
    std::printf("  \"v4_max_v2\": %llu,\n", static_cast<unsigned long long>(max_v2));
    std::printf("  \"v4_argmax_v2\": %llu,\n", static_cast<unsigned long long>(argmax_v2));
    std::printf("  \"v4_max_peak\": %llu,\n", static_cast<unsigned long long>(max_peak));
    std::printf("  \"v4_argmax_peak\": %llu,\n", static_cast<unsigned long long>(argmax_peak));
    std::printf("  \"v4_digest\": \"%016llx\",\n", static_cast<unsigned long long>(v4_h));
    std::printf("  \"v5_tshift_total\": %llu,\n", static_cast<unsigned long long>(total_tshift));
    std::printf("  \"v5_c5\": %llu, \"v5_c7\": %llu, \"v5_cm1\": %llu, \"v5_q5\": %llu, \"v5_q7\": %llu,\n",
                static_cast<unsigned long long>(c5), static_cast<unsigned long long>(c7),
                static_cast<unsigned long long>(cm1), static_cast<unsigned long long>(q5),
                static_cast<unsigned long long>(q7));
    std::printf("  \"v5_digest\": \"%016llx\"\n", static_cast<unsigned long long>(v5_h));
    std::printf("}\n");
    return all_ok ? 0 : 1;
}
