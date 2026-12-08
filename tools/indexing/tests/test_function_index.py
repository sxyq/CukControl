import csv
import tempfile
import unittest
from pathlib import Path

from tools.indexing import function_index as index


def symbol(**changes):
    row = {
        "platform": "macOS", "file": "src/macos/Sources/Module/File.swift", "owner": "Panel",
        "kind": "method", "name": "run", "qualified_name": "Panel.run", "signature": "func run()",
        "implementation": "IMPLEMENTATION", "line": "10", "end_line": "15", "span_lines": "6",
        "reviewed_revision": "abc123", "status": "REVIEWED_OK", "requirement_ids": "R-01",
        "caller_evidence": "caller", "issue_id": "", "finding": "", "fix_commit": "",
        "test_evidence": "", "performance_risk": "", "verification": "", "remaining_risk": "",
    }
    row.update(changes)
    return row


class FunctionIndexTests(unittest.TestCase):
    def choose(self, current, previous, used=(), current_rows=None):
        ledger = {index.ledger_key(row): row for row in previous}
        return index.match_previous(current, ledger, set(used), current_rows or [current])

    def test_one_source_maps_to_multiple_function_documents(self):
        source = "src/macos/Sources/CuktechTray/Dashboard/PanelView.swift"
        functions = [
            {"symbol_id": "panel-body", "source_path": source, "owner": "PanelView",
             "kind": "getter", "name": "get", "qualified_name": "PanelView.body",
             "signature": "var body: some View { get }", "start_line": "10"},
            {"symbol_id": "panel-chart", "source_path": source, "owner": "PanelView",
             "kind": "method", "name": "chartSection", "qualified_name": "PanelView.chartSection(compact:)",
             "signature": "func chartSection(compact: Bool)", "start_line": "20"},
            {"symbol_id": "panel-container", "source_path": source, "owner": "PanelView.body",
             "kind": "closure", "name": "closure", "qualified_name": "PanelView.body.closure@container",
             "signature": "closure()", "start_line": "21", "end_line": "23"},
            {"symbol_id": "panel-button", "source_path": source,
             "owner": "PanelView.body.closure@container", "kind": "closure", "name": "closure",
             "qualified_name": "PanelView.body.closure@container.closure@button",
             "signature": "closure()", "start_line": "25", "end_line": "27"},
        ]
        parent_context = "a" * 24
        child_context = "b" * 24
        functions.extend([
            {"symbol_id": "panel-run", "source_path": source, "owner": "PanelView",
             "kind": "method", "name": "run", "qualified_name": "PanelView.run()",
             "signature": "func run()", "start_line": "10", "end_line": "30"},
            {"symbol_id": "panel-parent", "source_path": source, "owner": "PanelView.run()",
             "kind": "closure", "name": "closure",
             "qualified_name": f"PanelView.run().closure@{parent_context}", "signature": "closure()",
             "start_line": "17", "end_line": "19"},
            {"symbol_id": "panel-collision-a", "source_path": source, "owner": "PanelView.run()",
             "kind": "closure", "name": "closure",
             "qualified_name": f"PanelView.run().closure@{parent_context}-{child_context}",
             "signature": "closure()", "start_line": "21", "end_line": "23"},
            {"symbol_id": "panel-collision-b", "source_path": source,
             "owner": f"PanelView.run().closure@{parent_context}", "kind": "closure", "name": "closure",
             "qualified_name": f"PanelView.run().closure@{parent_context}.closure@{child_context}",
             "signature": "closure()", "start_line": "25", "end_line": "27"},
        ])
        symbols = [
            {"source_path": source, "implementation": "TYPE", "kind": "struct",
             "qualified_name": "PanelView"},
        ]
        source_lines = [""] * 30
        source_lines[20:23] = ["if condition {", "return", "}"]
        source_lines[24:27] = ["if buttonPressed {", "return", "}"]

        paths = index.assign_function_doc_paths(functions, symbols, {source: source_lines})

        self.assertNotEqual(paths["panel-body"], paths["panel-chart"])
        self.assertNotEqual(paths["panel-container"], paths["panel-button"])
        self.assertEqual(paths["panel-body"],
                         "docs/20-源码实现/macOS/CuktechTray/Dashboard/PanelView/PanelView/body.md")
        self.assertTrue(paths["panel-container"].endswith("/body/closures/container.md"))
        self.assertTrue(paths["panel-button"].endswith("/body/closures/container-button.md"))
        self.assertNotEqual(paths["panel-collision-a"], paths["panel-collision-b"])
        extension_source = "src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift"
        extension_member = {"symbol_id": "ble-discover", "source_path": extension_source,
                            "owner": "CBMibleLink: CBCentralManagerDelegate", "kind": "method",
                            "name": "centralManager",
                            "qualified_name": "CBMibleLink: CBCentralManagerDelegate.centralManager(_:didDiscover:advertisementData:rssi:)",
                            "signature": "func centralManager(_:didDiscover:advertisementData:rssi:)",
                            "start_line": "80"}
        extension_symbols = [
            {"source_path": extension_source, "implementation": "TYPE", "kind": "class",
             "qualified_name": "CBMibleLink"},
            {"source_path": extension_source, "implementation": "TYPE", "kind": "extension",
             "qualified_name": "CBMibleLink: CBCentralManagerDelegate"},
        ]
        extension_path = index.assign_function_doc_paths(
            [extension_member], extension_symbols, {extension_source: []})["ble-discover"]
        self.assertTrue(extension_path.endswith(
            "/CuktechBle/Connection/CBMibleLink/CBMibleLink/centralmanager-diddiscover-advertisementdata-rssi.md"))
        self.assertEqual(index.doc_path_for_source(source),
                         "docs/20-源码实现/macOS/CuktechTray/Dashboard/PanelView/README.md")

    def test_line_move_and_path_alias_keep_same_symbol(self):
        old = symbol(file="mac/Sources/Module/File.swift", line="10", end_line="15")
        new = symbol(line="30", end_line="35")
        self.assertEqual(self.choose(new, [old])[1], old)

    def test_file_rename_or_move_does_not_transfer_state(self):
        old = symbol()
        for path in ("src/macos/Sources/Module/Renamed.swift", "src/macos/Sources/Other/File.swift"):
            self.assertIsNone(self.choose(symbol(file=path), [old])[0])

    def test_function_rename_does_not_transfer_state(self):
        self.assertIsNone(self.choose(symbol(name="start", qualified_name="Panel.start"), [symbol()])[0])

    def test_unique_signature_change_maps_for_diff_invalidation(self):
        old = symbol()
        new = symbol(signature="func run(value: Int)")
        self.assertEqual(self.choose(new, [old])[1], old)
        self.assertEqual(index.checked_review_status(old["status"], old["reviewed_revision"], (10, 15), [(10, 10)], []), "STALE")

    def test_overload_maps_only_matching_signature(self):
        old_a = symbol(signature="func run()", line="10", end_line="15")
        old_b = symbol(signature="func run(value: Int)", line="20", end_line="25")
        new = symbol(signature="func run(value: Int)", line="40", end_line="45")
        self.assertEqual(self.choose(new, [old_a, old_b])[1], old_b)

    def test_duplicate_overload_signature_is_ambiguous(self):
        old_a = symbol(signature="func run()", line="10", end_line="15")
        old_b = symbol(signature="func run()", line="20", end_line="25")
        self.assertIsNone(self.choose(symbol(signature="func run()", line="40", end_line="45"), [old_a, old_b])[0])

    def test_nested_function_identity_includes_parent(self):
        old = symbol(kind="nested_function", owner="Panel.run", name="parse", qualified_name="Panel.run::parse")
        new = symbol(kind="nested_function", owner="Panel.stop", name="parse", qualified_name="Panel.stop::parse")
        self.assertIsNone(self.choose(new, [old])[0])

    def test_closure_line_shift_maps_unique_signature(self):
        old = symbol(kind="closure", owner="Panel.run", name="closure@11:8",
                     qualified_name="Panel.run::closure@11:8", signature="closure(value)")
        new = symbol(kind="closure", owner="Panel.run", name="closure@31:8",
                     qualified_name="Panel.run::closure@31:8", signature="closure(value)", line="31", end_line="31")
        self.assertEqual(self.choose(new, [old])[1], old)

    def test_added_closure_disambiguates_only_when_signature_is_unique(self):
        old = symbol(kind="closure", owner="Panel.run", name="closure@11:8",
                     qualified_name="Panel.run::closure@11:8", signature="closure(value)")
        other = symbol(kind="closure", owner="Panel.run", name="closure@12:8",
                        qualified_name="Panel.run::closure@12:8", signature="closure(error)", line="12", end_line="12")
        current = symbol(kind="closure", owner="Panel.run", name="closure@31:8",
                         qualified_name="Panel.run::closure@31:8", signature="closure(value)", line="31", end_line="31")
        current["_source_context"] = ""
        self.assertEqual(self.choose(current, [old], current_rows=[current, other])[1], old)
        duplicate = symbol(kind="closure", owner="Panel.run", name="closure@32:8",
                           qualified_name="Panel.run::closure@32:8", signature="closure(value)", line="32", end_line="32")
        duplicate["_source_context"] = ""
        self.assertIsNone(self.choose(current, [old], current_rows=[current, duplicate])[0])
        self.assertEqual(index.logical_ledger_key(other), index.logical_ledger_key(old))

    def test_exact_duplicate_closure_identities_keep_review_across_generations(self):
        first = symbol(kind="closure", owner="Panel.run", name="closure@11:8",
                       qualified_name="Panel.run::closure@11:8", signature="closure()",
                       reviewed_revision="abc123", status="REVIEWED_OK")
        second = symbol(kind="closure", owner="Panel.run", name="closure@21:8",
                        qualified_name="Panel.run::closure@21:8", signature="closure()",
                        reviewed_revision="abc123", status="FIXED")
        current_rows = [first.copy(), second.copy()]
        previous_rows = [first, second]

        for _ in range(2):
            matched_rows = []
            for current in current_rows:
                key, previous = self.choose(current, previous_rows, current_rows=current_rows)
                self.assertEqual(key, index.ledger_key(current))
                self.assertEqual(previous["status"], current["status"])
                self.assertEqual(index.checked_review_status(
                    previous["status"], previous["reviewed_revision"],
                    (int(current["line"]), int(current["end_line"])), [], []), previous["status"])
                matched_rows.append(previous.copy())
            previous_rows = matched_rows

    def test_closure_insert_delete_and_reorder_do_not_reuse_changed_reviews(self):
        old = symbol(kind="closure", owner="Panel.run", name="closure@11:8",
                     qualified_name="Panel.run::closure@11:8", signature="closure()",
                     reviewed_revision="abc123", status="REVIEWED_OK")
        shifted = symbol(kind="closure", owner="Panel.run", name="closure@31:8",
                         qualified_name="Panel.run::closure@31:8", signature="closure()")
        inserted = symbol(kind="closure", owner="Panel.run", name="closure@41:8",
                          qualified_name="Panel.run::closure@41:8", signature="closure()")
        shifted["_source_context"] = ""
        inserted["_source_context"] = ""
        self.assertIsNone(self.choose(shifted, [old], current_rows=[shifted, inserted])[0])

        removed = symbol(kind="method", owner="Panel", name="stop", qualified_name="Panel.stop")
        self.assertIsNone(self.choose(removed, [old], current_rows=[removed])[0])

        old_first = old | {"implementation": "IMPLEMENTATION", "line": "11", "end_line": "11"}
        old_second = old | {"name": "closure@21:8", "qualified_name": "Panel.run::closure@21:8",
                            "line": "21", "end_line": "21", "implementation": "IMPLEMENTATION",
                            "_source_context": "second closure body"}
        old_first["_source_context"] = "first closure body"
        new_first = old_first | {"line": "41", "end_line": "41"}
        new_second = old_second | {"line": "31", "end_line": "31"}
        for current, previous in ((new_second, old_second), (new_first, old_first)):
            key, matched = self.choose(current, [old_first, old_second],
                                       current_rows=[new_first, new_second])
            self.assertEqual(key, index.ledger_key(previous))
            self.assertEqual(index.checked_review_status(
                matched["status"], matched["reviewed_revision"],
                (int(current["line"]), int(current["end_line"])),
                [(int(current["line"]), int(current["end_line"]))], []), "STALE")
        changed = new_first | {"_source_context": "edited closure body"}
        self.assertIsNone(self.choose(changed, [old_first, old_second],
                                      current_rows=[changed, new_second])[0])

    def test_exact_duplicate_closure_identity_stales_when_diff_overlaps_body(self):
        old = symbol(kind="closure", owner="Panel.run", name="closure@11:8",
                     qualified_name="Panel.run::closure@11:8", signature="closure()",
                     reviewed_revision="abc123", status="REVIEWED_OK", implementation="IMPLEMENTATION")
        current = old | {"implementation": "IMPLEMENTATION"}
        sibling = symbol(kind="closure", owner="Panel.run", name="closure@21:8",
                         qualified_name="Panel.run::closure@21:8", signature="closure()")
        key, matched = self.choose(current, [old], current_rows=[current, sibling])
        self.assertEqual(key, index.ledger_key(old))
        self.assertEqual(index.checked_review_status(
            matched["status"], matched["reviewed_revision"], (11, 15), [(12, 12)], []), "STALE")

    def test_removed_closure_and_deleted_function_do_not_map(self):
        old = symbol(kind="closure", owner="Panel.run", name="closure@11:8",
                     qualified_name="Panel.run::closure@11:8", signature="closure(value)")
        current = symbol(kind="method", name="stop", qualified_name="Panel.stop")
        self.assertIsNone(self.choose(current, [old])[0])

    def test_split_and_merge_candidates_remain_unmatched(self):
        old = symbol(name="parseAll", qualified_name="Panel.parseAll")
        split = [symbol(name="parseHeader", qualified_name="Panel.parseHeader"),
                 symbol(name="parseBody", qualified_name="Panel.parseBody")]
        self.assertIsNone(self.choose(split[0], [old])[0])
        self.assertIsNone(self.choose(split[1], [old])[0])
        old_parts = [symbol(name="parseHeader", qualified_name="Panel.parseHeader"),
                     symbol(name="parseBody", qualified_name="Panel.parseBody")]
        self.assertIsNone(self.choose(symbol(name="parseAll", qualified_name="Panel.parseAll"), old_parts)[0])

    def test_initializer_and_accessor_kinds_do_not_cross_match(self):
        initializer = symbol(kind="initializer", name="init", qualified_name="Panel.init", signature="init()")
        accessor = symbol(kind="accessor", name="get", qualified_name="Panel.mode::get", signature="var mode: Int")
        self.assertIsNone(self.choose(accessor, [initializer])[0])
        self.assertIsNone(self.choose(initializer, [accessor])[0])

    def test_deleted_and_stale_history_do_not_reenter_matching(self):
        for state in ("DELETED", "STALE"):
            old = symbol(status=state, line="1", end_line="3")
            self.assertIsNone(self.choose(symbol(line="20", end_line="22"), [old])[0])
        deleted = symbol(status="DELETED")
        self.assertIsNone(self.choose(symbol(), [deleted])[0])

    def test_missing_commit_and_dirty_worktree_require_verification(self):
        self.assertEqual(index.checked_review_status("REVIEWED_OK", "missing", (10, 15), None, []), "NEEDS_VERIFICATION")
        self.assertEqual(index.checked_review_status("REVIEWED_OK", "abc+working-tree", (10, 15), [], []), "NEEDS_VERIFICATION")
        self.assertEqual(index.checked_review_status("REVIEWED_OK", "", (10, 15), [], []), "NEEDS_VERIFICATION")
        self.assertIsNone(index.changed_ranges("not-a-real-commit", "src/macos/Sources/missing.swift"))

    def test_verification_reason_deduplicates_across_generation(self):
        reason = "CodeGraph 直接调用方在审阅版本后发生变更，调用条件需重新核对。"
        existing = f"审阅版本缺失; {reason}; {reason}"
        once = index.append_verification_note(existing, reason)
        self.assertEqual(once, f"审阅版本缺失; {reason}")
        self.assertEqual(index.append_verification_note(once, reason), once)

    def test_unmodified_source_and_nonoverlapping_line_shift_keep_state(self):
        self.assertEqual(index.checked_review_status("REVIEWED_OK", "abc123", (30, 35), [], [(1, 8)]), "REVIEWED_OK")

    def test_platforms_do_not_cross_match(self):
        windows = symbol(platform="Windows")
        self.assertIsNone(self.choose(symbol(platform="macOS"), [windows])[0])

    def test_archive_is_idempotent_and_not_loaded_as_active_ledger(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            active_path = root / "active.csv"
            archive_path = root / "archive.csv"
            with active_path.open("w", encoding="utf-8-sig", newline="") as stream:
                writer = csv.DictWriter(stream, fieldnames=index.AUDIT_FIELDS, lineterminator="\n")
                writer.writeheader()
                writer.writerow(symbol())
            archived = index.archive_entry(symbol(status="STALE"), [symbol()])
            self.assertEqual(index.append_archive([archived], archive_path), 1)
            self.assertEqual(index.append_archive([archived], archive_path), 0)
            original_audit = index.AUDIT
            index.AUDIT = active_path
            try:
                self.assertEqual(len(index.load_ledger()), 1)
            finally:
                index.AUDIT = original_audit
            with archive_path.open(encoding="utf-8-sig", newline="") as stream:
                self.assertEqual(len(list(csv.DictReader(stream))), 1)

    def test_archive_keeps_each_ambiguous_current_target_without_state_transfer(self):
        old = symbol(status="STALE", kind="closure", owner="Panel.run", name="closure@11:8",
                     qualified_name="Panel.run::closure@11:8", signature="closure(value)")
        first = symbol(qualified_name="Panel.run::closure@31:8", kind="closure",
                       owner="Panel.run", name="closure@31:8", signature="closure(value)")
        second = symbol(qualified_name="Panel.run::closure@32:8", kind="closure",
                        owner="Panel.run", name="closure@32:8", signature="closure(value)")
        archived = index.archive_entry(old, [first, second])

        self.assertEqual(archived["archive_status"], "UNRESOLVED_HISTORY")
        self.assertIn("Panel.run::closure@31:8", archived["current_target"])
        self.assertIn("Panel.run::closure@32:8", archived["current_target"])
        self.assertIn("2个候选", archived["archive_reason"])


if __name__ == "__main__":
    unittest.main()
