#!/usr/bin/env python3
"""Generate source symbols and review candidates from CodeGraph and Swift AST."""

import csv
import argparse
import io
import re
import sqlite3
import subprocess
import time
from pathlib import Path
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parents[2]
DATABASE = ROOT / ".codegraph" / "codegraph.db"
IO_BLOCK = 1 << 20
REQUIREMENTS = ROOT / "docs" / "20-源码实现" / "需求与源码映射.md"
TABLES = ROOT / "docs" / "00-总览" / "数据表"
MACOS = TABLES / "macOS-符号清单.csv"
WINDOWS = TABLES / "Windows-符号清单.csv"
AUDIT = TABLES / "函数审阅台账.csv"
REQUIREMENT_DOC = "docs/10-需求/产品需求索引.md"
MAPPING_DOC = "docs/20-源码实现/需求与源码映射.md"
ARCHIVE = ROOT / "docs" / "90-历史归档" / "索引" / "macos-function-review-history.csv"
AUDIT_FIELDS = ["platform", "file", "owner", "kind", "name", "qualified_name", "signature",
                "implementation", "line", "end_line", "span_lines", "reviewed_revision", "status",
                "requirement_ids", "caller_evidence", "issue_id", "finding", "fix_commit",
                "test_evidence", "performance_risk", "verification", "remaining_risk"]
ARCHIVE_FIELDS = AUDIT_FIELDS + ["archive_status", "current_target", "archive_reason"]
REQ_MAP = TABLES / "需求与实现映射.csv"
MAC_DOCS = {
    f"R-{number:02d}": REQUIREMENT_DOC for number in range(1, 18)
}
SOURCE_DOCS = [
    ("macOS", "src/macos/Sources/CuktechCore", "CuktechCore", MAPPING_DOC, "R-02;R-03;R-05;R-08;R-10;R-11;R-15", "swift build --package-path src/macos", "src/macos/Tests/CuktechCoreTests"),
    ("macOS", "src/macos/Sources/CuktechBle", "CuktechBle", MAPPING_DOC, "R-03;R-05;R-06;R-07;R-08;R-09;R-11", "swift build --package-path src/macos", "src/macos/Tests/CuktechBleTests"),
    ("macOS", "src/macos/Sources/CuktechTray/App", "CuktechTray-App", MAPPING_DOC, "R-01;R-12;R-13;R-14;R-15", "swift build --package-path src/macos", ""),
    ("macOS", "src/macos/Sources/CuktechTray/Dashboard", "CuktechTray-Dashboard", MAPPING_DOC, "R-05;R-06;R-07;R-10;R-16", "swift build --package-path src/macos", ""),
    ("macOS", "src/macos/Sources/CuktechTray/Devices", "CuktechTray-Devices", MAPPING_DOC, "R-04;R-05;R-11", "swift build --package-path src/macos", ""),
    ("macOS", "src/macos/Sources/CuktechTray/Pairing", "CuktechTray-Pairing", MAPPING_DOC, "R-02;R-03;R-15", "swift build --package-path src/macos", ""),
    ("macOS", "src/macos/Sources/CuktechTray/Settings", "CuktechTray-Settings", MAPPING_DOC, "R-08;R-09;R-15", "swift build --package-path src/macos", ""),
    ("macOS", "src/macos/Sources/CuktechTray/Capture", "CuktechTray-Capture", MAPPING_DOC, "R-10;R-11;R-15", "swift build --package-path src/macos", "src/macos/Tests/CuktechCoreTests/CaptureTests.swift"),
    ("Windows", "src/windows/apps/NativeAot", "NativeAot", MAPPING_DOC, "R-01;R-04;R-05;R-06;R-07;R-08;R-09;R-10;R-12;R-13;R-14;R-15;R-17", ".\\build.ps1 -Aot", "tools/diagnostics/windows/check-ui.ps1"),
    ("Windows", "src/windows/libraries/TrayCore", "TrayCore", MAPPING_DOC, "R-04;R-05;R-06;R-07;R-08;R-09;R-10;R-11;R-13;R-14;R-15", ".\\build.ps1 -Aot", ""),
    ("Windows", "src/windows/libraries/CuktechLogin", "CuktechLogin", MAPPING_DOC, "R-02;R-15", ".\\build.ps1 -Aot", ""),
    ("Windows", "src/windows/libraries/CuktechMible", "CuktechMible", MAPPING_DOC, "R-03;R-05;R-06;R-07;R-08", ".\\build.ps1 -Aot", ""),
    ("Windows", "src/windows/platform", "Platform", MAPPING_DOC, "R-03;R-05;R-06;R-07;R-08", ".\\build.ps1 -Aot", ""),
    ("Windows", "src/windows/installers/Setup", "SetupInstaller", MAPPING_DOC, "R-12", ".\\build-setup.ps1", ""),
]


def write_csv(path, fields, rows):
    buffer = io.StringIO(newline="")
    writer = csv.DictWriter(buffer, fieldnames=fields, lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)
    data = b"\xef\xbb\xbf" + buffer.getvalue().encode("utf-8")
    started = time.monotonic()
    with path.open("wb") as stream:
        for offset in range(0, len(data), IO_BLOCK):
            chunk = data[offset:offset + IO_BLOCK]
            target = (offset + len(chunk)) / (8 * IO_BLOCK)
            delay = target - (time.monotonic() - started)
            if delay > 0:
                time.sleep(delay)
            stream.write(chunk)


