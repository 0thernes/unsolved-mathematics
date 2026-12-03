#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""check_discovered_materials.py — offline integrity gate for the unranked materials annex.

The five Discovered Materials Grand Challenges live in
data/external/discovered-materials/ and are not Composite Severity Score entries.
This script checks that split, the prize total, citation bijection with the annex
verification log, and deduplication against the 120-problem registry (and, when the
Left to Solve mirror is present, against mirrored titles).

    python scripts/check_discovered_materials.py           # verify, exit 1 on any issue
    python scripts/check_discovered_materials.py --render  # rewrite docs/external/DISCOVERED_MATERIALS.md
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path
from typing import Any

import yaml

ROOT = Path(__file__).resolve().parent.parent
ANNEX = ROOT / "data" / "external" / "discovered-materials"
CATALOG_PATH = ANNEX / "catalog.yaml"
LOG_PATH = ANNEX / "citation-verification.json"
DOC_PATH = ROOT / "docs" / "external" / "DISCOVERED_MATERIALS.md"
PROBLEMS_YAML = ROOT / "data" / "problems.yaml"
PROBLEMS_JSON = ROOT / "data" / "problems.json"
LTS_ITEMS = ROOT / "data" / "external" / "lefttosolve" / "items"

EXPECTED_COUNT = 5
EXPECTED_PRIZE_USD = 1_000_000
CURATED_COUNT = 120
RANK1_SLUG = "riemann-hypothesis"
RANK1_CSS = 89.933

sys.path.insert(0, str(ROOT / "scripts"))
import sync_external_programs as sx  # noqa: E402


def load_catalog() -> dict[str, Any]:
    data = yaml.safe_load(CATALOG_PATH.read_text(encoding="utf-8"))
    if not isinstance(data, dict):
        raise ValueError("catalog.yaml root must be a mapping")
    return data


def load_log() -> dict[str, Any]:
    data = json.loads(LOG_PATH.read_text(encoding="utf-8"))
    if not isinstance(data, dict):
        raise ValueError("citation log root must be a mapping")
    return data


def _author_label(authors: list[str]) -> str:
    if not authors:
        return "—"
    family = authors[0].split()[-1]
    if len(authors) == 1:
        return family
    return f"{family} et al."


def _ident_url(identifier: str) -> str:
    if identifier.lower().startswith("arxiv:"):
        return "https://arxiv.org/abs/" + identifier.split(":", 1)[1]
    return "https://doi.org/" + identifier


def render_markdown(catalog: dict[str, Any], log: dict[str, Any]) -> str:
    meta = catalog["meta"]
    challenges: list[dict[str, Any]] = catalog["challenges"]
    by_id = {rec["identifier"]: rec for rec in log["records"]}
    lines: list[str] = [
        "# Discovered Materials Grand Challenges",
        "",
        "> **Unranked applied annex.** These five challenges are not part of the Composite Severity Score",
        "> ranking. The curated mathematical catalog remains **120** problems. Nothing here is a claim that",
        "> a challenge has been solved, and a sponsor's later decision is not mathematical consensus.",
        ">",
        f"> Source: [{meta['source_name']}]({meta['source_index']}), opened {meta['opened']}.",
        f"> Sponsor: {meta['sponsor']}.",
        f"> Official Rules (last updated {meta['rules_last_updated']}): {meta['rules_url']}.",
        f"> Submissions: `{meta['submission_email']}`.",
        f"> {meta['affiliation']}",
        "",
        "The atlas is a ranked collection of open mathematical problems. These challenges are",
        "materials-science prize problems whose mathematical content is many-body theory, electronic",
        "structure, nonequilibrium dynamics, and transport. Scoring them would change the audited order",
        "of the 120 mathematical problems, so they are catalogued beside that ranking rather than inside it.",
        "",
        f"Prize pool stated in the Official Rules: up to **USD {meta['prize_pool_usd']:,}**.",
        "Each amount below is a maximum taken from the rules table, not a guarantee.",
        f"Pages and rules were fetched on {meta['fetched_date']}.",
        "Bibliographic identifiers were resolved that day against Crossref and arXiv",
        f"({log['summary']['verified']} verified, {log['summary']['retracted']} retractions,",
        f"{log['summary']['errata']} publisher erratum). The log is",
        "`data/external/discovered-materials/citation-verification.json`, separate from the 537-row",
        "dossier bijection in `data/citation-verification-log.json`.",
        "",
        "This is a curated snapshot. Discovered Materials does not publish a problems API comparable",
        "to Left to Solve, so the annex is not part of the daily mirror in `scripts/sync_external_programs.py`.",
        "",
        "| # | Challenge | Mathematical core | Maximum prize (USD) | Status |",
        "|---:|---|---|---:|---|",
    ]
    for ch in challenges:
        lines.append(
            f"| {ch['number']} | [{ch['title']}]({ch['url']}) | {ch['mathematical_core']} | {ch['prize_usd']:,} | `{ch['status']}` |"
        )
    lines.append("")
    for ch in challenges:
        lines.extend(
            [
                f"## {ch['number']}. {ch['title']}",
                "",
                f"- **Page:** {ch['url']}",
                f"- **Rules label:** {ch['rules_label']}",
                f"- **Tags:** {', '.join(ch['tags'])}",
                f"- **Status:** `{ch['status']}`",
                f"- **Maximum prize:** USD {ch['prize_usd']:,}",
                f"- **Statement (quoted from the challenge page):** {ch['statement_plain']}",
                f"- **Mathematical core:** {ch['mathematical_core_detail']}",
                f"- **What a submission is asked to do:** {ch['task_plain']}",
                f"- **Named on the page:** {', '.join(ch['page_acknowledges'])}. {ch['page_acknowledges_note']}",
                "",
                "References linked from the challenge page. Titles and years are the Crossref or arXiv records",
                "resolved on 2026-12-03, not reconstructed bibliographic guesses.",
                "",
                "| Year | Authors | Title | Identifier |",
                "|---:|---|---|---|",
            ]
        )
        for ref in ch["references"]:
            rec = by_id[ref["identifier"]]
            note = ""
            if ref.get("erratum_doi"):
                note = f" (publisher erratum [{ref['erratum_doi']}](https://doi.org/{ref['erratum_doi']}), not a retraction)"
            lines.append(
                f"| {ref['year']} | {_author_label(rec['authors'])} | {ref['title']} | "
                f"[{ref['identifier']}]({_ident_url(ref['identifier'])}){note} |"
            )
        lines.append("")
    lines.extend(
        [
            "## What this annex does not do",
            "",
            "- It does not add a row to `data/problems.yaml`, `RANKING.md`, or the master table in `README.md`.",
            "- It does not assign difficulty, centrality, tractability, or a Composite Severity Score.",
            "- It does not treat a sponsor prize decision as a resolution of a mathematical conjecture.",
            "- It does not copy the long explanatory prose of the challenge pages. Statements above are the",
            "  one-sentence formulations published on those pages, plus an atlas description of the mathematical core.",
            "",
        ]
    )
    return "\n".join(lines)


