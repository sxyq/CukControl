import Foundation

public enum PortSampleSource: Sendable, Equatable {
    case poll
    case push
}

public struct PortHistorySample: Sendable, Equatable {
    public let deviceID: String
    public let portIndex: Int
    public let sessionID: UUID
    public let wallTime: Date
    public let monotonicTime: Double
    public let source: PortSampleSource
    public let data: PortData
    public let sharedOwner: Int?
    public let isSharedPassenger: Bool
    let maximumInterval: Double

    public init(deviceID: String, portIndex: Int, sessionID: UUID, wallTime: Date,
                monotonicTime: Double, source: PortSampleSource, data: PortData,
                sharedOwner: Int? = nil, isSharedPassenger: Bool = false,
                maximumInterval: Double? = nil) {
        self.deviceID = deviceID
        self.portIndex = portIndex
        self.sessionID = sessionID
        self.wallTime = wallTime
        self.monotonicTime = monotonicTime
        self.source = source
        self.maximumInterval = maximumInterval ?? PowerHistory.maximumSampleGap
        self.data = data
        self.sharedOwner = sharedOwner
        self.isSharedPassenger = isSharedPassenger
    }
}

public struct PortHistoryBoundary: Sendable, Equatable {
    public let deviceID: String
    public let portIndex: Int?
    public let sessionID: UUID
    public let wallTime: Date
    public let monotonicTime: Double

    public init(deviceID: String, portIndex: Int? = nil, sessionID: UUID,
                wallTime: Date, monotonicTime: Double) {
        self.deviceID = deviceID
        self.portIndex = portIndex
        self.sessionID = sessionID
        self.wallTime = wallTime
        self.monotonicTime = monotonicTime
    }
}

public enum PortHistoryEvent: Sendable, Equatable {
    case measured(PortHistorySample)
    case unchanged(portIndex: Int)
    case missing(PortHistoryBoundary)
    case disconnected(PortHistoryBoundary)
    case sharedPassenger(PortHistorySample)
}

public struct PowerChartReading: Sendable, Equatable, Identifiable {
    public struct ID: Hashable, Sendable {
        public let port: Int
        public let time: Double
        public let sequence: Int
    }

    public let port: Int
    public let time: Double
    public let wallTime: Date
    public let value: Double
    public let segment: Int
    public let sharedOwner: Int?
    public let maximumInterval: Double
    let sequence: Int
    public var id: ID { ID(port: port, time: time, sequence: sequence) }
    public var series: Int { port * (PowerHistory.eventLimit * 2 + 1) + segment }
}

public struct PowerChartProjection: Sendable, Equatable {
    public let readings: [[[PowerChartReading]]]
    public let maxima: [[Double]]
    public let latest: [PortHistorySample?]
    public let boundaries: [[Double]]
    public let boundaryCounts: [[Int]]
    public let hasSharedHistory: Bool
    public let retainedSeconds: [Double]
    public let maximumSampleAge: [Double]
    public let now: Double
    public let metrics: Set<Int>
    public let contentRevision: UUID
}

/// Each port keeps its own measured events and real break markers.
public struct PowerHistory: Sendable {
    public static let eventLimit = 7200
    public static let retentionSeconds: Double = 1800
    public static let maximumSampleGap: Double = 5

    private enum Entry: Sendable, Equatable {
        case measured(PortHistorySample)
        case missing(Double)
        case disconnected(Double)
        case sharedPassenger(Double)

        var time: Double {
            switch self {
            case .measured(let sample): sample.monotonicTime
            case .missing(let time), .disconnected(let time), .sharedPassenger(let time): time
            }
        }
    }

    private var entries = Array(repeating: [Entry](), count: 4)
    private var firstEntry = Array(repeating: 0, count: 4)
    private var latestSample = Array<PortHistorySample?>(repeating: nil, count: 4)
    private var latestEventTime = Array(repeating: -Double.infinity, count: 4)
    private var afterBoundary = Array(repeating: false, count: 4)
    private var revision = UUID()
    private let deviceID: String?
    public init(deviceID: String? = nil) { self.deviceID = deviceID }

