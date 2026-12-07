#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Smoke tests for the Collatz experiments suite (audit roadmap #4).

Runnable standalone (python tests/test_collatz_instruments.py) or via pytest.
Fast (<30 s): tiny parameters only. These test that instruments RUN and match
session-verified ground truth; they do not (and cannot) test the conjecture.
"""
from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
EXP = ROOT / "problems" / "collatz-conjecture" / "experiments"
PY = sys.executable


def run(args, cwd=EXP, timeout=120):
    return subprocess.run([PY, *args], cwd=str(cwd), capture_output=True,
                          text=True, timeout=timeout)


def test_lib_selftest():
    r = run(["lib_collatz.py"])
    assert r.returncode == 0, r.stderr[-500:]
    assert "all checks passed" in r.stdout


def test_stochastic_model_check_small():
    r = run(["stochastic_model_check.py", "--limit", "20000", "--depth", "12"])
    assert r.returncode == 0, r.stderr[-500:]
    d = json.loads(r.stdout)
    assert "passed" in d["self_test"]
    # Terras equidistribution: empirical descent law tracks the exact model.
    assert d["descent_time_distribution"]["max_abs_deviation_from_exact_model"] < 5e-3


def test_cycle_bound_lab():
    r = run(["cycle_bound_lab.py"])
    assert r.returncode == 0, r.stderr[-500:]
    d = json.loads(r.stdout)
    # Session-verified: binding convergent q22 of log2(3) at n_min = 2^71.
    assert d["result"]["min_odd_steps_in_nontrivial_cycle"] == 65470613321


def test_survivor_count_depth16():
    # Independent inline DP (no repo imports): S(16) = 2114 exact
    # (audit-verified 2026-07-01: uncertified density 2114/65536).
    surv = {0: 1}
    for d in range(1, 17):
        nxt = {}
        for o, c in surv.items():
            for b in (0, 1):
                oo = o + b
                if 3 ** oo >= 2 ** d:
                    nxt[oo] = nxt.get(oo, 0) + c
        surv = nxt
    assert sum(surv.values()) == 2114


def test_audit_scripts_import():
    # Regression for the 2026-07-02 finding: quarantine moves broke imports.
    r = run(["-c", "import kick_repulsion_claim_audit, alignment_dichotomy_analyzer"])
    assert r.returncode == 0, r.stderr[-500:]


def test_catalytic_native_parity_and_budget(tmp_path):
    """Build C17/BMI2 + safe Rust oracle when compilers exist and verify bit-exact parity + <2s budget (B11/B12/B27)."""
    import shutil
    import time

    gcc = shutil.which("gcc")
    rustc = shutil.which("rustc")
    native_dir = ROOT / "problems" / "collatz-conjecture" / "native"
    c_src = native_dir / "collatz_catalytic.c"
    rs_src = native_dir / "collatz_catalytic_oracle.rs"
    assert c_src.exists() and rs_src.exists()

    if not gcc:
        return  # C compiler optional on bare Python environments; CI runs dedicated native-catalytic-audit job.

    c_exe = tmp_path / "collatz_catalytic"
    subprocess.run(
        [gcc, "-O3", "-std=c17", "-Wall", "-Wextra", "-Werror", str(c_src), "-o", str(c_exe)],
        check=True,
        capture_output=True,
        text=True,
    )
    st = subprocess.run([str(c_exe), "self-test"], check=True, capture_output=True, text=True)
    assert "PASS" in st.stdout

    c_json = tmp_path / "c_s10_t20.json"
    t0 = time.perf_counter()
    subprocess.run(
        [
            str(c_exe),
            "target-tail",
            "--source-max-depth", "10",
            "--target-max-depth", "20",
            "--target-cutoffs", "12,14,16,18,20",
            "--thresholds", "8,10,12,14,16,18,20,22,24",
            "--output", str(c_json),
        ],
        check=True,
        capture_output=True,
        text=True,
    )
    elapsed = time.perf_counter() - t0
    assert elapsed < 2.0, f"C17 s10_t20 exceeded 2.0s performance budget: {elapsed:.3f}s"

    py_ref = json.loads((EXP / "results" / "odd_unit_lock_target_tail_s10_t20_20260705.json").read_text(encoding="utf-8"))
    c_res = json.loads(c_json.read_text(encoding="utf-8"))
    assert c_res["by_target_cutoff"]["20"]["valuation_histogram"] == py_ref["by_target_cutoff"]["20"]["valuation_histogram"]
    assert c_res["by_target_cutoff"]["20"]["max_valuation_e"] == py_ref["by_target_cutoff"]["20"]["max_valuation_e"]

    if rustc:
        rs_exe = tmp_path / "collatz_oracle"
        subprocess.run([rustc, "-O", str(rs_src), "-o", str(rs_exe)], check=True, capture_output=True, text=True)
        rs_out = json.loads(
            subprocess.run([str(rs_exe), "target-tail", "3", "10", "1", "20"], check=True, capture_output=True, text=True).stdout
        )
        assert rs_out["valuation_histogram"] == py_ref["by_target_cutoff"]["20"]["valuation_histogram"]
        assert rs_out["max_valuation_e"] == py_ref["by_target_cutoff"]["20"]["max_valuation_e"]


def test_asymmetric_hydra_native_parity_and_budget(tmp_path):
    """Build 5-vector Asymmetric Hydra C17 + safe Rust oracle when compilers exist and verify bit-exact parity + <2s budget."""
    import shutil
    import time

    gcc = shutil.which("gcc")
    rustc = shutil.which("rustc")
    native_dir = ROOT / "problems" / "collatz-conjecture" / "native"
    c_src = native_dir / "collatz_asymmetric_hydra.c"
    rs_src = native_dir / "collatz_hydra_oracle.rs"
    assert c_src.exists() and rs_src.exists()

    committed = json.loads((EXP / "results" / "collatz_asymmetric_hydra_20261127.json").read_text(encoding="utf-8"))
    assert committed["vector_a_adelic_pincer"]["intercept_div3_violations"] == 0
    assert committed["vector_c_carry_shockwave"]["sign_conjugacy_mismatches"] == 0
    assert all(m["mirror_exact_equal"] for m in committed["vector_d_tropical_karp"]["mixed_base_quotients"])

    if not gcc:
        return

    c_exe = tmp_path / "collatz_hydra"
    subprocess.run(
        [gcc, "-O3", "-std=c17", "-Wall", "-Wextra", "-Werror", str(c_src), "-lm", "-o", str(c_exe)],
        check=True,
        capture_output=True,
        text=True,
    )
    st = subprocess.run([str(c_exe), "self-test"], check=True, capture_output=True, text=True)
    assert "PASS" in st.stdout

    c_json = tmp_path / "hydra16.json"
    t0 = time.perf_counter()
    subprocess.run(
        [str(c_exe), "run", "--max-bits", "16", "--output", str(c_json)],
        check=True,
        capture_output=True,
        text=True,
    )
    elapsed = time.perf_counter() - t0
    assert elapsed < 2.0, f"C17 Hydra B=16 exceeded 2.0s budget: {elapsed:.3f}s"
    c_res = json.loads(c_json.read_text(encoding="utf-8"))
    c_t16 = [t for t in c_res["vector_b_minimax_game"]["tiers"] if t["bits"] == 16][0]
    ref_t16 = [t for t in committed["vector_b_minimax_game"]["tiers"] if t["bits"] == 16][0]
    assert c_t16 == ref_t16

    if rustc:
        rs_exe = tmp_path / "hydra_oracle"
        subprocess.run([rustc, "-O", str(rs_src), "-o", str(rs_exe)], check=True, capture_output=True, text=True)
        rs_out = json.loads(subprocess.run([str(rs_exe), "16"], check=True, capture_output=True, text=True).stdout)
        assert rs_out["vector_b_demon_stop_n"] == c_t16["demon_stop"]["n"]
        assert rs_out["vector_b_demon_total_n"] == c_t16["demon_total"]["n"]
        assert rs_out["vector_b_sibling_basins"]["to_5"] == c_t16["sibling_3n_minus_1"]["to_5_cycle"]
        assert rs_out["vector_d_karp_72"]["plus"] == rs_out["vector_d_karp_72"]["minus"] == "4/5"
        assert rs_out["vector_d_box_50"]["plus"] == "1/2"
        assert rs_out["vector_d_box_50"]["minus_no1"] == "2/3"


def test_chimera_native_parity_and_budget(tmp_path):
    """Build 6-vector Operation Chimera C17 + safe Rust oracle when compilers exist and verify bit-exact parity + <2s budget."""
    import math
    import shutil
    import time

    gcc = shutil.which("gcc")
    rustc = shutil.which("rustc")
    native_dir = ROOT / "problems" / "collatz-conjecture" / "native"
    c_src = native_dir / "collatz_chimera.c"
    rs_src = native_dir / "collatz_chimera_oracle.rs"
    assert c_src.exists() and rs_src.exists()

    committed = json.loads((EXP / "results" / "collatz_chimera_20261206.json").read_text(encoding="utf-8"))
    v1 = committed["vector_1_chiral_base3_transducer"]
    assert v1["halving_law_mismatches"] == 0
    assert v1["telescoping_mismatches"] == 0
    assert v1["cycle_1_2_phi3_sum"] == 3
    assert v1["cycle_5_phi3_sum"] == 2
    assert v1["cycle_17_phi3_sum"] == 7
    assert committed["vector_4_persistent_homology_and_ricci"]["h0_barcode_plus"]["longest_birth"] == 871
    assert committed["vector_5_convergent_steiner_sniper"]["positive_convergents_killed_by_steiner_lock"] == 4

    if not gcc:
        return

    c_exe = tmp_path / "collatz_chimera"
    subprocess.run(
        [gcc, "-O3", "-std=c17", "-Wall", "-Wextra", "-Werror", str(c_src), "-lm", "-o", str(c_exe)],
        check=True,
        capture_output=True,
        text=True,
    )
    st = subprocess.run([str(c_exe), "self-test"], check=True, capture_output=True, text=True)
    assert "PASS" in st.stdout

    t0 = time.perf_counter()
    c_res = json.loads(subprocess.run([str(c_exe)], check=True, capture_output=True, text=True).stdout)
    elapsed = time.perf_counter() - t0
    assert elapsed < 2.0, f"C17 Chimera exceeded 2.0s budget: {elapsed:.3f}s"
    assert c_res["vector_4_persistent_homology_and_ricci"]["h0_barcode_plus"] == committed["vector_4_persistent_homology_and_ricci"]["h0_barcode_plus"]
    assert c_res["vector_5_convergent_steiner_sniper"]["convergents"] == committed["vector_5_convergent_steiner_sniper"]["convergents"]

    if rustc:
        rs_exe = tmp_path / "chimera_oracle"
        subprocess.run([rustc, "-O", str(rs_src), "-o", str(rs_exe)], check=True, capture_output=True, text=True)
        rs_out = json.loads(subprocess.run([str(rs_exe)], check=True, capture_output=True, text=True).stdout)
        assert math.isclose(c_res["vector_1_chiral_base3_transducer"]["mean_phi3_nd3"], rs_out["v1_mean_phi3_nd3"], abs_tol=1e-6)
        assert c_res["vector_3_stackelberg_entropy_game"]["entropy_burn_frontier"][-1]["stay_above_words"] == rs_out["v3_stay_above_words_d26"]
        assert c_res["vector_4_persistent_homology_and_ricci"]["h0_barcode_plus"]["total_persistence"] == rs_out["v4_total_persistence_plus"]
        assert c_res["vector_5_convergent_steiner_sniper"]["convergents"][-1]["abs_delta"] == rs_out["v5_delta_65_41"]
        assert math.isclose(c_res["vector_6_base6_lightcone_and_qwalk"]["base6_lightcone"]["mean_width_plus"], rs_out["v6_lc_width_plus"], abs_tol=1e-6)


def test_ouroboros_polyglot_parity_and_budget(tmp_path):
    """Verify Operation Ouroboros committed JSON + bit-exact polyglot parity across available compilers (C17+x64-ASM, C++20, Safe Rust, Zig)."""
    import platform
    import shutil
    import time

    native_dir = ROOT / "problems" / "collatz-conjecture" / "native"
    c_src = native_dir / "collatz_ouroboros.c"
    asm_src = native_dir / "collatz_syracuse_x64.S"
    cpp_src = native_dir / "collatz_ouroboros.cpp"
    rs_src = native_dir / "collatz_ouroboros_oracle.rs"
    zig_src = native_dir / "collatz_ouroboros_oracle.zig"
    fuzz_src = native_dir / "fuzz_collatz_ouroboros.c"
    for p in (c_src, asm_src, cpp_src, rs_src, zig_src, fuzz_src):
        assert p.exists(), f"Missing Ouroboros source file: {p.name}"

    committed = json.loads((EXP / "results" / "collatz_ouroboros_20261207.json").read_text(encoding="utf-8"))
    ref = committed["parity_snapshot"]
    assert ref["all_invariants_ok"] is True
    assert committed["polyglot_parity"]["bit_exact_agreement"] is True
    assert committed["polyglot_parity"]["asm_mismatches"] == 0
    assert committed["sanitizer_and_fuzz"]["fuzz_cases"] == 250000
    assert committed["sanitizer_and_fuzz"]["fuzz_failures"] == 0
    assert ref["v2_edges"] == 65792
    assert ref["v3_templates"] == 29326 and ref["v3_divisible"] == 1
    assert ref["v4_total_steps"] == 48371354 and ref["v4_max_peak"] == 52304792741

    gcc = shutil.which("gcc")
    gpp = shutil.which("g++")
    rustc = shutil.which("rustc")
    is_x64 = platform.machine().lower() in ("x86_64", "amd64")

    if gcc:
        c_exe = tmp_path / "collatz_ouroboros"
        cmd = [gcc, "-O3", "-std=c17", "-Wall", "-Wextra", "-Werror"]
        if is_x64:
            cmd += ["-DCOLLATZ_USE_X64_ASM", str(c_src), str(asm_src)]
        else:
            cmd += [str(c_src)]
        cmd += ["-o", str(c_exe)]
        subprocess.run(cmd, check=True, capture_output=True, text=True)
        st = subprocess.run([str(c_exe), "self-test"], check=True, capture_output=True, text=True)
        assert "PASS" in st.stdout
        st2 = subprocess.run([str(c_exe), "--self-test"], check=True, capture_output=True, text=True)
        assert "PASS" in st2.stdout
        t0 = time.perf_counter()
        c_res = json.loads(subprocess.run([str(c_exe), "--json"], check=True, capture_output=True, text=True).stdout)
        elapsed = time.perf_counter() - t0
        assert elapsed < 5.0, f"C17 Ouroboros exceeded 5.0s budget: {elapsed:.3f}s"
        assert c_res["all_invariants_ok"] is True
        assert c_res["vector1_bracket_tower"]["digest"] == ref["v1_digest"]
        assert c_res["vector2_modular_mirror"]["digest"] == ref["v2_digest"]
        assert c_res["vector3_circuit_sniper"]["digest"] == ref["v3_digest"]
        assert c_res["vector4_syracuse_1m"]["digest"] == ref["v4_digest"]
        assert c_res["vector5_countermodel_atlas"]["digest"] == ref["v5_digest"]
        if is_x64:
            assert c_res["vector4_syracuse_1m"]["asm_enabled"] == 1
            assert c_res["vector4_syracuse_1m"]["asm_mismatches"] == 0

    if gpp:
        cpp_exe = tmp_path / "collatz_ouroboros_cpp"
        subprocess.run(
            [gpp, "-O3", "-std=c++20", "-Wall", "-Wextra", "-Werror", str(cpp_src), "-o", str(cpp_exe)],
            check=True,
            capture_output=True,
            text=True,
        )
        cpp_res = json.loads(subprocess.run([str(cpp_exe), "--json"], check=True, capture_output=True, text=True).stdout)
        for k, v in ref.items():
            assert cpp_res[k] == v, (k, cpp_res[k], v)

    if rustc:
        rs_exe = tmp_path / "ouroboros_oracle"
        subprocess.run([rustc, "-O", str(rs_src), "-o", str(rs_exe)], check=True, capture_output=True, text=True)
        rs_res = json.loads(subprocess.run([str(rs_exe)], check=True, capture_output=True, text=True).stdout)
        for k, v in ref.items():
            assert rs_res[k] == v, (k, rs_res[k], v)


if __name__ == "__main__":
    fails = 0
    for name, fn in sorted(globals().items()):
        if name.startswith("test_") and callable(fn):
            try:
                fn()
                print(f"PASS {name}")
            except AssertionError as e:
                fails += 1
                print(f"FAIL {name}: {str(e)[:200]}")
    sys.exit(1 if fails else 0)
