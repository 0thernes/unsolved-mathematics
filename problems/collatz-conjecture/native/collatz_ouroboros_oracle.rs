// collatz_ouroboros_oracle.rs — Independent Safe Rust Oracle for Operation Ouroboros (v0.12.0)
//
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Alexander S. Donahue (ORCID 0009-0006-8168-9648)
//
// Zero unsafe code (#![forbid(unsafe_code)]), zero external crates.
// Cross-verifies all 5 Operation Ouroboros vectors bit-for-bit against C17+x86-64 ASM,
// C++20, and Zig u512 oracles. Proves zero part of the overarching Collatz Conjecture.

#![forbid(unsafe_code)]

const FNV_OFFSET: u64 = 14695981039346656037;

fn fnv1a_u64(mut h: u64, v: u64) -> u64 {
    for i in 0..8 {
        h ^= (v >> (i * 8)) & 0xFF;
        h = h.wrapping_mul(1099511628211);
    }
    h
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
struct U512([u64; 8]);

impl U512 {
    const ZERO: U512 = U512([0; 8]);

    fn from_u64(v: u64) -> Self {
        U512([v, 0, 0, 0, 0, 0, 0, 0])
    }

    fn cmp_val(self, other: Self) -> i32 {
        for i in (0..8).rev() {
            if self.0[i] < other.0[i] {
                return -1;
            }
            if self.0[i] > other.0[i] {
                return 1;
            }
        }
        0
    }

    fn add(self, other: Self) -> Self {
        let mut r = [0u64; 8];
        let mut carry: u128 = 0;
        for i in 0..8 {
            let s = (self.0[i] as u128) + (other.0[i] as u128) + carry;
            r[i] = s as u64;
            carry = s >> 64;
        }
        U512(r)
    }

    fn sub(self, other: Self) -> Self {
        let mut r = [0u64; 8];
        let mut borrow: u64 = 0;
        for i in 0..8 {
            let (bi, ov1) = other.0[i].overflowing_add(borrow);
            let (di, ov2) = self.0[i].overflowing_sub(bi);
            r[i] = di;
            borrow = if ov1 || ov2 { 1 } else { 0 };
        }
        U512(r)
    }

    fn mul(self, other: Self) -> Self {
        let mut r = [0u64; 8];
        for i in 0..8 {
            if self.0[i] == 0 {
                continue;
            }
            let mut carry: u128 = 0;
            for j in 0..(8 - i) {
                let cur = (self.0[i] as u128) * (other.0[j] as u128) + (r[i + j] as u128) + carry;
                r[i + j] = cur as u64;
                carry = cur >> 64;
            }
        }
        U512(r)
    }

    fn shl(self, shift: u32) -> Self {
        let ws = (shift / 64) as usize;
        let bs = shift % 64;
        if ws >= 8 {
            return Self::ZERO;
        }
        let mut r = [0u64; 8];
        for i in (ws..8).rev() {
            let lo = self.0[i - ws];
            let hi = if bs != 0 && i > ws {
                self.0[i - ws - 1] >> (64 - bs)
            } else {
                0
            };
            r[i] = (lo << bs) | hi;
        }
        U512(r)
    }

    fn shr(self, shift: u32) -> Self {
        let ws = (shift / 64) as usize;
        let bs = shift % 64;
        if ws >= 8 {
            return Self::ZERO;
        }
        let mut r = [0u64; 8];
        for i in 0..(8 - ws) {
            let lo = self.0[i + ws] >> bs;
            let hi = if bs != 0 && i + ws + 1 < 8 {
                self.0[i + ws + 1] << (64 - bs)
            } else {
                0
            };
            r[i] = lo | hi;
        }
        U512(r)
    }

    fn div_u64(self, d: u64) -> Self {
        let mut q = [0u64; 8];
        let mut rem: u128 = 0;
        let d128 = d as u128;
        for i in (0..8).rev() {
            let cur = (rem << 64) | (self.0[i] as u128);
            q[i] = (cur / d128) as u64;
            rem = cur % d128;
        }
        U512(q)
    }

    fn bitlen(self) -> u32 {
        for i in (0..8).rev() {
            if self.0[i] != 0 {
                return (i as u32) * 64 + (64 - self.0[i].leading_zeros());
            }
        }
        0
    }

    fn pow2(e: u32) -> Self {
        Self::from_u64(1).shl(e)
    }

    fn pow3(mut e: u32) -> Self {
        let mut r = Self::from_u64(1);
        let mut base = Self::from_u64(3);
        while e > 0 {
            if (e & 1) != 0 {
                r = r.mul(base);
            }
            e >>= 1;
            if e > 0 {
                base = base.mul(base);
            }
        }
        r
    }

    fn hash_fnv(self, mut h: u64) -> u64 {
        for i in 0..4 {
            h = fnv1a_u64(h, self.0[i]);
        }
        h
    }
}

#[derive(Clone, Copy)]
struct Bracket {
    p: u64,
    q: u64,
    lo: U512,
    hi: U512,
}

fn bracket_mul(a: Bracket, b: Bracket) -> Bracket {
    let s = U512::pow2(160);
    let sm1 = s.sub(U512::from_u64(1));
    let prod_l = a.lo.mul(b.lo);
    let prod_u = a.hi.mul(b.hi);
    let lp = prod_l.shr(160);
    let up = prod_u.add(sm1).shr(160);
    assert!(lp.shl(160).cmp_val(prod_l) <= 0);
    assert!(prod_u.cmp_val(up.shl(160)) <= 0);
    assert!(lp.cmp_val(up) < 0);
    Bracket {
        p: a.p + b.p,
        q: a.q + b.q,
        lo: lp,
        hi: up,
    }
}

fn bracket_pow(b: Bracket, mut e: u32) -> Bracket {
    let mut cur = b;
    let mut res: Option<Bracket> = None;
    while e > 0 {
        if (e & 1) != 0 {
            res = Some(match res {
                None => cur,
                Some(r) => bracket_mul(r, cur),
            });
        }
        e >>= 1;
        if e > 0 {
            cur = bracket_mul(cur, cur);
        }
    }
    res.expect("positive exponent")
}

fn check_linear_gap(upper: Bracket, m: U512) -> bool {
    let s = U512::pow2(160);
    let three_m1 = U512::from_u64(3).mul(m).add(U512::from_u64(1));
    let qv = U512::from_u64(upper.q);
    if three_m1.cmp_val(qv) <= 0 {
        return false;
    }
    let lhs = three_m1.mul(s);
    let rhs = three_m1.sub(qv).mul(upper.lo);
    lhs.cmp_val(rhs) <= 0
}

fn emod_i64(a: i64, m: i64) -> i64 {
    let r = a % m;
    if r < 0 { r + m } else { r }
}

fn tshift_i64(c: i64, x: i64) -> i64 {
    if (x & 1) == 0 { x >> 1 } else { (3 * x + c) >> 1 }
}

fn tmul_i64(q: i64, x: i64) -> i64 {
    if (x & 1) == 0 { x >> 1 } else { (q * x + 1) >> 1 }
}

fn main() {
    // Vector 1: 160-bit Dyadic Bracket Tower
    let a_terms: [u32; 25] = [
        1, 1, 1, 2, 2, 3, 1, 5, 2, 23, 2, 2, 1, 1, 55, 1, 4, 3, 1, 1, 15, 1, 9, 2, 5,
    ];
    let s = U512::pow2(160);
    let two_s = s.shl(1);
    let l0 = s.shl(1).sub(U512::from_u64(1)).div_u64(3);
    let u0 = s.shl(1).div_u64(3).add(U512::from_u64(1));
    let l1 = s.shl(2).sub(U512::from_u64(1)).div_u64(3);
    let u1 = s.shl(2).div_u64(3).add(U512::from_u64(1));
    let mut br = [Bracket { p: 0, q: 0, lo: U512::ZERO, hi: U512::ZERO }; 25];
    br[0] = Bracket { p: 1, q: 1, lo: l0, hi: u0 };
    br[1] = Bracket { p: 2, q: 1, lo: l1, hi: u1 };
    let mut v1_ok = true;
    for k in 2..25 {
        let pw = bracket_pow(br[k - 1], a_terms[k]);
        br[k] = bracket_mul(pw, br[k - 2]);
        if k % 2 == 1 {
            if s.cmp_val(br[k].lo) > 0 { v1_ok = false; }
        } else if br[k].hi.cmp_val(s) > 0 {
            v1_ok = false;
        }
    }
    let s7_8 = bracket_mul(br[8], br[7]);
    let s13_14 = bracket_mul(br[14], br[13]);
    let s21_22 = bracket_mul(br[22], br[21]);
    let s23_24 = bracket_mul(br[24], br[23]);

    v1_ok = v1_ok
        && (br[7].p as u128) * (br[8].q as u128) == (br[8].p as u128) * (br[7].q as u128) + 1
        && (br[13].p as u128) * (br[14].q as u128) == (br[14].p as u128) * (br[13].q as u128) + 1
        && (br[21].p as u128) * (br[22].q as u128) == (br[22].p as u128) * (br[21].q as u128) + 1
        && (br[23].p as u128) * (br[24].q as u128) == (br[24].p as u128) * (br[23].q as u128) + 1
        && s21_22.hi.cmp_val(two_s) <= 0
        && s23_24.hi.cmp_val(two_s) <= 0;

    let el40 = check_linear_gap(br[13], U512::pow2(40).add(U512::from_u64(1)));
    let bar71 = check_linear_gap(br[21], U512::pow2(71).add(U512::from_u64(1)));
    let fut72 = check_linear_gap(s21_22, U512::pow2(72).add(U512::from_u64(1)));
    let uncond1c = check_linear_gap(br[23], U512::pow2(80).sub(U512::from_u64(1)));
    let m71 = U512::from_u64(3).mul(U512::pow2(71).add(U512::from_u64(1)));
    let bar71_sharp = s.cmp_val(s21_22.lo) <= 0
        && m71.mul(s21_22.hi).cmp_val(m71.add(U512::from_u64(s21_22.q)).mul(s)) <= 0;

    let mut v1_h = FNV_OFFSET;
    for b in br.iter().chain([s7_8, s13_14, s21_22, s23_24].iter()) {
        v1_h = fnv1a_u64(v1_h, b.p);
        v1_h = fnv1a_u64(v1_h, b.q);
        v1_h = b.lo.hash_fnv(v1_h);
        v1_h = b.hi.hash_fnv(v1_h);
    }

    // Vector 2: Modular-Mirror Isomorphism M = 1..256
    let mut v2_v: u64 = 0;
    let mut v2_e: u64 = 0;
    let mut v2_mis: u64 = 0;
    let mut v2_h = FNV_OFFSET;
    let mut g_plus = vec![0u8; 2 * 256 * 256];
    let mut g_minus = vec![0u8; 2 * 256 * 256];
    for m in 1i64..=256 {
        let mu_sz = m as usize;
        v2_v += m as u64;
        g_plus[..2 * mu_sz * mu_sz].fill(0);
        g_minus[..2 * mu_sz * mu_sz].fill(0);
        for x in 0..(2 * m) {
            let b = (x & 1) as usize;
            let u = emod_i64(x, m) as usize;
            let vp = emod_i64(tshift_i64(1, x), m) as usize;
            let vm = emod_i64(tshift_i64(-1, x), m) as usize;
            g_plus[(b * mu_sz + u) * mu_sz + vp] = 1;
            g_minus[(b * mu_sz + u) * mu_sz + vm] = 1;
        }
        for b in 0..2usize {
            for u in 0..mu_sz {
                let mu = emod_i64(-(u as i64), m) as usize;
                if m % 3 == 0 && ((u % 3 == 0) != (mu % 3 == 0)) {
                    v2_mis += 1;
                }
                for v in 0..mu_sz {
                    let mv = emod_i64(-(v as i64), m) as usize;
                    let ep = g_plus[(b * mu_sz + u) * mu_sz + v];
                    let em = g_minus[(b * mu_sz + mu) * mu_sz + mv];
                    if ep != em {
                        v2_mis += 1;
                    }
                    if ep != 0 {
                        v2_e += 1;
                        v2_h = fnv1a_u64(
                            v2_h,
                            ((m as u64) << 20) | ((b as u64) << 16) | ((u as u64) << 8) | (v as u64),
                        );
                    }
                }
            }
        }
    }

    // Vector 3: 1-Circuit Sniper + 2-Circuit Scanner
    let mut oc_checked: u64 = 0;
    let mut oc_hits: u64 = 0;
    let mut v3_h = FNV_OFFSET;
    for o in 2u32..=80 {
        oc_checked += 1;
        let p3 = U512::pow3(o);
        let p2o = U512::pow2(o);
        let d = p3.bitlen();
        let p2d = U512::pow2(d);
        let lhs = p3.sub(p2o);
        let rhs = p2o.sub(U512::from_u64(1)).mul(p2d.sub(p3));
        if lhs.cmp_val(rhs) >= 0 {
            oc_hits += 1;
        }
        v3_h = fnv1a_u64(v3_h, ((o as u64) << 16) | (d as u64));
    }

    let mut pow3 = [1u64; 25];
    for i in 1..=24 {
        pow3[i] = pow3[i - 1] * 3;
    }
    let mut tc_templates: u64 = 0;
    let mut tc_div: u64 = 0;
    let mut tc_nontrivial: u64 = 0;
    for o1 in 1usize..=12 {
        for e1 in 1usize..=16 {
            for o2 in 1usize..=12 {
                for e2 in 1usize..=16 {
                    let d = o1 + e1 + o2 + e2;
                    if d > 40 {
                        continue;
                    }
                    let p2d = 1u128 << d;
                    let p3o = pow3[o1 + o2] as u128;
                    if p2d <= p3o {
                        continue;
                    }
                    tc_templates += 1;
                    let denom = p2d - p3o;
                    let term1 = (pow3[o2] as u128) * ((pow3[o1] - (1u64 << o1)) as u128);
                    let term2 = (1u128 << (o1 + e1)) * ((pow3[o2] - (1u64 << o2)) as u128);
                    let num = term1 + term2;
                    if num % denom == 0 {
                        tc_div += 1;
                        let x = num / denom;
                        if x > 1 && ((x + 1) % (1u128 << o1) == 0) {
                            let mut cur = x;
                            let mut ok = true;
                            for _ in 0..o1 {
                                if (cur & 1) == 0 { ok = false; break; }
                                cur = (3 * cur + 1) >> 1;
                            }
                            for _ in 0..e1 {
                                if !ok || (cur & 1) != 0 { ok = false; break; }
                                cur >>= 1;
                            }
                            for _ in 0..o2 {
                                if !ok || (cur & 1) == 0 { ok = false; break; }
                                cur = (3 * cur + 1) >> 1;
                            }
                            for _ in 0..e2 {
                                if !ok || (cur & 1) != 0 { ok = false; break; }
                                cur >>= 1;
                            }
                            if ok && cur == x {
                                tc_nontrivial += 1;
                            }
                        }
                        v3_h = fnv1a_u64(
                            v3_h,
                            (x as u64)
                                ^ ((o1 as u64) << 48)
                                ^ ((e1 as u64) << 32)
                                ^ ((o2 as u64) << 16)
                                ^ (e2 as u64),
                        );
                    }
                }
            }
        }
    }

    // Vector 4: 1,000,000 Odd Syracuse Cocycle Trajectories
    let n_odd: u64 = 1_000_000;
    let mut total_steps: u64 = 0;
    let mut total_v2: u64 = 0;
    let mut max_steps: u64 = 0;
    let mut argmax_steps: u64 = 1;
    let mut max_v2: u64 = 0;
    let mut argmax_v2: u64 = 1;
    let mut max_peak: u64 = 1;
    let mut argmax_peak: u64 = 1;
    let mut v4_h = FNV_OFFSET;
    for k in 0..n_odd {
        let x0 = 2 * k + 1;
        let mut x = x0;
        let mut st: u64 = 0;
        let mut v2: u64 = 0;
        let mut pk: u64 = x0;
        while x > 1 {
            assert!(x <= 0x5555555555555554);
            let y = 3 * x + 1;
            let tz = y.trailing_zeros() as u64;
            v2 += tz;
            x = y >> tz;
            st += 1;
            if x > pk { pk = x; }
        }
        total_steps += st;
        total_v2 += v2;
        if st > max_steps { max_steps = st; argmax_steps = x0; }
        if v2 > max_v2 { max_v2 = v2; argmax_v2 = x0; }
        if pk > max_peak { max_peak = pk; argmax_peak = x0; }
        v4_h = fnv1a_u64(v4_h, x0 ^ (st << 32) ^ (v2 << 16) ^ pk);
    }

    // Vector 5: Generalized Countermodel Census
    let shifts: [i64; 12] = [-11, -9, -7, -5, -3, -1, 1, 3, 5, 7, 9, 11];
    let mults: [i64; 4] = [3, 5, 7, 9];
    let mut total_tshift: u64 = 0;
    let mut c5: u64 = 0;
    let mut c7: u64 = 0;
    let mut cm1: u64 = 0;
    let mut q5: u64 = 0;
    let mut q7: u64 = 0;
    let mut v_div3_col: u64 = 0;
    let mut v_div3_excl: u64 = 0;
    let mut v_qadic: u64 = 0;
    let mut v5_h = FNV_OFFSET;

    for &c in &shifts {
        let mut found_mins: Vec<i64> = Vec::new();
        for start in 1i64..=500 {
            let mut path = [0i64; 1024];
            let mut cur = start;
            'outer: for step in 0..1024 {
                path[step] = cur;
                let nxt = tshift_i64(c, cur);
                if nxt <= 0 || nxt > 1_000_000_000_000 { break; }
                for prev in 0..=step {
                    if path[prev] == nxt {
                        let mut cmin = nxt;
                        let mut odd_cnt = 0;
                        let period = (step - prev + 1) as u64;
                        for &val in &path[prev..=step] {
                            if val < cmin { cmin = val; }
                            if (val & 1) != 0 { odd_cnt += 1; }
                        }
                        if cmin <= 500 && odd_cnt >= 1 && !found_mins.contains(&cmin) {
                            found_mins.push(cmin);
                            for &val in &path[prev..=step] {
                                if c % 3 == 0 {
                                    if val % 3 != 0 { v_div3_col += 1; }
                                } else if val % 3 == 0 {
                                    v_div3_excl += 1;
                                }
                            }
                            v5_h = fnv1a_u64(
                                v5_h,
                                ((c + 100) as u64) ^ ((cmin as u64) << 16) ^ (period << 32),
                            );
                        }
                        break 'outer;
                    }
                }
                cur = nxt;
            }
        }
        let nf = found_mins.len() as u64;
        total_tshift += nf;
        if c == 5 { c5 = nf; }
        if c == 7 { c7 = nf; }
        if c == -1 { cm1 = nf; }
    }

    for &q in &mults {
        let mut found_mins: Vec<i64> = Vec::new();
        for start in 1i64..=500 {
            let mut path = [0i64; 512];
            let mut cur = start;
            'outerq: for step in 0..512 {
                path[step] = cur;
                let nxt = tmul_i64(q, cur);
                if nxt <= 0 || nxt > 1_000_000_000_000 { break; }
                for prev in 0..=step {
                    if path[prev] == nxt {
                        let mut cmin = nxt;
                        let mut odd_cnt = 0;
                        let period = (step - prev + 1) as u64;
                        for &val in &path[prev..=step] {
                            if val < cmin { cmin = val; }
                            if (val & 1) != 0 { odd_cnt += 1; }
                        }
                        if cmin <= 500 && odd_cnt >= 1 && !found_mins.contains(&cmin) {
                            found_mins.push(cmin);
                            for &val in &path[prev..=step] {
                                if val % q == 0 { v_qadic += 1; }
                            }
                            v5_h = fnv1a_u64(
                                v5_h,
                                0x9E3779B97F4A7C15u64
                                    ^ (q as u64)
                                    ^ ((cmin as u64) << 16)
                                    ^ (period << 32),
                            );
                        }
                        break 'outerq;
                    }
                }
                cur = nxt;
            }
        }
        let nf = found_mins.len() as u64;
        if q == 5 { q5 = nf; }
        if q == 7 { q7 = nf; }
    }

    let all_ok = v1_ok
        && el40
        && bar71
        && bar71_sharp
        && fut72
        && uncond1c
        && v2_mis == 0
        && oc_hits == 0
        && tc_nontrivial == 0
        && v_div3_col == 0
        && v_div3_excl == 0
        && v_qadic == 0;

    println!("{{");
    println!("  \"engine\": \"collatz_ouroboros_rust_safe\",");
    println!("  \"all_invariants_ok\": {},", all_ok);
    println!("  \"v1_digest\": \"{:016x}\",", v1_h);
    println!("  \"v2_edges\": {},", v2_e);
    println!("  \"v2_digest\": \"{:016x}\",", v2_h);
    println!("  \"v3_templates\": {},", tc_templates);
    println!("  \"v3_divisible\": {},", tc_div);
    println!("  \"v3_digest\": \"{:016x}\",", v3_h);
    println!("  \"v4_total_steps\": {},", total_steps);
    println!("  \"v4_total_v2\": {},", total_v2);
    println!("  \"v4_max_steps\": {},", max_steps);
    println!("  \"v4_argmax_steps\": {},", argmax_steps);
    println!("  \"v4_max_v2\": {},", max_v2);
    println!("  \"v4_argmax_v2\": {},", argmax_v2);
    println!("  \"v4_max_peak\": {},", max_peak);
    println!("  \"v4_argmax_peak\": {},", argmax_peak);
    println!("  \"v4_digest\": \"{:016x}\",", v4_h);
    println!("  \"v5_tshift_total\": {},", total_tshift);
    println!("  \"v5_c5\": {}, \"v5_c7\": {}, \"v5_cm1\": {}, \"v5_q5\": {}, \"v5_q7\": {},", c5, c7, cm1, q5, q7);
    println!("  \"v5_digest\": \"{:016x}\"", v5_h);
    println!("}}");
    assert!(all_ok);
}