    public static var now: Double { ProcessInfo.processInfo.systemUptime }
    public var count: Int { (0..<4).reduce(0) { $0 + entries[$1].count - firstEntry[$1] } }
    public var contentRevision: UUID { revision }
    var storageCount: Int { entries.reduce(0) { $0 + $1.count } }
    public var latestTime: Double? { latestEventTime.filter { $0.isFinite }.max() }

    public mutating func clear() {
        entries = Array(repeating: [], count: 4)
        firstEntry = Array(repeating: 0, count: 4)
        latestSample = Array(repeating: nil, count: 4)
        latestEventTime = Array(repeating: -Double.infinity, count: 4)
        afterBoundary = Array(repeating: false, count: 4)
        revision = UUID()
    }

    public mutating func record(_ event: PortHistoryEvent) {
        switch event {
        case .unchanged:
            return
        case .measured(let sample):
            guard !sample.isSharedPassenger else {
                record(.sharedPassenger(sample))
                return
            }
            append(sample)
        case .sharedPassenger(let sample):
            guard matches(sample.deviceID), valid(sample.portIndex) else { return }
            appendBoundary(port: sample.portIndex - 1, time: sample.monotonicTime,
                           kind: .sharedPassenger(sample.monotonicTime))
        case .missing(let boundary):
            guard matches(boundary.deviceID), let port = boundary.portIndex, valid(port) else { return }
            appendBoundary(port: port - 1, time: boundary.monotonicTime, kind: .missing(boundary.monotonicTime))
        case .disconnected(let boundary):
            guard matches(boundary.deviceID) else { return }
            for port in 0..<4 {
                appendBoundary(port: port, time: boundary.monotonicTime,
                               kind: .disconnected(boundary.monotonicTime))
            }
        }
    }

    public func statistics(port: Int, in range: ClosedRange<Double>? = nil,
                           maximumGap: Double? = nil) -> CaptureStatistics {
        let cutoff = retentionCutoff(port)
        let selected = range ?? cutoff.map { $0...latestEventTime[port] }
        return CaptureStatistics(samples: portSamples(port, includingPrevious: selected != nil),
                                 in: selected, maximumGap: maximumGap)
    }

