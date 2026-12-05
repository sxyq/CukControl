#!/usr/bin/env python3
"""Export the macOS Swift function inventory from the local CodeGraph index."""

import csv
import re
import sqlite3
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DATABASE = ROOT / ".codegraph" / "codegraph.db"
REQUIREMENTS = ROOT / "docs" / "implementation" / "requirements-to-code.md"
OUTPUT = ROOT / "docs" / "implementation" / "macos-function-index.csv"


def requirement_refs():
    refs = {}
    for line in REQUIREMENTS.read_text(encoding="utf-8").splitlines():
        cells = line.split("|")
        if len(cells) < 4:
            continue
        requirement = re.match(r"\s*(R-\d+)", cells[1])
        if not requirement:
            continue
        mac = cells[2]
        paths = list(re.finditer(r"`(mac/Sources/[^`]+\.swift)`", mac))
        for i, path in enumerate(paths):
            end = paths[i + 1].start() if i + 1 < len(paths) else len(mac)
            for symbol in re.findall(r"`([^`]+)`", mac[path.end():end]):
                name = symbol.rsplit(".", 1)[-1]
                if re.fullmatch(r"[A-Za-z_]\w*", name):
                    refs.setdefault((path.group(1), symbol), set()).add(requirement.group(1))
    return refs


def main():
    refs = requirement_refs()
    with sqlite3.connect(f"{DATABASE.as_uri()}?mode=ro&immutable=1", uri=True) as db:
        rows = db.execute(
            """SELECT kind, name, qualified_name, file_path, start_line, end_line
               FROM nodes
               WHERE language = 'swift' AND kind IN ('method', 'function')
                 AND file_path LIKE 'mac/Sources/%'
               ORDER BY file_path, start_line, qualified_name"""
        ).fetchall()

    requirements_by_row = [set() for _ in rows]
    for (file, symbol), requirements in refs.items():
        candidates = [i for i, row in enumerate(rows)
                      if row[3] == file and (
                          row[2].replace("::", ".").endswith(symbol)
                          if "." in symbol else row[1] == symbol)]
        if len(candidates) == 1:
            requirements_by_row[candidates[0]].update(requirements)

    fields = ["module", "file", "owner", "kind", "name", "qualified_name",
              "line", "end_line", "span_lines", "requirement_ids", "mapping_doc"]
    mapped = 0
    with OUTPUT.open("w", encoding="utf-8-sig", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=fields)
        writer.writeheader()
        for i, (kind, name, qualified, file, start, end) in enumerate(rows):
            owner = qualified.rsplit("::", 1)[0] if "::" in qualified else "-"
            requirements = sorted(requirements_by_row[i])
            mapped += bool(requirements)
            writer.writerow({
                "module": file.split("/")[2],
                "file": file,
                "owner": owner,
                "kind": kind,
                "name": name,
                "qualified_name": qualified,
                "line": start,
                "end_line": end,
                "span_lines": end - start + 1,
                "requirement_ids": ";".join(requirements),
                "mapping_doc": "docs/implementation/requirements-to-code.md" if requirements else "",
            })
    print(f"{len(rows)} Swift functions indexed; {mapped} mapped to requirements")


if __name__ == "__main__":
    main()
