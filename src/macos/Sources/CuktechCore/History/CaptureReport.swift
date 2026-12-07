import Foundation

public enum CaptureReportMetric: String, CaseIterable {
    case power = "功率", voltage = "电压", current = "电流", energy = "Wh", charge = "mAh"

    public var index: Int {
        switch self {
        case .power: return 0
        case .voltage: return 1
        case .current: return 2
        case .energy: return 3
        case .charge: return 4
        }
    }

    public var unit: String {
        switch self { case .power: "W"; case .voltage: "V"; case .current: "A"; case .energy: "Wh"; case .charge: "mAh" }
    }

    public func value(_ point: CaptureReportPoint) -> Double {
        if point.sample.sharedPassenger == true { return -1 }
        return switch self {
        case .power: point.sample.power
        case .voltage: point.sample.voltage
        case .current: point.sample.current
        case .energy: point.energyWh
        case .charge: point.chargeMAh
        }
    }

    public static func maxima(for points: [CaptureReportPoint]) -> [Double] {
        var maxima = Array(repeating: 0.0, count: allCases.count)
        for point in points {
            for metric in allCases {
                maxima[metric.index] = max(maxima[metric.index], metric.value(point))
            }
        }
        return maxima
    }
}

public struct CaptureReportPoint: Identifiable {
    public let id: String
    public let time: Date
    public let sample: CaptureSample
    public let energyWh: Double
    public let chargeMAh: Double
    public let segment: String
    public let isBoundary: Bool

    public init(id: String, time: Date, sample: CaptureSample, energyWh: Double, chargeMAh: Double,
                segment: String, isBoundary: Bool) {
        self.id = id
        self.time = time
        self.sample = sample
        self.energyWh = energyWh
        self.chargeMAh = chargeMAh
        self.segment = segment
        self.isBoundary = isBoundary
    }
}

public struct CaptureReportTotals {
    public var energyWh = 0.0
    public var chargeMAh = 0.0
    public var retainedObservedSeconds = 0.0
    public var unretainedSampleSeconds = 0.0
    public var effectiveSeconds = 0.0
    public var peakPower = 0.0
    public var sampleCount = 0
    public var containsSharedChannel = false

    mutating func add(_ value: Self) {
        energyWh += value.energyWh
        chargeMAh += value.chargeMAh
        retainedObservedSeconds += value.retainedObservedSeconds
        unretainedSampleSeconds += value.unretainedSampleSeconds
        effectiveSeconds += value.effectiveSeconds
        peakPower = max(peakPower, value.peakPower)
        sampleCount += value.sampleCount
        containsSharedChannel = containsSharedChannel || value.containsSharedChannel
    }
}

struct CaptureReportPiece {
    let record: CaptureResult
    let range: ClosedRange<Date>
    let isWholeRecord: Bool
    var retainedObservedSeconds = 0.0

    private func unretainedSamples(in requested: ClosedRange<Date>) -> Double {
        guard !record.stats.hasCompleteSamples else { return 0 }
        let omittedFrom = record.stats.samples.last.map { record.startedAt.addingTimeInterval($0.t) } ?? record.startedAt
        let lower = max(max(range.lowerBound, requested.lowerBound), omittedFrom)
        let upper = min(range.upperBound, requested.upperBound)
        return max(0, upper.timeIntervalSince(lower))
    }

    func totals(in requested: ClosedRange<Date>) -> CaptureReportTotals? {
        let lower = max(range.lowerBound, requested.lowerBound)
        let upper = min(range.upperBound, requested.upperBound)
        guard lower <= upper else { return nil }
        if isWholeRecord, lower <= record.startedAt, upper >= record.endedAt {
            return CaptureReportTotals(energyWh: record.stats.energyWh,
                                       chargeMAh: record.stats.outputChargeMAh,
                                       retainedObservedSeconds: retainedObservedSeconds,
                                       unretainedSampleSeconds: unretainedSamples(in: requested),
                                       effectiveSeconds: record.stats.effectiveSeconds,
                                       peakPower: record.stats.peakPower,
                                       sampleCount: record.stats.sampleCount,
                                       containsSharedChannel: record.containsSharedChannel)
        }
        let start = max(0, lower.timeIntervalSince(record.startedAt))
        let end = min(record.totalSeconds, upper.timeIntervalSince(record.startedAt))
        let stats = record.stats.statistics(in: start...max(start, end))
        return CaptureReportTotals(energyWh: stats.outputEnergyWh,
                                   chargeMAh: stats.outputChargeMAh,
                                   retainedObservedSeconds: stats.observedSeconds,
                                   unretainedSampleSeconds: unretainedSamples(in: requested),
                                   effectiveSeconds: stats.effectiveSeconds,
                                   peakPower: stats.peakPower,
                                   sampleCount: stats.sampleCount,
                                   containsSharedChannel: stats.containsSharedChannel)
    }
}

public struct CaptureReportPort: Identifiable {
    public let port: Int
    let pieces: [CaptureReportPiece]
    public let points: [CaptureReportPoint]
    public let maxima: [Double]
    public var id: Int { port }

