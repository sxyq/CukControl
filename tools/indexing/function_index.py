#!/usr/bin/env python3
"""Index the current macOS Swift sources and their technical documentation."""

import csv
import argparse
import io
import os
import re
import subprocess
import time
from pathlib import Path
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parents[2]
IO_BLOCK = 1 << 20
_io_read_started = time.monotonic()
_io_read_bytes = 0
_io_write_started = time.monotonic()
_io_write_bytes = 0
REQUIREMENTS = ROOT / "docs" / "20-源码实现" / "需求与源码映射.md"
TABLES = ROOT / "docs" / "00-总览" / "数据表"
MACOS = TABLES / "macOS-符号清单.csv"
FUNCTIONS = TABLES / "函数技术说明索引.csv"
AUDIT = TABLES / "函数审阅台账.csv"
ARCHIVE = ROOT / "docs" / "90-历史归档" / "索引" / "macos-function-review-history.csv"
AUDIT_FIELDS = ["platform", "file", "owner", "kind", "name", "qualified_name", "signature",
                "implementation", "line", "end_line", "span_lines", "reviewed_revision", "status",
                "requirement_ids", "caller_evidence", "issue_id", "finding", "fix_commit",
                "test_evidence", "performance_risk", "verification", "remaining_risk"]
ARCHIVE_FIELDS = AUDIT_FIELDS + ["archive_status", "current_target", "archive_reason"]
REQ_MAP = TABLES / "需求与实现映射.csv"
SOURCE_MAP = TABLES / "源码与文档映射.csv"
VALIDATION = TABLES / "验证与待办台账.csv"
MAC_DOCS = {
    **{f"R-{number:02d}": "docs/10-需求/产品需求索引.md" for number in range(1, 18)}
}
SOURCE_ROOT = "src/macos/Sources"
DOC_ROOT = "docs/20-源码实现/macOS"
TEST_ROOT = "src/macos/Tests"
FUNCTION_FIELDS = ["symbol_id", "module", "source_path", "owner", "kind", "qualified_name",
                   "signature", "start_line", "end_line", "source_revision", "doc_path",
                   "doc_anchor", "purpose", "parameters", "return_semantics", "caller_ids",
                   "callee_ids", "requirement_ids", "side_effects", "concurrency",
                   "review_status", "test_evidence", "documentation_status"]


def write_csv(path, fields, rows):
    global _io_write_bytes
    buffer = io.StringIO(newline="")
    writer = csv.DictWriter(buffer, fieldnames=fields, lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)
    data = b"\xef\xbb\xbf" + buffer.getvalue().encode("utf-8")
    with path.open("wb") as stream:
        for offset in range(0, len(data), IO_BLOCK):
            chunk = data[offset:offset + IO_BLOCK]
            _io_write_bytes += len(chunk)
            target = _io_write_bytes / (8 * IO_BLOCK)
            delay = target - (time.monotonic() - _io_write_started)
            if delay > 0:
                time.sleep(delay)
            stream.write(chunk)


def read_limited_text(path, encoding="utf-8"):
    global _io_read_bytes
    data = bytearray()
    with path.open("rb") as stream:
        while chunk := stream.read(IO_BLOCK):
            data.extend(chunk)
            _io_read_bytes += len(chunk)
            target = _io_read_bytes / (16 * IO_BLOCK)
            delay = target - (time.monotonic() - _io_read_started)
            if delay > 0:
                time.sleep(delay)
    return data.decode(encoding).replace("\r\n", "\n").replace("\r", "\n")


def preserve_indexed_revision(rows, path):
    fields = ("platform", "file", "owner", "kind", "name", "qualified_name", "signature", "implementation", "line", "end_line")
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


def doc_path_for_source(path):
    if path.startswith(SOURCE_ROOT + "/"):
        relative = Path(path.removeprefix(SOURCE_ROOT + "/"))
        directory = Path(DOC_ROOT) / relative.parent / relative.stem
    elif path.startswith("scripts/macos/") and path.endswith(".swift"):
        directory = Path(DOC_ROOT) / "构建脚本" / Path(path).stem
    else:
        return f"{DOC_ROOT}/工程与测试.md"
    return f"{directory.as_posix()}/README.md"