    public func outputSummaryStatistics(in range: ClosedRange<Double>)
        -> (energyWh: Double, peakPower: Double?, effectiveSeconds: Double, sampleCount: Int) {
        var energyWh = 0.0
        var sampleCount = 0
        var activeIntervals: [ClosedRange<Double>] = []
        var events: [(time: Double, port: Int, sample: PortHistorySample?)] = []

        for port in 0..<4 {
            let entries = integrationEntries(port)
            let lowerIndex = entryIndex(in: entries, at: range.lowerBound)
            let start = max(entries.startIndex, lowerIndex - 1)
            let end = min(entries.endIndex, entryIndex(in: entries, at: range.upperBound, after: true) + 1)
            var previous: (sample: PortHistorySample, capture: CaptureSample)?
            for index in start..<end {
                let entry = entries[index]
                if case .measured(let sample) = entry,
                   range.contains(sample.monotonicTime), sample.data.power >= 0,
                   !sample.isSharedPassenger {
                    sampleCount += 1
                }
                switch entry {
                case .measured(let sample):
                    let current = captureSample(sample)
                    if let previous {
                        let maximumInterval = Self.maximumSampleInterval(between: previous.sample, and: sample)
                        if let part = previous.capture.integral(to: current, in: range,
                                                               maximumGap: maximumInterval) {
                            energyWh += part.wh
                            if current.live, part.seconds > 0 {
                                let lower = max(previous.capture.t, range.lowerBound)
                                let upper = min(current.t, range.upperBound)
                                if upper > lower { activeIntervals.append(lower...upper) }
                            }
                        }
                    }
                    previous = (sample, current)
                case .missing, .disconnected, .sharedPassenger:
                    previous = nil
                }
            }

            for index in start..<end where entries[index].time <= range.upperBound {
                let entry = entries[index]
                switch entry {
                case .measured(let sample): events.append((sample.monotonicTime, port, sample))
                case .missing, .disconnected, .sharedPassenger: events.append((entry.time, port, nil))
                }
            }
        }

        activeIntervals.sort { $0.lowerBound < $1.lowerBound }
        var effectiveSeconds = 0.0
        var activeRange: ClosedRange<Double>?
        for interval in activeIntervals {
            if let current = activeRange, interval.lowerBound <= current.upperBound {
                activeRange = current.lowerBound...max(current.upperBound, interval.upperBound)
            } else {
                if let current = activeRange { effectiveSeconds += current.upperBound - current.lowerBound }
                activeRange = interval
            }
        }
        if let activeRange { effectiveSeconds += activeRange.upperBound - activeRange.lowerBound }

        events.sort { $0.time < $1.time }
        var latest = Array<PortHistorySample?>(repeating: nil, count: 4)
        var peakPower: Double?
        func includePeak(at time: Double) {
            var total = 0.0
            var hasReading = false
            for sample in latest.compactMap({ $0 })
            where time >= sample.monotonicTime && time - sample.monotonicTime <= sample.maximumInterval && sample.data.power >= 0 {
                total += sample.data.power
                hasReading = true
            }
            if hasReading { peakPower = max(peakPower ?? 0, total) }
        }
        var index = 0
        func applyEvents(at time: Double) {
            let start = index
            while index < events.count && events[index].time == time { index += 1 }
            for event in events[start..<index] where event.sample == nil { latest[event.port] = nil }
            for event in events[start..<index] {
                if let sample = event.sample {
                    if event.port >= 2, sample.sharedOwner != nil || latest[5 - event.port]?.sharedOwner != nil {
                        latest[5 - event.port] = nil
                    }
                    latest[event.port] = sample
                }
            }
        }
        while index < events.count && events[index].time <= range.lowerBound {
            applyEvents(at: events[index].time)
        }
        includePeak(at: range.lowerBound)
        while index < events.count && events[index].time <= range.upperBound {
            let time = events[index].time
            applyEvents(at: time)
            includePeak(at: time)
        }
        return (energyWh, peakPower, effectiveSeconds, sampleCount)
    }

    public func cumulativeOutput(port: Int, maximumGap: Double? = nil) -> [CaptureOutputPoint] {
        guard let cutoff = retentionCutoff(port) else {
            return CaptureOutputPoint.accumulating(samples: portSamples(port), maximumGap: maximumGap)
        }
        let output = chartOutput(port: port, windowStart: cutoff, maximumGap: maximumGap)
        return output.cumulative.dropFirst().map {
            CaptureOutputPoint(t: $0.t, outputEnergyWh: max(0, $0.outputEnergyWh - output.baselineWh),
                               outputChargeMAh: max(0, $0.outputChargeMAh - output.baselineMAh),
                               hasMeasuredInterval: $0.hasMeasuredInterval)
        }
    }

    public func chartOutput(port: Int, windowStart: Double,
                            maximumGap: Double? = nil) -> (cumulative: [CaptureOutputPoint], baselineWh: Double, baselineMAh: Double) {
        let samples = portSamples(port, includingPrevious: true)
        var isOrdered = true
        let cumulative = CaptureOutputPoint.accumulating(samples: samples, maximumGap: maximumGap,
                                                         isOrdered: &isOrdered)
        if !isOrdered {
            var energy = 0.0, charge = 0.0
            for index in samples.indices.dropFirst() {
                let previous = samples[index - 1], next = samples[index]
                let end = min(next.t, windowStart)
                guard end > previous.t,
                      let part = previous.integral(to: next, in: previous.t...end, maximumGap: maximumGap) else { continue }
                energy += part.wh
                charge += part.amps / 3.6
            }
            return (cumulative, energy, charge)
        }
        var low = 0, high = samples.count
        while low < high {
            let middle = (low + high) / 2
            if samples[middle].t < windowStart { low = middle + 1 } else { high = middle }
        }
        guard low > 0 else { return (cumulative, 0, 0) }
        let previous = cumulative[low - 1]
        var energy = previous.outputEnergyWh, charge = previous.outputChargeMAh
        if low < samples.count, samples[low - 1].t < windowStart,
           let part = samples[low - 1].integral(to: samples[low], in: samples[low - 1].t...windowStart,
                                                maximumGap: maximumGap) {
            energy += part.wh
            charge += part.amps / 3.6
        }
        return (cumulative, energy, charge)
    }

