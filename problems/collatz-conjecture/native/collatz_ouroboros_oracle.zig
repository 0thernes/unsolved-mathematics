// collatz_ouroboros_oracle.zig — Independent Zig 0.17 Native-u512 Oracle for Operation Ouroboros (v0.12.0)
//
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Alexander S. Donahue (ORCID 0009-0006-8168-9648)
//
// Uses Zig's native hardware-agnostic arbitrary-width integers (u512, u128) compiled with
// -OReleaseSafe (runtime overflow & bounds checks enabled) to independently verify all 5
// Operation Ouroboros vectors bit-for-bit against C17+x86-64 ASM, C++20, and Safe Rust.
// Proves zero part of the overarching Collatz Conjecture (status: OPEN).

const std = @import("std");
extern "c" fn printf(fmt: [*:0]const u8, ...) c_int;

const FNV_OFFSET: u64 = 14695981039346656037;

fn fnv1aU64(h_in: u64, v: u64) u64 {
    var h: u64 = h_in;
    var i: u6 = 0;
    while (true) : (i += 1) {
        const shift: u6 = @intCast(@as(u7, i) * 8);
        h ^= (v >> shift) & 0xFF;
        h *%= 1099511628211;
        if (i == 7) break;
    }
    return h;
}

fn fnv1aU512Low256(h_in: u64, v: u512) u64 {
    var h: u64 = h_in;
    var i: usize = 0;
    while (i < 4) : (i += 1) {
        const shift: u9 = @intCast(i * 64);
        const limb: u64 = @truncate(v >> shift);
        h = fnv1aU64(h, limb);
    }
    return h;
}

const Bracket = struct {
    p: u64,
    q: u64,
    lo: u512,
    hi: u512,
};

const SCALE_S: u512 = @as(u512, 1) << 160;

fn bracketMul(a: Bracket, b: Bracket) Bracket {
    const prod_l: u512 = a.lo * b.lo;
    const prod_u: u512 = a.hi * b.hi;
    const lp: u512 = prod_l >> 160;
    const up: u512 = (prod_u + (SCALE_S - 1)) >> 160;
    if ((lp << 160) > prod_l or prod_u > (up << 160) or lp >= up) {
        @panic("Zig u512 bracket invariant failure");
    }
    return .{ .p = a.p + b.p, .q = a.q + b.q, .lo = lp, .hi = up };
}

fn bracketPow(b: Bracket, e_in: u32) Bracket {
    var cur = b;
    var res: ?Bracket = null;
    var e: u32 = e_in;
    while (e > 0) {
        if ((e & 1) != 0) {
            res = if (res) |r| bracketMul(r, cur) else cur;
        }
        e >>= 1;
        if (e > 0) cur = bracketMul(cur, cur);
    }
    return res.?;
}

fn checkLinearGap(upper: Bracket, m: u512) bool {
    const three_m1: u512 = @as(u512, 3) * m + 1;
    const qv: u512 = @as(u512, upper.q);
    if (three_m1 <= qv) return false;
    return (three_m1 * SCALE_S) <= ((three_m1 - qv) * upper.lo);
}

fn pow3U512(e_in: u32) u512 {
    var r: u512 = 1;
    var base: u512 = 3;
    var e: u32 = e_in;
    while (e > 0) {
        if ((e & 1) != 0) r *= base;
        e >>= 1;
        if (e > 0) base *= base;
    }
    return r;
}

fn bitlenU512(v: u512) u32 {
    if (v == 0) return 0;
    return 512 - @as(u32, @clz(v));
}

fn emodI64(a: i64, m: i64) i64 {
    return @mod(a, m);
}

fn tshiftI64(c: i64, x: i64) i64 {
    if ((x & 1) == 0) return x >> 1;
    return (3 * x + c) >> 1;
}

fn tmulI64(q: i64, x: i64) i64 {
    if ((x & 1) == 0) return x >> 1;
    return (q * x + 1) >> 1;
}