def assign_function_doc_paths(functions, symbols, source_cache):
    """Map each implementation to a short, type-scoped page or closure anchor page."""
    types = {}
    for row in symbols:
        if row["implementation"] == "TYPE" and row["kind"] != "extension":
            types.setdefault(row["source_path"], set()).add(row["qualified_name"])

    by_qualified = {}
    for row in functions:
        by_qualified.setdefault((row["source_path"], row["qualified_name"]), []).append(row)

    slugs = {}
    slug_groups = {}
    for row in functions:
        if row["kind"] == "closure":
            context = row["qualified_name"].rsplit(".closure@", 1)[-1]
            parent_context = row["owner"].rsplit(".closure@", 1)[-1] if ".closure@" in row["owner"] else ""
            slug = source_slug(f"{parent_context[-24:]}-{context[:24]}" if parent_context else context)[:48].strip("-") or "closure"
        else:
            component = row["qualified_name"].rsplit(".", 1)[-1]
            if row["kind"] in ("setter", "willSet", "didSet"):
                component = f"{component}-{row['kind']}"
            slug = source_slug(component) or source_slug(row["name"]) or row["kind"]
        slug_groups.setdefault((row["source_path"], row["owner"], row["kind"], slug), []).append(row)
        slugs[id(row)] = slug
    for group in slug_groups.values():
        if len(group) > 1:
            for ordinal, row in enumerate(sorted(group, key=lambda item: (int(item["start_line"]), item["symbol_id"])), 1):
                slugs[id(row)] = f"{slugs[id(row)]}-{ordinal}"

    def type_directory(row):
        source_path = row["source_path"]
        candidates = types.get(source_path, set())
        context = (row["owner"] or row["qualified_name"]).split(":", 1)[0].strip()
        owner = max((name for name in candidates if context == name or context.startswith(name + ".")),
                    key=len, default="")
        source = Path(source_path)
        if source_path.startswith(SOURCE_ROOT + "/"):
            directory = Path(DOC_ROOT) / Path(source_path.removeprefix(SOURCE_ROOT + "/")).parent / source.stem
        else:
            directory = Path(DOC_ROOT) / "构建脚本" / source.stem
        return directory / Path(owner.replace(".", "/")) if owner else directory

    def parent_row(row):
        matches = by_qualified.get((row["source_path"], row["owner"]), ())
        return next((candidate for candidate in matches if candidate is not row), None)

    def complex_closure(row):
        lines = source_cache.get(row["source_path"], ())
        body = lines[int(row["start_line"]) - 1:int(row["end_line"])]
        text = "\n".join(body)
        return (len(body) > 4 or re.search(
            r"\b(?:guard|switch|for|while|await|try|catch|throw|Task)\b|DispatchQueue|\bif\b|\breturn\b|\+=|\b(?:self|model|[a-zA-Z_]\w*)\.\w+\s*=",
            text) is not None)

    paths = {}
    resolving = set()

    def path_for(row):
        key = row["symbol_id"]
        if key in paths:
            return paths[key]
        if key in resolving:
            return type_directory(row) / f"{slugs[id(row)]}.md"
        resolving.add(key)
        parent = parent_row(row)
        if row["kind"] == "closure":
            while parent and parent["kind"] == "closure":
                parent = parent_row(parent)
            parent_path = path_for(parent) if parent else None
            function_directory = parent_path.with_suffix("") if parent_path else type_directory(row)
            if complex_closure(row):
                path = function_directory / "closures" / f"{slugs[id(row)]}.md"
            else:
                path = function_directory / "closures.md"
        elif row["kind"] == "nested_function" and parent:
            path = path_for(parent).with_suffix("") / "nested" / f"{slugs[id(row)]}.md"
        else:
            path = type_directory(row) / f"{slugs[id(row)]}.md"
        resolving.remove(key)
        paths[key] = path
        return path

    assigned = {row["symbol_id"]: path_for(row) for row in functions}
    collisions = {}
    for row in functions:
        collisions.setdefault(assigned[row["symbol_id"]], []).append(row)
    occupied = set(assigned.values())
    for path, rows in collisions.items():
        if len(rows) < 2 or path.name == "closures.md":
            continue
        for ordinal, row in enumerate(sorted(rows, key=lambda item: (int(item["start_line"]), item["symbol_id"]))[1:], 2):
            candidate = path.with_name(f"{path.stem}-{ordinal}{path.suffix}")
            while candidate in occupied:
                ordinal += 1
                candidate = path.with_name(f"{path.stem}-{ordinal}{path.suffix}")
            assigned[row["symbol_id"]] = candidate
            occupied.add(candidate)
    return {symbol_id: path.as_posix() for symbol_id, path in assigned.items()}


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
    binding_ranges = []
    range_pattern = re.compile(r"range=\[<stdin>:(\d+):(\d+) - line:(\d+):(\d+)\]")
    type_kinds = {"class_decl", "struct_decl", "enum_decl", "protocol_decl", "actor_decl", "extension_decl"}
    member_kinds = ("func_decl", "constructor_decl", "destructor_decl", "subscript_decl", "accessor_decl")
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
            coordinates = tuple(map(int, location.groups())) if location else None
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
            if kind in type_kinds and coordinates:
                start_line, start_column, end_line, end_column = coordinates
                if kind == "extension_decl":
                    name = swift_signature(lines, start_line, end_line).removeprefix("extension ").strip()
                elif quoted:
                    name = quoted.group(1)
                if name:
                    node = {"kind": "type_decl", "type_kind": kind, "name": name,
                            "line": start_line, "column": start_column, "end_line": end_line,
                            "end_column": end_column, "body": False}
                    ast.append(node)
            elif kind in ("typealias_decl", "associatedtype_decl", "enum_element_decl") and coordinates and quoted:
                start_line, start_column, end_line, end_column = coordinates
                node = {"kind": "data_decl", "type_kind": kind, "name": quoted.group(1),
                        "line": start_line, "column": start_column, "end_line": end_line,
                        "end_column": end_column, "body": False}
                ast.append(node)
            elif kind == "pattern_binding_decl" and coordinates:
                binding_ranges.append(coordinates)
            elif kind == "var_decl" and coordinates and quoted:
                binding = next((item for item in reversed(binding_ranges)
                                if item[0] <= coordinates[0] <= item[2]), None)
                inside_function = any(frame["kind"] in (*member_kinds, "closure_expr") for frame in stack)
                if not inside_function:
                    start_line, start_column, end_line, end_column = binding or coordinates
                    node = {"kind": "property_decl", "name": quoted.group(1),
                            "line": start_line, "column": start_column, "end_line": end_line,
                            "end_column": end_column, "body": False}
                    ast.append(node)
            if kind == "closure_expr":
                name = ""
                node = {"kind": kind, "name": name, "line": 0, "column": 0, "end_line": 0,
                        "end_column": 0, "body": False, "parameters": [], "property": ""}
            elif kind in member_kinds and name and coordinates:
                start_line, start_column, end_line, end_column = coordinates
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
                        prefix = lines[start_line - 1][:max(start_column - 1, 0)].strip()
                        previous = lines[start_line - 2].strip() if start_line > 1 else ""
                        parent["node"].update(line=start_line, column=start_column, end_line=end_line,
                                              end_column=end_column, name=f"closure@{start_line}:{start_column}",
                                              callsite_context=re.sub(r"\s+", " ", prefix or previous).strip())
                        ast.append(parent["node"])
            elif kind == "parameter":
                parameter = re.search(r'\(parameter "([^"]+)"', line)
                scope = next((frame for frame in reversed(stack) if frame["kind"] in
                              (*member_kinds, "closure_expr")), None)
                if parameter and scope and scope["kind"] == "closure_expr" and scope.get("node"):
                    scope["node"]["parameters"].append(parameter.group(1))
            stack.append({"indent": indent, "kind": kind, "node": node, "range": coordinates})
    unique = {}
    for item in ast:
        unique[(item["kind"], item["name"], item["line"], item["column"], item["end_line"], item["end_column"])] = item
    return list(unique.values())