    public func chartProjection(_ windowSeconds: Double, at now: Double? = nil,
                                metrics: Set<Int> = Set(0..<5), ports: Set<Int> = Set(0..<4)) -> PowerChartProjection {
        let now = now ?? Self.now
        let windowStart = now - max(1, windowSeconds)
        var readings = Array(repeating: Array(repeating: [PowerChartReading](), count: 4), count: 5)
        var maxima = Array(repeating: Array(repeating: 0.0, count: 4), count: 5)
        var shared = false
        var boundaries = Array(repeating: [Double](), count: 4)
        var boundaryCounts = Array(repeating: Array(repeating: 0, count: 3), count: 4)
        var retained = Array(repeating: 0.0, count: 4)
        var latest = Array<PortHistorySample?>(repeating: nil, count: 4)
        var maximumSampleAge = Array(repeating: Self.maximumSampleGap, count: 4)

        for port in 0..<4 where ports.contains(port) {
            let allEntries = visibleEntries(port)
            shared = shared || allEntries.contains { entry in
                switch entry {
                case .sharedPassenger: true
                case .measured(let sample): sample.sharedOwner != nil || sample.data.state == 0x11
                default: false
                }
            }
            let start = entryIndex(in: allEntries, at: windowStart)
            let end = entryIndex(in: allEntries, at: now, after: true)
            var segment = 0
            for index in start..<end {
                let entry = allEntries[index]
                switch entry {
                case .missing(let time):
                    if (windowStart...now).contains(time) {
                        boundaries[port].append(time)
                        boundaryCounts[port][0] += 1
                    }
                    segment += 1
                case .disconnected(let time):
                    if (windowStart...now).contains(time) {
                        boundaries[port].append(time)
                        boundaryCounts[port][1] += 1
                    }
                    segment += 1
                case .sharedPassenger(let time):
                    if (windowStart...now).contains(time) {
                        boundaries[port].append(time)
                        boundaryCounts[port][2] += 1
                    }
                    segment += 1
                case .measured(let sample):
                    latest[port] = sample
                    maximumSampleAge[port] = sample.maximumInterval
                    guard sample.monotonicTime >= windowStart, sample.monotonicTime <= now else { continue }
                    let values = [sample.data.power, sample.data.voltage, sample.data.current]
                    for metric in 0..<3 where metrics.contains(metric) {
                        readings[metric][port].append(PowerChartReading(port: port, time: sample.monotonicTime,
                            wallTime: sample.wallTime, value: values[metric], segment: segment,
                            sharedOwner: sample.sharedOwner, maximumInterval: sample.maximumInterval,
                            sequence: index))
                        maxima[metric][port] = max(maxima[metric][port], values[metric])
                    }
                }
            }

            if metrics.contains(3) || metrics.contains(4) {
                let outputEntries = integrationEntries(port)
                let outputStart = entryIndex(in: outputEntries, at: windowStart)
                let outputEnd = entryIndex(in: outputEntries, at: now, after: true)
                let sliceStart = max(outputEntries.startIndex, outputStart - 1)
                let selected = outputEntries[sliceStart..<outputEnd]
                let samples = selected.map(captureSample)
                var isOrdered = true
                let cumulative = CaptureOutputPoint.accumulating(samples: samples, maximumGap: nil,
                                                                  isOrdered: &isOrdered)
                let localStart = outputStart - sliceStart
                var baselineWh = 0.0
                var baselineMAh = 0.0
                if localStart > 0 {
                    let previousIndex = localStart - 1
                    baselineWh = cumulative[previousIndex].outputEnergyWh
                    baselineMAh = cumulative[previousIndex].outputChargeMAh
                    if localStart < samples.count, samples[previousIndex].t < windowStart,
                       let part = samples[previousIndex].integral(to: samples[localStart],
                            in: samples[previousIndex].t...windowStart, maximumGap: nil) {
                        baselineWh += part.wh
                        baselineMAh += part.amps / 3.6
                    }
                }
                let firstVisible = outputEntries.startIndex + (firstEntry[port] > 0 ? 1 : 0)
                var outputSegment = 0
                for index in cumulative.indices {
                    let entryIndex = sliceStart + index
                    let point = cumulative[index]
                    guard entryIndex >= firstVisible, point.t >= windowStart, point.t <= now else { continue }
                    guard point.hasMeasuredInterval else {
                        if case .measured = selected[entryIndex], index > 0,
                           point.t == cumulative[index - 1].t {
                            continue
                        }
                        outputSegment += 1
                        continue
                    }
                    guard case .measured(let sample) = selected[entryIndex] else { continue }
                    for metric in 3..<5 where metrics.contains(metric) {
                        let value = metric == 3
                            ? max(0, point.outputEnergyWh - baselineWh)
                            : max(0, point.outputChargeMAh - baselineMAh)
                        readings[metric][port].append(PowerChartReading(port: port, time: point.t,
                            wallTime: sample.wallTime, value: value,
                            segment: outputSegment,
                            sharedOwner: sample.sharedOwner, maximumInterval: sample.maximumInterval,
                            sequence: entryIndex))
                        maxima[metric][port] = max(maxima[metric][port], value)
                    }
                }
            }
            if let first = allEntries.first, let last = allEntries.last {
                retained[port] = max(0, min(Self.retentionSeconds, min(now, last.time) - min(now, first.time)))
            }
            if let sample = latestSample[port] {
                maximumSampleAge[port] = sample.maximumInterval
                if case .measured? = allEntries.last { latest[port] = sample }
                else { latest[port] = nil }
            }
        }

        return PowerChartProjection(readings: readings, maxima: maxima, latest: latest,
            boundaries: boundaries, boundaryCounts: boundaryCounts,
            hasSharedHistory: shared, retainedSeconds: retained,
            maximumSampleAge: maximumSampleAge, now: now, metrics: metrics,
            contentRevision: contentRevision)
    }