pub fn main() !void {
    // Vector 1: 160-bit Dyadic Rational-Bracket Tower using native u512!
    const a_terms = [_]u32{
        1, 1, 1, 2, 2, 3, 1, 5, 2, 23, 2, 2, 1, 1, 55, 1, 4, 3, 1, 1, 15, 1, 9, 2, 5,
    };
    const two_s: u512 = SCALE_S << 1;
    var br: [25]Bracket = undefined;
    br[0] = .{
        .p = 1,
        .q = 1,
        .lo = ((SCALE_S << 1) - 1) / 3,
        .hi = ((SCALE_S << 1) / 3) + 1,
    };
    br[1] = .{
        .p = 2,
        .q = 1,
        .lo = ((SCALE_S << 2) - 1) / 3,
        .hi = ((SCALE_S << 2) / 3) + 1,
    };

    var v1_ok: bool = true;
    for (2..25) |k| {
        br[k] = bracketMul(bracketPow(br[k - 1], a_terms[k]), br[k - 2]);
        if ((k % 2) == 1) {
            if (SCALE_S > br[k].lo) v1_ok = false;
        } else {
            if (br[k].hi > SCALE_S) v1_ok = false;
        }
    }

    const s7_8 = bracketMul(br[8], br[7]);
    const s13_14 = bracketMul(br[14], br[13]);
    const s21_22 = bracketMul(br[22], br[21]);
    const s23_24 = bracketMul(br[24], br[23]);

    v1_ok = v1_ok and
        (@as(u128, br[7].p) * br[8].q == @as(u128, br[8].p) * br[7].q + 1) and
        (@as(u128, br[13].p) * br[14].q == @as(u128, br[14].p) * br[13].q + 1) and
        (@as(u128, br[21].p) * br[22].q == @as(u128, br[22].p) * br[21].q + 1) and
        (@as(u128, br[23].p) * br[24].q == @as(u128, br[24].p) * br[23].q + 1) and
        (s21_22.hi <= two_s) and (s23_24.hi <= two_s);

    const el40 = checkLinearGap(br[13], (@as(u512, 1) << 40) + 1);
    const bar71 = checkLinearGap(br[21], (@as(u512, 1) << 71) + 1);
    const fut72 = checkLinearGap(s21_22, (@as(u512, 1) << 72) + 1);
    const uncond1c = checkLinearGap(br[23], (@as(u512, 1) << 80) - 1);
    const m71: u512 = @as(u512, 3) * ((@as(u512, 1) << 71) + 1);
    const bar71_sharp = (SCALE_S <= s21_22.lo) and
        ((m71 * s21_22.hi) <= ((m71 + @as(u512, s21_22.q)) * SCALE_S));

    var v1_h: u64 = FNV_OFFSET;
    for (br) |b| {
        v1_h = fnv1aU64(v1_h, b.p);
        v1_h = fnv1aU64(v1_h, b.q);
        v1_h = fnv1aU512Low256(v1_h, b.lo);
        v1_h = fnv1aU512Low256(v1_h, b.hi);
    }
    const semis = [_]Bracket{ s7_8, s13_14, s21_22, s23_24 };
    for (semis) |b| {
        v1_h = fnv1aU64(v1_h, b.p);
        v1_h = fnv1aU64(v1_h, b.q);
        v1_h = fnv1aU512Low256(v1_h, b.lo);
        v1_h = fnv1aU512Low256(v1_h, b.hi);
    }

    // Vector 2: Modular-Mirror Isomorphism M = 1..256
    var gp: [2 * 256 * 256]u8 = undefined;
    var gm: [2 * 256 * 256]u8 = undefined;
    var v2_e: u64 = 0;
    var v2_mis: u64 = 0;
    var v2_h: u64 = FNV_OFFSET;

    var m_i: i64 = 1;
    while (m_i <= 256) : (m_i += 1) {
        const ms: usize = @intCast(m_i);
        @memset(gp[0 .. 2 * ms * ms], 0);
        @memset(gm[0 .. 2 * ms * ms], 0);
        var x: i64 = 0;
        while (x < 2 * m_i) : (x += 1) {
            const b: usize = @intCast(x & 1);
            const u: usize = @intCast(emodI64(x, m_i));
            const vp: usize = @intCast(emodI64(tshiftI64(1, x), m_i));
            const vm: usize = @intCast(emodI64(tshiftI64(-1, x), m_i));
            gp[(b * ms + u) * ms + vp] = 1;
            gm[(b * ms + u) * ms + vm] = 1;
        }
        var b: usize = 0;
        while (b < 2) : (b += 1) {
            var u: usize = 0;
            while (u < ms) : (u += 1) {
                const mu: usize = @intCast(emodI64(-@as(i64, @intCast(u)), m_i));
                if (@rem(m_i, 3) == 0 and ((u % 3 == 0) != (mu % 3 == 0))) {
                    v2_mis += 1;
                }
                var v: usize = 0;
                while (v < ms) : (v += 1) {
                    const mv: usize = @intCast(emodI64(-@as(i64, @intCast(v)), m_i));
                    const ep = gp[(b * ms + u) * ms + v];
                    const em = gm[(b * ms + mu) * ms + mv];
                    if (ep != em) v2_mis += 1;
                    if (ep != 0) {
                        v2_e += 1;
                        v2_h = fnv1aU64(v2_h, (@as(u64, @intCast(m_i)) << 20) |
                            (@as(u64, b) << 16) | (@as(u64, u) << 8) | @as(u64, v));
                    }
                }
            }
        }
    }

    // Vector 3: 1-Circuit Sniper + 2-Circuit Scanner
    var oc_hits: u64 = 0;
    var v3_h: u64 = FNV_OFFSET;
    var o_u: u32 = 2;
    while (o_u <= 80) : (o_u += 1) {
        const p3 = pow3U512(o_u);
        const p2o = @as(u512, 1) << @as(u9, @intCast(o_u));
        const d = bitlenU512(p3);
        const p2d = @as(u512, 1) << @as(u9, @intCast(d));
        if ((p3 - p2o) >= ((p2o - 1) * (p2d - p3))) oc_hits += 1;
        v3_h = fnv1aU64(v3_h, (@as(u64, o_u) << 16) | @as(u64, d));
    }

    var pow3_u64: [25]u64 = undefined;
    pow3_u64[0] = 1;
    for (1..25) |i| pow3_u64[i] = pow3_u64[i - 1] * 3;
    var tc_templates: u64 = 0;
    var tc_div: u64 = 0;
    var tc_nontrivial: u64 = 0;

    for (1..13) |o1| {
        for (1..17) |e1| {
            for (1..13) |o2| {
                for (1..17) |e2| {
                    const d = o1 + e1 + o2 + e2;
                    if (d > 40) continue;
                    const p2d: u128 = @as(u128, 1) << @as(u7, @intCast(d));
                    const p3o: u128 = @as(u128, pow3_u64[o1 + o2]);
                    if (p2d <= p3o) continue;
                    tc_templates += 1;
                    const denom = p2d - p3o;
                    const term1 = @as(u128, pow3_u64[o2]) * @as(u128, pow3_u64[o1] - (@as(u64, 1) << @as(u6, @intCast(o1))));
                    const term2 = (@as(u128, 1) << @as(u7, @intCast(o1 + e1))) * @as(u128, pow3_u64[o2] - (@as(u64, 1) << @as(u6, @intCast(o2))));
                    const num = term1 + term2;
                    if (num % denom == 0) {
                        tc_div += 1;
                        const xv = num / denom;
                        if (xv > 1 and ((xv + 1) % (@as(u128, 1) << @as(u7, @intCast(o1))) == 0)) {
                            var cur = xv;
                            var match = true;
                            for (0..o1) |_| {
                                if ((cur & 1) == 0) { match = false; break; }
                                cur = (3 * cur + 1) >> 1;
                            }
                            if (match) for (0..e1) |_| {
                                if ((cur & 1) != 0) { match = false; break; }
                                cur >>= 1;
                            };
                            if (match) for (0..o2) |_| {
                                if ((cur & 1) == 0) { match = false; break; }
                                cur = (3 * cur + 1) >> 1;
                            };
                            if (match) for (0..e2) |_| {
                                if ((cur & 1) != 0) { match = false; break; }
                                cur >>= 1;
                            };
                            if (match and cur == xv) tc_nontrivial += 1;
                        }
                        v3_h = fnv1aU64(v3_h, @as(u64, @truncate(xv)) ^
                            (@as(u64, o1) << 48) ^ (@as(u64, e1) << 32) ^
                            (@as(u64, o2) << 16) ^ @as(u64, e2));
                    }
                }
            }
        }
    }

    // Vector 4: 1,000,000 Odd Syracuse Seeds
    var total_steps: u64 = 0;
    var total_v2: u64 = 0;
    var max_steps: u64 = 0;
    var argmax_steps: u64 = 1;
    var max_v2: u64 = 0;
    var argmax_v2: u64 = 1;
    var max_peak: u64 = 1;
    var argmax_peak: u64 = 1;
    var v4_h: u64 = FNV_OFFSET;

    var k_odd: u64 = 0;
    while (k_odd < 1_000_000) : (k_odd += 1) {
        const x0: u64 = 2 * k_odd + 1;
        var xv: u64 = x0;
        var st: u64 = 0;
        var v2: u64 = 0;
        var pk: u64 = x0;
        while (xv > 1) {
            const y: u64 = 3 * xv + 1;
            const tz: u6 = @intCast(@ctz(y));
            v2 += tz;
            xv = y >> tz;
            st += 1;
            if (xv > pk) pk = xv;
        }
        total_steps += st;
        total_v2 += v2;
        if (st > max_steps) { max_steps = st; argmax_steps = x0; }
        if (v2 > max_v2) { max_v2 = v2; argmax_v2 = x0; }
        if (pk > max_peak) { max_peak = pk; argmax_peak = x0; }
        v4_h = fnv1aU64(v4_h, x0 ^ (st << 32) ^ (v2 << 16) ^ pk);
    }

    // Vector 5: Countermodel Census
    const shifts = [_]i64{ -11, -9, -7, -5, -3, -1, 1, 3, 5, 7, 9, 11 };
    const mults = [_]i64{ 3, 5, 7, 9 };
    var total_tshift: u64 = 0;
    var c5: u64 = 0;
    var c7: u64 = 0;
    var cm1: u64 = 0;
    var q5: u64 = 0;
    var q7: u64 = 0;
    var v_div3_col: u64 = 0;
    var v_div3_excl: u64 = 0;
    var v_qadic: u64 = 0;
    var v5_h: u64 = FNV_OFFSET;

    for (shifts) |c| {
        var found_mins: [64]i64 = undefined;
        var n_found: usize = 0;
        var start: i64 = 1;
        while (start <= 500) : (start += 1) {
            var path: [1024]i64 = undefined;
            var cur = start;
            var step: usize = 0;
            outer: while (step < 1024) : (step += 1) {
                path[step] = cur;
                const nxt = tshiftI64(c, cur);
                if (nxt <= 0 or nxt > 1_000_000_000_000) break;
                var prev: usize = 0;
                while (prev <= step) : (prev += 1) {
                    if (path[prev] == nxt) {
                        var cmin = nxt;
                        var odd_cnt: usize = 0;
                        const period: u64 = @intCast(step - prev + 1);
                        for (path[prev .. step + 1]) |val| {
                            if (val < cmin) cmin = val;
                            if ((val & 1) != 0) odd_cnt += 1;
                        }
                        if (cmin <= 500 and odd_cnt >= 1) {
                            var dup = false;
                            for (found_mins[0..n_found]) |fm| {
                                if (fm == cmin) { dup = true; break; }
                            }
                            if (!dup and n_found < 64) {
                                found_mins[n_found] = cmin;
                                n_found += 1;
                                for (path[prev .. step + 1]) |val| {
                                    if (@rem(c, 3) == 0) {
                                        if (@rem(val, 3) != 0) v_div3_col += 1;
                                    } else if (@rem(val, 3) == 0) {
                                        v_div3_excl += 1;
                                    }
                                }
                                v5_h = fnv1aU64(v5_h, @as(u64, @intCast(c + 100)) ^
                                    (@as(u64, @intCast(cmin)) << 16) ^ (period << 32));
                            }
                        }
                        break :outer;
                    }
                }
                cur = nxt;
            }
        }
        total_tshift += @intCast(n_found);
        if (c == 5) c5 = @intCast(n_found);
        if (c == 7) c7 = @intCast(n_found);
        if (c == -1) cm1 = @intCast(n_found);
    }

    for (mults) |q| {
        var found_mins: [64]i64 = undefined;
        var n_found: usize = 0;
        var start: i64 = 1;
        while (start <= 500) : (start += 1) {
            var path: [512]i64 = undefined;
            var cur = start;
            var step: usize = 0;
            outerq: while (step < 512) : (step += 1) {
                path[step] = cur;
                const nxt = tmulI64(q, cur);
                if (nxt <= 0 or nxt > 1_000_000_000_000) break;
                var prev: usize = 0;
                while (prev <= step) : (prev += 1) {
                    if (path[prev] == nxt) {
                        var cmin = nxt;
                        var odd_cnt: usize = 0;
                        const period: u64 = @intCast(step - prev + 1);
                        for (path[prev .. step + 1]) |val| {
                            if (val < cmin) cmin = val;
                            if ((val & 1) != 0) odd_cnt += 1;
                        }
                        if (cmin <= 500 and odd_cnt >= 1) {
                            var dup = false;
                            for (found_mins[0..n_found]) |fm| {
                                if (fm == cmin) { dup = true; break; }
                            }
                            if (!dup and n_found < 64) {
                                found_mins[n_found] = cmin;
                                n_found += 1;
                                for (path[prev .. step + 1]) |val| {
                                    if (@rem(val, q) == 0) v_qadic += 1;
                                }
                                v5_h = fnv1aU64(v5_h, 0x9E3779B97F4A7C15 ^
                                    @as(u64, @intCast(q)) ^ (@as(u64, @intCast(cmin)) << 16) ^
                                    (period << 32));
                            }
                        }
                        break :outerq;
                    }
                }
                cur = nxt;
            }
        }
        if (q == 5) q5 = @intCast(n_found);
        if (q == 7) q7 = @intCast(n_found);
    }

    const all_ok = v1_ok and el40 and bar71 and bar71_sharp and fut72 and uncond1c and
        (v2_mis == 0) and (oc_hits == 0) and (tc_nontrivial == 0) and
        (v_div3_col == 0) and (v_div3_excl == 0) and (v_qadic == 0);

    _ = printf(
        \\{
        \\  "engine": "collatz_ouroboros_zig_u512",
        \\  "all_invariants_ok": %s,
        \\  "v1_digest": "%016llx",
        \\  "v2_edges": %llu,
        \\  "v2_digest": "%016llx",
        \\  "v3_templates": %llu,
        \\  "v3_divisible": %llu,
        \\  "v3_digest": "%016llx",
        \\  "v4_total_steps": %llu,
        \\  "v4_total_v2": %llu,
        \\  "v4_max_steps": %llu,
        \\  "v4_argmax_steps": %llu,
        \\  "v4_max_v2": %llu,
        \\  "v4_argmax_v2": %llu,
        \\  "v4_max_peak": %llu,
        \\  "v4_argmax_peak": %llu,
        \\  "v4_digest": "%016llx",
        \\  "v5_tshift_total": %llu,
        \\  "v5_c5": %llu, "v5_c7": %llu, "v5_cm1": %llu, "v5_q5": %llu, "v5_q7": %llu,
        \\  "v5_digest": "%016llx"
        \\}
        \\
    ,
        @as([*:0]const u8, if (all_ok) "true" else "false"),
        @as(c_ulonglong, v1_h),
        @as(c_ulonglong, v2_e),
        @as(c_ulonglong, v2_h),
        @as(c_ulonglong, tc_templates),
        @as(c_ulonglong, tc_div),
        @as(c_ulonglong, v3_h),
        @as(c_ulonglong, total_steps),
        @as(c_ulonglong, total_v2),
        @as(c_ulonglong, max_steps),
        @as(c_ulonglong, argmax_steps),
        @as(c_ulonglong, max_v2),
        @as(c_ulonglong, argmax_v2),
        @as(c_ulonglong, max_peak),
        @as(c_ulonglong, argmax_peak),
        @as(c_ulonglong, v4_h),
        @as(c_ulonglong, total_tshift),
        @as(c_ulonglong, c5),
        @as(c_ulonglong, c7),
        @as(c_ulonglong, cm1),
        @as(c_ulonglong, q5),
        @as(c_ulonglong, q7),
        @as(c_ulonglong, v5_h),
    );
    if (!all_ok) std.process.exit(1);
}
