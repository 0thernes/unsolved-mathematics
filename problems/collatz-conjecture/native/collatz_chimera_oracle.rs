// SPDX-License-Identifier: MIT
// Independent 100% Safe Rust Oracle for Operation Chimera (v0.11.0).
// Zero `unsafe` blocks. Independently recomputes all 6 Chimera vectors for
// bit-exact / tolerance-checked parity verification against collatz_chimera.c.

#![forbid(unsafe_code)]

fn step_t(x: u64) -> u64 {
    if (x & 1) != 0 { (3 * x + 1) / 2 } else { x >> 1 }
}

fn step_tminus(x: u64) -> u64 {
    if (x & 1) != 0 { (3 * x - 1) / 2 } else { x >> 1 }
}

fn step_5n1(x: u64) -> u64 {
    if (x & 1) != 0 { (5 * x + 1) / 2 } else { x >> 1 }
}

fn base3_digit_sum(mut n: u64) -> u32 {
    let mut s = 0u32;
    while n > 0 {
        s += (n % 3) as u32;
        n /= 3;
    }
    s
}

fn base3_odd_prefixes(mut n: u64) -> u32 {
    let mut r = 0u32;
    n /= 3;
    while n > 0 {
        r += (n & 1) as u32;
        n /= 3;
    }
    r
}

fn phi3(n: u64) -> i64 {
    base3_digit_sum(n) as i64 - 2 * (base3_odd_prefixes(n) as i64)
}

fn uf_find(parent: &mut [usize], mut x: usize) -> usize {
    while parent[x] != x {
        parent[x] = parent[parent[x]];
        x = parent[x];
    }
    x
}