    public static func demo(c3Only: Bool = false, samples: Int = 180, now: Double? = nil) -> PowerHistory {
        var history = PowerHistory(deviceID: "demo")
        let base = now ?? Self.now
        let session = UUID()
        let count = max(2, samples)
        var seed: UInt64 = 0x2545_F491_4F6C_DD1D
        func unit() -> Double {
            seed ^= seed << 13; seed ^= seed >> 7; seed ^= seed << 17
            return Double(seed % 1000) / 1000
        }
        for index in 0...count {
            let phase = Double(index) / Double(count)
            let time = base - Double(count - index)
            let wall = Date(timeIntervalSinceNow: time - base)
            let zero = PortData(state: 0, code: 0, current: 0, voltage: 0)
            history.record(.measured(PortHistorySample(deviceID: "demo", portIndex: 1, sessionID: session,
                wallTime: wall, monotonicTime: time, source: .poll, data: zero)))
            if index.isMultiple(of: 2) {
                let watts = c3Only ? 0 : max(0, 42 + 28 * sin(phase * .pi * 2.1) + unit() * 4 - 2)
                let data = PortData(state: watts > 0.05 ? 0x01 : 0, code: 0,
                                    current: watts / (watts > 0.05 ? 20 : 1), voltage: watts > 0.05 ? 20 : 0)
                history.record(.measured(PortHistorySample(deviceID: "demo", portIndex: 2, sessionID: session,
                    wallTime: wall, monotonicTime: time, source: .push, data: data)))
            } else {
                history.record(.unchanged(portIndex: 2))
            }
            if index == count / 2 {
                history.record(.missing(PortHistoryBoundary(deviceID: "demo", portIndex: 3, sessionID: session,
                    wallTime: wall, monotonicTime: time)))
            } else if phase > 0.68 && phase < 0.78 {
                let watts = 20.0
                let owner = PortData(state: 0x11, code: 0, current: watts / 20, voltage: 20)
                let passenger = PortData(state: 0x11, code: 0, current: watts / 20, voltage: 20)
                history.record(.measured(PortHistorySample(deviceID: "demo", portIndex: 3, sessionID: session,
                    wallTime: wall, monotonicTime: time, source: .poll, data: owner, sharedOwner: 3)))
                history.record(.sharedPassenger(PortHistorySample(deviceID: "demo", portIndex: 4, sessionID: session,
                    wallTime: wall, monotonicTime: time, source: .push, data: passenger,
                    sharedOwner: 3, isSharedPassenger: true)))
            } else {
                let watts = c3Only ? max(0.6, 9 + 5 * sin(phase * 9) + unit() * 0.6) :
                    (phase > 0.35 && phase < 0.82 ? 16 + 7 * sin(phase * 11) : 0)
                let data = PortData(state: watts > 0.05 ? 0x01 : 0, code: 0,
                                    current: watts / (watts > 0.05 ? 20 : 1), voltage: watts > 0.05 ? 20 : 0)
                history.record(.measured(PortHistorySample(deviceID: "demo", portIndex: 3, sessionID: session,
                    wallTime: wall, monotonicTime: time, source: .poll, data: data)))
                let idle = PortData(state: 0, code: 0, current: 0, voltage: 0)
                history.record(.measured(PortHistorySample(deviceID: "demo", portIndex: 4, sessionID: session,
                    wallTime: wall, monotonicTime: time, source: .push, data: idle)))
            }
        }
        return history
    }

