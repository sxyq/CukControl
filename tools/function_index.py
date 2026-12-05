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


def swift_signature(lines, start, end):
    parts = []
    parens = brackets = comment_depth = 0
    string_end = None
    raw_string = escaped = False
    for line in lines[start - 1:end]:
        i = 0
        while i < len(line):
            if comment_depth:
                if line.startswith("/*", i):
                    comment_depth += 1
                    i += 2
                elif line.startswith("*/", i):
                    comment_depth -= 1
                    i += 2
                else:
                    i += 1
                continue
            if string_end:
                if line.startswith(string_end, i) and (raw_string or not escaped):
                    parts.append(string_end)
                    i += len(string_end)
                    string_end = None
                    escaped = False
                    continue
                char = line[i]
                parts.append(char)
                if not raw_string:
                    if escaped:
                        escaped = False
                    elif char == "\\":
                        escaped = True
                i += 1
                continue
            if line.startswith("//", i):
                break
            if line.startswith("/*", i):
                comment_depth = 1
                i += 2
                continue
            quote = i
            while quote < len(line) and line[quote] == "#":
                quote += 1
            if quote < len(line) and line[quote] == '"':
                hashes = quote - i
                width = 3 if line.startswith('"""', quote) else 1
                parts.append("#" * hashes + '"' * width)
                string_end = '"' * width + "#" * hashes
                raw_string = hashes > 0
                escaped = False
                i = quote + width
                continue
            char = line[i]
            if char == "(":
                parens += 1
            elif char == ")":
                parens -= 1
            elif char == "[":
                brackets += 1
            elif char == "]":
                brackets -= 1
            elif char == "{" and parens == 0 and brackets == 0:
                return re.sub(r"\s+", " ", "".join(parts)).strip()
            parts.append(char)
            i += 1
        parts.append(" ")
    return re.sub(r"\s+", " ", "".join(parts)).strip()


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


def supplemental_rows():
    if not OUTPUT.exists():
        return []
    rows = []
    source = {}
    kinds = {"init", "deinit", "subscript", "observer", "setter"}
    with OUTPUT.open(encoding="utf-8-sig", newline="") as stream:
        for row in csv.DictReader(stream):
            if row["kind"] not in kinds:
                continue
            file = row["file"]
            if file not in source:
                source[file] = (ROOT / file).read_text(encoding="utf-8").splitlines()
            lines = source[file]
            signature = row["signature"]
            matches = [] if row["kind"] == "observer" else [
                line + 1 for line in range(len(lines))
                if (lines[line].strip().startswith("set {") if row["kind"] == "setter"
                    else swift_signature(lines, line + 1, min(line + 40, len(lines))) == signature)
            ]
            previous_line = int(row["line"]) if row["line"].isdigit() else 0
            row["line"] = str(min(matches, key=lambda line: abs(line - previous_line))) if matches else (
                str(previous_line) if row["kind"] == "observer" else ""
            )
            row["end_line"] = ""
            row["span_lines"] = ""
            rows.append(row)
    return rows


def main():
    refs = requirement_refs()
    supplemental = supplemental_rows()
    with sqlite3.connect(f"{DATABASE.as_uri()}?mode=ro&immutable=1", uri=True) as db:
        rows = db.execute(
            """SELECT kind, name, qualified_name, file_path, start_line, end_line
               FROM nodes
               WHERE language = 'swift' AND kind IN ('method', 'function', 'property')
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

    source = {}
    fields = ["module", "file", "owner", "kind", "name", "qualified_name", "signature", "accessors",
              "line", "end_line", "span_lines", "requirement_ids", "mapping_doc"]
    mapped = 0
    with OUTPUT.open("w", encoding="utf-8-sig", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=fields, lineterminator="\n")
        writer.writeheader()
        for i, (kind, name, qualified, file, start, end) in enumerate(rows):
            owner = qualified.rsplit("::", 1)[0] if "::" in qualified else "-"
            requirements = sorted(requirements_by_row[i])
            mapped += bool(requirements)
            if file not in source:
                source[file] = (ROOT / file).read_text(encoding="utf-8").splitlines()
            signature = swift_signature(source[file], start, end)
            accessors = ["get"] if kind == "property" else []
            if kind == "property":
                accessors = ["get"]
                signature += " { " + " ".join(accessors) + " }"
            writer.writerow({
                "module": file.split("/")[2],
                "file": file,
                "owner": owner,
                "kind": kind,
                "name": name,
                "qualified_name": qualified,
                "signature": signature,
                "accessors": "|".join(accessors),
                "line": start,
                "end_line": end,
                "span_lines": end - start + 1,
                "requirement_ids": ";".join(requirements),
                "mapping_doc": "docs/implementation/requirements-to-code.md" if requirements else "",
            })
        writer.writerows(supplemental)
    print(f"{len(rows) + len(supplemental)} Swift members indexed; {mapped} mapped to requirements")


if __name__ == "__main__":
    main()