def collect_issues(catalog: dict[str, Any] | None = None, log: dict[str, Any] | None = None) -> list[str]:
    issues: list[str] = []
    if catalog is None:
        catalog = load_catalog()
    if log is None:
        log = load_log()
    meta = catalog.get("meta") or {}
    challenges = catalog.get("challenges") or []
    if meta.get("ranked") is not False or meta.get("css_eligible") is not False:
        issues.append("annex meta must set ranked: false and css_eligible: false")
    if meta.get("curated_mathematics_count_unchanged") != CURATED_COUNT:
        issues.append("annex must record that the curated count stays 120")
    if meta.get("prize_pool_usd") != EXPECTED_PRIZE_USD:
        issues.append(f"prize pool {meta.get('prize_pool_usd')} != {EXPECTED_PRIZE_USD}")
    if len(challenges) != EXPECTED_COUNT:
        issues.append(f"expected {EXPECTED_COUNT} challenges, found {len(challenges)}")

    slugs = [c.get("slug") for c in challenges]
    if len(set(slugs)) != len(slugs):
        issues.append(f"duplicate challenge slugs: {slugs}")
    numbers = [c.get("number") for c in challenges]
    if numbers != list(range(1, EXPECTED_COUNT + 1)):
        issues.append(f"challenge numbers must be 1..{EXPECTED_COUNT} in order, found {numbers}")
    if sum(int(c.get("prize_usd") or 0) for c in challenges) != EXPECTED_PRIZE_USD:
        issues.append("per-challenge prize_usd values do not sum to the prize pool")

    reg = yaml.safe_load(PROBLEMS_YAML.read_text(encoding="utf-8"))
    atlas = reg["problems"]
    if len(atlas) != CURATED_COUNT:
        issues.append(f"data/problems.yaml has {len(atlas)} problems, expected {CURATED_COUNT}")
    atlas_slugs = {p["slug"] for p in atlas}
    atlas_titles = {sx.norm_title(p["title"]) for p in atlas}
    for ch in challenges:
        slug = str(ch.get("slug") or "")
        if slug in atlas_slugs:
            issues.append(f"{slug} collides with a curated atlas slug")
        title_key = sx.norm_title(str(ch.get("title") or ""))
        if title_key in atlas_titles:
            issues.append(f"{slug} title matches a curated atlas title")
        for key in ("mathematical_core", "mathematical_core_detail", "statement_plain", "url", "status"):
            if not ch.get(key):
                issues.append(f"{slug} missing {key}")
        if ch.get("status") != "open":
            issues.append(f"{slug} status must stay open unless the sponsor has closed it in a re-fetch")
        if "css" in ch or "difficulty" in ch or "rank" in ch:
            issues.append(f"{slug} must not carry CSS ranking fields")

    if PROBLEMS_JSON.exists():
        ranked = json.loads(PROBLEMS_JSON.read_text(encoding="utf-8"))["problems"]
        if len(ranked) != CURATED_COUNT:
            issues.append(f"data/problems.json has {len(ranked)} problems, expected {CURATED_COUNT}")
        top = next((p for p in ranked if p.get("rank") == 1), None)
        css_ok = top is not None and round(float(top.get("css")), 3) == RANK1_CSS
        if top is None or top.get("slug") != RANK1_SLUG or not css_ok:
            issues.append(f"rank-1 entry changed; expected {RANK1_SLUG} at CSS {RANK1_CSS}")
        ranked_slugs = {p["slug"] for p in ranked}
        for slug in slugs:
            if slug in ranked_slugs:
                issues.append(f"{slug} is present in the ranked problems.json registry")

    records = log.get("records") or []
    by_id: dict[str, dict[str, Any]] = {}
    for rec in records:
        ident = rec.get("identifier")
        if ident in by_id:
            issues.append(f"duplicate verification record {ident}")
        by_id[str(ident)] = rec
        if rec.get("verdict") != "verified":
            issues.append(f"{ident} verdict is {rec.get('verdict')}, not verified")
        flags = " ".join(rec.get("retraction_flags") or []).lower()
        if "retract" in flags or "withdraw" in flags:
            issues.append(f"{ident} carries a retraction or withdrawal flag")
    catalog_ids: list[tuple[str, str]] = []
    for ch in challenges:
        for ref in ch.get("references") or []:
            ident = str(ref.get("identifier"))
            catalog_ids.append((str(ch["slug"]), ident))
            rec = by_id.get(ident)
            if rec is None:
                issues.append(f"{ch['slug']} cites {ident} with no verification record")
                continue
            if rec.get("challenge") != ch["slug"]:
                issues.append(f"{ident} log challenge {rec.get('challenge')} != {ch['slug']}")
            if rec.get("published_title") != ref.get("title"):
                issues.append(f"{ident} title drifted between catalog and verification log")
            if str(rec.get("remote_year")) != str(ref.get("year")):
                issues.append(f"{ident} year drifted between catalog and verification log")
            if ref.get("erratum_doi") and ref.get("erratum_doi") != rec.get("erratum_doi"):
                issues.append(f"{ident} erratum DOI drifted")
    log_ids = {rec["identifier"] for rec in records}
    catalog_id_set = {ident for _, ident in catalog_ids}
    if log_ids != catalog_id_set:
        issues.append(
            f"citation bijection broken: log-only {sorted(log_ids - catalog_id_set)}, "
            f"catalog-only {sorted(catalog_id_set - log_ids)}"
        )
    summary = log.get("summary") or {}
    if summary.get("verified") != len(records) or summary.get("retracted") != 0:
        issues.append(f"log summary {summary} does not match records")

    if LTS_ITEMS.is_dir():
        external_titles: set[str] = set()
        for path in sorted(LTS_ITEMS.glob("*.jsonl")):
            for line in path.read_text(encoding="utf-8").splitlines():
                if not line.strip():
                    continue
                external_titles.add(sx.norm_title(str(json.loads(line).get("title") or "")))
        for ch in challenges:
            if sx.norm_title(str(ch.get("title") or "")) in external_titles:
                issues.append(f"{ch['slug']} title matches a Left to Solve mirror title")

    rendered = render_markdown(catalog, log)
    if not DOC_PATH.exists():
        issues.append("docs/external/DISCOVERED_MATERIALS.md is missing; run --render")
    elif DOC_PATH.read_text(encoding="utf-8") != rendered:
        issues.append("DISCOVERED_MATERIALS.md drifted from catalog; run --render")
    return issues


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--render", action="store_true", help="Rewrite the annex markdown from the catalog")
    args = ap.parse_args()
    catalog = load_catalog()
    log = load_log()
    if args.render:
        DOC_PATH.parent.mkdir(parents=True, exist_ok=True)
        DOC_PATH.write_text(render_markdown(catalog, log), encoding="utf-8", newline="\n")
        print(f"Wrote {DOC_PATH.relative_to(ROOT)}")
    issues = collect_issues(catalog, log)
    if issues:
        print("DISCOVERED MATERIALS ANNEX CHECK FAILED:")
        for item in issues:
            print(f"  - {item}")
        return 1
    n_refs = sum(len(c["references"]) for c in catalog["challenges"])
    print(
        f"OK: unranked annex holds {len(catalog['challenges'])} challenges, "
        f"USD {catalog['meta']['prize_pool_usd']:,} maximum prize pool, "
        f"{n_refs} API-verified citations, curated ranking unchanged at {CURATED_COUNT}."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
