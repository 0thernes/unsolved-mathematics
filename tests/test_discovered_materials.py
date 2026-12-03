# SPDX-License-Identifier: MIT
"""Offline tests for the unranked Discovered Materials annex."""
from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

import check_discovered_materials as dm  # noqa: E402
import search_all_problems as sap  # noqa: E402


def test_annex_check_passes_and_keeps_rank_one() -> None:
    assert dm.collect_issues() == []


def test_annex_rejects_css_field() -> None:
    catalog = dm.load_catalog()
    catalog["challenges"][0]["css"] = 50
    issues = dm.collect_issues(catalog, dm.load_log())
    assert any("CSS ranking" in item for item in issues)


def test_search_materials_is_unranked_and_deduped_from_atlas() -> None:
    hits = sap.search_materials(query="cuprate")
    assert len(hits) == 1
    assert hits[0]["id"] == "cuprate-superconductivity"
    assert hits[0]["rank"] is None
    assert hits[0]["layer"] == "applied-discovered-materials"
    assert hits[0]["prize_usd"] == 400_000
    assert sap.search_materials(query="cuprate", limit=0) == []
    assert sap.search_atlas(query="cuprate superconductivity") == []
    heat = sap.search_materials(field="transport")
    assert {h["id"] for h in heat} == {"interfacial-heat-transport"}


def test_five_prizes_sum_to_one_million() -> None:
    catalog = dm.load_catalog()
    assert [c["slug"] for c in catalog["challenges"]] == [
        "cuprate-superconductivity",
        "interfacial-electrical-properties",
        "speed-accuracy-barrier",
        "tuning-materials-with-light",
        "interfacial-heat-transport",
    ]
    assert sum(c["prize_usd"] for c in catalog["challenges"]) == 1_000_000
    assert catalog["meta"]["ranked"] is False


def test_hodge_bridges_stay_beside_rank_six() -> None:
    import check_hodge_bridges as hb

    assert hb.collect_issues() == []
    hits = sap.search_hodge_bridges(query="algebraic cycles")
    assert [h["id"] for h in hits] == ["catalytic-cycle-search"]
    assert hits[0]["rank"] is None
    assert sap.search_hodge_bridges(limit=0) == []
    assert sap.search_atlas(query="catalytic-cycle-search") == []
