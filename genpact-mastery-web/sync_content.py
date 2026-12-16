#!/usr/bin/env python3
"""Syncs Genpact_Analyst_Mastery_Guide markdowns & practice assets into Astro."""

import re
import shutil
from pathlib import Path

ROOT = Path("/home/dividh/learning/genpact")
SRC_GUIDE = ROOT / "Genpact_Analyst_Mastery_Guide"
WEB_ROOT = ROOT / "genpact-mastery-web"
CONTENT_DIR = WEB_ROOT / "src/content/modules"
PUBLIC_ASSETS = WEB_ROOT / "public/practice_assets"

META = [
    ("00_INDEX_AND_STUDY_PLAN.md", "00-index", "00", "Index, Role Matrix & Study Plan", "Core", 12, "POS vs. CIP comparison, 7-day & 48-hour plans, NovaTech reference card, and topic jump map.", None, "01-domain"),
    ("01_Domain_and_Lifecycles.md", "01-domain", "01", "Commercial Operations & Domain Mastery", "POS", 35, "Manufacturer-Distributor-Buyer flows, POS/CIP lifecycles, 6-step Data Conditioning, Rebates, Chargebacks, Clawbacks, MDM & 3-Way Match.", "00-index", "02-excel"),
    ("02_Excel_Mastery.md", "02-excel", "02", "Microsoft Excel Mastery", "Analytics", 30, "Data cleaning toolkit, VLOOKUP/XLOOKUP/INDEX-MATCH, 2/3-way recon grids, IFS/SUMIFS/SUMPRODUCT, Pivots & 10 Trap Qs.", "01-domain", "03-sql"),
    ("03_SQL_Mastery.md", "03-sql", "03", "SQL Mastery (PostgreSQL)", "Analytics", 35, "5-table NovaTech DDL, Join Fan-Out Trap, 16 progressive queries (WHERE/HAVING, Recon Joins, CASE, CTEs, Window Functions).", "02-excel", "04-powerbi"),
    ("04_PowerBI_and_KPIs.md", "04-powerbi", "04", "Power BI, DAX & Executive KPIs", "Analytics", 25, "Star vs. Snowflake schema, Row vs. Filter Context, SUMX/DIVIDE/CALCULATE/Time Intelligence, 5-KPI dictionary & Governance.", "03-sql", "05-enterprise"),
    ("05_Enterprise_Tools_and_Automation.md", "05-enterprise", "05", "Enterprise Ecosystem & Automation", "CIP", 20, "Salesforce CRM -> SAP ERP -> Excel/SQL -> Power BI -> VBA/Power Automate/Power Apps & your n8n/API bridge.", "04-powerbi", "06-scenarios"),
    ("06_Scenarios_RCA_and_Interview_Prep.md", "06-scenarios", "06", "Case Scenarios, RCA & Resume Defense", "Interview", 35, "5-Whys & Fishbone RCA, 10 exception scenarios, STAR defenses for 3 resume projects + Rannlab internship, and HR fitment.", "05-enterprise", "07-cheatsheet"),
    ("07_Quick_Revision_Cheatsheet_and_Mock_Test.md", "07-cheatsheet", "07", "Quick Revision Cheatsheet & Mock Test", "Interview", 30, "1-page rapid-fire cheatsheet + 25-question timed OA & interview simulation with complete 100-pt answer key.", "06-scenarios", None),
]

BASE = "/genpact-learner"
LINK_MAP = {fname: f"{BASE}/modules/{slug}" for fname, slug, *_ in META}


def rewrite_links(text: str) -> str:
    for fname, route in LINK_MAP.items():
        text = text.replace(f"./{fname}", route)
        text = text.replace(f"({fname})", f"({route})")
    text = text.replace("./practice_assets/", f"{BASE}/practice_assets/")
    text = text.replace("./STUDY_COMPANION.html", f"{BASE}/playground/rebate-simulator")
    # Strip redundant top/bottom Navigation lines since Astro layout provides sticky prev/next & sidebar
    lines = [
        ln for ln in text.splitlines()
        if not ln.strip().startswith("> **Navigation:**") and not ln.strip().startswith("**Navigation:**")
    ]
    return "\n".join(lines).strip() + "\n"


def main() -> None:
    CONTENT_DIR.mkdir(parents=True, exist_ok=True)
    PUBLIC_ASSETS.mkdir(parents=True, exist_ok=True)

    for fname, slug, num, title, track, mins, summary, prev_s, next_s in META:
        raw = (SRC_GUIDE / fname).read_text(encoding="utf-8")
        cleaned = rewrite_links(raw)
        prev_yaml = f'"{prev_s}"' if prev_s else "null"
        next_yaml = f'"{next_s}"' if next_s else "null"
        fm = (
            f'---\n'
            f'title: "{title}"\n'
            f'moduleNumber: "{num}"\n'
            f'track: "{track}"\n'
            f'readingMinutes: {mins}\n'
            f'summary: "{summary}"\n'
            f'prevSlug: {prev_yaml}\n'
            f'nextSlug: {next_yaml}\n'
            f'---\n\n'
        )
        (CONTENT_DIR / f"{slug}.md").write_text(fm + cleaned, encoding="utf-8")
        print(f"Synced {slug}.md")

    for asset in (SRC_GUIDE / "practice_assets").glob("*"):
        shutil.copy2(asset, PUBLIC_ASSETS / asset.name)
        print(f"Copied asset {asset.name}")


if __name__ == "__main__":
    main()