def read_limited_text(path, encoding="utf-8"):
    data = bytearray()
    started = time.monotonic()
    with path.open("rb") as stream:
        while chunk := stream.read(IO_BLOCK):
            data.extend(chunk)
            target = len(data) / (16 * IO_BLOCK)
            delay = target - (time.monotonic() - started)
            if delay > 0:
                time.sleep(delay)
    return data.decode(encoding).replace("\r\n", "\n").replace("\r", "\n")


def preserve_indexed_revision(rows, path):
    fields = ("platform", "file", "owner", "kind", "name", "qualified_name", "signature", "implementation", "line", "end_line")
    if not path.exists():
        return
    previous = csv.DictReader(io.StringIO(read_limited_text(path, "utf-8-sig"), newline=""))
    revisions = {tuple(str(row[field]) for field in fields): row["indexed_revision"] for row in previous}
    for row in rows:
        revision = revisions.get(tuple(str(row[field]) for field in fields))
        if revision:
            row["indexed_revision"] = revision


def source_lines(path, cache):
    if path not in cache:
        cache[path] = read_limited_text(ROOT / path).splitlines()
    return cache[path]


_revision_lines = {}
_working_source_lines = {}
_revision_read_started = time.monotonic()
_revision_read_bytes = 0


def source_identity(row, revision):
    if row.get("_source_context") is not None:
        return row["_source_context"], "", re.search(r"closure@\d+:(\d+)", row["name"]).group(1) if re.search(r"closure@\d+:(\d+)", row["name"]) else ""
    path = canonical_file(row["file"])
    if revision == "WORKTREE":
        lines = source_lines(path, _working_source_lines)
    else:
        key = (revision, path)
        if key not in _revision_lines:
            process = subprocess.Popen(["git", "show", f"{revision}:{path}"], cwd=ROOT,
                                       stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
            data = bytearray()
            global _revision_read_bytes
            while True:
                chunk = process.stdout.read(IO_BLOCK)
                if not chunk:
                    break
                data.extend(chunk)
                _revision_read_bytes += len(chunk)
                delay = _revision_read_bytes / (16 * IO_BLOCK) - (time.monotonic() - _revision_read_started)
                if delay > 0:
                    time.sleep(delay)
            process.stdout.close()
            _revision_lines[key] = data.decode("utf-8").splitlines() if process.wait() == 0 else None
        lines = _revision_lines[key]
    if lines is None:
        return "", ""
    first = int(row["line"]) - 1
    last = int(row["end_line"])
    body = "\n".join(line.strip() for line in lines[first:last])
    context = "\n".join(line.strip() for line in lines[max(0, first - 1):first] + lines[last:last + 1])
    column = re.search(r"closure@\d+:(\d+)", row["name"])
    return body, context, column.group(1) if column else ""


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


def swift_ast(path, cache):
    lines = source_lines(path, cache)
    source = list(lines)
    # Parse platform-only bodies even when the local Swift frontend cannot import CoreBluetooth.
    if source and source[0].strip() in ("#if os(macOS)", "#if canImport(CoreBluetooth)") and source[-1].strip() == "#endif":
        source[0] = ""
        source[-1] = ""
    variants = [source]
    if any(line.strip() == "#if DEBUG" for line in source):
        # Retain both DEBUG branches; Swift's parser dump omits the inactive source branch.
        variants.append(["" if line.strip() in ("#if DEBUG", "#else", "#endif") else line for line in source])
    ast = []
    range_pattern = re.compile(r"range=\[<stdin>:(\d+):(\d+) - line:(\d+):(\d+)\]")
    for variant in variants:
        result = subprocess.run(
            ["swiftc", "-frontend", "-dump-parse", "-"], input="\n".join(variant) + "\n",
            text=True, capture_output=True, check=True,
        )
        stack = []
        for line in (result.stdout + result.stderr).splitlines():
            stripped = line.lstrip()
            if not stripped.startswith("("):
                continue
            indent = len(line) - len(line.lstrip())
            while stack and stack[-1]["indent"] >= indent:
                stack.pop()
            kind_match = re.match(r"\(([^\s()]+)", stripped)
            if not kind_match:
                continue
            kind = kind_match.group(1)
            parent = stack[-1] if stack else None
            location = range_pattern.search(line)
            node = None
            name = ""
            quoted = re.search(r'"([^"\n]+)"', line)
            if kind == "func_decl" and quoted:
                name = quoted.group(1).split("(", 1)[0]
            elif kind == "constructor_decl":
                name = "init"
            elif kind == "destructor_decl":
                name = "deinit"
            elif kind == "subscript_decl":
                name = "subscript"
            elif kind == "accessor_decl":
                accessor = re.search(r"\b(get|set|willSet|didSet)\s+for=\"([^\"]+)\"", line)
                if accessor:
                    name = accessor.group(1)
                    quoted = None
            if kind == "closure_expr":
                name = ""
                node = {"kind": kind, "name": name, "line": 0, "column": 0, "end_line": 0,
                        "end_column": 0, "body": False, "parameters": [], "property": ""}
            elif kind in ("func_decl", "constructor_decl", "destructor_decl", "subscript_decl", "accessor_decl") and name and location:
                start_line, start_column, end_line, end_column = map(int, location.groups())
                node = {"kind": kind, "name": name, "line": start_line, "column": start_column,
                        "end_line": end_line, "end_column": end_column, "body": False,
                        "parameters": [], "property": accessor.group(2) if kind == "accessor_decl" and accessor else ""}
                ast.append(node)
            elif kind == "brace_stmt" and parent and parent.get("node"):
                parent["node"]["body"] = True
                if parent["kind"] == "closure_expr":
                    brace_location = range_pattern.search(line)
                    if brace_location:
                        start_line, start_column, end_line, end_column = map(int, brace_location.groups())
                        parent["node"].update(line=start_line, column=start_column, end_line=end_line,
                                              end_column=end_column, name=f"closure@{start_line}:{start_column}")
                        ast.append(parent["node"])
            elif kind == "parameter":
                parameter = re.search(r'\(parameter "([^"]+)"', line)
                scope = next((frame for frame in reversed(stack) if frame["kind"] in
                              ("func_decl", "constructor_decl", "destructor_decl", "subscript_decl", "accessor_decl", "closure_expr")), None)
                if parameter and scope and scope["kind"] == "closure_expr" and scope.get("node"):
                    scope["node"]["parameters"].append(parameter.group(1))
            stack.append({"indent": indent, "kind": kind, "node": node})
    unique = {}
    for item in ast:
        unique[(item["kind"], item["name"], item["line"], item["column"], item["end_line"], item["end_column"])] = item
    return list(unique.values())


def requirement_refs():
    refs = []
    path_pattern = re.compile(r"`((?:src/macos/Sources|src/windows)/[^`]+)`")
    for line in read_limited_text(REQUIREMENTS).splitlines():
        cells = line.split("|")
        if len(cells) < 4:
            continue
        requirement = re.match(r"\s*(R-\d+)", cells[1])
        if not requirement:
            continue
        body = cells[2] + " " + cells[3]
        paths = list(path_pattern.finditer(body))
        for i, path in enumerate(paths):
            end = paths[i + 1].start() if i + 1 < len(paths) else len(body)
            current_file = path.group(1)
            for symbol in re.findall(r"`([^`]+)`", body[path.end():end]):
                if symbol.endswith((".swift", ".cs")):
                    current_file = symbol if symbol.startswith("src/") else (Path(current_file).parent / symbol).as_posix()
                else:
                    refs.append({"requirement_id": requirement.group(1), "file": current_file,
                                 "symbol": symbol, "requirement_doc": MAC_DOCS[requirement.group(1)]})
    return refs


def module_doc_for_file(file):
    module = next((item for item in sorted(SOURCE_DOCS, key=lambda item: len(item[1]), reverse=True)
                   if file.startswith(item[1] + "/")), None)
    if module:
        return module[3]
    return MAPPING_DOC if file.startswith("src/macos/Sources/CuktechTray/") else ""


def row_matches(row, symbol):
    name = re.sub(r"\(.*", "", symbol.rsplit(".", 1)[-1])
    return row["name"] == name or row["qualified_name"].endswith(symbol.replace(".", "::"))


def codegraph_rows(db, language, path_clause, params):
    query = f"""SELECT kind,name,qualified_name,file_path,start_line,end_line,signature,is_abstract
                 FROM nodes WHERE language=? AND ({path_clause})
                   AND kind IN ('method','function','property','field','constant')
                 ORDER BY file_path,start_line,qualified_name"""
    return db.execute(query, (language, *params)).fetchall()


def load_ledger():
    if not AUDIT.exists():
        return []
    with AUDIT.open(encoding="utf-8-sig", newline="") as stream:
        return list(csv.DictReader(stream))


def canonical_file(path):
    return path.replace("mac/Sources/", "src/macos/Sources/")


def ledger_key(row):
    return (row["platform"], canonical_file(row["file"]), row["kind"], row["qualified_name"],
            row["signature"], str(row["line"]), str(row["end_line"]))


def logical_ledger_key(row):
    qualified_name = row["qualified_name"]
    if row["kind"] == "closure":
        qualified_name = re.sub(r"closure@\d+:\d+", "closure", qualified_name)
    return (row["platform"], canonical_file(row["file"]), row["kind"], qualified_name)


def match_previous(row, old_ledger, used_old, current_rows):
    key = ledger_key(row)
    exact = old_ledger.get(key)
    if exact is not None and key not in used_old and exact.get("status") not in ("STALE", "DELETED"):
        return key, exact
    logical_current = [current for current in current_rows
                       if logical_ledger_key(current) == logical_ledger_key(row)]
    current_signatures = [current for current in logical_current if current["signature"] == row["signature"]]
    matches = [(old_key, old_row) for old_key, old_row in old_ledger.items()
               if old_key not in used_old and old_row.get("status") not in ("STALE", "DELETED")
               and logical_ledger_key(old_row) == logical_ledger_key(row)]
    signature_matches = [(old_key, old_row) for old_key, old_row in matches
                         if old_row["signature"] == row["signature"]]
    if len(signature_matches) == 1 and len(current_signatures) == 1:
        return signature_matches[0]
    if signature_matches:
        if row["kind"] != "closure":
            return None, {}
        current_identity = source_identity(row, "WORKTREE")
        if current_identity[0]:
            current_bodies = [current for current in current_signatures
                              if source_identity(current, "WORKTREE")[0] == current_identity[0]]
            old_bodies = [(old_key, old_row) for old_key, old_row in signature_matches
                          if source_identity(old_row, "HEAD")[0] == current_identity[0]]
            if len(current_bodies) == 1 and len(old_bodies) == 1:
                return old_bodies[0]
            current_context = [current for current in current_signatures
                               if source_identity(current, "WORKTREE") == current_identity]
            old_context = [(old_key, old_row) for old_key, old_row in signature_matches
                           if source_identity(old_row, "HEAD") == current_identity]
            if len(current_context) == 1 and len(old_context) == 1:
                return old_context[0]
        return None, {}
    if len(current_signatures) != 1:
        return None, {}
    if not signature_matches and len(matches) == 1 and len(logical_current) == 1:
        return matches[0]
    return None, {}


def checked_review_status(status, revision, span, source_changes, worktree_changes):
    if status in ("NOT_REVIEWED", "DECLARATION", "DELETED"):
        return status
    if not revision or revision.endswith("+working-tree") or source_changes is None or worktree_changes is None:
        return "NEEDS_VERIFICATION"
    if any(start <= span[1] and end >= span[0]
           for start, end in source_changes + worktree_changes):
        return "STALE"
    return status


def append_verification_note(existing, reason):
    notes = []
    seen = False
    for note in existing.split("; ") if existing else []:
        if note == reason:
            if seen:
                continue
            seen = True
        notes.append(note)
    if not seen:
        notes.append(reason)
    return "; ".join(notes)


def archive_entry(previous, current_rows):
    result = {field: previous.get(field, "") for field in AUDIT_FIELDS}
    logical = [row for row in current_rows if logical_ledger_key(row) == logical_ledger_key(previous)]
    signatures = [row for row in logical if row["signature"] == previous["signature"]]
    def target_ref(row):
        return f"{row['file']}#{row['qualified_name']} [{row['signature']}]"

    if previous.get("status") == "DELETED":
        disposition, target = "DELETED", ""
        reason = "旧台账已标记 DELETED；保留原始记录，不进入当前实现统计。"
    elif previous.get("reviewed_revision", "").endswith("+working-tree"):
        disposition = "UNRECOVERABLE_HISTORY"
        target = ""
        reason = "审阅版本引用未提交工作树，但该源码快照未保存；不能用父提交替代审阅版本。"
    elif len(signatures) == 1:
        disposition, target = "MAPPED_SIGNATURE_NO_STATE_TRANSFER", target_ref(signatures[0])
        reason = "同文件、同种类、同限定逻辑名称中签名唯一；只保留身份关联，不继承旧审阅状态。"
    elif not signatures and len(logical) == 1:
        disposition, target = "POSSIBLE_TARGET_NO_STATE_TRANSFER", target_ref(logical[0])
        reason = "同限定逻辑名称仅有一个当前候选，但签名变化；仅记录候选关联，不继承旧审阅状态。"
    else:
        disposition, target = "UNRESOLVED_HISTORY", ""
        target = "; ".join(target_ref(row) for row in logical)
        reason = (f"当前同限定逻辑身份有{len(logical)}个候选、{len(signatures)}个签名候选；"
                  "保留全部候选，不按行号或相同正文猜配，也不继承审阅状态。"
                  if logical else "当前同限定逻辑身份无候选；保留原始历史记录，不继承审阅状态。")
    result.update(archive_status=disposition, current_target=target, archive_reason=reason)
    return result


def append_archive(rows, path=ARCHIVE):
    if not rows:
        return 0
    path.parent.mkdir(parents=True, exist_ok=True)
    existing = []
    if path.exists():
        with path.open(encoding="utf-8-sig", newline="") as stream:
            existing = list(csv.DictReader(stream))
    known = {tuple(row.get(field, "") for field in AUDIT_FIELDS) for row in existing}
    added = 0
    for row in rows:
        key = tuple(row.get(field, "") for field in AUDIT_FIELDS)
        if key not in known:
            existing.append(row)
            known.add(key)
            added += 1
    write_csv(path, ARCHIVE_FIELDS, sorted(existing,
              key=lambda row: (row["platform"], row["file"], int(row["line"] or 0), row["qualified_name"])))
    return added


def changed_ranges(revision, file):
    revision = revision.removesuffix("+working-tree")
    result = subprocess.run(["git", "diff", "--unified=0", revision, "--", file],
                            cwd=ROOT, text=True, capture_output=True, check=False)
    if result.returncode:
        return None
    ranges = []
    for line in result.stdout.splitlines():
        match = re.match(r"@@ -\d+(?:,\d+)? \+(\d+)(?:,(\d+))? @@", line)
        if match:
            start, count = int(match.group(1)), int(match.group(2) or 1)
            ranges.append((start, start + max(count, 1) - 1))
    return ranges


def cached_changed_ranges(cache, revision, file):
    key = (revision, file)
    if key not in cache:
        cache[key] = changed_ranges(revision, file)
    return cache[key]


def caller_dependency_changed(row, revision, callers_by_target, file_ranges):
    target = (canonical_file(row["file"]), row["kind"], row["qualified_name"],
              int(row["line"]), int(row["end_line"]))
    for file, start, end in callers_by_target.get(target, ()):
        for source_revision in (revision, "HEAD"):
            changes = cached_changed_ranges(file_ranges, source_revision, file)
            if changes is None:
                return None
            if any(left <= end and right >= start for left, right in changes):
                return True
    return False


def exact_path_exists(path):
    current = ROOT
    for part in path.parts:
        if part in ("", "."):
            continue
        if part == "..":
            current = current.parent
            continue
        if not current.is_dir():
            return False
        match = next((entry for entry in current.iterdir() if entry.name == part), None)
        if match is None:
            return False
        current = match
    return current.exists()


def mask_markdown_code(content):
    result = []
    fence = None
    width = 0
    for line in content.splitlines(keepends=True):
        if fence:
            closing = re.match(r"^\s*(`+|~+)\s*(?:\r?\n)?$", line)
            result.append("".join("\n" if char == "\n" else " " for char in line))
            if closing and closing.group(1)[0] == fence and len(closing.group(1)) >= width:
                fence = None
            continue
        opening = re.match(r"^\s*(`{3,}|~{3,})", line)
        if opening:
            fence = opening.group(1)[0]
            width = len(opening.group(1))
            result.append("".join("\n" if char == "\n" else " " for char in line))
            continue
        result.append(re.sub(r"(`+).*?\1", lambda match: "".join(
            "\n" if char == "\n" else " " for char in match.group()), line))
    return "".join(result)


def check_markdown_links():
    listing = subprocess.run(
        ["git", "-c", "core.quotePath=false", "ls-files", "--cached", "--others", "--exclude-standard", "--", "*.md"],
        cwd=ROOT, text=True, capture_output=True, check=True,
    )
    inline = re.compile(r"!?\[[^\]]*\]\(\s*(?:<([^>]+)>|([^\s)]+))")
    definition = re.compile(r"(?m)^\s*\[[^\]]+\]:\s*(?:<([^>]+)>|(\S+))")
    files = listing.stdout.splitlines()
    broken = []
    links = 0
    for relative in files:
        source = ROOT / relative
        content = read_limited_text(source)
        visible = mask_markdown_code(content)
        matches = list(inline.finditer(visible)) + list(definition.finditer(visible))
        for match in matches:
            destination = match.group(1) or match.group(2)
            parsed = urlsplit(destination)
            if parsed.scheme or parsed.netloc or not parsed.path:
                continue
            links += 1
            decoded = Path(unquote(parsed.path))
            target = (decoded if decoded.is_absolute() else source.parent / decoded).resolve()
            try:
                relative_target = target.relative_to(ROOT)
            except ValueError:
                line = content.count("\n", 0, match.start()) + 1
                broken.append((relative, line, destination))
                continue
            if not exact_path_exists(relative_target):
                line = content.count("\n", 0, match.start()) + 1
                broken.append((relative, line, destination))
    for relative, line, destination in broken:
        print(f"{relative}:{line}: missing link target: {destination}")
    print(f"{links} local Markdown links across {len(files)} files; {len(broken)} missing targets")
    return bool(broken)


def main():
    TABLES.mkdir(parents=True, exist_ok=True)
    revision = subprocess.run(["git", "rev-parse", "--short=12", "HEAD"], cwd=ROOT,
                              text=True, capture_output=True, check=True).stdout.strip()
    if subprocess.run(["git", "status", "--porcelain", "--untracked-files=all", "--",
                       "src/macos/Sources", "src/windows/apps/NativeAot", "src/windows/libraries",
                       "src/windows/platform", "src/windows/installers/Setup"], cwd=ROOT,
                      text=True, capture_output=True, check=True).stdout:
        revision += "+working-tree"
    lines_cache = {}
    with sqlite3.connect(DATABASE.resolve().as_uri() + "?mode=ro&immutable=1", uri=True) as db:
        mac_db = codegraph_rows(db, "swift", "file_path LIKE ?", ["src/macos/Sources/%"])
        win_db = codegraph_rows(db, "csharp", "file_path LIKE ? OR file_path LIKE ? OR file_path LIKE ? OR file_path LIKE ?",
                                ["src/windows/apps/NativeAot/%", "src/windows/libraries/%", "src/windows/platform/%", "src/windows/installers/Setup/%"])
        type_rows = db.execute("""SELECT kind,name,qualified_name,file_path,start_line,end_line
                                  FROM nodes WHERE language='swift' AND file_path LIKE ?
                                  AND kind IN ('class','struct','enum')""", ("src/macos/Sources/%",)).fetchall()
        win_type_rows = db.execute("""SELECT kind,name,qualified_name,file_path,start_line,end_line,signature
                                     FROM nodes WHERE language='csharp' AND
                                     (file_path LIKE ? OR file_path LIKE ? OR file_path LIKE ? OR file_path LIKE ?)
                                     AND kind IN ('class','struct','enum','interface')""",
                                   ("src/windows/apps/NativeAot/%", "src/windows/libraries/%", "src/windows/platform/%", "src/windows/installers/Setup/%")).fetchall()
        swift_files = [row[0] for row in db.execute("SELECT file_path FROM nodes WHERE language='swift' AND kind='file' AND file_path LIKE 'src/macos/Sources/%' ORDER BY file_path")]
        call_edges = db.execute("""SELECT t.file_path,t.kind,t.qualified_name,t.start_line,t.end_line,
                                          s.file_path,s.start_line,s.end_line
                                   FROM edges e JOIN nodes s ON s.id=e.source JOIN nodes t ON t.id=e.target
                                   WHERE e.kind='calls' AND s.language='swift' AND t.language='swift'
                                   AND s.kind IN ('method','function') AND t.kind IN ('method','function')
                                   AND s.file_path LIKE 'src/macos/Sources/%'
                                   AND t.file_path LIKE 'src/macos/Sources/%'""").fetchall()

    callers_by_target = {}
    for target_file, target_kind, target_name, target_start, target_end, source_file, source_start, source_end in call_edges:
        target = (canonical_file(target_file), target_kind, target_name.replace("::", "."), target_start, target_end)
        callers_by_target.setdefault(target, set()).add((canonical_file(source_file), source_start, source_end))
    ast_by_file = {file: swift_ast(file, lines_cache) for file in swift_files}
    ast_methods = {(file, node["line"], node["name"]): node
                   for file, nodes in ast_by_file.items() for node in nodes if node["kind"] == "func_decl"}
    ast_methods_by_file_name = {}
    for (file, _, name), node in ast_methods.items():
        ast_methods_by_file_name.setdefault((file, name), []).append(node)
    accessors = {}
    for file, nodes in ast_by_file.items():
        for node in nodes:
            if node["kind"] == "accessor_decl":
                accessors.setdefault((file, node["property"]), []).append(node)

    symbol_fields = ["platform", "kind", "file", "owner", "name", "qualified_name", "signature",
                     "implementation", "line", "end_line", "span_lines", "accessors",
                     "requirement_ids", "mapping_doc", "indexed_revision"]
    mac_symbols = []
    win_symbols = []
    ledger_candidates = []

    def nearest_owner(file, line, candidates):
        matches = [candidate for candidate in candidates if candidate["file"] == file
                   and candidate["line"] <= line <= candidate["end_line"]]
        return min(matches, key=lambda item: item["end_line"] - item["line"], default=None)

    requirement_symbols = requirement_refs()
    for platform, source_rows, target, lang in [("macOS", mac_db, mac_symbols, "swift"), ("Windows", win_db, win_symbols, "csharp")]:
        for kind, name, qualified, file, start, end, graph_signature, is_abstract in source_rows:
            source = source_lines(file, lines_cache)
            signature = swift_signature(source, start, end) if lang == "swift" else (graph_signature or "")
            qualified = qualified.replace("::", ".")
            body = "DECLARATION" if is_abstract else "IMPLEMENTATION"
            access = accessors.get((file, name), []) if lang == "swift" and kind in ("property", "field", "constant") else []
            if kind in ("method", "function") and lang == "swift":
                parsed = ast_methods.get((file, start, name))
                if parsed is None:
                    # CodeGraph may include declaration attributes that the Swift AST range omits.
                    parsed = next((node for node in ast_methods_by_file_name.get((file, name), [])
                                   if start <= node["line"] <= end), None)
                if parsed:
                    body = "IMPLEMENTATION" if parsed["body"] else "DECLARATION"
            if kind in ("property", "field", "constant") and lang == "swift":
                names = sorted({item["name"] for item in access})
                body = "OBSERVED" if any(item in names for item in ("willSet", "didSet")) else "COMPUTED" if names or kind == "property" else "STORED"
            elif kind in ("field", "constant"):
                body = "STORED"
            elif kind == "property":
                body = "PROPERTY"
            requirements = sorted({ref["requirement_id"] for ref in requirement_symbols
                                   if ref["file"] == file and row_matches({"name": name, "qualified_name": qualified}, ref["symbol"])})
            row = {"platform": platform, "kind": kind, "file": file, "owner": qualified.rsplit(".", 1)[0] if "." in qualified else "-",
                   "name": name, "qualified_name": qualified, "signature": signature, "implementation": body,
                   "line": start, "end_line": end, "span_lines": end - start + 1,
                   "accessors": "|".join(sorted({item["name"] for item in access})),
                   "requirement_ids": ";".join(requirements),
                   "mapping_doc": "docs/20-源码实现/需求与源码映射.md" if requirements else "",
                   "indexed_revision": revision}
            target.append(row)
            if platform == "macOS" and kind in ("method", "function"):
                ledger_candidates.append(row.copy())

    types = [{"kind": row[0], "name": row[1], "qualified_name": row[2].replace("::", "."),
              "file": row[3], "line": row[4], "end_line": row[5]} for row in type_rows]
    for item in types:
        parent, _, name = item["qualified_name"].rpartition(".")
        requirements = sorted({ref["requirement_id"] for ref in requirement_symbols
                               if ref["file"] == item["file"] and row_matches({"name": name, "qualified_name": item["qualified_name"]}, ref["symbol"])})
        mac_symbols.append({"platform": "macOS", "kind": item["kind"], "file": item["file"],
                            "owner": parent or "-", "name": name, "qualified_name": item["qualified_name"],
                            "signature": item["qualified_name"], "implementation": "TYPE", "line": item["line"],
                            "end_line": item["end_line"], "span_lines": item["end_line"] - item["line"] + 1,
                            "accessors": "", "requirement_ids": ";".join(requirements),
                            "mapping_doc": "docs/20-源码实现/需求与源码映射.md" if requirements else "", "indexed_revision": revision})
    for kind, name, qualified, file, start, end, signature in win_type_rows:
        qualified = qualified.replace("::", ".")
        parent, _, simple_name = qualified.rpartition(".")
        requirements = sorted({ref["requirement_id"] for ref in requirement_symbols
                               if ref["file"] == file and row_matches({"name": simple_name or name, "qualified_name": qualified}, ref["symbol"])})
        win_symbols.append({"platform": "Windows", "kind": kind, "file": file, "owner": parent or "-",
                            "name": simple_name or name, "qualified_name": qualified,
                            "signature": signature or qualified, "implementation": "TYPE", "line": start,
                            "end_line": end, "span_lines": end - start + 1, "accessors": "",
                            "requirement_ids": ";".join(requirements),
                            "mapping_doc": "docs/20-源码实现/需求与源码映射.md" if requirements else "", "indexed_revision": revision})
    for file, nodes in ast_by_file.items():
        for node in nodes:
            kind = node["kind"]
            if kind == "func_decl" and (file, node["line"], node["name"]) in ast_methods:
                continue
            if kind == "func_decl":
                identity_kind = "nested_function"
            elif kind == "constructor_decl":
                identity_kind = "initializer"
            elif kind == "destructor_decl":
                identity_kind = "deinitializer"
            elif kind == "subscript_decl":
                identity_kind = "subscript"
            elif kind == "accessor_decl":
                identity_kind = "accessor"
            elif kind == "closure_expr":
                identity_kind = "closure"
            else:
                continue
            owner_row = nearest_owner(file, node["line"], types if identity_kind in ("initializer", "deinitializer", "subscript") else mac_symbols)
            owner = owner_row["qualified_name"] if owner_row else "-"
            if identity_kind == "accessor":
                properties = [row for row in mac_symbols if row["file"] == file and row["name"] == node["property"]
                              and row["kind"] in ("property", "field", "constant")
                              and row["line"] <= node["line"] <= row["end_line"]]
                property_row = min(properties, key=lambda row: row["end_line"] - row["line"], default=None)
                if property_row:
                    owner = property_row["qualified_name"]
            signature = swift_signature(source_lines(file, lines_cache), node["line"], node["end_line"]) if identity_kind != "closure" else "closure(" + ",".join(node["parameters"]) + ")"
            name = node["name"]
            qualified = f"{owner}::{name}" if owner != "-" else name
            if identity_kind == "closure":
                signature = f"closure({','.join(node['parameters'])})"
                qualified = f"{owner}::{name}" if owner != "-" else name
            requirements = sorted({ref["requirement_id"] for ref in requirement_symbols
                                   if ref["file"] == file and row_matches({"name": name, "qualified_name": qualified}, ref["symbol"])})
            row = {"platform": "macOS", "kind": identity_kind, "file": file, "owner": owner, "name": name,
                   "qualified_name": qualified, "signature": signature,
                   "implementation": "IMPLEMENTATION" if node["body"] else "DECLARATION",
                   "line": node["line"], "end_line": node["end_line"],
                   "span_lines": node["end_line"] - node["line"] + 1, "accessors": "",
                   "requirement_ids": ";".join(requirements),
                   "mapping_doc": "docs/20-源码实现/需求与源码映射.md" if requirements else "", "indexed_revision": revision}
            mac_symbols.append(row)
            if node["body"]:
                ledger_candidates.append(row)

    closure_rows = [row for row in mac_symbols if row["kind"] == "closure"]
    for row in closure_rows:
        outer = [candidate for candidate in closure_rows if candidate["file"] == row["file"]
                 and candidate is not row and candidate["line"] <= row["line"] <= candidate["end_line"]
                 and (candidate["line"], candidate["end_line"]) != (row["line"], row["end_line"])]
        if outer:
            parent = min(outer, key=lambda item: item["end_line"] - item["line"])
            row["owner"] = parent["qualified_name"]
            row["qualified_name"] = f"{parent['qualified_name']}::{row['name']}"

    win_source = {}
    for row in win_symbols:
        source = source_lines(row["file"], win_source)
        block = "\n".join(source[int(row["line"]) - 1:int(row["end_line"])])
        if row["kind"] == "method":
            row["implementation"] = "IMPLEMENTATION" if "{" in block or "=>" in block else "DECLARATION"
        elif row["kind"] in ("field", "constant"):
            row["implementation"] = "STORED"
        elif row["kind"] == "property":
            row["implementation"] = "PROPERTY"
        if row["kind"] == "method":
            ledger_candidates.append(row.copy())

    preserve_indexed_revision(mac_symbols, MACOS)
    preserve_indexed_revision(win_symbols, WINDOWS)
    write_csv(MACOS, symbol_fields, sorted(mac_symbols, key=lambda row: (row["file"], int(row["line"]), row["qualified_name"])))
    write_csv(WINDOWS, symbol_fields, sorted(win_symbols, key=lambda row: (row["file"], int(row["line"]), row["qualified_name"])))

    req_rows = []
    all_symbols = mac_symbols + win_symbols
    for ref in requirement_symbols:
        matches = [row for row in all_symbols if row["file"] == ref["file"] and row_matches(row, ref["symbol"])]
        if matches:
            for row in matches:
                req_rows.append({"requirement_id": ref["requirement_id"], "platform": row["platform"],
                                 "file": row["file"], "qualified_symbol": row["qualified_name"],
                                 "role": row["kind"], "requirement_doc": ref["requirement_doc"],
                                 "module_doc": module_doc_for_file(row["file"])})
        else:
            external = ref["symbol"].startswith(".") or ref["symbol"].startswith(("NSApp.", "SMAppService."))
            platform = "macOS" if ref["file"].startswith("src/macos/") else "Windows" if ref["file"].startswith("src/windows/") else ""
            req_rows.append({"requirement_id": ref["requirement_id"], "platform": platform, "file": ref["file"],
                             "qualified_symbol": ref["symbol"], "role": "platform API or source expression" if external else "source reference not indexed",
                             "requirement_doc": ref["requirement_doc"], "module_doc": module_doc_for_file(ref["file"])})
    write_csv(REQ_MAP, ["requirement_id", "platform", "file", "qualified_symbol", "role", "requirement_doc", "module_doc"], req_rows)

    source_doc_rows = [{"platform": p, "source_root": root, "module": module, "module_doc": doc,
                        "requirement_ids": reqs, "build_entry": build, "test_entry": tests, "source_status": "CURRENT"}
                       for p, root, module, doc, reqs, build, tests in SOURCE_DOCS]
    source_doc_rows.extend([
        {"platform": "macOS", "source_root": "src/macos/Sources/CuktechTray/About", "module": "CuktechTray-About", "module_doc": MAPPING_DOC, "requirement_ids": "R-01;R-14", "build_entry": "swift build --package-path src/macos", "test_entry": "", "source_status": "CURRENT"},
        {"platform": "macOS", "source_root": "src/macos/Sources/CuktechTray/Shared", "module": "CuktechTray-Shared", "module_doc": MAPPING_DOC, "requirement_ids": "R-01;R-16", "build_entry": "swift build --package-path src/macos", "test_entry": "", "source_status": "CURRENT"},
        {"platform": "Windows", "source_root": "src/windows/apps/WinForms033", "module": "WinForms033", "module_doc": "", "requirement_ids": "", "build_entry": "", "test_entry": "", "source_status": "HISTORICAL"},
        {"platform": "Windows", "source_root": "src/windows/experiments/probes", "module": "WindowsProbes", "module_doc": "", "requirement_ids": "", "build_entry": "", "test_entry": "", "source_status": "EXPERIMENT"},
    ])
    write_csv(TABLES / "源码与文档映射.csv", ["platform", "source_root", "module", "module_doc", "requirement_ids", "build_entry", "test_entry", "source_status"], source_doc_rows)

    previous_rows = load_ledger()
    old_ledger = {ledger_key(row): row for row in previous_rows}
    current_keys = set()
    used_old = set()
    ledger_rows = []
    file_ranges = {}
    for candidate in ledger_candidates:
        row = {key: candidate[key] for key in symbol_fields if key in candidate}
        key = ledger_key(row)
        current_keys.add(key)
        previous_key, previous = match_previous(row, old_ledger, used_old, ledger_candidates)
        if previous_key is not None:
            used_old.add(previous_key)
        status = previous.get("status", "DECLARATION" if row["implementation"] == "DECLARATION" else "NOT_REVIEWED")
        reviewed_revision = previous.get("reviewed_revision", "")
        prior_status = status
        if row["implementation"] == "DECLARATION":
            status, reviewed_revision = "DECLARATION", ""
        elif status == "DECLARATION":
            status, reviewed_revision = "NOT_REVIEWED", ""
        # A symbol's absolute lines may shift while its implementation stays unchanged.
        # The changed-range overlap below marks edits that intersect this body.
        if status not in ("NOT_REVIEWED", "DECLARATION", "DELETED"):
            span = (int(row["line"]), int(row["end_line"]))
            if reviewed_revision and not reviewed_revision.endswith("+working-tree"):
                changed = cached_changed_ranges(file_ranges, reviewed_revision, row["file"])
                worktree = cached_changed_ranges(file_ranges, "HEAD", row["file"])
            else:
                changed = worktree = None
            status = checked_review_status(status, reviewed_revision, span, changed, worktree)
        verification = previous.get("verification", "")
        if status == "NEEDS_VERIFICATION" and prior_status != "NEEDS_VERIFICATION":
            reason = "审阅版本缺失、不可读取或引用未保存的工作树源码快照。"
            verification = append_verification_note(verification, reason)
        if reviewed_revision and not reviewed_revision.endswith("+working-tree") and status not in (
                "NOT_REVIEWED", "DECLARATION", "STALE"):
            caller_change = caller_dependency_changed(row, reviewed_revision, callers_by_target, file_ranges)
            if caller_change is None:
                if status in ("REVIEWED_OK", "FIXED", "DEAD_CANDIDATE"):
                    status = "NEEDS_VERIFICATION"
                reason = "CodeGraph 直接调用方的源码差异无法读取，当前审阅关联待核实。"
                verification = append_verification_note(verification, reason)
            elif caller_change:
                if status in ("REVIEWED_OK", "FIXED", "DEAD_CANDIDATE"):
                    status = "NEEDS_VERIFICATION"
                reason = "CodeGraph 直接调用方在审阅版本后发生变更，调用条件需重新核对。"
                verification = append_verification_note(verification, reason)
        ledger_rows.append({"platform": row["platform"], "file": row["file"], "owner": row["owner"],
                            "kind": row["kind"], "name": row["name"], "qualified_name": row["qualified_name"],
                            "signature": row["signature"], "implementation": row["implementation"],
                            "line": row["line"], "end_line": row["end_line"], "span_lines": row["span_lines"],
                            "reviewed_revision": reviewed_revision, "status": status,
                            "requirement_ids": row.get("requirement_ids", ""),
                            "caller_evidence": previous.get("caller_evidence", ""),
                            "issue_id": previous.get("issue_id", ""),
                            "finding": previous.get("finding", ""),
                            "fix_commit": previous.get("fix_commit", ""),
                            "test_evidence": previous.get("test_evidence", ""),
                            "performance_risk": previous.get("performance_risk", ""),
                            "verification": verification,
                            "remaining_risk": previous.get("remaining_risk", "")})
    historic_rows = []
    for key, previous in old_ledger.items():
        if key in used_old or key in current_keys:
            continue
        if previous.get("status") in ("STALE", "DELETED") or (
                previous.get("reviewed_revision") or previous.get("status") not in ("NOT_REVIEWED", "DECLARATION")):
            historic_rows.append(archive_entry(previous, ledger_candidates))
    archived = append_archive(historic_rows)
    write_csv(AUDIT, AUDIT_FIELDS,
              sorted(ledger_rows, key=lambda row: (row["platform"], row["file"], int(row["line"]), row["qualified_name"])))
    print(f"macOS: {len(mac_symbols)} symbols; Windows: {len(win_symbols)} symbols; {len(ledger_rows)} current review rows; archived {archived} historic rows; {len(req_rows)} requirement links; indexed at {revision}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--check-links", action="store_true")
    if parser.parse_args().check_links:
        raise SystemExit(check_markdown_links())
    main()
