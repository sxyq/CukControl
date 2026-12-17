import XCTest
@testable import CuktechCore

final class PowerHistoryTests: XCTestCase {
    private let deviceID = "device"
    private let sessionID = UUID()

    private func sample(_ port: Int, _ time: Double, _ watts: Double, state: UInt8? = nil,
                        owner: Int? = nil, passenger: Bool = false,
                        source: PortSampleSource = .poll, maximumInterval: Double? = nil) -> PortHistorySample {
        let voltage = watts > 0 ? 20.0 : 0.0
        let current = watts > 0 ? watts / voltage : 0.0
        let data = PortData(state: state ?? (watts > 0 ? 0x01 : 0), code: 0,
                            current: current, voltage: voltage)
        return PortHistorySample(deviceID: deviceID, portIndex: port, sessionID: sessionID,
            wallTime: Date(timeIntervalSince1970: time), monotonicTime: time,
            source: source, data: data, sharedOwner: owner, isSharedPassenger: passenger,
            maximumInterval: maximumInterval)
    }

    private func measured(_ port: Int, _ time: Double, _ watts: Double, state: UInt8? = nil,
                          owner: Int? = nil, source: PortSampleSource = .poll) -> PortHistoryEvent {
        .measured(sample(port, time, watts, state: state, owner: owner, source: source))
    }

    private func missing(_ port: Int, _ time: Double) -> PortHistoryEvent {
        .missing(PortHistoryBoundary(deviceID: deviceID, portIndex: port, sessionID: sessionID,
            wallTime: Date(timeIntervalSince1970: time), monotonicTime: time))
    }

    func testIdleZeroRemainsContinuous() {
        var history = PowerHistory(deviceID: deviceID)
        for time in 100...102 { history.record(measured(1, Double(time), 0)) }
        let track = history.chartProjection(60, at: 102).readings[0][0]
        XCTAssertEqual(track.map(\.value), [0, 0, 0])
        XCTAssertEqual(Set(track.map(\.segment)).count, 1)
        XCTAssertTrue(history.cumulativeOutput(port: 0)[1].hasMeasuredInterval)

        var transition = PowerHistory(deviceID: deviceID)
        transition.record(measured(1, 100, 0, state: 0))
        transition.record(measured(1, 101, 0, state: 0))
        transition.record(measured(1, 102, 20, state: 1))
        let changedState = transition.chartProjection(60, at: 102).readings[0][0]
        XCTAssertEqual(changedState.map(\.value), [0, 0, 20])
        XCTAssertEqual(Set(changedState.map(\.segment)).count, 1)
    }

    func testPollGapBeyondFiniteLimitBreaksSeries() {
        var history = PowerHistory(deviceID: deviceID)
        history.record(measured(1, 100, 20))
        history.record(measured(1, 106, 20))
        let track = history.chartProjection(60, at: 106).readings[0][0]
        XCTAssertEqual(track.map(\.segment), [0, 1])
        XCTAssertFalse(history.cumulativeOutput(port: 0)[1].hasMeasuredInterval)
    }

    func testTenSecondPollingUsesFiniteGapLimit() {
        var history = PowerHistory(deviceID: deviceID)
        history.record(.measured(sample(1, 100, 20, maximumInterval: 15)))
        history.record(.measured(sample(1, 110, 20, maximumInterval: 15)))
        history.record(.measured(sample(1, 126, 20, maximumInterval: 15)))

        let projection = history.chartProjection(60, at: 126)
        XCTAssertEqual(projection.readings[0][0].map(\.segment), [0, 0, 1])
        XCTAssertEqual(projection.maximumSampleAge[0], 15)
        XCTAssertEqual(projection.boundaryCounts[0], [1, 0, 0])
    }

    func testInterleavedPortUpdatesDoNotBreakHistory() {
        var history = PowerHistory(deviceID: deviceID)
        history.record(measured(1, 100, 20))
        history.record(measured(2, 101, 8))
        history.record(measured(1, 102, 20))
        let projection = history.chartProjection(60, at: 102)
        XCTAssertEqual(projection.readings[0][0].map(\.segment), [0, 0])
        XCTAssertEqual(history.statistics(port: 0).outputEnergyWh, 20 * 2 / 3600, accuracy: 0.000001)
    }

    func testDifferentPortsWithinMinStepAreRetained() {
        var history = PowerHistory(deviceID: deviceID)
        history.record(measured(1, 100, 10))
        history.record(measured(2, 100.1, 5))
        history.record(measured(1, 100.2, 12))
        let projection = history.chartProjection(60, at: 101)
        XCTAssertEqual(projection.readings[0][0].count, 2)
        XCTAssertEqual(projection.readings[0][1].count, 1)
    }

    func testDuplicateSampleDoesNotDuplicateEnergy() {
        var history = PowerHistory(deviceID: deviceID)
        history.record(measured(1, 100, 10))
        history.record(measured(1, 100, 10, source: .push))
        history.record(measured(1, 101, 10))
        XCTAssertEqual(history.chartProjection(60, at: 101).readings[0][0].count, 2)
        XCTAssertEqual(history.statistics(port: 0).outputEnergyWh, 10 / 3600, accuracy: 0.000001)
    }

    func testActualMissingReadingBreaksSeries() {
        var history = PowerHistory(deviceID: deviceID)
        history.record(measured(1, 100, 20))
        history.record(measured(1, 101, 20))
        history.record(missing(1, 102))
        history.record(measured(1, 103, 20))
        history.record(measured(1, 104, 20))
        let projection = history.chartProjection(60, at: 104)
        let track = projection.readings[0][0]
        XCTAssertEqual(track.map(\.segment), [0, 0, 1, 1])
        XCTAssertEqual(projection.boundaries[0], [102])
        XCTAssertEqual(projection.boundaryCounts[0], [1, 0, 0])
        XCTAssertEqual(history.statistics(port: 0).outputEnergyWh, 20 * 2 / 3600, accuracy: 0.000001)
    }