    private enum BoundaryKind { case missing(Double), disconnected(Double), sharedPassenger(Double) }

    private func matches(_ id: String) -> Bool { deviceID == nil || deviceID == id }
    private func valid(_ port: Int) -> Bool { (1...4).contains(port) }

    private static func maximumSampleInterval(between previous: PortHistorySample,
                                              and sample: PortHistorySample) -> Double {
        previous.source == .poll || sample.source == .poll
            ? max(previous.maximumInterval, sample.maximumInterval)
            : min(previous.maximumInterval, sample.maximumInterval)
    }

    private mutating func append(_ sample: PortHistorySample) {
        guard matches(sample.deviceID), valid(sample.portIndex) else { return }
        let port = sample.portIndex - 1
        guard sample.monotonicTime >= latestEventTime[port] else { return }
        if let previous = latestSample[port] {
            let maximumInterval = Self.maximumSampleInterval(between: previous, and: sample)
            if !afterBoundary[port] && (previous.sessionID != sample.sessionID ||
                previous.sharedOwner != sample.sharedOwner ||
                sample.monotonicTime - previous.monotonicTime > maximumInterval) {
                appendBoundary(port: port, time: sample.monotonicTime, kind: .missing(sample.monotonicTime))
            }
        }
        entries[port].append(.measured(sample))
        latestSample[port] = sample
        latestEventTime[port] = sample.monotonicTime
        afterBoundary[port] = false
        trim(port: port, now: sample.monotonicTime)
        revision = UUID()
    }

