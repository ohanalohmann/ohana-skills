#!/usr/bin/env python3
"""
PM Archive — move resolved risks and old decisions to _pm/archive/{YYYY-QX}/.

Uso:
    python3 archive.py PROJECT_PATH [--dry-run]
    python3 archive.py --all [--dry-run]

Exemplos:
    python3 archive.py ~/Documents/Clients/Fazenda-Guanabara
    python3 archive.py --all --dry-run
"""
import argparse
import datetime as dt
import re
import sys
from pathlib import Path

PROJECT_ALIASES = {
    "fg": Path.home() / "Documents/Clients/Fazenda-Guanabara",
    "fazenda": Path.home() / "Documents/Clients/Fazenda-Guanabara",
    "fazenda-guanabara": Path.home() / "Documents/Clients/Fazenda-Guanabara",
    "sossiety": Path.home() / "Documents/Clients/sOSSiety",
    "linkfin": Path.home() / "Documents/Clients/LinkFin",
    "trukkit": Path.home() / "Documents/Clients/Trukkit",
}

RESOLVED_KEYWORDS = ["resolved", "mitigated"]
DECISION_AGE_MONTHS = 6


def current_quarter(today=None):
    today = today or dt.date.today()
    q = (today.month - 1) // 3 + 1
    return f"{today.year}-Q{q}"


def parse_sections(md_text):
    """Split markdown by ## headings. Returns list of (title, body, start_line, end_line)."""
    lines = md_text.split("\n")
    sections = []
    current_title = None
    current_start = None
    current_body = []
    pre_content = []
    for i, line in enumerate(lines):
        if line.startswith("## "):
            if current_title is not None:
                sections.append({
                    "title": current_title,
                    "body": "\n".join(current_body).rstrip(),
                    "start": current_start,
                    "end": i,
                })
            else:
                pre_content = current_body[:]
            current_title = line[3:].strip()
            current_start = i
            current_body = []
        elif current_title is not None:
            current_body.append(line)
        else:
            current_body.append(line)
    if current_title is not None:
        sections.append({
            "title": current_title,
            "body": "\n".join(current_body).rstrip(),
            "start": current_start,
            "end": len(lines),
        })
    else:
        pre_content = current_body
    return "\n".join(pre_content), sections


def render_section(section):
    """Re-render a section back to markdown."""
    return f"## {section['title']}\n{section['body']}"


def is_risk_resolved(section):
    """Check if a risk section is resolved."""
    m = re.search(r"\*\*Status:\*\*\s*(.+?)(?:\n|$)", section["body"])
    if not m:
        return False
    status = m.group(1).strip().lower()
    return any(kw in status for kw in RESOLVED_KEYWORDS)


def decision_age_months(section, today=None):
    """Return age of decision in months. Returns None if no date in title."""
    today = today or dt.date.today()
    m = re.match(r"(\d{4})-(\d{2})-(\d{2}):", section["title"])
    if not m:
        return None
    try:
        d = dt.date(int(m.group(1)), int(m.group(2)), int(m.group(3)))
    except ValueError:
        return None
    diff_days = (today - d).days
    return diff_days / 30.0


def append_to_archive(archive_path, sections, closed_today, kind):
    """Append sections to archive file. Create file if needed."""
    archive_path.parent.mkdir(parents=True, exist_ok=True)
    existing_titles = set()
    if archive_path.exists():
        existing_text = archive_path.read_text(encoding="utf-8")
        _, existing_sections = parse_sections(existing_text)
        existing_titles = {s["title"] for s in existing_sections}
    else:
        existing_text = f"# Archived {kind} — {archive_path.parent.name}\n\n"

    to_append = []
    skipped = []
    for sec in sections:
        if sec["title"] in existing_titles:
            skipped.append(sec["title"])
            continue
        body_with_closed = f"Closed: {closed_today}\n\n{sec['body']}"
        to_append.append(f"## {sec['title']}\n{body_with_closed}")

    if to_append:
        new_text = existing_text.rstrip() + "\n\n" + "\n\n---\n\n".join(to_append) + "\n"
        archive_path.write_text(new_text, encoding="utf-8")
    return len(to_append), skipped


