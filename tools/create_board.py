#!/usr/bin/env python3
"""docs/ROADMAP.md -> GitHub labels, milestones, issues and a Project (v2) board.

Usage:
    python3 tools/create_board.py --dry-run
    python3 tools/create_board.py --repo sah575/Shooter --owner sah575 --title "Particle Up"

Requires an authenticated `gh` CLI with the `project` scope.
Idempotent-ish: existing labels/milestones are reused, issues whose title already
exists (by [ID] prefix) are skipped.
"""
import argparse
import json
import re
import subprocess
import sys
from pathlib import Path

ROADMAP = Path(__file__).resolve().parent.parent / "docs" / "ROADMAP.md"
LINE = re.compile(r"^- \[( |x)\] \[(?P<id>[A-Z0-9-]+)\] (?P<title>[^|]+)\|(?P<labels>[^|]*)\|(?P<body>.*)$")

LABEL_COLORS = {
    "bug": "d73a4a", "infra": "0e8a16", "ci": "1d76db", "net": "5319e7", "art": "fbca04",
    "combat": "b60205", "gameplay": "0052cc", "content": "c5def5", "refactor": "bfd4f2",
    "cleanup": "ededed", "test": "c2e0c6", "level": "d4c5f9", "juice": "f9d0c4",
    "ui": "fef2c0", "vfx": "ffd8b1", "ai": "e99695", "input": "bfdadc", "tech": "cccccc",
    "audio": "a2eeef", "release": "006b75",
}


def gh(*args, capture=True):
    r = subprocess.run(["gh", *args], text=True, capture_output=capture)
    if r.returncode != 0:
        raise SystemExit(f"gh {' '.join(args)} failed:\n{r.stderr}")
    return r.stdout


def parse():
    items, milestone = [], None
    for raw in ROADMAP.read_text(encoding="utf-8").splitlines():
        if raw.startswith("## "):
            milestone = raw[3:].strip()
            continue
        m = LINE.match(raw)
        if m and milestone:
            items.append({
                "id": m["id"], "title": m["title"].strip(), "milestone": milestone,
                "labels": [l.strip() for l in m["labels"].split(",") if l.strip()],
                "body": m["body"].strip(), "done": m.group(1) == "x",
            })
    return items


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--repo", default="sah575/Shooter")
    ap.add_argument("--owner", default="sah575")
    ap.add_argument("--title", default="Particle Up")
    ap.add_argument("--dry-run", action="store_true")
    a = ap.parse_args()

    items = parse()
    if a.dry_run:
        for i in items:
            print(f"{i['milestone']:<35} [{i['id']}] {i['title']}  {i['labels']}")
        print(f"\n{len(items)} items")
        return

    # labels
    existing = {l["name"] for l in json.loads(gh("label", "list", "-R", a.repo, "--limit", "200", "--json", "name"))}
    for name in sorted({l for i in items for l in i["labels"]} - existing):
        gh("label", "create", name, "-R", a.repo, "--color", LABEL_COLORS.get(name, "cccccc"))

    # milestones
    ms = json.loads(gh("api", f"repos/{a.repo}/milestones?state=all&per_page=100"))
    have = {m["title"] for m in ms}
    for title in dict.fromkeys(i["milestone"] for i in items):
        if title not in have:
            gh("api", f"repos/{a.repo}/milestones", "-f", f"title={title}")

    # project
    projects = json.loads(gh("project", "list", "--owner", a.owner, "--format", "json"))["projects"]
    proj = next((p for p in projects if p["title"] == a.title), None)
    if not proj:
        proj = json.loads(gh("project", "create", "--owner", a.owner, "--title", a.title, "--format", "json"))
        gh("project", "link", str(proj["number"]), "--owner", a.owner, "--repo", a.repo)
    num = str(proj["number"])

    # issues
    issues = json.loads(gh("issue", "list", "-R", a.repo, "--state", "all", "--limit", "500", "--json", "title"))
    have_titles = {i["title"] for i in issues}
    for i in items:
        title = f"[{i['id']}] {i['title']}"
        if title in have_titles:
            continue
        args = ["issue", "create", "-R", a.repo, "--title", title, "--body", i["body"] or "-",
                "--milestone", i["milestone"]]
        for l in i["labels"]:
            args += ["--label", l]
        url = gh(*args).strip()
        gh("project", "item-add", num, "--owner", a.owner, "--url", url)
        if i["done"]:
            gh("issue", "close", url, "--reason", "completed", "--comment", f"Tamamlandı: {i['body']}")
        print("created", title, "(done)" if i["done"] else "")

    print(f"Board: https://github.com/users/{a.owner}/projects/{num}")


if __name__ == "__main__":
    sys.exit(main())