    private mutating func appendBoundary(port: Int, time: Double, kind: BoundaryKind) {
        guard latestSample[port] != nil, time >= latestEventTime[port], !afterBoundary[port] else { return }
        switch kind {
        case .missing(let t): entries[port].append(.missing(t))
        case .disconnected(let t): entries[port].append(.disconnected(t))
        case .sharedPassenger(let t):
            entries[port].append(.sharedPassenger(t))
        }
        latestEventTime[port] = time
        afterBoundary[port] = true
        trim(port: port, now: time)
        revision = UUID()
    }

    private mutating func trim(port: Int, now: Double) {
        let cutoff = now - Self.retentionSeconds
        while firstEntry[port] < entries[port].count && entries[port][firstEntry[port]].time < cutoff {
            firstEntry[port] += 1
        }
        firstEntry[port] = max(firstEntry[port], entries[port].count - Self.eventLimit)
        if firstEntry[port] >= Self.eventLimit / 2 {
            let removed = firstEntry[port] - 1
            entries[port].removeFirst(removed)
            firstEntry[port] = 1
        }
    }

    private func visibleEntries(_ port: Int) -> ArraySlice<Entry> {
        entries[port].dropFirst(firstEntry[port])
    }

    private func entryIndex(in entries: ArraySlice<Entry>, at time: Double, after: Bool = false) -> Int {
        var low = entries.startIndex, high = entries.endIndex
        while low < high {
            let middle = (low + high) / 2
            if after ? entries[middle].time <= time : entries[middle].time < time { low = middle + 1 }
            else { high = middle }
        }
        return low
    }

    private func captureSample(_ entry: Entry) -> CaptureSample {
        switch entry {
        case .measured(let sample): captureSample(sample)
        case .missing(let time), .disconnected(let time), .sharedPassenger(let time):
            CaptureSample(t: time, voltage: -1, current: -1, power: -1, live: false)
        }
    }

    private func captureSample(_ sample: PortHistorySample) -> CaptureSample {
        CaptureSample(t: sample.monotonicTime, voltage: sample.data.voltage,
            current: sample.data.current, power: sample.data.power,
            live: !sample.data.isIdle && sample.data.voltage * sample.data.current > 0.05,
            state: sample.data.state)
    }

    private func integrationEntries(_ port: Int) -> ArraySlice<Entry> {
        entries[port].dropFirst(max(0, firstEntry[port] - 1))
    }

    private func retentionCutoff(_ port: Int) -> Double? {
        guard (0..<4).contains(port), firstEntry[port] > 0 else { return nil }
        let cutoff = latestEventTime[port] - Self.retentionSeconds
        return entries[port][firstEntry[port] - 1].time < cutoff ? cutoff : nil
    }

    private func portSamples(_ port: Int, includingPrevious: Bool = false) -> [CaptureSample] {
        guard (0..<4).contains(port) else { return [] }
        return (includingPrevious ? integrationEntries(port) : visibleEntries(port)).map(captureSample)
    }
}

public struct PowerChartProjectionCache {
    private struct Key: Equatable {
        let deviceID: String?
        let contentRevision: UUID?
        let historyCount: Int
        let latestTime: Double?
        let seconds: Int
        let second: Int
        let metrics: Set<Int>
        let ports: Set<Int>
    }

    private var entry: (key: Key, projection: PowerChartProjection)?

    public init() {}

    public mutating func projection(for history: PowerHistory, deviceID: String?, seconds: Int,
                                    metrics: Set<Int> = Set(0..<5),
                                    ports: Set<Int> = Set(0..<4),
                                    at now: Double = PowerHistory.now) -> PowerChartProjection {
        let key = Key(deviceID: deviceID, contentRevision: history.count == 0 ? nil : history.contentRevision,
                      historyCount: history.count, latestTime: history.latestTime,
                      seconds: seconds, second: Int(now), metrics: metrics, ports: ports)
        if let entry, entry.key == key { return entry.projection }
        let projection = history.chartProjection(Double(seconds), at: now, metrics: metrics, ports: ports)
        entry = (key, projection)
        return projection
    }

    public mutating func clear() { entry = nil }
}