def archive_project(project_path, dry_run=False):
    """Archive a single project. Returns dict with summary stats."""
    project_path = Path(project_path)
    pm = project_path / "_pm"
    if not pm.exists():
        print(f"⚠️  {project_path.name}: sem pasta _pm/, pulando")
        return None

    today_str = dt.date.today().isoformat()
    quarter = current_quarter()
    archive_dir = pm / "archive" / quarter

    stats = {"project": project_path.name, "quarter": quarter,
             "risks_moved": 0, "decisions_moved": 0,
             "risks_kept": 0, "decisions_kept": 0,
             "dry_run": dry_run}

    # ===== RISKS =====
    risks_file = pm / "00-risks.md"
    if risks_file.exists():
        text = risks_file.read_text(encoding="utf-8")
        pre, sections = parse_sections(text)
        to_archive = [s for s in sections if is_risk_resolved(s)]
        to_keep = [s for s in sections if not is_risk_resolved(s)]
        stats["risks_moved"] = len(to_archive)
        stats["risks_kept"] = len(to_keep)

        if to_archive and not dry_run:
            archive_path = archive_dir / "risks-resolved.md"
            count, skipped = append_to_archive(archive_path, to_archive, today_str, "Risks")
            # Rewrite risks file without archived items
            new_body = pre.rstrip() + "\n\n" + "\n\n---\n\n".join(render_section(s) for s in to_keep) + "\n"
            risks_file.write_text(new_body, encoding="utf-8")
            print(f"   ✅ {count} risks → {archive_path.relative_to(Path.home())}")
            if skipped:
                print(f"   (já no archive, pulados: {skipped})")
        elif to_archive:
            print(f"   [DRY-RUN] {len(to_archive)} risks seriam arquivados:")
            for s in to_archive: print(f"     - {s['title']}")

    # ===== DECISIONS =====
    dec_file = pm / "00-decisions.md"
    if dec_file.exists():
        text = dec_file.read_text(encoding="utf-8")
        pre, sections = parse_sections(text)
        to_archive = []
        to_keep = []
        for s in sections:
            age = decision_age_months(s)
            if age is not None and age > DECISION_AGE_MONTHS:
                to_archive.append(s)
            else:
                to_keep.append(s)
        stats["decisions_moved"] = len(to_archive)
        stats["decisions_kept"] = len(to_keep)

        if to_archive and not dry_run:
            archive_path = archive_dir / "decisions-old.md"
            count, skipped = append_to_archive(archive_path, to_archive, today_str, "Decisions")
            new_body = pre.rstrip() + "\n\n" + "\n\n---\n\n".join(render_section(s) for s in to_keep) + "\n"
            dec_file.write_text(new_body, encoding="utf-8")
            print(f"   ✅ {count} decisions → {archive_path.relative_to(Path.home())}")
            if skipped:
                print(f"   (já no archive, puladas: {skipped})")
        elif to_archive:
            print(f"   [DRY-RUN] {len(to_archive)} decisions seriam arquivadas:")
            for s in to_archive: print(f"     - {s['title']}")

    return stats


def main():
    parser = argparse.ArgumentParser(description="Archive resolved risks and old decisions.")
    parser.add_argument("project", nargs="?", help="Project alias or path (e.g., fg, sossiety, or full path)")
    parser.add_argument("--all", action="store_true", help="Process all configured projects")
    parser.add_argument("--dry-run", action="store_true", help="Preview without writing")
    args = parser.parse_args()

    if args.all:
        projects = list(set(PROJECT_ALIASES.values()))
    elif args.project:
        if args.project in PROJECT_ALIASES:
            projects = [PROJECT_ALIASES[args.project]]
        else:
            projects = [Path(args.project).expanduser()]
    else:
        parser.print_help()
        sys.exit(1)

    print(f"📂 Quarter atual: {current_quarter()}")
    print(f"   Critério risks: status contains {RESOLVED_KEYWORDS}")
    print(f"   Critério decisions: date > {DECISION_AGE_MONTHS} months ago")
    if args.dry_run:
        print(f"   🔍 DRY-RUN — nada será modificado\n")
    else:
        print()

    results = []
    for p in projects:
        print(f"\n=== {p.name} ===")
        stats = archive_project(p, dry_run=args.dry_run)
        if stats:
            results.append(stats)

    print("\n📊 Resumo:")
    for r in results:
        suffix = " (dry-run)" if r["dry_run"] else ""
        print(f"  {r['project']:25} risks: {r['risks_moved']} moved / {r['risks_kept']} kept · "
              f"decisions: {r['decisions_moved']} moved / {r['decisions_kept']} kept{suffix}")


if __name__ == "__main__":
    main()
