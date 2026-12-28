import XCTest
@testable import CuktechTray
import CuktechCore

final class QuickDeleteTests: XCTestCase {
    private func makeEntry(startEpoch: TimeInterval, duration: TimeInterval = 30) -> CaptureArchiveEntry {
        let start = Date(timeIntervalSince1970: startEpoch)
        let end = start.addingTimeInterval(duration)
        let results = (1...4).map { port in
            var result = CaptureResult(
                portIndex: port,
                startedAt: start,
                endedAt: end,
                stats: CaptureAccumulator(startedAt: start),
                reason: .stopped,
                firmware: nil
            )
            result.deviceAddress = "TEST:00:00:00:00:01"
            return result
        }
        return CaptureArchiveEntry(records: results)
    }

    func testQuickDeleteAndUndoRestoresSummaries() {
        let model = PanelModel()
        let first = makeEntry(startEpoch: 1_700_000_000)
        let second = makeEntry(startEpoch: 1_700_001_000)
        model.archiveSummaries = first.records + second.records

        model.quickDeleteCapture(first)
        XCTAssertEqual(Set(model.archiveSummaries.map(\.archiveGroupID)), [second.id])
        XCTAssertEqual(model.undoableDeletion?.id, first.id)
        XCTAssertEqual(model.undoableDeletion?.label, first.timeRange)

        let restoredID = model.undoQuickDeleteCapture()
        XCTAssertEqual(restoredID, first.id)
        XCTAssertNil(model.undoableDeletion)
        XCTAssertEqual(Set(model.archiveSummaries.map(\.archiveGroupID)), [first.id, second.id])
    }

    func testSecondQuickDeleteReplacesUndoBanner() {
        let model = PanelModel()
        let first = makeEntry(startEpoch: 1_700_002_000)
        let second = makeEntry(startEpoch: 1_700_003_000)
        model.archiveSummaries = first.records + second.records

        model.quickDeleteCapture(first)
        XCTAssertEqual(model.undoableDeletion?.id, first.id)

        model.quickDeleteCapture(second)
        XCTAssertEqual(model.undoableDeletion?.id, second.id)
        XCTAssertTrue(model.archiveSummaries.isEmpty)

        // Cancel pending background timer via undo so no async disk work remains after test exit.
        let restoredID = model.undoQuickDeleteCapture()
        XCTAssertEqual(restoredID, second.id)
        XCTAssertNil(model.undoableDeletion)
        XCTAssertEqual(Set(model.archiveSummaries.map(\.archiveGroupID)), [second.id])
    }
}
