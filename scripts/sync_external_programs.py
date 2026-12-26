#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""sync_external_programs.py — daily full mirror of all lefttosolve.com research programs.

Left to Solve (https://lefttosolve.com/programs) aggregates all published open-problem
"programs" (32 programs / 62k+ targets as of the 2026-12-09 snapshot: Erdős problems, OEIS conjectures,
Wikipedia's list, arXiv abstracts, Millennium Prize problems, Green's 100, Kourovka
Notebook, MathOverflow, etc.) whose formal Lean statements come from
google-deepmind/formal-conjectures (Apache-2.0). This script mirrors ALL programs and
ALL items into the Atlas as a clearly separated, daily-synced third-party layer:

    data/external/lefttosolve/snapshot.json         program counts, kinds, solved_by_kind, provenance
    data/external/lefttosolve/items/<slug>.jsonl    item index (sharded at <=4 MB into .part-NNN.jsonl)
    data/external/lefttosolve/crosswalk.json        Atlas slug -> matching curated/formal external items
    data/external/lefttosolve/history.jsonl         append-only change log (one JSON line per change)
    docs/external/PROGRAMS.md, CROSSWALK.md, programs/<slug>.md   generated views

Honesty & licensing boundaries (enforced in code and repeated in every view):
  * Nothing here modifies data/problems.yaml. External "solved" flags are
    third-party, agent-submitted claims disaggregated by kind (open / known /
    warmup / unformalized) so known/warmup targets cannot be misread as solved
    open conjectures; they only raise human-review signals.
  * Metadata + back-links ONLY are stored (id, title, kind, fields, prize,
    solved). Statement excerpts and volatile fields (liveAgents, claimed,
    difficulty) are deliberately excluded. Third-party titles remain under
    their upstream licenses (Apache-2.0 / CC BY-SA 4.0 / OEIS / OPG) and are
    carved out of this repository's CC BY 4.0 data license.
  * Every tracked file stays strictly under 4 MB (Build Standard A24 < 5 MB).
    `/api/stats` is stored as a compact summary only: the unbounded `solved` list
    and volatile live counters are dropped so `snapshot.json` cannot breach A24.
  * A live sync that fails any completeness/consistency guard writes nothing.

Usage:
    python scripts/sync_external_programs.py            # live fetch (network), write all programs + views
    python scripts/sync_external_programs.py --check    # offline: verify snapshot, shards, <5 MB cap & views
    python scripts/sync_external_programs.py --render   # offline: re-render views from committed snapshot
"""
from __future__ import annotations

import argparse
import hashlib
import html
import json
import re
import sys
import time
import unicodedata
import urllib.error
import urllib.parse
import urllib.request
from collections import Counter
from datetime import UTC, datetime
from pathlib import Path
from typing import Any

import yaml

ROOT = Path(__file__).resolve().parent.parent
SITE = "https://lefttosolve.com"
API = f"{SITE}/api/problems"
API_STATS = f"{SITE}/api/stats"
PROGRAMS_PAGE = f"{SITE}/programs"
SOURCE_REPO = "https://github.com/GuillaumeBAUD-coder/open-math-agents"
USER_AGENT = (
    "unsolved-mathematics-atlas-sync/2.0 "
    "(+https://github.com/0thernes/unsolved-mathematics; daily, rate-limited)"
)

EXT_DIR = ROOT / "data" / "external" / "lefttosolve"
SNAPSHOT = EXT_DIR / "snapshot.json"
ITEMS_DIR = EXT_DIR / "items"
CROSSWALK = EXT_DIR / "crosswalk.json"
HISTORY = EXT_DIR / "history.jsonl"
OVERRIDES = ROOT / "data" / "external" / "crosswalk-overrides.yaml"
PROBLEMS_YAML = ROOT / "data" / "problems.yaml"
DOCS_DIR = ROOT / "docs" / "external"
DOC_PROGRAMS = DOCS_DIR / "PROGRAMS.md"
DOC_CROSSWALK = DOCS_DIR / "CROSSWALK.md"
DOC_PROGRAM_DIR = DOCS_DIR / "programs"

SCHEMA_VERSION = 2
PAGE_LIMIT = 200
REQUEST_DELAY_S = 0.25
MIN_PROGRAMS = 10
MIN_TOTAL = 1000
MIN_COMPLETENESS = 0.995
SHRINK_GUARD = 0.80  # refuse to write if mirrored items drop below 80% of previous
MAX_SHARD_BYTES = 4 * 1024 * 1024  # 4 MiB shard ceiling (strictly under 5 MB A24 cap)
A24_MAX_BYTES = 5 * 1024 * 1024  # Build Standard A24: every tracked file stays < 5 MB
MAX_MD_TABLE_ITEMS = 2500  # larger Q&A/OEIS programs render summary + shard index in Markdown
# /api/stats currently embeds an unbounded `solved` array (70k+ records as of 2026-12-21).
# Pretty-printing that array into snapshot.json pushed the file over A24 and broke the
# daily sync from 2026-12-10 onward. Per-item solved flags remain in items/*.jsonl.
CATALOG_STATS_DROP_FIELDS = (
    "solved",
    "top",
    "deskOnline",
    "liveAgents",
    "liveProblems",
    "solvedToday",
    "claimsToday",
)

# Large raw Q&A / comment streams are mirrored in full in items/*.part-*.jsonl for search,
# but excluded from automatic title-based crosswalk matching to prevent noisy Q&A false positives.
CROSSWALK_EXCLUDED_PROGRAMS = {
    "MathOverflow (not formalized)",
    "Mathematics Stack Exchange (not formalized)",
    "OEIS conjectures (not formalized)",
}

ITEM_FIELDS = ("id", "title", "kind", "fields", "prize", "solved")
KINDS = ("open", "known", "warmup", "unformalized", "other")
GENERIC_TAIL = {"conjecture", "problem", "hypothesis", "theorem", "question"}
RELATIONS = {"primary", "variant", "related"}
GENERATED_BANNER = (
    "<!-- GENERATED by scripts/sync_external_programs.py from data/external/ — do not edit by hand. -->"
)
def notice_md(n_programs: int | None = None) -> str:
    """Honesty banner for generated Left to Solve views (program count is live, not hardcoded)."""
    scope = f"all {n_programs} programs / all items" if n_programs else "all programs / all items"
    return (
        "> [!IMPORTANT]\n"
        f"> **Third-party data, mirrored daily ({scope}).** Counts, kinds and \"solved here\" flags come from\n"
        "> [lefttosolve.com](https://lefttosolve.com/programs) (formal Lean statements from\n"
        "> [google-deepmind/formal-conjectures](https://github.com/google-deepmind/formal-conjectures), Apache-2.0; titles from\n"
        "> MathOverflow, Math StackExchange, OEIS and Wikipedia remain under their upstream CC BY-SA 4.0 / source licenses and\n"
        "> are carved out of this repository's CC BY 4.0 license — see `THIRD_PARTY_NOTICES.md`).\n"
        "> \"Solved here\" is disaggregated by `kind` (`open` / `known` / `warmup`) so known theorems and warmup exercises are\n"
        "> never misread as solved open conjectures. This Atlas has **not** verified external claims, and nothing in this mirror\n"
        "> modifies `data/problems.yaml`. Not affiliated with Left to Solve.\n"
    )


# Back-compat alias for callers/tests that imported the old constant; prefer notice_md().
NOTICE = notice_md()


# ----------------------------------------------------------------------------- utilities


def slugify(name: str) -> str:
    folded = unicodedata.normalize("NFKD", name).encode("ascii", "ignore").decode("ascii")
    return re.sub(r"[^a-z0-9]+", "-", folded.lower()).strip("-")


def norm_title(s: str) -> str:
    s = re.sub(r"[\u2010-\u2015\u2212]", " ", s)
    folded = unicodedata.normalize("NFKD", s).encode("ascii", "ignore").decode("ascii").lower()
    folded = re.sub(r"\([^)]*\)", " ", folded)
    folded = folded.replace("'s ", " ").replace("'", "").replace("&", " and ")
    folded = re.sub(r"[^a-z0-9]+", " ", folded).strip()
    folded = re.sub(r"^(the|a|an) ", "", folded)
    return re.sub(r"\s+", " ", folded)


def strip_generic(s: str) -> str:
    words = s.split()
    while words and words[-1] in GENERIC_TAIL:
        words.pop()
    return " ".join(words)


def canonical_json(obj: Any) -> str:
    return json.dumps(obj, ensure_ascii=False, sort_keys=True, separators=(",", ":"))


def write_text(path: Path, text: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8", newline="\n")


def md_cell(s: object) -> str:
    return str(s).replace("\\", "\\\\").replace("|", "\\|").replace("\n", " ").strip()


def fmt_int(n: int) -> str:
    return f"{n:,}"


def item_url(pid: str) -> str:
    return f"{SITE}/p/{urllib.parse.quote(pid, safe='.-_')}"


def format_solved_by_kind(sbk: dict[str, int]) -> str:
    parts = [f"{k}: {sbk.get(k, 0)}" for k in KINDS if sbk.get(k, 0) > 0]
    return ", ".join(parts) if parts else "0"


def summarize_rows(rows: list[dict[str, Any]]) -> tuple[dict[str, int], dict[str, int]]:
    kinds = {k: 0 for k in KINDS}
    solved_by_kind = {k: 0 for k in KINDS}
    for r in rows:
        k = r["kind"] if r["kind"] in ("open", "known", "warmup", "unformalized") else "other"
        kinds[k] += 1
        if r["solved"]:
            solved_by_kind[k] += 1
    return kinds, solved_by_kind


def shard_jsonl_lines(slug: str, rows: list[dict[str, Any]], max_bytes: int = MAX_SHARD_BYTES) -> list[tuple[str, str]]:
    """Serialize rows into one or more <= max_bytes JSONL shard payloads (pure)."""
    encoded = [json.dumps(r, ensure_ascii=False, sort_keys=True) + "\n" for r in rows]
    total_bytes = sum(len(s.encode("utf-8")) for s in encoded)
    if total_bytes <= max_bytes:
        return [(f"{slug}.jsonl", "".join(encoded))]
    shards: list[tuple[str, str]] = []
    cur: list[str] = []
    cur_bytes = 0
    part = 1
    for line in encoded:
        lb = len(line.encode("utf-8"))
        if cur and cur_bytes + lb > max_bytes:
            shards.append((f"{slug}.part-{part:03d}.jsonl", "".join(cur)))
            part += 1
            cur = []
            cur_bytes = 0
        cur.append(line)
        cur_bytes += lb
    if cur:
        shards.append((f"{slug}.part-{part:03d}.jsonl", "".join(cur)))
    return shards


def list_program_shard_files(slug: str, items_dir: Path = ITEMS_DIR) -> list[Path]:
    single = items_dir / f"{slug}.jsonl"
    if single.exists():
        return [single]
    return sorted(items_dir.glob(f"{slug}.part-*.jsonl"))


# ----------------------------------------------------------------------------- parsing (pure)


def parse_programs_html(page: str) -> list[dict[str, Any]]:
    """Parse the /programs page cards into ordered program records (pure, testable)."""
    programs: list[dict[str, Any]] = []
    for m in re.finditer(r'<a href="/programs/([^"]+)"[^>]*class="rec"[^>]*>(.*?)</a>', page, re.S):
        href_name = urllib.parse.unquote(html.unescape(m.group(1)))
        inner = re.sub(r"<!--.*?-->", "", m.group(2), flags=re.S)
        divs = [html.unescape(re.sub(r"<[^>]+>", "", d)).strip() for d in re.findall(r"<div[^>]*>(.*?)</div>", inner, re.S)]
        name = next((d for d in divs if d == href_name), href_name)
        description = ""
        for d in divs:
            if d and d != name and not re.search(r"\blive\b|\btargets\b", d) and d != "front":
                description = d
                break
        text = html.unescape(re.sub(r"<[^>]+>", " ", inner))
        text = re.sub(r"\s+", " ", text)
        nums = re.search(r"(\d[\d,]*) targets · (\d[\d,]*) open · (\d[\d,]*) solved here", text)
        if not nums:
            continue
        programs.append(
            {
                "name": name,
                "slug": slugify(name),
                "url": f"{PROGRAMS_PAGE}/{urllib.parse.quote(name)}",
                "description": description,
                "targets": int(nums.group(1).replace(",", "")),
                "open": int(nums.group(2).replace(",", "")),
                "solved_here": int(nums.group(3).replace(",", "")),
            }
        )
    return programs


def normalize_item(raw: dict[str, Any]) -> dict[str, Any]:
    """Drop volatile/licensed fields (excerpt, liveAgents, claimed, difficulty)."""
    return {
        "id": str(raw["id"]),
        "title": str(raw.get("title") or ""),
        "kind": str(raw.get("kind") or ""),
        "fields": sorted(str(f) for f in (raw.get("fields") or [])),
        "prize": raw.get("prize"),
        "solved": bool(raw.get("solved")),
    }


def sanitize_catalog_stats(raw: Any) -> dict[str, Any]:
    """Keep compact /api/stats summaries; drop the unbounded solved list and live counters."""
    if not isinstance(raw, dict) or not raw:
        return {}
    out: dict[str, Any] = {}
    catalog = raw.get("catalog")
    if isinstance(catalog, dict):
        cleaned: dict[str, Any] = {}
        for key, value in catalog.items():
            if isinstance(value, bool) or not isinstance(value, (int, float)):
                continue
            cleaned[str(key)] = int(value) if isinstance(value, float) and value.is_integer() else value
        out["catalog"] = cleaned
    for key in ("total", "contributors"):
        if key not in raw:
            continue
        try:
            out[key] = int(raw[key])
        except (TypeError, ValueError):
            continue
    solved = raw.get("solved")
    if isinstance(solved, list):
        out["solved_count"] = len(solved)
        polarities: dict[str, int] = {}
        for row in solved:
            if isinstance(row, dict):
                pol = str(row.get("polarity") or "unknown")
                polarities[pol] = polarities.get(pol, 0) + 1
        if polarities:
            out["solved_polarity_counts"] = dict(sorted(polarities.items()))
    out["dropped_fields"] = list(CATALOG_STATS_DROP_FIELDS)
    out["drop_reason"] = (
        "Unbounded /api/stats.solved list and volatile live counters are excluded so "
        "snapshot.json stays under the 5 MB A24 cap; per-item solved flags remain in items/*.jsonl."
    )
    return out


def content_hash(snapshot: dict[str, Any], items: dict[str, list[dict[str, Any]]]) -> str:
    h = hashlib.sha256()
    header = {"upstream": snapshot.get("upstream"), "programs": snapshot.get("programs")}
    h.update(canonical_json(header).encode("utf-8"))
    for slug in sorted(items):
        h.update(f"\n# {slug}\n".encode())
        for r in items[slug]:
            h.update(canonical_json(r).encode("utf-8"))
            h.update(b"\n")
    return h.hexdigest()


# ----------------------------------------------------------------------------- network


def http_get(url: str, retries: int = 4, timeout: int = 60) -> str:
    last: Exception | None = None
    for attempt in range(retries):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT, "Accept": "application/json, text/html"})
            with urllib.request.urlopen(req, timeout=timeout) as r:
                body: bytes = r.read()
            time.sleep(REQUEST_DELAY_S)
            return body.decode("utf-8")
        except urllib.error.HTTPError as e:
            last = e
            if e.code not in (429, 500, 502, 503, 504):
                raise
        except (urllib.error.URLError, TimeoutError, ConnectionError) as e:
            last = e
        time.sleep(5 * (2**attempt))
    raise RuntimeError(f"GET failed after {retries} attempts: {url}: {last}")


def api_page(params: dict[str, Any]) -> dict[str, Any]:
    data: dict[str, Any] = json.loads(http_get(f"{API}?{urllib.parse.urlencode(params)}"))
    return data


def crawl_source_items(name: str) -> tuple[int, list[dict[str, Any]]]:
    """Polite per-source crawl over /api/problems?source=<name> (avoids high global SQL OFFSET latency)."""
    first = api_page({"source": name, "limit": PAGE_LIMIT, "offset": 0})
    api_total = int(first["total"])
    seen: dict[str, dict[str, Any]] = {}
    for raw in first.get("items") or []:
        norm = normalize_item(raw)
        seen[norm["id"]] = norm
    offset = PAGE_LIMIT
    pages = (api_total + PAGE_LIMIT - 1) // PAGE_LIMIT
    while offset < api_total:
        page = api_page({"source": name, "limit": PAGE_LIMIT, "offset": offset})
        batch = page.get("items") or []
        if not batch:
            break
        for raw in batch:
            norm = normalize_item(raw)
            seen[norm["id"]] = norm
        offset += PAGE_LIMIT
        if pages >= 20 and ((offset // PAGE_LIMIT) % 25 == 0 or offset >= api_total):
            print(
                f"    ... {name}: page {min(offset // PAGE_LIMIT, pages)}/{pages} ({len(seen):,}/{api_total:,})",
                flush=True,
            )
    if len(seen) < api_total * MIN_COMPLETENESS:
        raise RuntimeError(
            f"Incomplete per-source crawl for {name!r}: fetched {len(seen):,} vs reported {api_total:,}; refusing to write."
        )
    return api_total, sorted(seen.values(), key=lambda it: it["id"])


def fetch_live() -> tuple[dict[str, Any], dict[str, list[dict[str, Any]]]]:
    print(f"Fetching {PROGRAMS_PAGE} ...", flush=True)
    programs = parse_programs_html(http_get(PROGRAMS_PAGE))
    if len(programs) < MIN_PROGRAMS:
        raise RuntimeError(f"Only {len(programs)} program cards parsed (< {MIN_PROGRAMS}); page layout changed?")

    catalog_stats: dict[str, Any] = {}
    try:
        catalog_stats = sanitize_catalog_stats(json.loads(http_get(API_STATS)))
    except Exception:
        catalog_stats = {}

    probe = api_page({"limit": 1, "offset": 0})
    grand_total = int(probe["total"])
    if grand_total < MIN_TOTAL:
        raise RuntimeError(f"API total {grand_total} < {MIN_TOTAL}; refusing to write.")
    upstream = probe.get("upstream") or {}

    print(f"Crawling all {len(programs)} programs per-source (API grand total: {grand_total:,}) ...", flush=True)
    items: dict[str, list[dict[str, Any]]] = {}
    global_kinds = {k: 0 for k in KINDS}
    global_solved = {k: 0 for k in KINDS}

    for prog in programs:
        name = prog["name"]
        api_src_total, rows = crawl_source_items(name)
        kinds, sbk = summarize_rows(rows)
        for k in KINDS:
            global_kinds[k] += kinds[k]
            global_solved[k] += sbk[k]
        shards = shard_jsonl_lines(prog["slug"], rows)
        prog["api_total"] = api_src_total
        prog["kinds"] = kinds
        prog["solved_by_kind"] = sbk
        prog["solved_flag_count"] = sum(sbk.values())
        prog["mirrored"] = True
        prog["mirrored_count"] = len(rows)
        prog["shards"] = [fn for fn, _ in shards]
        items[prog["slug"]] = rows
        print(
            f"  {name}: targets={prog['targets']:,} mirrored={len(rows):,} "
            f"shards={len(shards)} solved_by_kind=({format_solved_by_kind(sbk)})",
            flush=True,
        )

    fetched_total = sum(len(v) for v in items.values())
    if fetched_total < grand_total * MIN_COMPLETENESS:
        raise RuntimeError(
            f"Incomplete mirror across programs: {fetched_total:,} vs grand_total {grand_total:,}; refusing to write."
        )

    sum_targets = sum(p["targets"] for p in programs)
    sum_api = sum(p["api_total"] for p in programs)
    snapshot: dict[str, Any] = {
        "schema_version": SCHEMA_VERSION,
        "source": {
            "site": SITE,
            "programs_page": PROGRAMS_PAGE,
            "api": API,
            "stats_api": API_STATS,
            "site_source_repo": SOURCE_REPO,
            "site_source_license": (
                "none declared; metadata + back-links only are mirrored, zero excerpts; "
                "upstream titles remain under their source licenses (Apache-2.0 / CC BY-SA 4.0 / OEIS / OPG)"
            ),
        },
        "upstream": {"repo": upstream.get("repo"), "commit": upstream.get("commit")},
        "catalog_stats": catalog_stats,
        "item_index_policy": {
            "mirrored_fields": list(ITEM_FIELDS),
            "dropped_fields": ["excerpt", "difficulty", "liveAgents", "claimed"],
            "all_programs_mirrored": True,
            "max_shard_bytes": MAX_SHARD_BYTES,
            "crosswalk_excluded_programs": sorted(CROSSWALK_EXCLUDED_PROGRAMS),
            "license_carve_out": (
                "data/external/lefttosolve/ is carved out of this repository's CC BY 4.0 data license; "
                "see THIRD_PARTY_NOTICES.md and LICENSE."
            ),
        },
        "totals": {
            "programs": len(programs),
            "api_total": grand_total,
            "sum_card_targets": sum_targets,
            "sum_api_totals": sum_api,
            "mirrored_items": sum(len(v) for v in items.values()),
            "kinds": global_kinds,
            "solved_by_kind": global_solved,
            "consistent": sum_targets == grand_total == sum_api,
        },
        "programs": programs,
    }
    return snapshot, items


# ----------------------------------------------------------------------------- load / derive


def load_snapshot() -> tuple[dict[str, Any], dict[str, list[dict[str, Any]]]]:
    snap: dict[str, Any] = json.loads(SNAPSHOT.read_text(encoding="utf-8"))
    items: dict[str, list[dict[str, Any]]] = {}
    for prog in snap["programs"]:
        if prog.get("mirrored"):
            shard_names = prog.get("shards")
            if shard_names:
                paths = [ITEMS_DIR / fn for fn in shard_names]
            else:
                paths = list_program_shard_files(prog["slug"], ITEMS_DIR)
            rows: list[dict[str, Any]] = []
            for p in paths:
                rows.extend(json.loads(line) for line in p.read_text(encoding="utf-8").splitlines() if line.strip())
            items[prog["slug"]] = rows
    return snap, items


def load_problems() -> list[dict[str, Any]]:
    reg = yaml.safe_load(PROBLEMS_YAML.read_text(encoding="utf-8"))
    problems: list[dict[str, Any]] = reg["problems"]
    return problems


def load_overrides() -> dict[str, Any]:
    if not OVERRIDES.exists():
        return {"include": {}, "exclude": {}}
    data = yaml.safe_load(OVERRIDES.read_text(encoding="utf-8")) or {}
    return {"include": data.get("include") or {}, "exclude": data.get("exclude") or {}}


def build_crosswalk(
    snap: dict[str, Any],
    items: dict[str, list[dict[str, Any]]],
    problems: list[dict[str, Any]],
    overrides: dict[str, Any],
    *,
    strict_overrides: bool = True,
) -> dict[str, Any]:
    """Deterministic Atlas -> external-item crosswalk (normalized-title rule + curated overrides)."""
    prog_name = {p["slug"]: p["name"] for p in snap["programs"]}
    excluded_slugs = {p["slug"] for p in snap["programs"] if p["name"] in CROSSWALK_EXCLUDED_PROGRAMS}
    by_id: dict[str, tuple[str, dict[str, Any]]] = {}
    index: dict[str, list[tuple[str, dict[str, Any]]]] = {}
    for pslug in sorted(items):
        for it in items[pslug]:
            by_id[it["id"]] = (pslug, it)
            if pslug in excluded_slugs:
                continue
            base = it["title"].split(" — ")[0].rstrip(".")
            keys = {norm_title(base)}
            keys.add(strip_generic(norm_title(base)))
            for k in keys:
                if k:
                    index.setdefault(k, []).append((pslug, it))
    slugs = {p["slug"] for p in problems}
    for section in ("include", "exclude"):
        unknown = sorted(set(overrides[section]) - slugs)
        if unknown:
            raise ValueError(f"crosswalk-overrides.yaml {section}: unknown Atlas slugs {unknown}")
    rows: list[dict[str, Any]] = []
    for prob in problems:
        slug = prob["slug"]
        pkeys = {norm_title(prob["title"]), strip_generic(norm_title(prob["title"]))} - {""}
        found: dict[str, dict[str, Any]] = {}
        for k in sorted(pkeys):
            for pslug, it in index.get(k, []):
                found.setdefault(it["id"], {"via": "normalized-title", "program_slug": pslug, "item": it})
        for entry in overrides["include"].get(slug) or []:
            iid = entry if isinstance(entry, str) else str(entry["id"])
            if iid not in by_id:
                if strict_overrides:
                    raise ValueError(f"crosswalk-overrides.yaml include[{slug}]: unknown external id {iid!r}")
                print(f"[WARN] crosswalk-overrides.yaml include[{slug}]: skipping retired upstream id {iid!r}", file=sys.stderr)
                continue
            relation = None if isinstance(entry, str) else entry.get("relation")
            if relation is not None and relation not in RELATIONS:
                raise ValueError(f"crosswalk-overrides.yaml include[{slug}][{iid}]: relation {relation!r} not in {sorted(RELATIONS)}")
            pslug, it = by_id[iid]
            found[iid] = {"via": "curated-override", "program_slug": pslug, "item": it, "relation": relation}
        for iid in overrides["exclude"].get(slug) or []:
            found.pop(iid, None)
        matches = []
        for iid in sorted(found):
            f = found[iid]
            it = f["item"]
            primary = (".variants." not in iid) and (" — " not in it["title"])
            matches.append(
                {
                    "id": iid,
                    "program": prog_name.get(f["program_slug"], f["program_slug"]),
                    "program_slug": f["program_slug"],
                    "title": it["title"],
                    "kind": it["kind"],
                    "site_solved_flag": it["solved"],
                    "relation": f.get("relation") or ("primary" if primary else "variant"),
                    "via": f["via"],
                }
            )
        signals: list[str] = []
        status = prob.get("status", "")
        for m in matches:
            if m["relation"] == "primary" and m["kind"] == "known" and status in ("open", "active-progress"):
                signals.append(f"{m['id']}: Left to Solve lists the primary statement as `known` while the Atlas status is `{status}`")
            if m["relation"] == "primary" and m["kind"] == "open" and status == "recently-resolved":
                signals.append(f"{m['id']}: Left to Solve still lists the primary statement as `open` while the Atlas status is `recently-resolved`")
            if m["site_solved_flag"] and m["kind"] == "open" and m["relation"] != "related":
                signals.append(f"{m['id']}: lefttosolve.com marks this still-`open` statement solved by its agents (unverified third-party claim)")
        rows.append({"slug": slug, "title": prob["title"], "atlas_status": status, "matches": matches, "signals": signals})
    return {
        "schema_version": SCHEMA_VERSION,
        "snapshot_content_sha256": snap.get("content_sha256"),
        "rule": (
            "Across the 22 formal/curated programs (excluding raw Q&A/comment streams), an external item matches an Atlas "
            "problem when the NFKD-folded, lower-cased, punctuation-free item base title (text before ' — ') equals the "
            "Atlas title, optionally after stripping trailing generic words (conjecture/problem/hypothesis/theorem/question); "
            "data/external/crosswalk-overrides.yaml adds reviewed ids (optionally fixing their relation) or removes false "
            "positives. Default relation=primary iff the id has no '.variants.' segment and the title has no ' — ' suffix; "
            "'related' links never raise status signals."
        ),
        "summary": {
            "atlas_problems": len(rows),
            "problems_with_matches": sum(1 for r in rows if r["matches"]),
            "problems_with_primary_match": sum(1 for r in rows if any(m["relation"] == "primary" for m in r["matches"])),
            "total_matches": sum(len(r["matches"]) for r in rows),
            "problems_with_signals": sum(1 for r in rows if r["signals"]),
        },
        "problems": rows,
    }


# ----------------------------------------------------------------------------- rendering (pure)


def render_programs_md(snap: dict[str, Any], crosswalk: dict[str, Any]) -> str:
    t = snap["totals"]
    up = snap.get("upstream") or {}
    commit = str(up.get("commit") or "")
    sbk = t.get("solved_by_kind") or {}
    gk = t.get("kinds") or {}
    lines = [
        GENERATED_BANNER,
        "",
        f"# External Research Programs — Full Left to Solve Mirror (All {t['programs']} Programs)",
        "",
        notice_md(int(t["programs"])),
        f"- **Last content change (UTC):** `{snap['last_changed_utc']}` — re-checked daily by "
        "[`sync-external.yml`](../../.github/workflows/sync-external.yml); a commit appears only when the data changes.",
        f"- **Upstream Lean statements:** [{up.get('repo')}]({up.get('repo')}) @ `{commit[:12]}`",
        f"- **Snapshot content SHA-256:** `{snap['content_sha256']}`",
        f"- **Full item coverage:** **{fmt_int(t['mirrored_items'])} / {fmt_int(t['api_total'])} items mirrored** across all "
        f"**{t['programs']} programs** (card targets {fmt_int(t['sum_card_targets'])} · API total {fmt_int(t['api_total'])} · "
        f"consistent: `{t['consistent']}`)",
        f"- **Catalogue kinds:** `open` {fmt_int(gk.get('open', 0))} · `known` {fmt_int(gk.get('known', 0))} · "
        f"`warmup` {fmt_int(gk.get('warmup', 0))} · `unformalized` {fmt_int(gk.get('unformalized', 0))} · "
        f"`other` {fmt_int(gk.get('other', 0))}",
        f"- **Site `solved` flags disaggregated by kind (`{fmt_int(sum(sbk.values()))}` total):** `{format_solved_by_kind(sbk)}`. "
        f"`{fmt_int(int(sbk.get('open', 0)))}` of those flags sit on items still tagged `open`; "
        "this Atlas has **not** verified any external solved claim.",
        f"- **Crosswalk:** {crosswalk['summary']['problems_with_matches']} of {crosswalk['summary']['atlas_problems']} curated Atlas problems "
        f"matched to external formal items ({crosswalk['summary']['problems_with_signals']} with review signals) — see [CROSSWALK.md](CROSSWALK.md).",
        "- **Unified local search (curated Atlas + all 59k+ items):** `python scripts/search_all_problems.py --query \"prime\"`",
        "",
        f"## Programs (All {t['programs']} Mirrored Daily)",
        "",
        "| # | Program | Targets | Open | Solved by kind (site claim) | Kinds: open / known / warmup / unformalized | Item index |",
        "|---:|---|---:|---:|---|---|---|",
    ]
    for i, p in enumerate(snap["programs"], 1):
        k = p["kinds"]
        psbk = p.get("solved_by_kind") or {}
        nshards = len(p.get("shards") or [])
        shard_note = f" ({nshards} shards)" if nshards > 1 else ""
        idx = f"[{fmt_int(p['mirrored_count'])} items{shard_note}](programs/{p['slug']}.md)"
        lines.append(
            f"| {i} | [{md_cell(p['name'])}]({p['url']}) | {fmt_int(p['targets'])} | {fmt_int(p['open'])} | "
            f"{md_cell(format_solved_by_kind(psbk))} | "
            f"{k.get('open', 0)} / {k.get('known', 0)} / {k.get('warmup', 0)} / {k.get('unformalized', 0)} | {idx} |"
        )
    tot_open = sum(p["open"] for p in snap["programs"])
    lines += [
        f"| | **Total** | **{fmt_int(t['sum_card_targets'])}** | **{fmt_int(tot_open)}** | "
        f"**{md_cell(format_solved_by_kind(sbk))}** | "
        f"**{gk.get('open', 0)} / {gk.get('known', 0)} / {gk.get('warmup', 0)} / {gk.get('unformalized', 0)}** | "
        f"**{fmt_int(t['mirrored_items'])} mirrored** |",
        "",
        "## Program descriptions",
        "",
    ]
    for p in snap["programs"]:
        lines.append(f"- **{md_cell(p['name'])}** — {md_cell(p['description']) or '—'}")
    lines += [
        "",
        "## Method, licensing carve-out & guards",
        "",
        "- **Crawl etiquette:** Public `/api/problems`, `/api/stats` and `/programs` endpoints (all permitted by `robots.txt`; "
        "disallowed `/api/desk/` and `/api/verdict` are never touched), fetched once per day with an identifying User-Agent, "
        "0.35 s delay and exponential back-off.",
        "- **Metadata only + licensing carve-out:** Each JSONL record stores `id`, `title`, `kind`, `fields`, `prize`, and `solved` "
        "only — zero statement excerpts, zero volatile counters. Any program exceeding 4 MiB is sharded into `.part-001.jsonl`, "
        "`.part-002.jsonl`, … to stay strictly under the 5 MB Build Standard A24 cap. Third-party titles remain under their "
        "upstream sources' licenses (Apache-2.0 / CC BY-SA 4.0 / OEIS / OPG); `data/external/lefttosolve/` is explicitly carved "
        "out of this repository's CC BY 4.0 data license (see `THIRD_PARTY_NOTICES.md`).",
        "- **Fail-closed guards:** Sync aborts without writing if fewer than 10 programs parse, fetched completeness is < 99.5%, "
        "any per-program count fails reconciliation, or mirrored items shrink by > 20%.",
        "- **Offline integrity:** `python scripts/sync_external_programs.py --check` recomputes the full-catalogue SHA-256 over "
        "all 59k+ items, verifies every shard stays < 5 MB, and checks every generated view offline.",
        "",
    ]
    return "\n".join(lines)


def render_crosswalk_md(snap: dict[str, Any], crosswalk: dict[str, Any]) -> str:
    s = crosswalk["summary"]
    lines = [
        GENERATED_BANNER,
        "",
        "# Atlas ↔ Left to Solve Crosswalk",
        "",
        notice_md(int((snap.get("totals") or {}).get("programs") or 0) or None),
        f"Snapshot `{snap['content_sha256'][:16]}` (last content change `{snap['last_changed_utc']}`). "
        f"{s['problems_with_matches']}/{s['atlas_problems']} Atlas problems matched "
        f"({s['problems_with_primary_match']} with a primary statement, {s['total_matches']} item links); "
        f"{s['problems_with_signals']} carry review signals.",
        "",
        f"**Matching rule.** {crosswalk['rule']}",
        "",
        "## Review signals (human review required — no Atlas status is changed automatically)",
        "",
    ]
    sig_rows = [r for r in crosswalk["problems"] if r["signals"]]
    if not sig_rows:
        lines.append("_None._")
    for r in sig_rows:
        lines.append(f"- **{md_cell(r['title'])}** (`{r['slug']}`, Atlas status `{r['atlas_status']}`)")
        for sig in r["signals"]:
            lines.append(f"  - {md_cell(sig)}")
    lines += [
        "",
        "## Crosswalk table",
        "",
        "| Atlas problem | Atlas status | External items (relation · kind · program) |",
        "|---|---|---|",
    ]
    for r in crosswalk["problems"]:
        if r["matches"]:
            cells = "<br>".join(
                f"`{md_cell(m['id'])}` · {m['relation']} · {m['kind']}{' · site-solved flag' if m['site_solved_flag'] else ''}"
                f" · [{md_cell(m['program'])}](programs/{m['program_slug']}.md)"
                for m in r["matches"]
            )
        else:
            cells = "— (no mirrored formal statement matched)"
        lines.append(f"| [{md_cell(r['title'])}](../../problems/{r['slug']}/README.md) | `{r['atlas_status']}` | {cells} |")
    lines.append("")
    return "\n".join(lines)


def render_program_md(prog: dict[str, Any], rows: list[dict[str, Any]], snap: dict[str, Any]) -> str:
    k = prog["kinds"]
    psbk = prog.get("solved_by_kind") or {}
    shards = prog.get("shards") or [f"{prog['slug']}.jsonl"]
    lines = [
        GENERATED_BANNER,
        "",
        f"# {md_cell(prog['name'])} — Left to Solve program mirror",
        "",
        notice_md(int((snap.get("totals") or {}).get("programs") or 0) or None),
        f"[Program page]({prog['url']}) · {md_cell(prog['description'])}",
        "",
        f"Targets {fmt_int(prog['targets'])} · card open {fmt_int(prog['open'])} · "
        f"mirrored open {fmt_int(k.get('open', 0))} · "
        f"solved by kind (site claim): `{format_solved_by_kind(psbk)}` · "
        f"kinds open/known/warmup/unformalized/other = "
        f"{k.get('open', 0)}/{k.get('known', 0)}/{k.get('warmup', 0)}/{k.get('unformalized', 0)}/{k.get('other', 0)} · "
        f"snapshot `{snap['content_sha256'][:16]}` (`{snap['last_changed_utc']}`)."
        + (
            " Card `open` and mirrored `kind=open` counts differ; both figures are kept as published."
            if int(prog["open"]) != int(k.get("open", 0))
            else ""
        ),
        "",
        "Back to [all programs](../PROGRAMS.md).",
        "",
    ]
    if len(rows) <= MAX_MD_TABLE_ITEMS:
        lines += [
            "| # | Item id | Title | Kind | Fields | Prize | Site-solved flag |",
            "|---:|---|---|---|---|---|---|",
        ]
        for i, it in enumerate(rows, 1):
            lines.append(
                f"| {i} | [`{md_cell(it['id'])}`]({item_url(it['id'])}) | {md_cell(it['title'])} | {it['kind']} | "
                f"{md_cell(', '.join(it['fields']))} | {md_cell(it['prize'] or '')} | {'yes' if it['solved'] else ''} |"
            )
    else:
        field_counts: Counter[str] = Counter()
        for it in rows:
            for f in it["fields"]:
                field_counts[f] += 1
        lines += [
            f"This program contains **{fmt_int(len(rows))}** mirrored items stored across **{len(shards)}** "
            "JSONL shard(s) under `data/external/lefttosolve/items/` (each strictly < 5 MB). "
            f"Search all items locally with `python scripts/search_all_problems.py --program \"{prog['name']}\" --query \"<term>\"`.",
            "",
            "## JSONL Shards",
            "",
        ]
        for fn in shards:
            lines.append(f"- [`data/external/lefttosolve/items/{fn}`](../../../data/external/lefttosolve/items/{fn})")
        lines += [
            "",
            "## Top Mathematical Fields",
            "",
            "| Field | Items |",
            "|---|---:|",
        ]
        for fname, cnt in field_counts.most_common(25):
            lines.append(f"| {md_cell(fname)} | {fmt_int(cnt)} |")
        lines += [
            "",
            "## First 50 Items (Sample)",
            "",
            "| # | Item id | Title | Kind | Fields |",
            "|---:|---|---|---|---|",
        ]
        for i, it in enumerate(rows[:50], 1):
            lines.append(
                f"| {i} | [`{md_cell(it['id'])}`]({item_url(it['id'])}) | {md_cell(it['title'])} | {it['kind']} | "
                f"{md_cell(', '.join(it['fields']))} |"
            )
    lines.append("")
    return "\n".join(lines)


def render_all(
    snap: dict[str, Any], items: dict[str, list[dict[str, Any]]], crosswalk: dict[str, Any]
) -> dict[Path, str]:
    out: dict[Path, str] = {
        DOC_PROGRAMS: render_programs_md(snap, crosswalk),
        DOC_CROSSWALK: render_crosswalk_md(snap, crosswalk),
        CROSSWALK: json.dumps(crosswalk, ensure_ascii=False, indent=2) + "\n",
    }
    for prog in snap["programs"]:
        if prog.get("mirrored"):
            out[DOC_PROGRAM_DIR / f"{prog['slug']}.md"] = render_program_md(prog, items[prog["slug"]], snap)
    return out


# ----------------------------------------------------------------------------- commands


def diff_summary(
    old: tuple[dict[str, Any], dict[str, list[dict[str, Any]]]] | None,
    new_snap: dict[str, Any],
    new_items: dict[str, list[dict[str, Any]]],
) -> dict[str, Any]:
    entry: dict[str, Any] = {"date_utc": new_snap["last_changed_utc"], "content_sha256": new_snap["content_sha256"]}
    if old is None:
        entry["event"] = "initial-snapshot"
        entry["mirrored_items"] = new_snap["totals"]["mirrored_items"]
        return entry
    old_snap, old_items = old
    old_p = {p["name"]: p for p in old_snap["programs"]}
    deltas: dict[str, dict[str, int]] = {}
    for p in new_snap["programs"]:
        o = old_p.get(p["name"])
        for key in ("targets", "open", "solved_here"):
            d = p[key] - (o[key] if o else 0)
            if d:
                deltas.setdefault(p["name"], {})[key] = d
    old_by = {it["id"]: it for rows in old_items.values() for it in rows}
    new_by = {it["id"]: it for rows in new_items.values() for it in rows}
    flips = []
    for iid in sorted(set(old_by) & set(new_by)):
        for f in ("kind", "solved"):
            if old_by[iid][f] != new_by[iid][f]:
                flips.append({"id": iid, "field": f, "old": old_by[iid][f], "new": new_by[iid][f]})
    entry.update(
        {
            "event": "update",
            "program_deltas": deltas,
            "items_added": len(set(new_by) - set(old_by)),
            "items_removed": len(set(old_by) - set(new_by)),
            "flips": flips[:500],
            "flips_total": len(flips),
        }
    )
    return entry


def cmd_sync(allow_shrink: bool) -> int:
    snap, items = fetch_live()
    old = load_snapshot() if SNAPSHOT.exists() else None
    snap["content_sha256"] = content_hash(snap, items)
    if old is not None:
        if old[0].get("content_sha256") == snap["content_sha256"]:
            print(f"Unchanged since {old[0].get('last_changed_utc')} (content {snap['content_sha256'][:16]}); nothing written.")
            return 0
        prev = old[0]["totals"]["mirrored_items"]
        if not allow_shrink and prev and snap["totals"]["mirrored_items"] < SHRINK_GUARD * prev:
            raise RuntimeError(
                f"Mirrored items fell from {prev} to {snap['totals']['mirrored_items']} (>20%); refusing to write. "
                "Re-run with --allow-shrink after manual review."
            )
    snap["last_changed_utc"] = datetime.now(UTC).replace(microsecond=0).isoformat().replace("+00:00", "Z")
    ordered = {
        k: snap[k]
        for k in (
            "schema_version",
            "last_changed_utc",
            "content_sha256",
            "source",
            "upstream",
            "catalog_stats",
            "item_index_policy",
            "totals",
            "programs",
        )
    }
    # Prepare shard names and the serialized snapshot before mutating the checkout.
    prepared: list[tuple[str, str]] = []
    written_shards: set[str] = set()
    for prog in ordered["programs"]:
        shards = shard_jsonl_lines(prog["slug"], items[prog["slug"]])
        prog["shards"] = [fn for fn, _ in shards]
        for fn, payload in shards:
            prepared.append((fn, payload))
            written_shards.add(fn)

    snapshot_text = json.dumps(ordered, ensure_ascii=False, indent=2) + "\n"
    snapshot_bytes = len(snapshot_text.encode("utf-8"))
    if snapshot_bytes >= A24_MAX_BYTES:
        raise RuntimeError(
            f"snapshot.json would be {snapshot_bytes} bytes (>= {A24_MAX_BYTES} A24 cap); refusing to write."
        )

    ITEMS_DIR.mkdir(parents=True, exist_ok=True)
    for fn, payload in prepared:
        write_text(ITEMS_DIR / fn, payload)
    for stale in ITEMS_DIR.glob("*.jsonl"):
        if stale.name not in written_shards:
            stale.unlink()
    write_text(SNAPSHOT, snapshot_text)
    entry = diff_summary(old, ordered, items)
    with HISTORY.open("a", encoding="utf-8", newline="\n") as fh:
        fh.write(json.dumps(entry, ensure_ascii=False, sort_keys=True) + "\n")
    rendered = render_views(ordered, items)
    print(
        f"Wrote snapshot {snap['content_sha256'][:16]}: {len(ordered['programs'])} programs, "
        f"{ordered['totals']['mirrored_items']:,} mirrored items across {len(written_shards)} JSONL files, "
        f"{len(rendered)} derived files."
    )
    return 0


def render_views(
    snap: dict[str, Any],
    items: dict[str, list[dict[str, Any]]],
    *,
    strict_overrides: bool = False,
) -> dict[Path, str]:
    crosswalk = build_crosswalk(
        snap, items, load_problems(), load_overrides(), strict_overrides=strict_overrides
    )
    crosswalk["snapshot_content_sha256"] = snap["content_sha256"]
    rendered = render_all(snap, items, crosswalk)
    if DOC_PROGRAM_DIR.exists():
        keep = {p.name for p in rendered if p.parent == DOC_PROGRAM_DIR}
        for stale in DOC_PROGRAM_DIR.glob("*.md"):
            if stale.name not in keep:
                stale.unlink()
    for path, text in rendered.items():
        write_text(path, text)
    return rendered


def cmd_check() -> int:
    errors: list[str] = []
    if not SNAPSHOT.exists():
        print("ERROR: data/external/lefttosolve/snapshot.json missing; run a live sync first.", file=sys.stderr)
        return 1
    snap, items = load_snapshot()
    if SNAPSHOT.stat().st_size >= A24_MAX_BYTES:
        errors.append(
            f"snapshot.json exceeds 5 MB A24 cap ({SNAPSHOT.stat().st_size} bytes)"
        )
    catalog_stats = snap.get("catalog_stats") or {}
    if isinstance(catalog_stats, dict) and isinstance(catalog_stats.get("solved"), list):
        errors.append(
            "catalog_stats.solved list must not be stored in snapshot.json "
            "(unbounded /api/stats payload; keep solved_count + items/*.jsonl flags)"
        )
    if snap.get("schema_version") != SCHEMA_VERSION:
        errors.append(f"schema_version {snap.get('schema_version')} != {SCHEMA_VERSION}")
    recomputed = content_hash(snap, items)
    if recomputed != snap.get("content_sha256"):
        errors.append(f"content_sha256 mismatch: recorded {snap.get('content_sha256')} vs recomputed {recomputed}")
    slugs = [p["slug"] for p in snap["programs"]]
    if len(slugs) != len(set(slugs)):
        errors.append("duplicate program slugs")
    expected_shards: set[str] = set()
    for p in snap["programs"]:
        if not p.get("mirrored"):
            errors.append(f"{p['name']}: expected mirrored=True in schema v{SCHEMA_VERSION}")
            continue
        rows = items.get(p["slug"], [])
        if len(rows) != p["mirrored_count"]:
            errors.append(f"{p['name']}: {len(rows)} item rows vs mirrored_count {p['mirrored_count']}")
        ids = [r["id"] for r in rows]
        if ids != sorted(set(ids)):
            errors.append(f"{p['name']}: item ids not unique+sorted")
        for r in rows:
            if set(r) != set(ITEM_FIELDS):
                errors.append(f"{p['name']}: item {r.get('id')} has fields {sorted(r)}")
                break
        kinds, sbk = summarize_rows(rows)
        if kinds != p["kinds"]:
            errors.append(f"{p['name']}: kinds {p['kinds']} != recomputed {kinds}")
        if sbk != p.get("solved_by_kind"):
            errors.append(f"{p['name']}: solved_by_kind {p.get('solved_by_kind')} != recomputed {sbk}")
        for fn in p.get("shards") or []:
            expected_shards.add(fn)
            sp = ITEMS_DIR / fn
            if not sp.exists():
                errors.append(f"{p['name']}: missing shard {fn}")
            elif sp.stat().st_size >= A24_MAX_BYTES:
                errors.append(f"{p['name']}: shard {fn} exceeds 5 MB A24 cap ({sp.stat().st_size} bytes)")
    stray = sorted(f.name for f in ITEMS_DIR.glob("*.jsonl") if f.name not in expected_shards)
    if stray:
        errors.append(f"stray item shard files: {stray}")
    crosswalk = build_crosswalk(snap, items, load_problems(), load_overrides(), strict_overrides=False)
    crosswalk["snapshot_content_sha256"] = snap["content_sha256"]
    for path, text in render_all(snap, items, crosswalk).items():
        if not path.exists() or path.read_text(encoding="utf-8").replace("\r\n", "\n") != text:
            errors.append(f"stale generated view: {path.relative_to(ROOT).as_posix()} (run --render)")
    if DOC_PROGRAM_DIR.exists():
        expected = {f"{p['slug']}.md" for p in snap["programs"] if p.get("mirrored")}
        extra = sorted(f.name for f in DOC_PROGRAM_DIR.glob("*.md") if f.name not in expected)
        if extra:
            errors.append(f"stray program views: {extra}")
    if HISTORY.exists():
        for n, line in enumerate(HISTORY.read_text(encoding="utf-8").splitlines(), 1):
            try:
                json.loads(line)
            except json.JSONDecodeError:
                errors.append(f"history.jsonl line {n} is not valid JSON")
        if HISTORY.stat().st_size >= A24_MAX_BYTES:
            errors.append(f"history.jsonl exceeds 5 MB A24 cap ({HISTORY.stat().st_size} bytes)")
    ext_root = ROOT / "data" / "external"
    if ext_root.exists():
        for path in ext_root.rglob("*"):
            if path.is_file() and path.stat().st_size >= A24_MAX_BYTES:
                errors.append(
                    f"{path.relative_to(ROOT).as_posix()} exceeds 5 MB A24 cap ({path.stat().st_size} bytes)"
                )
    if errors:
        print("EXTERNAL PROGRAMS CHECK FAILED:", file=sys.stderr)
        for e in errors:
            print(f"  - {e}", file=sys.stderr)
        return 1
    t = snap["totals"]
    sbk = t.get("solved_by_kind") or {}
    print(
        f"OK: full external program mirror verified offline — {t['programs']} programs, {t['sum_card_targets']:,} targets, "
        f"{t['mirrored_items']:,} mirrored items ({len(expected_shards)} shards, all <5 MB), "
        f"solved_by_kind=({format_solved_by_kind(sbk)}), crosswalk {crosswalk['summary']['problems_with_matches']}/"
        f"{crosswalk['summary']['atlas_problems']} (content {snap['content_sha256'][:16]}, last change {snap['last_changed_utc']})."
    )
    return 0


def main() -> int:
    try:
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")  # type: ignore[union-attr]
    except Exception:
        pass
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    g = ap.add_mutually_exclusive_group()
    g.add_argument("--check", action="store_true", help="offline integrity + shard size + freshness check (no network)")
    g.add_argument("--render", action="store_true", help="offline re-render of views from the committed snapshot")
    ap.add_argument("--allow-shrink", action="store_true", help="permit >20%% drop in mirrored items (manual review)")
    args = ap.parse_args()
    if args.check:
        return cmd_check()
    if args.render:
        snap, items = load_snapshot()
        rendered = render_views(snap, items)
        print(f"Re-rendered {len(rendered)} views from snapshot {snap['content_sha256'][:16]}.")
        return 0
    return cmd_sync(args.allow_shrink)


if __name__ == "__main__":
    raise SystemExit(main())