def requirement_refs():
    refs = []
    file_pattern = re.compile(r"(?:<code>|`)([^<`]+\.swift)(?:</code>|`)")
    for line in read_limited_text(REQUIREMENTS).splitlines():
        requirement = re.search(r"\b(R-\d{2})\b", line)
        if not requirement:
            continue
        codes = re.findall(r"<code>(.*?)</code>|`([^`]+)`", line)
        current_file = ""
        for html_code, markdown_code in codes:
            value = html_code or markdown_code
            if value.endswith(".swift"):
                current_file = value if value.startswith(("src/", "scripts/")) else f"{SOURCE_ROOT}/{value}"
            elif current_file and value not in ("CuktechCore", "CuktechBle", "CuktechTray"):
                refs.append({"requirement_id": requirement.group(1), "file": current_file,
                             "symbol": value, "requirement_doc": MAC_DOCS[requirement.group(1)]})
    return refs


def module_doc_for_file(file):
    return doc_path_for_source(file) if file.startswith((SOURCE_ROOT + "/", "scripts/macos/")) else ""


def row_matches(row, symbol):
    name = re.sub(r"\(.*", "", symbol.rsplit(".", 1)[-1])
    return row["name"] == name or row["qualified_name"].endswith(symbol.replace(".", "::"))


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
    path_cache = {}
    for relative in files:
        source = ROOT / relative
        if not source.is_file():
            continue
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
            target = decoded if decoded.is_absolute() else source.parent / decoded
            target_text = os.path.normpath(str(target))
            try:
                if os.path.commonpath((str(ROOT), target_text)) != str(ROOT):
                    raise ValueError
                relative_target = Path(os.path.relpath(target_text, ROOT))
            except ValueError:
                line = content.count("\n", 0, match.start()) + 1
                broken.append((relative, line, destination))
                continue
            target_exists = path_cache.get(relative_target)
            if target_exists is None:
                target_exists = exact_path_exists(relative_target)
                path_cache[relative_target] = target_exists
            if not target_exists:
                line = content.count("\n", 0, match.start()) + 1
                broken.append((relative, line, destination))
    for relative, line, destination in broken:
        print(f"{relative}:{line}: missing link target: {destination}")
    print(f"{links} local Markdown links across {len(files)} files; {len(broken)} missing targets")
    return bool(broken)


def check_function_anchors(function_rows):
    expected = {row["doc_anchor"] for row in function_rows if row["doc_anchor"]}
    actual = {}
    for path in sorted((ROOT / DOC_ROOT).rglob("*.md")):
        text = read_limited_text(path)
        for match in re.finditer(r'<a\s+id=["\'](sym-[^"\']+)["\']\s*>', text):
            actual.setdefault(match.group(1), []).append(path.relative_to(ROOT).as_posix())
    orphan = sorted(set(actual) - expected)
    duplicates = sorted(anchor for anchor, paths in actual.items() if len(paths) > 1)
    for anchor in orphan:
        print(f"无对应实现体的函数锚点：{actual[anchor][0]}#{anchor}")
    for anchor in duplicates:
        print(f"重复函数锚点：{anchor} ({', '.join(actual[anchor])})")
    return bool(orphan or duplicates)


def source_slug(value):
    return re.sub(r"-+", "-", re.sub(r"[^a-z0-9]+", "-", value.lower())).strip("-")


def source_revision():
    revision = subprocess.run(
        ["git", "log", "-1", "--format=%H", "HEAD", "--", SOURCE_ROOT, TEST_ROOT, "scripts/macos"],
        cwd=ROOT, text=True, capture_output=True, check=True,
    ).stdout.strip()
    dirty = subprocess.run(
        ["git", "status", "--porcelain", "--untracked-files=all", "--", SOURCE_ROOT, TEST_ROOT, "scripts/macos"],
        cwd=ROOT, text=True, capture_output=True, check=True,
    ).stdout
    return revision + ("+working-tree" if dirty else "")


def read_csv_rows(path):
    if not path.exists():
        return []
    return list(csv.DictReader(io.StringIO(read_limited_text(path, "utf-8-sig"), newline="")))


def nearest_containing(node, candidates):
    start = (node["line"], node["column"])
    end = (node["end_line"], node["end_column"])
    matches = [candidate for candidate in candidates if candidate is not node
               and (candidate["line"], candidate["column"]) <= start
               and (candidate["end_line"], candidate["end_column"]) >= end
               and ((candidate["line"], candidate["column"]) < start
                    or (candidate["end_line"], candidate["end_column"]) > end)]
    return min(matches, key=lambda item: (item["end_line"] - item["line"],
                                          item["end_column"] - item["column"]), default=None)


def function_signature(node, lines):
    if node["kind"] == "closure_expr":
        return "closure(" + ", ".join(node.get("parameters", [])) + ")"
    return swift_signature(lines, node["line"], node["end_line"])


def callable_component(name, signature):
    match = re.search(rf"\b(?:func\s+)?{re.escape(name)}\s*\(", signature)
    if not match:
        return name
    start = match.end()
    depth = 1
    end = start
    while end < len(signature) and depth:
        if signature[end] == "(":
            depth += 1
        elif signature[end] == ")":
            depth -= 1
        end += 1
    labels, part, nested = [], "", 0
    # Swift range and return operators do not delimit generic arguments.
    for char in re.sub(r"\.\.<|->", "", signature[start:end - 1]):
        if char in "(<[":
            nested += 1
        elif char in ")>]":
            nested -= 1
        if char == "," and nested == 0:
            label = part.split(":", 1)[0].strip().split()
            labels.append((label[0] if label else "_") + ":")
            part = ""
        else:
            part += char
    if part.strip():
        label = part.split(":", 1)[0].strip().split()
        labels.append((label[0] if label else "_") + ":")
    return name + "(" + "".join(labels) + ")"