    func testDisconnectReconnectCreatesNewSegment() {
        var history = PowerHistory(deviceID: deviceID)
        history.record(measured(1, 100, 10))
        history.record(measured(1, 101, 10))
        history.record(.disconnected(PortHistoryBoundary(deviceID: deviceID, sessionID: sessionID,
            wallTime: Date(timeIntervalSince1970: 102), monotonicTime: 102)))
        let nextSession = UUID()
        let next = PortHistorySample(deviceID: deviceID, portIndex: 1, sessionID: nextSession,
            wallTime: Date(timeIntervalSince1970: 103), monotonicTime: 103, source: .poll,
            data: PortData(state: 1, code: 0, current: 0.5, voltage: 20))
        history.record(.measured(next))
        let track = history.chartProjection(60, at: 103).readings[0][0]
        XCTAssertEqual(track.map(\.segment), [0, 0, 1])
        XCTAssertEqual(history.chartProjection(60, at: 103).boundaryCounts[0], [0, 1, 0])
        XCTAssertEqual(history.statistics(port: 0).outputEnergyWh, 10 / 3600, accuracy: 0.000001)
    }

    func testOutOfOrderPushDoesNotOverwriteNewSample() {
        var history = PowerHistory(deviceID: deviceID)
        history.record(measured(1, 100, 10, source: .push))
        history.record(measured(1, 102, 12, source: .poll))
        history.record(measured(1, 101, 50, source: .push))
        history.record(measured(1, 103, 14, source: .push))
        let track = history.chartProjection(60, at: 103).readings[0][0]
        XCTAssertEqual(track.map(\.value), [10, 12, 14])
        XCTAssertEqual(history.chartProjection(60, at: 103).latest[0]?.monotonicTime, 103)
    }

    func testSharedChannelDoesNotDoubleCount() {
        var history = PowerHistory(deviceID: deviceID)
        history.record(measured(3, 100, 30, state: 0x11, owner: 3))
        history.record(.sharedPassenger(sample(4, 100, 30, state: 0x11, owner: 3, passenger: true)))
        history.record(measured(3, 101, 30, state: 0x11, owner: 3))
        XCTAssertEqual(history.statistics(port: 2).outputEnergyWh, 30 / 3600, accuracy: 0.000001)
        XCTAssertEqual(history.statistics(port: 3).outputEnergyWh, 0, accuracy: 0.000001)
        let projection = history.chartProjection(60, at: 101)
        XCTAssertTrue(projection.hasSharedHistory)
        XCTAssertEqual(projection.boundaryCounts[3], [0, 0, 1])
    }

    func testHistoryRetainsConfiguredTimeWindow() {
        var history = PowerHistory(deviceID: deviceID)
        for time in [0.0, 600, 1800, 1801] { history.record(measured(1, time, 1)) }
        history.record(measured(2, 1800, 1))
        history.record(measured(2, 1800.5, 1))
        let projection = history.chartProjection(3600, at: 1801)
        XCTAssertEqual(projection.readings[0][0].first?.time, 600)
        XCTAssertEqual(projection.retainedSeconds[0], 1201)
        XCTAssertEqual(projection.retainedSeconds[1], 0.5)
    }

    func testHistoryStorageRemainsBounded() {
        var history = PowerHistory(deviceID: deviceID)
        for index in 0...(PowerHistory.eventLimit + 20) {
            for port in 1...4 { history.record(measured(port, Double(index) / 10, 1)) }
        }
        XCTAssertEqual(history.count, PowerHistory.eventLimit * 4)
        XCTAssertLessThanOrEqual(history.storageCount, PowerHistory.eventLimit * 6)
    }

    func testCumulativeOutputSkipsRealGaps() {
        var history = PowerHistory(deviceID: deviceID)
        history.record(measured(1, 100, 10))
        history.record(measured(1, 101, 10))
        history.record(missing(1, 102))
        history.record(measured(1, 103, 20))
        history.record(measured(1, 104, 20))
        let output = history.cumulativeOutput(port: 0)
        XCTAssertFalse(output[2].hasMeasuredInterval)
        XCTAssertFalse(output[3].hasMeasuredInterval)
        XCTAssertEqual(output.last?.outputEnergyWh ?? 0, 30 / 3600, accuracy: 0.000001)
    }

    func testDemoContainsValidSamples() {
        let history = PowerHistory.demo(samples: 8, now: 100)
        let projection = history.chartProjection(60, at: 100)
        XCTAssertTrue(projection.readings[0][0].contains { $0.value == 0 })
        XCTAssertFalse(projection.readings[0][1].isEmpty)
        XCTAssertTrue(projection.hasSharedHistory)
        XCTAssertTrue(projection.readings[0][2].contains { $0.sharedOwner == 3 })
    }

    func testProjectionCacheInvalidation() {
        var history = PowerHistory(deviceID: deviceID)
        history.record(measured(1, 100, 10))
        var cache = PowerChartProjectionCache()
        let first = cache.projection(for: history, deviceID: deviceID, seconds: 60, at: 101)
        history.record(measured(1, 101, 20))
        let second = cache.projection(for: history, deviceID: deviceID, seconds: 60, at: 102)
        XCTAssertNotEqual(first, second)
        XCTAssertEqual(second.readings[0][0].count, 2)
    }
}