    public func totals(in range: ClosedRange<Date>) -> CaptureReportTotals {
        pieces.reduce(into: CaptureReportTotals()) { result, piece in
            if let value = piece.totals(in: range) { result.add(value) }
        }
    }

    public static func build(port: Int, selectedRecord: CaptureResult, records: [CaptureResult],
                              window: ClosedRange<Date>) -> Self {
        let candidates = CaptureResult.reportCandidates(records, port: port, selected: selectedRecord, within: window)
        var claimed: [ClosedRange<Date>] = []
        var pieces: [CaptureReportPiece] = []
        for record in candidates {
            let clipped = max(record.startedAt, window.lowerBound)...min(record.endedAt, window.upperBound)
            for range in uncovered(clipped, by: claimed) {
                pieces.append(CaptureReportPiece(record: record, range: range,
                                                 isWholeRecord: range.lowerBound <= record.startedAt && range.upperBound >= record.endedAt))
            }
            claimed.append(clipped)
        }
        pieces.sort { $0.range.lowerBound < $1.range.lowerBound }

        var points: [CaptureReportPoint] = []
        var usedTimes = Set<Date>()
        var baseWh = 0.0, baseMAh = 0.0
        for (pieceIndex, piece) in pieces.enumerated() {
            let samples = piece.record.stats.samples
            let start = max(0, piece.range.lowerBound.timeIntervalSince(piece.record.startedAt))
            let end = min(piece.record.totalSeconds, piece.range.upperBound.timeIntervalSince(piece.record.startedAt))
            var measuredWh = 0.0, measuredMAh = 0.0, observedSeconds = 0.0
            var gap = 0
            for index in samples.indices {
                let sample = samples[index]
                let time = piece.record.startedAt.addingTimeInterval(sample.t)
                if index > 0 {
                    let previous = samples[index - 1]
                    let lower = max(previous.t, start)
                    let upper = min(sample.t, end)
                    if upper > lower {
                        if let part = previous.integral(to: sample, in: lower...upper,
                                                        maximumGap: CaptureAccumulator.maximumSampleGap) {
                            observedSeconds += part.seconds
                            if lower > previous.t {
                                points.append(CaptureReportPoint(
                                    id: "\(piece.record.id)-\(index)-start",
                                    time: piece.record.startedAt.addingTimeInterval(lower), sample: previous,
                                    energyWh: baseWh + measuredWh, chargeMAh: baseMAh + measuredMAh,
                                    segment: "\(port)-\(pieceIndex)-\(gap)", isBoundary: true
                                ))
                            }
                            measuredWh += part.wh
                            measuredMAh += part.amps / 3.6
                        } else {
                            gap += 1
                        }
                    }
                }
                if piece.range.contains(time), window.contains(time), usedTimes.insert(time).inserted {
                    points.append(CaptureReportPoint(
                        id: "\(piece.record.id)-\(index)", time: time, sample: sample,
                        energyWh: baseWh + measuredWh, chargeMAh: baseMAh + measuredMAh,
                        segment: "\(port)-\(pieceIndex)-\(gap)", isBoundary: false
                    ))
                }
                if index + 1 < samples.count {
                    let next = samples[index + 1]
                    let lower = max(sample.t, start)
                    let upper = min(next.t, end)
                    if upper < next.t, upper > lower,
                       let part = sample.integral(to: next, in: lower...upper,
                                                  maximumGap: CaptureAccumulator.maximumSampleGap) {
                        points.append(CaptureReportPoint(
                            id: "\(piece.record.id)-\(index)-end",
                            time: piece.record.startedAt.addingTimeInterval(upper), sample: next,
                            energyWh: baseWh + measuredWh + part.wh,
                            chargeMAh: baseMAh + measuredMAh + part.amps / 3.6,
                            segment: "\(port)-\(pieceIndex)-\(gap)", isBoundary: true
                        ))
                    }
                }
            }
            if let totals = piece.totals(in: piece.range) {
                baseWh += totals.energyWh
                baseMAh += totals.chargeMAh
            }
            pieces[pieceIndex].retainedObservedSeconds = observedSeconds
        }
        points.sort { $0.time < $1.time }
        return Self(port: port, pieces: pieces, points: points, maxima: CaptureReportMetric.maxima(for: points))
    }

    private static func uncovered(_ range: ClosedRange<Date>, by claimed: [ClosedRange<Date>]) -> [ClosedRange<Date>] {
        claimed.reduce([range]) { remaining, occupied in
            remaining.flatMap { part in
                if occupied.upperBound <= part.lowerBound || occupied.lowerBound >= part.upperBound { return [part] }
                var result: [ClosedRange<Date>] = []
                if occupied.lowerBound > part.lowerBound { result.append(part.lowerBound...occupied.lowerBound) }
                if occupied.upperBound < part.upperBound { result.append(occupied.upperBound...part.upperBound) }
                return result
            }
        }
    }
}