def collect_symbols(source_files, revision):
    cache = {}
    symbols = []
    implementation_rows = []
    for source_path in source_files:
        relative = source_path.relative_to(ROOT).as_posix()
        lines = source_lines(relative, cache)
        nodes = swift_ast(relative, cache)
        types = [node for node in nodes if node["kind"] == "type_decl"]
        properties = [node for node in nodes if node["kind"] == "property_decl"]
        executable = sorted((node for node in nodes if node["kind"] in (
            "func_decl", "constructor_decl", "destructor_decl", "subscript_decl",
            "accessor_decl", "closure_expr")),
            key=lambda node: (node["line"], node["column"], -node["end_line"], -node["end_column"]))
        type_names = {}
        property_names = {}

        def type_name(node):
            if id(node) not in type_names:
                parent = nearest_containing(node, types)
                owner = type_name(parent) if parent else ""
                name = node["name"]
                type_names[id(node)] = f"{owner}.{name}" if owner else name
            return type_names[id(node)]

        def property_name(node):
            if id(node) not in property_names:
                parent = nearest_containing(node, types)
                owner = type_name(parent) if parent else ""
                property_names[id(node)] = f"{owner}.{node['name']}" if owner else node["name"]
            return property_names[id(node)]

        accessors = [node for node in executable if node["kind"] == "accessor_decl"]
        accessor_names = {}
        for prop in properties:
            accessor_names[id(prop)] = [node["name"] for node in accessors
                                        if node.get("property") == prop["name"]
                                        and prop["line"] <= node["line"] <= prop["end_line"]]
        file_symbols = []
        identity_counts = {}
        anchor_counts = {}

        def add_symbol(node, kind, owner, name, qualified, signature, implementation, context=""):
            base = f"{relative}#{qualified}#{kind}#{signature}"
            if context:
                base += f"#callsite#{context}"
            duplicate = identity_counts.get(base, 0) + 1
            identity_counts[base] = duplicate
            symbol_id = base if duplicate == 1 else f"{base}#occurrence#{duplicate}"
            doc_anchor = ""
            if kind in ("method", "function", "nested_function", "initializer", "deinitializer",
                        "subscript", "getter", "setter", "willSet", "didSet", "closure"):
                anchor_key = (qualified, kind)
                ordinal = anchor_counts.get(anchor_key, 0) + 1
                anchor_counts[anchor_key] = ordinal
                doc_anchor = f"sym-{source_slug(Path(relative).stem)}-{source_slug(qualified)}-{source_slug(kind)}-sig{ordinal}"
            module, _, submodule = relative.removeprefix(SOURCE_ROOT + "/").partition("/")
            if not relative.startswith(SOURCE_ROOT + "/"):
                module, submodule = "Build", "macOS"
            doc_path = doc_path_for_source(relative)
            prefix = lines[node["line"] - 1] if node["line"] <= len(lines) else ""
            access_match = re.search(r"\b(public|private|fileprivate|internal|package)\b", prefix)
            modifiers = sorted(set(re.findall(
                r"\b(static|class|mutating|nonmutating|async|throws|rethrows|override|final|nonisolated)\b",
                signature,
            )))
            row = {
                "symbol_id": symbol_id, "module": module, "submodule": submodule or module,
                "source_path": relative, "owner": owner or "-", "kind": kind, "name": name,
                "qualified_name": qualified, "signature": signature,
                "implementation": implementation, "start_line": node["line"], "end_line": node["end_line"],
                "access": access_match.group(1) if access_match else "default",
                "modifiers": ";".join(modifiers), "source_revision": revision,
                "doc_path": doc_path, "doc_anchor": doc_anchor,
            }
            file_symbols.append(row)
            symbols.append(row)
            return row

        for node in types:
            name = type_name(node)
            owner, _, simple = name.rpartition(".")
            type_kind = node.get("type_kind", "type_decl").removesuffix("_decl")
            add_symbol(node, type_kind, owner, simple or name, name,
                       swift_signature(lines, node["line"], node["end_line"]), "TYPE")
        for node in properties:
            qualified = property_name(node)
            owner, _, name = qualified.rpartition(".")
            access_names = accessor_names[id(node)]
            behavior = "OBSERVED" if any(value in ("willSet", "didSet") for value in access_names) else (
                "COMPUTED" if access_names else "STORED")
            add_symbol(node, "property", owner, name, qualified,
                       swift_signature(lines, node["line"], node["end_line"]), behavior)
        for node in nodes:
            if node["kind"] == "data_decl":
                parent = nearest_containing(node, types)
                owner = type_name(parent) if parent else ""
                kind = {"typealias_decl": "typealias", "associatedtype_decl": "associatedtype",
                        "enum_element_decl": "enum_case"}.get(node["type_kind"], "declaration")
                name = node["name"]
                qualified = f"{owner}.{name}" if owner else name
                add_symbol(node, kind, owner, name, qualified,
                           swift_signature(lines, node["line"], node["end_line"]), "DECLARATION")

        provisional = []
        for node in executable:
            node_kind = node["kind"]
            parent_exec = nearest_containing(node, executable)
            if node_kind == "closure_expr":
                context = re.sub(r"\s+", " ", node.get("callsite_context", "")).strip()
                owner = ""
                if parent_exec:
                    owner = next((row["qualified_name"] for row in provisional if row["_node"] is parent_exec), "")
                if not owner:
                    parent_type = nearest_containing(node, types)
                    owner = type_name(parent_type) if parent_type else ""
                context_slug = source_slug(context) or "unresolved-callsite"
                name = "closure"
                qualified = f"{owner}.closure@{context_slug}" if owner else f"closure@{context_slug}"
                signature = function_signature(node, lines)
                row = add_symbol(node, "closure", owner, name, qualified, signature, "IMPLEMENTATION", context)
            elif node_kind == "accessor_decl":
                prop = next((item for item in properties if item["name"] == node.get("property")
                             and item["line"] <= node["line"] <= item["end_line"]), None)
                name = node["name"]
                kind = {"get": "getter", "set": "setter"}.get(name, name)
                subscript_parent = next((item for item in nodes if item["kind"] == "subscript_decl"
                                         and item["line"] == node["line"]
                                         and item["end_line"] == node["end_line"]), None)
                if prop:
                    qualified = property_name(prop)
                    owner, _, _ = qualified.rpartition(".")
                    property_accessors = accessor_names[id(prop)]
                    base_signature = swift_signature(lines, prop["line"], prop["end_line"])
                elif subscript_parent:
                    type_parent = nearest_containing(subscript_parent, types)
                    owner = type_name(type_parent) if type_parent else ""
                    subscript_signature = swift_signature(lines, subscript_parent["line"], subscript_parent["end_line"])
                    component = callable_component("subscript", subscript_signature)
                    qualified = f"{owner}.{component}" if owner else component
                    property_accessors = [item["name"] for item in accessors
                                          if item["line"] == subscript_parent["line"]
                                          and item["end_line"] == subscript_parent["end_line"]]
                    base_signature = subscript_signature
                else:
                    owner, qualified, property_accessors, base_signature = "", name, [name], name
                signature = base_signature + " { " + " ".join(property_accessors) + " }"
                row = add_symbol(node, kind, owner, name, qualified, signature,
                                 "IMPLEMENTATION" if node["body"] else "DECLARATION")
            else:
                parent_type = nearest_containing(node, types)
                type_owner = type_name(parent_type) if parent_type else ""
                parent_row = next((row for row in provisional if row["_node"] is parent_exec), None) if parent_exec else None
                owner = parent_row["qualified_name"] if parent_row else type_owner
                if node_kind == "func_decl":
                    kind = "nested_function" if parent_exec else "method" if type_owner else "function"
                    name = node["name"]
                    component = callable_component(name, function_signature(node, lines))
                else:
                    kind, name = {
                        "constructor_decl": ("initializer", "init"),
                        "destructor_decl": ("deinitializer", "deinit"),
                        "subscript_decl": ("subscript", "subscript"),
                    }[node_kind]
                signature = function_signature(node, lines)
                component = callable_component(name, signature) if node_kind in (
                    "func_decl", "constructor_decl", "subscript_decl") else name
                qualified = f"{owner}.{component}" if owner else component
                row = add_symbol(node, kind, owner, name, qualified, signature,
                                 "IMPLEMENTATION" if node["body"] else "DECLARATION")
            row["_node"] = node
            row["_parent_id"] = next((item["symbol_id"] for item in provisional if item["_node"] is parent_exec), "")
            provisional.append(row)
        implementation_rows.extend({**row, "_callsite_context": row.get("_node", {}).get("callsite_context", "")}
                                    for row in provisional
                                    if row["implementation"] == "IMPLEMENTATION")
    unique = {}
    for row in symbols:
        unique[row["symbol_id"]] = row
    return list(unique.values()), implementation_rows, cache