fn main() {
    // Vector 1: Exact base-3 carry law, 3^12 block, Demon 3873535
    for m in 0u64..=200_000 {
        let lhs = 2 * base3_digit_sum(m >> 1) as u64 + (m & 1);
        let rhs = base3_digit_sum(m) as u64 + 2 * base3_odd_prefixes(m) as u64;
        assert_eq!(lhs, rhs, "base3 halving carry law mismatch at {m}");
    }
    let b3 = 531_441u64;
    let mut sum_all = 0i64;
    let mut sum_nd3 = 0i64;
    let mut cnt_nd3 = 0u64;
    let mut min_p = i64::MAX;
    let mut max_p = i64::MIN;
    for n in 0..b3 {
        let p = phi3(n);
        sum_all += p;
        if p < min_p { min_p = p; }
        if p > max_p { max_p = p; }
        if n % 3 != 0 {
            sum_nd3 += p;
            cnt_nd3 += 1;
        }
    }
    let mean_all = sum_all as f64 / b3 as f64;
    let mean_nd3 = sum_nd3 as f64 / cnt_nd3 as f64;

    // Vector 2: Chiral commutator at k=6 (64 states) & Archimedean cut N=512
    let n64 = 64usize;
    let mut p0 = vec![0usize; n64];
    let mut p1 = vec![0usize; n64];
    let mut m0 = vec![0usize; n64];
    let mut m1 = vec![0usize; n64];
    for r in 0..n64 {
        for hi in 0..2 {
            let val = (r + hi * n64) as i64;
            let np = if val % 2 == 0 { val / 2 } else { (3 * val + 1) / 2 };
            let nm = if val % 2 == 0 { val / 2 } else { (3 * val - 1) / 2 };
            let dp = np.rem_euclid(n64 as i64) as usize;
            let dm = nm.rem_euclid(n64 as i64) as usize;
            if hi == 0 { p0[r] = dp; m0[r] = dm; } else { p1[r] = dp; m1[r] = dm; }
        }
    }
    let mut pm = vec![0.0f64; n64 * n64];
    let mut mp = vec![0.0f64; n64 * n64];
    for i in 0..n64 {
        for &u in &[p0[i], p1[i]] {
            pm[i * n64 + m0[u]] += 0.25;
            pm[i * n64 + m1[u]] += 0.25;
        }
        for &v in &[m0[i], m1[i]] {
            mp[i * n64 + p0[v]] += 0.25;
            mp[i * n64 + p1[v]] += 0.25;
        }
    }
    let comm_k6 = pm.iter().zip(mp.iter()).map(|(a, b)| (a - b) * (a - b)).sum::<f64>().sqrt();
    let mut surv_p200_512 = 0u32;
    let mut trapped_m_512 = 0u32;
    for n in 2u64..=512 {
        let mut x = n;
        let mut st = 0u32;
        while x >= 2 && x <= 512 && st < 300 { x = step_t(x); st += 1; }
        if st >= 200 { surv_p200_512 += 1; }
        let mut y = n;
        let mut mst = 0u32;
        while y >= 2 && y <= 512 && mst < 300 { y = step_tminus(y); mst += 1; }
        if mst == 300 { trapped_m_512 += 1; }
    }

    // Vector 3: Catalytic DFS stay-above parity words at d=26 + B=16 Stackelberg stay demon
    let mut pow3 = [1.0f64; 27];
    let mut pow2 = [1.0f64; 27];
    for i in 1..=26 {
        pow3[i] = pow3[i - 1] * 3.0;
        pow2[i] = pow2[i - 1] * 2.0;
    }
    let mut counts = [0u64; 27];
    let mut stk: Vec<(usize, usize, usize)> = vec![(0, 0, 0)];
    while let Some(top) = stk.last_mut() {
        if top.2 > 1 {
            stk.pop();
            continue;
        }
        let b = top.2;
        top.2 += 1;
        let nd = top.0 + 1;
        let no = top.1 + b;
        if pow3[no] > pow2[nd] {
            counts[nd] += 1;
            if nd < 26 {
                stk.push((nd, no, 0));
            }
        }
    }
    let mut best_stay_16 = 0u64;
    let mut demon_stay_16 = 3u64;
    let mut inf_minus_16 = 0u64;
    for n in (3u64..(1u64 << 16)).step_by(2) {
        let mut x = n;
        let mut stay = 0u64;
        while x >= n {
            x = step_t(x);
            stay += 1;
            if x < n { break; }
        }
        if stay > best_stay_16 { best_stay_16 = stay; demon_stay_16 = n; }
        let mut y = n;
        for _ in 0..2000 {
            if y == 1 { break; }
            if y == 5 || y == 17 { inf_minus_16 += 1; break; }
            y = step_tminus(y);
        }
    }

    // Vector 4: Exact Sublevel Persistent Homology at N = 100,000
    let run_ph = |nmax: usize, eps: i32| -> (usize, usize, i32, i32, u64) {
        let mut parent: Vec<usize> = (0..=nmax).collect();
        let birth: Vec<usize> = (0..=nmax).collect();
        let mut target = vec![0usize; nmax + 1];
        let mut head = vec![0usize; nmax + 1];
        let mut next_e = vec![0usize; nmax + 1];
        for u in 1..=nmax {
            let nxt = if eps == 1 { step_t(u as u64) } else { step_tminus(u as u64) };
            if nxt <= nmax as u64 {
                let v = nxt as usize;
                target[u] = v;
                let te = u.max(v);
                next_e[u] = head[te];
                head[te] = u;
            }
        }
        let mut comps = 0usize;
        let mut loops = 0usize;
        let mut mb = 0i32;
        let mut md = 0i32;
        let mut tpers = 0u64;
        for t in 1..=nmax {
            comps += 1;
            let mut u = head[t];
            while u != 0 {
                let v = target[u];
                if u == v {
                    loops += 1;
                } else {
                    let ru = uf_find(&mut parent, u);
                    let rv = uf_find(&mut parent, v);
                    if ru == rv {
                        loops += 1;
                    } else {
                        let (elder, younger) = if birth[ru] < birth[rv] { (ru, rv) } else { (rv, ru) };
                        let life = t - birth[younger];
                        tpers += life as u64;
                        if life as i32 > md - mb {
                            mb = birth[younger] as i32;
                            md = t as i32;
                        }
                        parent[younger] = elder;
                        comps -= 1;
                    }
                }
                u = next_e[u];
            }
        }
        (comps, loops, mb, md, tpers)
    };
    let (h0p, h1p, mbp, mdp, tpp) = run_ph(100_000, 1);
    let (h0m, h1m, mbm, mdm, tpm) = run_ph(100_000, -1);

    // Vector 5: Exact Steiner convergent (d=65, o=41)
    let p2_65: u128 = 1u128 << 65;
    let mut p3_41: u128 = 1;
    for _ in 0..41 { p3_41 *= 3; }
    let delta_65_41 = (p2_65 - p3_41) as u64;

    // Vector 6: Base-6 lightcone mean width (3n+1, 3n-1, 5n+1)
    let measure_lc = |mode: i32| -> f64 {
        let base = 60_466_176u64;
        let pert = 7_776u64;
        let mut sum_w = 0.0f64;
        for s in 0..10_000u64 {
            let mut a = base + 2 * s + 1;
            let mut b = a + pert;
            for _ in 0..20 {
                if mode == 1 { a = step_t(a); b = step_t(b); }
                else if mode == -1 { a = step_tminus(a); b = step_tminus(b); }
                else { a = step_5n1(a); b = step_5n1(b); }
            }
            let mut lo = 100i32;
            let mut hi = -1i32;
            let mut len = 0i32;
            let (mut ta, mut tb) = (a, b);
            while ta > 0 || tb > 0 {
                if ta % 6 != tb % 6 {
                    if len < lo { lo = len; }
                    if len > hi { hi = len; }
                }
                ta /= 6; tb /= 6; len += 1;
            }
            if hi >= lo { sum_w += (hi - lo + 1) as f64; }
        }
        sum_w / 10_000.0
    };
    let lc_plus = measure_lc(1);
    let lc_minus = measure_lc(-1);
    let lc_5n1 = measure_lc(5);

    println!("{{");
    println!("  \"engine\": \"collatz_chimera_safe_rust_oracle\",");
    println!("  \"v1_mean_phi3_all\": {:.6},", mean_all);
    println!("  \"v1_mean_phi3_nd3\": {:.6},", mean_nd3);
    println!("  \"v1_min_phi3_block\": {},", min_p);
    println!("  \"v1_max_phi3_block\": {},", max_p);
    println!("  \"v2_commutator_frob_k6\": {:.6},", comm_k6);
    println!("  \"v2_surv_plus_t200_512\": {},", surv_p200_512);
    println!("  \"v2_trapped_minus_512\": {},", trapped_m_512);
    println!("  \"v3_stay_above_words_d26\": {},", counts[26]);
    println!("  \"v3_max_stay_plus_b16\": {},", best_stay_16);
    println!("  \"v3_demon_stay_plus_b16\": {},", demon_stay_16);
    println!("  \"v3_infinite_stay_minus_b16\": {},", inf_minus_16);
    println!("  \"v4_immortal_h0_plus\": {},", h0p);
    println!("  \"v4_immortal_h1_plus\": {},", h1p);
    println!("  \"v4_longest_birth_plus\": {},", mbp);
    println!("  \"v4_longest_death_plus\": {},", mdp);
    println!("  \"v4_total_persistence_plus\": {},", tpp);
    println!("  \"v4_immortal_h0_minus\": {},", h0m);
    println!("  \"v4_immortal_h1_minus\": {},", h1m);
    println!("  \"v4_longest_birth_minus\": {},", mbm);
    println!("  \"v4_longest_death_minus\": {},", mdm);
    println!("  \"v4_total_persistence_minus\": {},", tpm);
    println!("  \"v5_delta_65_41\": {},", delta_65_41);
    println!("  \"v6_lc_width_plus\": {:.6},", lc_plus);
    println!("  \"v6_lc_width_minus\": {:.6},", lc_minus);
    println!("  \"v6_lc_width_5n1\": {:.6}", lc_5n1);
    println!("}}");
}
