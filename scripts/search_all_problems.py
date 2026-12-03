#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""search_all_problems.py — offline search across the curated Atlas, the Left to Solve mirror, and the unranked materials annex.

Searches:
  1. Curated Atlas dossiers (data/problems.json — full 7-section dossiers + CSS ranks)
  2. All daily-mirrored Left to Solve programs (data/external/lefttosolve/items/*.jsonl)
  3. The five unranked Discovered Materials grand challenges (data/external/discovered-materials/catalog.yaml)

The materials annex is not part of the Composite Severity Score ranking. PyYAML is used only to read that catalog.

Examples:
    python scripts/search_all_problems.py --query "prime gap"
    python scripts/search_all_problems.py --program "Erdős Problems" --prize-only --kind open
    python scripts/search_all_problems.py --field "Number Theory" --kind open --limit 30
    python scripts/search_all_problems.py --query "collatz" --json
"""
from __future__ import annotations

import argparse
import json
import sys
import urllib.parse
from pathlib import Path
from typing import Any

import yaml

ROOT = Path(__file__).resolve().parent.parent
PROBLEMS_JSON = ROOT / "data" / "problems.json"
EXT_DIR = ROOT / "data" / "external" / "lefttosolve"
SNAPSHOT = EXT_DIR / "snapshot.json"
ITEMS_DIR = EXT_DIR / "items"
MATERIALS_CATALOG = ROOT / "data" / "external" / "discovered-materials" / "catalog.yaml"
HODGE_BRIDGES = ROOT / "problems" / "hodge-conjecture" / "candidate-bridges.yaml"


def search_atlas(
    query: str = "",
    field: str = "",
    limit: int = 25,
) -> list[dict[str, Any]]:
    """Search curated Atlas core problems in data/problems.json."""
    if limit <= 0 or not PROBLEMS_JSON.exists():
        return []
    reg = json.loads(PROBLEMS_JSON.read_text(encoding="utf-8"))
    q = query.strip().lower()
    fld = field.strip().lower()
    hits: list[dict[str, Any]] = []
    for p in reg.get("problems", []):
        blob = " ".join(
            [
                str(p.get("slug", "")),
                str(p.get("title", "")),
                str(p.get("field", "")),
                " ".join(p.get("subfields") or []),
                " ".join(p.get("tags") or []),
                str(p.get("statement_plain", "")),
            ]
        ).lower()
        if q and q not in blob:
            continue
        if fld and fld not in str(p.get("field", "")).lower() and not any(fld in sf.lower() for sf in (p.get("subfields") or [])):
            continue
        hits.append(
            {
                "layer": "curated-atlas",
                "rank": p.get("rank"),
                "id": p["slug"],
                "title": p["title"],
                "field": p.get("field", ""),
                "status": p.get("status", ""),
                "css": p.get("css"),
                "url": f"https://github.com/0thernes/unsolved-mathematics/tree/main/problems/{p['slug']}",
            }
        )
        if len(hits) >= limit:
            break
    return hits


def search_external(
    query: str = "",
    program: str = "",
    field: str = "",
    kind: str = "",
    prize_only: bool = False,
    solved_only: bool = False,
    limit: int = 25,
) -> list[dict[str, Any]]:
    """Search all daily-mirrored Left to Solve items across all 25 sharded JSONL programs."""
    if limit <= 0 or not SNAPSHOT.exists():
        return []
    snap = json.loads(SNAPSHOT.read_text(encoding="utf-8"))
    q = query.strip().lower()
    prog_q = program.strip().lower()
    fld = field.strip().lower()
    knd = kind.strip().lower()
    # Search formal/curated Lean programs before large unformalized Q&A/comment streams
    programs = sorted(
        snap.get("programs", []),
        key=lambda p: (1 if "(not formalized)" in str(p.get("name", "")).lower() else 0, str(p.get("name", ""))),
    )
    hits: list[dict[str, Any]] = []
    for p in programs:
        if prog_q and prog_q not in p["name"].lower() and prog_q not in p["slug"].lower():
            continue
        shard_names = p.get("shards") or [f"{p['slug']}.jsonl"]
        for fn in shard_names:
            sp = ITEMS_DIR / fn
            if not sp.exists():
                continue
            with sp.open("r", encoding="utf-8") as fh:
                for line in fh:
                    if not line.strip():
                        continue
                    it = json.loads(line)
                    if knd and str(it.get("kind", "")).lower() != knd:
                        continue
                    if prize_only and not it.get("prize"):
                        continue
                    if solved_only and not it.get("solved"):
                        continue
                    if fld and not any(fld in str(f).lower() for f in (it.get("fields") or [])):
                        continue
                    if q:
                        hay = f"{it.get('id', '')} {it.get('title', '')} {' '.join(it.get('fields') or [])}".lower()
                        if q not in hay:
                            continue
                    hits.append(
                        {
                            "layer": "external-lefttosolve",
                            "program": p["name"],
                            "id": it["id"],
                            "title": it["title"],
                            "kind": it["kind"],
                            "fields": it.get("fields") or [],
                            "prize": it.get("prize"),
                            "solved": bool(it.get("solved")),
                            "url": f"https://lefttosolve.com/p/{urllib.parse.quote(str(it['id']), safe='.-_')}",
                        }
                    )
                    if len(hits) >= limit:
                        return hits
    return hits


def search_materials(
    query: str = "",
    field: str = "",
    limit: int = 25,
) -> list[dict[str, Any]]:
    """Search the unranked Discovered Materials annex. These hits have no CSS rank."""
    if limit <= 0 or not MATERIALS_CATALOG.exists():
        return []
    catalog = yaml.safe_load(MATERIALS_CATALOG.read_text(encoding="utf-8")) or {}
    q = query.strip().lower()
    fld = field.strip().lower()
    hits: list[dict[str, Any]] = []
    for ch in catalog.get("challenges") or []:
        topics = list(ch.get("core_topics") or []) + list(ch.get("tags") or [])
        blob = " ".join(
            [
                str(ch.get("slug", "")),
                str(ch.get("title", "")),
                str(ch.get("statement_plain", "")),
                str(ch.get("mathematical_core", "")),
                str(ch.get("mathematical_core_detail", "")),
                " ".join(topics),
            ]
        ).lower()
        if q and q not in blob:
            continue
        if fld and fld not in blob:
            continue
        hits.append(
            {
                "layer": "applied-discovered-materials",
                "rank": None,
                "id": ch["slug"],
                "title": ch["title"],
                "field": ch.get("mathematical_core", ""),
                "status": ch.get("status", ""),
                "prize_usd": ch.get("prize_usd"),
                "url": ch.get("url", ""),
            }
        )
        if len(hits) >= limit:
            break
    return hits


def search_hodge_bridges(query: str = "", limit: int = 25) -> list[dict[str, Any]]:
    """Search the unranked Hodge-catalytic candidate bridges. They have no CSS rank."""
    if limit <= 0 or not HODGE_BRIDGES.exists():
        return []
    catalog = yaml.safe_load(HODGE_BRIDGES.read_text(encoding="utf-8")) or {}
    q = query.strip().lower()
    hits: list[dict[str, Any]] = []
    for bridge in catalog.get("bridges") or []:
        blob = " ".join(
            [
                str(bridge.get("slug", "")),
                str(bridge.get("title", "")),
                str(bridge.get("statement", "")),
                str(bridge.get("mathematical_core", "")),
            ]
        ).lower()
        if q and q not in blob:
            continue
        hits.append(
            {
                "layer": "hodge-catalytic-bridge",
                "rank": None,
                "host": "hodge-conjecture",
                "id": bridge["slug"],
                "title": bridge["title"],
                "role": bridge.get("role", ""),
            }
        )
        if len(hits) >= limit:
            break
    return hits


def main() -> int:
    try:
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")  # type: ignore[union-attr]
    except Exception:
        pass
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--query", "-q", default="", help="Substring search over id, title, fields, tags")
    ap.add_argument("--program", "-p", default="", help="Filter Left to Solve program name or slug")
    ap.add_argument("--field", "-f", default="", help="Filter mathematical field substring")
    ap.add_argument("--kind", "-k", default="", help="Filter external kind: open, known, warmup, unformalized")
    ap.add_argument("--prize-only", action="store_true", help="Only return external items carrying a prize label")
    ap.add_argument("--solved-only", action="store_true", help="Only return external items with site solved flag")
    ap.add_argument(
        "--layer",
        choices=("all", "atlas", "external", "materials"),
        default="all",
        help="Search scope. materials is the unranked Discovered Materials annex.",
    )
    ap.add_argument("--limit", "-n", type=int, default=20, help="Max results per layer (default 20)")
    ap.add_argument("--json", action="store_true", dest="as_json", help="Emit JSON output")
    args = ap.parse_args()

    skip_atlas = args.layer in {"external", "materials"} or bool(args.program or args.kind or args.prize_only or args.solved_only)
    atlas_hits = [] if skip_atlas else search_atlas(query=args.query, field=args.field, limit=args.limit)
    ext_hits: list[dict[str, Any]] = []
    if args.layer not in {"atlas", "materials"}:
        ext_hits = search_external(
            query=args.query,
            program=args.program,
            field=args.field,
            kind=args.kind,
            prize_only=args.prize_only,
            solved_only=args.solved_only,
            limit=args.limit,
        )
    skip_materials = args.layer in {"atlas", "external"} or bool(args.program or args.kind or args.solved_only)
    materials_hits = [] if skip_materials else search_materials(query=args.query, field=args.field, limit=args.limit)
    if args.prize_only:
        materials_hits = [h for h in materials_hits if h.get("prize_usd")]
    skip_bridges = args.layer != "all" or bool(args.program or args.kind or args.prize_only or args.solved_only)
    bridge_hits = [] if skip_bridges else search_hodge_bridges(query=args.query, limit=args.limit)
    if args.as_json:
        print(
            json.dumps(
                {"atlas": atlas_hits, "external": ext_hits, "materials": materials_hits, "bridges": bridge_hits},
                ensure_ascii=False,
                indent=2,
            )
        )
        return 0

    print(f"=== Curated Atlas Core ({len(atlas_hits)} match(es)) ===")
    for h in atlas_hits:
        print(f"  #{h['rank']:>3} [{h['status']}] {h['title']} ({h['field']}) — {h['id']}")
    print(f"\n=== Left to Solve Daily Mirror ({len(ext_hits)} match(es), cap={args.limit}) ===")
    for h in ext_hits:
        pr = f" [{h['prize']}]" if h.get("prize") else ""
        sl = " [site-solved]" if h.get("solved") else ""
        print(f"  [{h['program']} | {h['kind']}{pr}{sl}] {h['id']} — {h['title']}")
    print(f"\n=== Discovered Materials annex, unranked ({len(materials_hits)} match(es)) ===")
    for h in materials_hits:
        print(f"  [open | USD {h['prize_usd']:,} | {h['field']}] {h['id']} — {h['title']}")
    print(f"\n=== Hodge-catalytic bridges, unranked ({len(bridge_hits)} match(es)) ===")
    for h in bridge_hits:
        print(f"  [{h['role']} | host {h['host']}] {h['id']} — {h['title']}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