def build_call_edges(functions, cache):
    by_name = {}
    for row in functions:
        by_name.setdefault(row["name"], []).append(row)
    callees = {row["symbol_id"]: set() for row in functions}
    callers = {row["symbol_id"]: set() for row in functions}
    for caller in functions:
        node = caller["_node"]
        lines = source_lines(caller["source_path"], cache)
        body_start = node["line"] - 1
        opening = next((index for index in range(body_start, min(node["end_line"], len(lines)))
                        if "{" in lines[index]), body_start)
        body = "\n".join([lines[opening].split("{", 1)[-1], *lines[opening + 1:node["end_line"]]])
        for child in functions:
            if child.get("_parent_id") == caller["symbol_id"] and child["kind"] == "closure":
                callees[caller["symbol_id"]].add(child["symbol_id"])
                callers[child["symbol_id"]].add(caller["symbol_id"])
        for name, candidates in by_name.items():
            if not re.search(rf"(?<![\w]){re.escape(name)}\s*(?:<[^>]*>)?\s*\(", body):
                continue
            local = [item for item in candidates if item["symbol_id"] != caller["symbol_id"]
                     and item["source_path"] == caller["source_path"]
                     and item["owner"] == caller["owner"]]
            choices = local
            if len(choices) == 1:
                target = choices[0]["symbol_id"]
                callees[caller["symbol_id"]].add(target)
                callers[target].add(caller["symbol_id"])
                continue
            qualified = []
            for target_row in candidates:
                owner = target_row["owner"]
                if owner in ("", "-") or target_row["symbol_id"] == caller["symbol_id"]:
                    continue
                owner_type = owner.rsplit(".", 1)[-1]
                explicit = re.search(
                    rf"(?<![\w]){re.escape(owner_type)}\s*\.\s*{re.escape(name)}\s*(?:<[^>]*>)?\s*\(", body)
                self_call = owner == caller["owner"] and re.search(
                    rf"(?<![\w])Self\s*\.\s*{re.escape(name)}\s*(?:<[^>]*>)?\s*\(", body)
                if explicit or self_call:
                    qualified.append(target_row)
            if len(qualified) == 1:
                target = qualified[0]["symbol_id"]
                callees[caller["symbol_id"]].add(target)
                callers[target].add(caller["symbol_id"])
    for row in functions:
        row["caller_ids"] = ";".join(sorted(callers[row["symbol_id"]]))
        row["callee_ids"] = ";".join(sorted(callees[row["symbol_id"]]))
    return callers, callees


def diff_intersects(previous, row, file_ranges):
    revision = previous.get("source_revision", "")
    if not revision or revision.endswith("+working-tree"):
        return True
    changes = cached_changed_ranges(file_ranges, revision, row["source_path"])
    if changes is None:
        return True
    return any(start <= int(row["end_line"]) and end >= int(row["start_line"])
               for start, end in changes)


def doc_fields_for_anchor(content, anchor):
    marker = f'id="{anchor}"'
    start = content.find(marker)
    if start < 0:
        marker = f"id='{anchor}'"
        start = content.find(marker)
    if start < 0:
        return {}
    end = content.find("<a id=", start + len(marker))
    block = content[start:end if end >= 0 else None]
    labels = {
        "purpose": ("功能与设计目的", "用途与结果", "行为", "职责"),
        "parameters": ("输入参数", "输入状态", "输入输出"),
        "return_semantics": ("返回值与错误", "输出与错误", "结果"),
        "side_effects": ("状态与副作用", "副作用/并发", "副作用", "状态 / 副作用"),
        "concurrency": ("并发及生命周期", "副作用/并发", "状态/并发", "并发"),
        "test_evidence": ("需求及验证证据", "测试及验证证据", "验证状态"),
    }
    extracted = {}
    for key, names in labels.items():
        for label in names:
            match = re.search(rf"(?m)^\s*(?:-\s*)?\*{{0,2}}{re.escape(label)}\s*[:：]\*{{0,2}}\s*(.*)$", block)
            if match:
                value = match.group(1).strip().strip("；; ")
                value = re.sub(r"<br\s*/?>\s*$", "", value, flags=re.IGNORECASE).strip()
                if value:
                    extracted[key] = value
                    break
    return extracted


