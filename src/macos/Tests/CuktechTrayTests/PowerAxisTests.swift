import XCTest
@testable import CuktechTray

final class PowerAxisTests: XCTestCase {
    func testConstantAndSmallVariationUseLocalRange() {
        let constant = PowerAxis(values: [32, 32, 32], minimumRange: 0.01)
        let variation = PowerAxis(values: [31.9, 32, 32.1], minimumRange: 0.01)

        XCTAssertLessThan(constant.lower, 32)
        XCTAssertGreaterThan(constant.upper, 32)
        XCTAssertLessThan(variation.upper - variation.lower, 5)
        XCTAssertLessThanOrEqual(variation.lower, 31.9)
        XCTAssertGreaterThanOrEqual(variation.upper, 32.1)

        let loadedPort = PowerAxis(values: [36.2, 36.4], minimumRange: 0.01)
        XCTAssertLessThan(loadedPort.upper - loadedPort.lower, 1)
    }

    func testPeakZeroSinglePointAndEmptyInputs() {
        let peak = PowerAxis(values: [32, 32, 65], minimumRange: 0.01)
        let fallingToZero = PowerAxis(values: [32, 31.9, 0], minimumRange: 0.01)
        let zero = PowerAxis(values: [0, 0], minimumRange: 0.01)
        let single = PowerAxis(values: [4.6], minimumRange: 0.01)
        let empty = PowerAxis(values: [], minimumRange: 0.1)

        XCTAssertGreaterThanOrEqual(peak.upper, 65)
        XCTAssertGreater(fallingToZero.lower, 0)
        XCTAssertGreaterThanOrEqual(fallingToZero.upper, 32)
        XCTAssertEqual(zero.lower, 0)
        XCTAssertGreaterThanOrEqual(zero.upper, 0.01)
        XCTAssertLessThan(single.lower, 4.6)
        XCTAssertGreaterThan(single.upper, 4.6)
        XCTAssertGreaterThanOrEqual(empty.upper - empty.lower, 0.1)
        XCTAssertTrue(empty.ticks.allSatisfy(\.isFinite))
    }

    func testMinimumRangeAndNonFiniteValues() {
        let axis = PowerAxis(values: [Double.nan, .infinity, 0.001], minimumRange: 0.1)

        XCTAssertGreaterThanOrEqual(axis.upper - axis.lower, 0.1)
        XCTAssertLessThan(axis.lower, 0.001)
        XCTAssertGreaterThan(axis.upper, 0.001)
    }

    func testAxisUsesOnlyVisiblePortsAndCurrentWindow() {
        let tracks = [
            [(time: 49.0, value: 500.0), (time: 50.0, value: 30.0),
             (time: 100.0, value: 31.0), (time: 101.0, value: 600.0)],
            [(time: 70.0, value: 900.0)],
            [(time: 70.0, value: 0.0)],
            [(time: 70.0, value: Double.nan), (time: 71.0, value: -1.0)]
        ]
        var visited = 0
        let selected = PowerAxis(tracks: tracks, ports: [0], window: 50...100, minimumRange: 0.01) {
            visited += 1
            return $0
        }
        XCTAssertEqual(visited, tracks[0].count)
        XCTAssertLessThanOrEqual(selected.lower, 30)
        XCTAssertGreaterThanOrEqual(selected.upper, 31)
        XCTAssertGreaterThan(selected.lower, 29)
        XCTAssertLessThan(selected.upper, 32)

        let withZero = PowerAxis(tracks: tracks, ports: [0, 2, 3], window: 50...100, minimumRange: 0.01) { $0 }
        XCTAssertGreater(withZero.lower, 0)
        XCTAssertGreaterThanOrEqual(withZero.upper, 31)
        XCTAssertLessThan(withZero.upper, 32)

        let noPorts = PowerAxis(tracks: tracks, ports: [], window: 50...100, minimumRange: 0.01) { $0 }
        XCTAssertEqual(noPorts.lower, 0)
        XCTAssertGreaterThanOrEqual(noPorts.upper, 0.01)
        let invalid = PowerAxis(tracks: tracks, ports: [3], window: 50...100, minimumRange: 0.01) { $0 }
        XCTAssertEqual(invalid, noPorts)
    }

    func testAllMetricsIncludeZerosAndPeaks() {
        for metric in LiveMetric.allCases {
            let stable = PowerAxis(values: [10, 10 + metric.minimumRange / 10],
                                   minimumRange: metric.minimumRange)
            XCTAssertLessThan(stable.lower, 10, metric.rawValue)
            XCTAssertGreaterThan(stable.upper, 10 + metric.minimumRange / 10, metric.rawValue)
            XCTAssertLessThan(stable.upper - stable.lower, metric.minimumRange * 4, metric.rawValue)

            let peak = PowerAxis(values: [0, 10, 25], minimumRange: metric.minimumRange)
            XCTAssertGreater(peak.lower, 0, metric.rawValue)
            XCTAssertGreaterThanOrEqual(peak.upper, 25, metric.rawValue)

            let zero = PowerAxis(values: [0], minimumRange: metric.minimumRange)
            XCTAssertEqual(zero.lower, 0, metric.rawValue)
            XCTAssertGreaterThanOrEqual(zero.upper + 1e-10, metric.minimumRange, metric.rawValue)
        }
    }

    func testChartClockAndFiltersSurviveClearing() {
        let model = PanelModel()
        XCTAssertNil(model.chartVisiblePorts)
        model.toggleChartPort(0)
        model.toggleChartPort(2)
        XCTAssertEqual(model.chartVisiblePorts, Set([1, 3]))
        model.toggleChartPort(0)
        XCTAssertEqual(model.chartVisiblePorts, Set([0, 1, 3]))
        model.setChartMetric(.current)
        model.setChartSeconds(900)
        model.chartSelectedRange = 20...30

        let first = model.chartProjection(at: 100)
        XCTAssertEqual(first.now, 100)
        XCTAssertEqual(model.chartProjection(at: 101).now, 101)
        model.clearChartProjection()
        XCTAssertEqual(model.chartProjection(at: 105).now, 105)
        XCTAssertEqual(model.chartVisiblePorts, Set([0, 1, 3]))
        XCTAssertEqual(model.chartMetric, .current)
        XCTAssertEqual(model.chartSeconds, 900)
        XCTAssertEqual(model.chartSelectedRange, 20...30)

        model.toggleChartPort(nil)
        XCTAssertNil(model.chartVisiblePorts)
        model.setChartMetric(.voltage)
        XCTAssertNil(model.chartSelectedRange)
    }
}
