#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Offline check: three Hodge-catalytic bridges stay unranked and cited."""
from __future__ import annotations

import json
from pathlib import Path
from typing import Any

import yaml

ROOT = Path(__file__).resolve().parent.parent
BRIDGE_DIR = ROOT / "problems" / "hodge-conjecture"
CATALOG = BRIDGE_DIR / "candidate-bridges.yaml"
LOG = BRIDGE_DIR / "candidate-bridges-citations.json"
DOC = BRIDGE_DIR / "candidate-bridges.md"
LEAN = ROOT / "lean" / "sketches" / "HodgeCatalyticBridge.lean"
PROBLEMS = ROOT / "data" / "problems.yaml"
RANKED = ROOT / "data" / "problems.json"
AUDITED_LEAN = (
    "lean/FormalAtlas.lean",
    "lean/Challenge.lean",
    "lean/Solution.lean",
    "lean/NonVacuity.lean",
    "lean/Adversarial.lean",
    "lean/VerifyAxioms.lean",
)


def load() -> tuple[dict[str, Any], dict[str, Any]]:
    catalog = yaml.safe_load(CATALOG.read_text(encoding="utf-8"))
    log = json.loads(LOG.read_text(encoding="utf-8"))
    return catalog, log


def collect_issues() -> list[str]:
    issues: list[str] = []
    catalog, log = load()
    meta = catalog["meta"]
    bridges = catalog["bridges"]
    if meta.get("ranked") is not False or meta.get("direct_bridge_claimed") is not False:
        issues.append("bridges must stay unranked and must not claim a direct bridge")
    if meta.get("host_slug") != "hodge-conjecture" or meta.get("host_rank") != 6:
        issues.append("bridges must stay attached to Hodge rank 6")
    if round(float(meta.get("host_css")), 3) != 79.967:
        issues.append("host CSS drifted from the audited Hodge value 79.967")
    if len(bridges) != 3 or bridges[0].get("role") != "lead":
        issues.append("expected 3 bridges with the cycle-search item in the lead role")
    slugs = [b["slug"] for b in bridges]
    if slugs != [
        "catalytic-cycle-search",
        "hodge-decidability-catalytic-bounds",
        "three-register-powering-exponents",
    ]:
        issues.append(f"unexpected bridge slugs: {slugs}")

    reg = yaml.safe_load(PROBLEMS.read_text(encoding="utf-8"))["problems"]
    atlas = {p["slug"] for p in reg}
    for slug in slugs:
        if slug in atlas:
            issues.append(f"{slug} was inserted into the ranked registry")
    hodge = next(p for p in reg if p["slug"] == "hodge-conjecture")
    if len(reg) != 120 or hodge["difficulty"] != 97 or hodge["centrality"] != 90:
        issues.append("Hodge registry scores or the 120-count changed")
    ranked = json.loads(RANKED.read_text(encoding="utf-8"))["problems"]
    row = next(p for p in ranked if p["slug"] == "hodge-conjecture")
    if row.get("rank") != 6 or round(float(row.get("css")), 3) != 79.967:
        issues.append("ranked Hodge row is no longer rank 6 at CSS 79.967")

    by_id = {rec["identifier"]: rec for rec in log["records"]}
    if log["summary"]["verified"] != len(by_id) or log["summary"]["retracted"] != 0:
        issues.append("citation summary does not match verified records")
    if log.get("arxiv_simpson_decidability_query", {}).get("total_results") != 0:
        issues.append("Simpson decidability query is no longer recorded as empty")
    cited: set[str] = set()
    for bridge in bridges:
        for ident in bridge["nearest_verified_literature"]:
            cited.add(ident)
            rec = by_id.get(ident)
            if rec is None or rec.get("verdict") != "verified":
                issues.append(f"{ident} is not a verified bridge citation")
            flags = " ".join(rec.get("retraction_flags") or []).lower() if rec else ""
            if "retract" in flags or "withdraw" in flags:
                issues.append(f"{ident} is retracted")
    if cited != set(by_id):
        issues.append("bridge citation log is not in bijection with the catalog")
    doc = DOC.read_text(encoding="utf-8")
    for ident in cited:
        if ident not in doc:
            issues.append(f"{ident} missing from candidate-bridges.md")
    if "not** ranked" not in doc and "not ranked" not in doc.lower():
        issues.append("candidate-bridges.md must say the bridges are not ranked")

    sketch = LEAN.read_text(encoding="utf-8")
    if not sketch.splitlines()[0].strip() == "module":
        issues.append("HodgeCatalyticBridge.lean must start with module")
    for token in ("sorry", "admit", "native_decide", "axiom "):
        if token in sketch:
            issues.append(f"sketch contains forbidden token {token}")
    for rel in AUDITED_LEAN:
        text = (ROOT / rel).read_text(encoding="utf-8")
        if "HodgeCatalyticBridge" in text:
            issues.append(f"{rel} imports the unranked sketch")
    return issues


def main() -> int:
    issues = collect_issues()
    if issues:
        print("HODGE BRIDGE CHECK FAILED:")
        for item in issues:
            print(f"  - {item}")
        return 1
    print("OK: 3 unranked Hodge-catalytic bridges; Hodge remains rank 6 at CSS 79.967; 6 citations verified.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