def requirement_matches(row, refs):
    return sorted({ref["requirement_id"] for ref in refs
                   if ref["file"] == row["source_path"] and row_matches(
                       {"name": row["name"], "qualified_name": row["qualified_name"]}, ref["symbol"])})


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--check-links", action="store_true")
    args = parser.parse_args()
    if args.check_links:
        raise SystemExit(check_markdown_links())

    revision = source_revision()
    source_files = sorted((ROOT / SOURCE_ROOT).rglob("*.swift"))
    script_swift_files = sorted((ROOT / "scripts/macos").rglob("*.swift"))
    symbols, functions, cache = collect_symbols(source_files + script_swift_files, revision)
    refs = requirement_refs()
    for row in symbols:
        row["requirement_ids"] = ";".join(requirement_matches(row, refs))
    for row in functions:
        row["requirement_ids"] = ";".join(requirement_matches(row, refs))
    callers, callees = build_call_edges(functions, cache)
    function_doc_paths = assign_function_doc_paths(functions, symbols, cache)

    old_functions = {row.get("symbol_id", ""): row for row in read_csv_rows(FUNCTIONS)}
    old_validation = {row.get("validation_id", ""): row for row in read_csv_rows(VALIDATION)}
    function_rows = []
    document_cache = {}
    file_ranges = {}
    for row in functions:
        old = old_functions.get(row["symbol_id"], {})
        doc_path = function_doc_paths[row["symbol_id"]]
        if doc_path not in document_cache:
            path = ROOT / doc_path
            document_cache[doc_path] = read_limited_text(path) if path.exists() else ""
        doc_text = document_cache[doc_path]
        documented = f'id="{row["doc_anchor"]}"' in doc_text or f"id='{row['doc_anchor']}'" in doc_text
        if not documented:
            module_doc = Path(doc_path_for_source(row["source_path"]))
            directory = Path(doc_path).parent
            while True:
                candidate = directory / "README.md"
                if (ROOT / candidate).exists():
                    doc_path = candidate.as_posix()
                    break
                if directory == module_doc.parent:
                    doc_path = module_doc.as_posix()
                    break
                directory = directory.parent
            doc_anchor = ""
            if doc_path not in document_cache:
                document_cache[doc_path] = read_limited_text(ROOT / doc_path)
            doc_text = document_cache[doc_path]
            documentation_status = "SOURCE_INDEXED"
        else:
            doc_anchor = row["doc_anchor"]
            documentation_status = "DOCUMENTED"
        details = doc_fields_for_anchor(doc_text, row["doc_anchor"])
        status = old.get("review_status", "NOT_REVIEWED")
        if revision.endswith("+working-tree"):
            status = "SOURCE_UNCOMMITTED"
        elif old and old.get("source_revision") != revision and diff_intersects(old, row, file_ranges):
            status = "SOURCE_CHANGED"
        elif old and old.get("source_revision") != revision and (
                      old.get("caller_ids", "") != row.get("caller_ids", "")
                      or old.get("callee_ids", "") != row.get("callee_ids", "")):
            status = "CALL_RELATION_CHANGED"
        signature = row["signature"]
        parameters = ""
        if "(" in signature and ")" in signature:
            parameters = signature[signature.find("(") + 1:signature.rfind(")")]
        if "->" in signature:
            result = signature.rsplit("->", 1)[1].strip()
        elif row["kind"] == "getter":
            property_type = re.search(r"\b(?:var|let)\s+\w+\s*:\s*(.*?)\s*\{", signature)
            result = property_type.group(1).strip() if property_type else "property value type in source"
        elif row["kind"] == "initializer":
            result = "initializes the owning type"
        elif row["kind"] == "closure":
            result = "read from the closure body; not inferred from closure parameter syntax"
        elif row["kind"] in ("setter", "willSet", "didSet", "deinitializer"):
            result = "no returned value"
        else:
            result = "Void (implicit)"
        function_rows.append({
            "symbol_id": row["symbol_id"], "module": row["module"], "source_path": row["source_path"],
            "owner": row["owner"], "kind": row["kind"], "qualified_name": row["qualified_name"],
            "signature": signature, "start_line": row["start_line"], "end_line": row["end_line"],
            "source_revision": revision, "doc_path": doc_path, "doc_anchor": doc_anchor,
            "purpose": details.get("purpose", old.get("purpose", "")),
            "parameters": details.get("parameters", old.get("parameters", parameters)),
            "return_semantics": details.get("return_semantics", old.get("return_semantics", result)),
            "caller_ids": row["caller_ids"], "callee_ids": row["callee_ids"],
            "requirement_ids": row["requirement_ids"],
            "side_effects": details.get("side_effects", old.get("side_effects", "")),
            "concurrency": details.get("concurrency", old.get("concurrency", "")), "review_status": status,
            "test_evidence": details.get("test_evidence", old.get("test_evidence", "")),
            "documentation_status": documentation_status,
        })

    function_doc_by_id = {row["symbol_id"]: (row["doc_path"], row["doc_anchor"]) for row in function_rows}
    type_names = {}
    for row in symbols:
        if row["implementation"] == "TYPE" and row["kind"] != "extension":
            type_names.setdefault(row["source_path"], set()).add(row["qualified_name"])
    for row in symbols:
        if row["symbol_id"] in function_doc_by_id:
            row["doc_path"], row["doc_anchor"] = function_doc_by_id[row["symbol_id"]]
            continue
        context = row["qualified_name"] if row["implementation"] == "TYPE" else row["owner"]
        context = context.split(":", 1)[0].strip()
        owner = max((name for name in type_names.get(row["source_path"], set())
                     if context == name or context.startswith(name + ".")), key=len, default="")
        if owner:
            base = Path(doc_path_for_source(row["source_path"])).parent
            type_doc = base / Path(owner.replace(".", "/")) / "README.md"
            if (ROOT / type_doc).is_file():
                row["doc_path"] = type_doc.as_posix()

    symbol_fields = ["symbol_id", "module", "submodule", "source_path", "owner", "kind", "name",
                     "qualified_name", "signature", "implementation", "start_line", "end_line",
                     "access", "modifiers", "source_revision", "doc_path", "doc_anchor"]
    public_symbols = [{field: row[field] for field in symbol_fields} for row in symbols]
    all_sources = []
    production_map = {}
    for row in symbols:
        production_map.setdefault(row["source_path"], []).append(row)
    for path in source_files:
        source_path = path.relative_to(ROOT).as_posix()
        rows = production_map.get(source_path, [])
        relative_parts = Path(source_path).relative_to(SOURCE_ROOT).parts
        module = relative_parts[0] if relative_parts else ""
        submodule = relative_parts[1] if len(relative_parts) > 1 else module
        related_refs = sorted({ref["requirement_id"] for ref in refs if ref["file"] == source_path})
        doc_path = doc_path_for_source(source_path)
        all_sources.append({
            "source_path": source_path, "source_role": "production_swift",
            "module": module, "submodule": submodule,
            "doc_path": doc_path, "requirement_ids": ";".join(related_refs),
            "related_tests": "", "symbol_count": len(rows),
            "implementation_body_count": sum(row["implementation"] == "IMPLEMENTATION" for row in rows),
            "source_revision": revision,
            "documentation_status": "DOCUMENTED" if (ROOT / doc_path).exists() else "MISSING",
        })
    for path in script_swift_files:
        source_path = path.relative_to(ROOT).as_posix()
        rows = production_map.get(source_path, [])
        all_sources.append({
            "source_path": source_path, "source_role": "swift_build_script", "module": "Build",
            "submodule": "macOS", "doc_path": f"{DOC_ROOT}/工程与测试.md", "requirement_ids": "",
            "related_tests": "", "symbol_count": len(rows),
            "implementation_body_count": sum(row["implementation"] == "IMPLEMENTATION" for row in rows),
            "source_revision": revision,
            "documentation_status": "DOCUMENTED" if (ROOT / f"{DOC_ROOT}/工程与测试.md").exists() else "MISSING",
        })
    test_functions = []
    test_root = ROOT / TEST_ROOT
    for path in sorted(test_root.rglob("*.swift")):
        relative = path.relative_to(ROOT).as_posix()
        nodes = swift_ast(relative, cache)
        lines = source_lines(relative, cache)
        for node in nodes:
            if node["kind"] == "func_decl" and node["name"].startswith("test") and node["body"]:
                type_node = nearest_containing(node, [item for item in nodes if item["kind"] == "type_decl"])
                owner = type_node["name"] if type_node else Path(relative).stem
                test_id = f"{relative}::{owner}::{node['name']}::{function_signature(node, lines)}"
                test_functions.append({"source_path": relative, "name": node["name"], "owner": owner,
                                       "test_id": test_id, "line": node["line"], "end_line": node["end_line"],
                                       "body": "\n".join(lines[node["line"] - 1:node["end_line"]])})
        all_sources.append({
            "source_path": relative, "source_role": "swift_test", "module": "Tests",
            "submodule": path.parent.name, "doc_path": f"{DOC_ROOT}/工程与测试.md",
            "requirement_ids": "", "related_tests": "", "symbol_count": len(nodes),
            "implementation_body_count": sum(node["kind"] in ("func_decl", "constructor_decl",
                                         "destructor_decl", "subscript_decl", "accessor_decl", "closure_expr")
                                         and node["body"] for node in nodes),
            "source_revision": revision,
            "documentation_status": "DOCUMENTED" if (ROOT / f"{DOC_ROOT}/工程与测试.md").exists() else "MISSING",
        })
    support = [(ROOT / "src/macos/Package.swift", "swiftpm_config")]
    support.extend((path, "resource") for path in sorted((ROOT / "src/macos/Resources").rglob("*")) if path.is_file())
    support.extend((path, "build_script") for path in sorted((ROOT / "scripts/macos").rglob("*"))
                   if path.is_file() and path.suffix != ".swift")
    support.extend((path, "index_tool") for path in (ROOT / "tools/indexing/function_index.py",
                                                       ROOT / "tools/indexing/tests/test_function_index.py") if path.exists())
    for path, role in support:
        relative = path.relative_to(ROOT).as_posix()
        all_sources.append({
            "source_path": relative, "source_role": role, "module": role, "submodule": path.parent.name,
            "doc_path": f"{DOC_ROOT}/工程与测试.md", "requirement_ids": "", "related_tests": "",
            "symbol_count": 0, "implementation_body_count": 0, "source_revision": revision,
            "documentation_status": "DOCUMENTED" if (ROOT / f"{DOC_ROOT}/工程与测试.md").exists() else "MISSING",
        })

    related_test_paths = {}
    for row in function_rows:
        for path in re.findall(r"src/macos/Tests/[^`<>\s;]+\.swift", row["test_evidence"]):
            related_test_paths.setdefault(row["source_path"], set()).add(path)
    for row in all_sources:
        row["related_tests"] = ";".join(sorted(related_test_paths.get(row["source_path"], set())))

    requirement_rows = []
    for ref in refs:
        matches = [row for row in symbols if row["source_path"] == ref["file"] and row_matches(row, ref["symbol"])]
        if matches:
            for row in matches:
                requirement_rows.append({
                    "requirement_id": ref["requirement_id"], "symbol_id": row["symbol_id"],
                    "source_path": row["source_path"], "qualified_name": row["qualified_name"],
                    "role": row["kind"], "requirement_doc": ref["requirement_doc"],
                    "doc_path": row["doc_path"], "doc_anchor": row["doc_anchor"],
                    "test_paths": ";".join(sorted(related_test_paths.get(row["source_path"], set()))),
                    "mapping_status": "MATCHED",
                })
        else:
            external = ref["symbol"].startswith((".", "NSApp.", "SMAppService."))
            requirement_rows.append({
                "requirement_id": ref["requirement_id"], "symbol_id": "", "source_path": ref["file"],
                "qualified_name": ref["symbol"],
                "role": "platform API or source expression" if external else "unmatched source reference",
                "requirement_doc": ref["requirement_doc"], "doc_path": module_doc_for_file(ref["file"]),
                "doc_anchor": "", "test_paths": "",
                "mapping_status": "PLATFORM_API" if external else "UNMATCHED",
            })

    validation_rows = []
    for test in test_functions:
        key = "xctest::" + test["test_id"]
        old = old_validation.get(key, {})
        validation_rows.append({
            "validation_id": key, "scope": test["owner"], "source_path": "", "symbol_id": "",
            "test_path": test["source_path"], "test_name": test["name"],
            "validation_type": "XCTest", "status": old.get("status", "NOT_RUN_IN_THIS_TASK"),
            "evidence": old.get("evidence", "测试函数存在于当前 SwiftPM 测试源码；本轮文档任务未运行 XCTest。"),
            "pending_condition": old.get("pending_condition", "在 macOS XCTest 环境运行。"),
        })
    python_tests = ROOT / "tools/indexing/tests/test_function_index.py"
    if python_tests.exists():
        python_text = read_limited_text(python_tests)
        for name in re.findall(r"^    def (test_[A-Za-z0-9_]+)\(", python_text, re.MULTILINE):
            key = "index-test::" + name
            old = old_validation.get(key, {})
            validation_rows.append({
                "validation_id": key, "scope": "function_index.py", "source_path": "tools/indexing/function_index.py",
                "symbol_id": "", "test_path": "tools/indexing/tests/test_function_index.py", "test_name": name,
                "validation_type": "Python unittest", "status": old.get("status", "NOT_RUN_IN_THIS_TASK"),
                "evidence": old.get("evidence", "现有索引工具回归测试；本轮结果待执行后记录。"),
                "pending_condition": old.get("pending_condition", "运行现有 22 项索引回归测试。"),
            })
    for key, scope, path, pending in (
        ("swiftpm-build", "macOS 产品构建", "src/macos/Package.swift", "本轮未修改产品源码，保留最近构建证据。"),
        ("xctest-suite", "macOS XCTest", "src/macos/Tests", "需在具备 XCTest 的 macOS 工具链运行。"),
        ("doc-index-check", "源码与文档索引", "tools/indexing/function_index.py", "运行本工具 --check 并处理缺文档项。"),
    ):
        old = old_validation.get(key, {})
        validation_rows.append({
            "validation_id": key, "scope": scope, "source_path": path, "symbol_id": "",
            "test_path": "", "test_name": "", "validation_type": "task status",
            "status": old.get("status", "NOT_RUN_IN_THIS_TASK"),
            "evidence": old.get("evidence", ""), "pending_condition": old.get("pending_condition", pending),
        })

    source_fields = ["source_path", "source_role", "module", "submodule", "doc_path", "requirement_ids",
                     "related_tests", "symbol_count", "implementation_body_count", "source_revision",
                     "documentation_status"]
    requirement_fields = ["requirement_id", "symbol_id", "source_path", "qualified_name", "role",
                          "requirement_doc", "doc_path", "doc_anchor", "test_paths", "mapping_status"]
    validation_fields = ["validation_id", "scope", "source_path", "symbol_id", "test_path", "test_name",
                         "validation_type", "status", "evidence", "pending_condition"]
    documented_count = sum(row["documentation_status"] == "DOCUMENTED" for row in function_rows)
    source_indexed_count = sum(row["documentation_status"] == "SOURCE_INDEXED" for row in function_rows)
    missing = [row for row in function_rows if row["documentation_status"] not in ("DOCUMENTED", "SOURCE_INDEXED")]
    duplicate_ids = len({row["symbol_id"] for row in symbols}) != len(symbols)
    if args.check:
        saved_symbols = {row.get("symbol_id", "") for row in read_csv_rows(MACOS)}
        saved_function_rows = {row.get("symbol_id", ""): row for row in read_csv_rows(FUNCTIONS)}
        stale = saved_symbols != {row["symbol_id"] for row in public_symbols} or set(saved_function_rows) != {
            row["symbol_id"] for row in function_rows}
        stale |= any(saved_function_rows.get(row["symbol_id"], {}).get(field, "") != str(row[field])
                     for row in function_rows
                     for field in ("source_revision", "start_line", "end_line", "doc_path", "doc_anchor",
                                   "caller_ids", "callee_ids"))
        stale_reviews = [row for row in function_rows if row["review_status"] in (
            "SOURCE_CHANGED", "SOURCE_UNCOMMITTED", "CALL_RELATION_CHANGED")]
        missing_source_docs = [row for row in all_sources if row["documentation_status"] != "DOCUMENTED"]
        links_broken = check_markdown_links()
        orphan_anchors = check_function_anchors(function_rows)
        production_count = sum(row["source_path"].startswith(SOURCE_ROOT + "/") for row in functions)
        print(f"{len(source_files)} 个生产 Swift 文件，{production_count} 个产品实现体、"
              f"{len(functions) - production_count} 个 Swift 构建脚本实现体，"
              f"{documented_count} 个独立说明锚点、{source_indexed_count} 个源码符号索引。")
        if missing:
            print(f"缺少函数文档及源码索引：{len(missing)}")
            for row in missing:
                print(f"  {row['source_path']}:{row['start_line']} {row['qualified_name']} -> "
                      f"{row['doc_path']}#{row['doc_anchor']}")
        if duplicate_ids:
            print("发现重复 Symbol_ID。")
        if stale:
            print("符号表与当前源码不一致；重新生成索引。")
        if stale_reviews:
            print(f"源码或调用关系变化后尚未重新阅读：{len(stale_reviews)} 个实现体。")
        if missing_source_docs:
            print(f"缺少源码、测试或构建文件说明：{len(missing_source_docs)} 项。")
        raise SystemExit(1 if missing or duplicate_ids or stale or stale_reviews or missing_source_docs or links_broken or orphan_anchors else 0)

    TABLES.mkdir(parents=True, exist_ok=True)
    write_csv(MACOS, symbol_fields, sorted(public_symbols,
              key=lambda row: (row["source_path"], int(row["start_line"]), row["qualified_name"])))
    write_csv(FUNCTIONS, FUNCTION_FIELDS, sorted(function_rows,
              key=lambda row: (row["source_path"], int(row["start_line"]), row["symbol_id"])))
    write_csv(SOURCE_MAP, source_fields, sorted(all_sources, key=lambda row: row["source_path"]))
    write_csv(REQ_MAP, requirement_fields, sorted(requirement_rows,
              key=lambda row: (row["requirement_id"], row["source_path"], row["qualified_name"])))
    write_csv(VALIDATION, validation_fields, sorted(validation_rows,
              key=lambda row: (row["validation_type"], row["test_path"], row["test_name"])))
    production_count = sum(row["source_path"].startswith(SOURCE_ROOT + "/") for row in functions)
    print(f"索引已写入：{len(source_files)} 个生产 Swift 文件、{production_count} 个产品实现体、"
          f"{len(functions) - production_count} 个 Swift 构建脚本实现体、{len(symbols)} 个符号、"
          f"{documented_count} 个独立说明锚点、{source_indexed_count} 个源码符号索引；"
          f"{len(requirement_rows)} 条需求映射、{len(validation_rows)} 条验证记录。")


if __name__ == "__main__":
    main()
