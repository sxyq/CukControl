import Foundation

/// 一拍采样：单调时钟上的秒数 + 四路瓦数。
///
/// 某一路 < 0 表示这一拍画不出点（没连上 / 这一路没读数 / C3+A 合并时被并进去的那一路）。
/// 曲线在那里要**断开**，而不是连一条直线过去 —— 连过去会让「拔了线」看着像「功率平滑下降」。
public struct PowerPoint: Sendable, Equatable {
    public let t: Double
    public let watts: [Double]
    /// 四个端口的原始 V/A/W；缺测及 C3+A 被合并的一路为 nil。t 同为单调秒数。
    public let samples: [CaptureSample?]
    /// C3+A 共用读数的代表端口，1…4；未合并为 nil。
    public let mergedOwner: Int?

    public init(t: Double, watts: [Double], samples: [CaptureSample?] = [], mergedOwner: Int? = nil) {
        self.t = t
        self.watts = watts
        self.samples = samples
        self.mergedOwner = mergedOwner
    }

    /// 第 i 路（0..3）这一刻的瓦数；越界或负数表示这一点不存在。
    public func at(_ index: Int) -> Double {
        index >= 0 && index < watts.count ? watts[index] : -1
    }

    public func sample(at index: Int) -> CaptureSample? {
        samples.indices.contains(index) ? samples[index] : nil
    }

    public func voltage(at index: Int) -> Double { sample(at: index)?.voltage ?? -1 }
    public func current(at index: Int) -> Double { sample(at: index)?.current ?? -1 }

    /// V/A/W 曲线与累计曲线采用相同的逐路断段口径；false 时从本点重新起段。
    public func hasMeasuredInterval(at index: Int, since previous: PowerPoint) -> Bool {
        guard let before = previous.sample(at: index), let after = sample(at: index) else { return false }
        return before.integral(to: after, maximumGap: .infinity) != nil
    }
}

public struct PowerChartReading: Sendable, Equatable, Identifiable {
    public struct ID: Hashable, Sendable {
        public let port: Int
        public let time: Double
    }

    public let port: Int
    public let time: Double
    public let value: Double
    public let segment: Int
    public var id: ID { ID(port: port, time: time) }
    // One live window has at most capacity points and each segment can advance twice per point.
    public var series: Int { port * (PowerHistory.capacity * 2 + 1) + segment }
}

public struct PowerChartProjection: Sendable, Equatable {
    public let points: [PowerPoint]
    public let readings: [[[PowerChartReading]]]
    public let maxima: [[Double]]
    public let hasSharedHistory: Bool
    public let now: Double
}

/// 实时曲线的内存数据。长期数据由单口采集记录保存，可重新查看与导出。
///
/// 容量：1 Hz × 30 分钟 = 1800 点，到顶丢最老的。时间戳用 systemUptime（单调时钟），
/// 不用 Date：改系统时间、夏令时都不会让曲线打结。
public struct PowerHistory: Sendable {
    /// 最多留多少个点（1 Hz 下 30 分钟）。
    public static let capacity = 1800
    /// 两拍之间太近就不记：设备推送偶尔会连着来两次，记下来只是让曲线多几个重复点。
    public static let minStep: Double = 0.4

    private var points: [PowerPoint] = []
    private var firstPoint = 0
    private var lastT: Double = -.infinity
    private var lastReadAt: [Date?] = Array(repeating: nil, count: 4)
    private var revision = UUID()

    public init() {}

    /// 当前单调时钟（秒）。
    public static var now: Double { ProcessInfo.processInfo.systemUptime }

    public var count: Int { points.count - firstPoint }
    public var latestTime: Double? { points.last?.t }
    var contentRevision: UUID { revision }
    var storageCount: Int { points.count }

    public mutating func clear() {
        points.removeAll(keepingCapacity: true)
        firstPoint = 0
        lastT = -.infinity
        lastReadAt = Array(repeating: nil, count: 4)
        revision = UUID()
    }

    /// 普通轮询按缺读/断线事件断段；单口采集传入 CaptureAccumulator.maximumSampleGap。
    public mutating func add(_ snap: DeviceSnapshot, maximumGap: Double = .infinity) {
        add(snap, at: Self.now, maximumGap: maximumGap)
    }

    /// 显式给时间戳的版本：单元测试用，也方便演示数据对齐。
    public mutating func add(_ snap: DeviceSnapshot, at t: Double, maximumGap: Double = .infinity) {
        // 先处理时钟回退再节流：回退时 t - lastT 是负数，落在 minStep 那一侧，
        // 顺序反了的话这一拍会被当成「来得太快」直接丢掉，曲线就停在旧数据上不更新了。
        if t < lastT {
            clear()
        }
        let connectionBoundary = !snap.connected || points.last?.watts.allSatisfy { $0 < 0 } == true
        if !connectionBoundary && lastT > -.infinity && t - lastT < Self.minStep { return }
        let samples: [CaptureSample?] = (0..<4).map { index in
            guard snap.connected,
                  let slot = snap.ports.first(where: { $0.index == index + 1 }),
                  slot.hasData, !snap.isMergedPassenger(slot),
                  let readAt = slot.sampledAt, readAt != lastReadAt[index] else { return nil }
            lastReadAt[index] = readAt
            var sample = CaptureSample(t: t + readAt.timeIntervalSince(snap.at), voltage: slot.voltage,
                                       current: slot.current, power: slot.watts,
                                       live: !slot.idle && slot.voltage * slot.current > 0.05, state: slot.state)
            sample.maximumInterval = maximumGap
            return sample
        }
        points.append(PowerPoint(t: t, watts: samples.map { $0?.power ?? -1 }, samples: samples,
                                 mergedOwner: snap.pairMerged ? snap.mergedOwner : nil))
        revision = UUID()
        if points.count - firstPoint > Self.capacity {
            firstPoint += points.count - firstPoint - Self.capacity
            if firstPoint >= Self.capacity {
                points.removeFirst(firstPoint)
                firstPoint = 0
            }
        }
        lastT = t
    }

    /// 取最近 windowSeconds 秒内的点（窗口右端可以指定，方便测试）。
    public func snapshot(_ windowSeconds: Double, at now: Double? = nil) -> [PowerPoint] {
        let window = max(1, windowSeconds)
        let from = (now ?? Self.now) - window
        var low = firstPoint, high = points.count
        while low < high {
            let middle = (low + high) / 2
            if points[middle].t < from { low = middle + 1 } else { high = middle }
        }
        return Array(points[low...])
    }

    /// port 为 0…3；range 是 PowerPoint.t 使用的单调秒数，仅统计内存仍保留的区间。
    /// 普通轮询按逐路实测时间积分，nil/负值点切断相邻两段；采集间隔口径在 add 时保留。
    public func statistics(port: Int, in range: ClosedRange<Double>? = nil,
                           maximumGap: Double = .infinity) -> CaptureStatistics {
        CaptureStatistics(samples: portSamples(port), in: range, maximumGap: maximumGap)
    }

    public func chartOutput(port: Int, windowStart: Double,
                            maximumGap: Double = .infinity) -> (cumulative: [CaptureOutputPoint], baselineWh: Double, baselineMAh: Double) {
        let samples = portSamples(port)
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
        var energy = previous.outputEnergyWh
        var charge = previous.outputChargeMAh
        if low < samples.count, samples[low - 1].t < windowStart,
           let part = samples[low - 1].integral(to: samples[low], in: samples[low - 1].t...windowStart,
                                                maximumGap: maximumGap) {
            energy += part.wh
            charge += part.amps / 3.6
        }
        return (cumulative, energy, charge)
    }

    public func chartProjection(_ windowSeconds: Double, at now: Double? = nil) -> PowerChartProjection {
        let now = now ?? Self.now
        let windowStart = now - max(1, windowSeconds)
        let points = snapshot(windowSeconds, at: now)
        var readings = Array(repeating: Array(repeating: [PowerChartReading](), count: 4), count: 5)
        var maxima = Array(repeating: Array(repeating: 0.0, count: 4), count: 5)

        for port in 0..<4 {
            var segments = [0, 0, 0]
            for (index, point) in points.enumerated() {
                let startsSegment = index > 0 && !point.hasMeasuredInterval(at: port, since: points[index - 1])
                let sample = point.sample(at: port)
                let time = sample?.t ?? point.t
                for metric in 0..<3 {
                    if startsSegment { segments[metric] += 1 }
                    let value = metric == 0 ? point.at(port) : metric == 1 ? sample?.voltage ?? -1 : sample?.current ?? -1
                    guard value >= 0 else { segments[metric] += 1; continue }
                    readings[metric][port].append(PowerChartReading(port: port, time: time, value: value,
                                                                    segment: segments[metric]))
                    maxima[metric][port] = max(maxima[metric][port], value)
                }
            }

            let output = chartOutput(port: port, windowStart: windowStart)
            var segment = 0
            for point in output.cumulative {
                guard point.t >= windowStart, point.t <= now else { continue }
                guard point.hasMeasuredInterval else { segment += 1; continue }
                for metric in 3..<5 {
                    let value = metric == 3
                        ? max(0, point.outputEnergyWh - output.baselineWh)
                        : max(0, point.outputChargeMAh - output.baselineMAh)
                    readings[metric][port].append(PowerChartReading(port: port, time: point.t, value: value,
                                                                    segment: segment))
                    maxima[metric][port] = max(maxima[metric][port], value)
                }
            }
        }

        return PowerChartProjection(points: points, readings: readings, maxima: maxima,
                                    hasSharedHistory: points.contains { $0.mergedOwner != nil }, now: now)
    }

    public func cumulativeOutput(port: Int, maximumGap: Double = .infinity) -> [CaptureOutputPoint] {
        CaptureOutputPoint.accumulating(samples: portSamples(port), maximumGap: maximumGap)
    }

    private func portSamples(_ port: Int) -> [CaptureSample] {
        points[firstPoint...].map { point in
            point.sample(at: port) ?? CaptureSample(t: point.t, voltage: -1, current: -1, power: -1, live: false)
        }
    }

    /// --panel-demo 与文档截图用：造一段固定形状的假数据（同一条曲线每次跑都一样）。
    /// c3Only = true 时只有 C3 带载、另外三路 0 瓦，用来看「单口输出」时曲线页认不认得出来。
    public static func demo(c3Only: Bool = false, samples: Int = 180, now: Double? = nil) -> PowerHistory {
        var h = PowerHistory()
        let base = now ?? Self.now
        // xorshift64：要的是「每次跑都一样」的可复现抖动，不是真随机数。
        var seed: UInt64 = 0x2545_F491_4F6C_DD1D
        func unit() -> Double {
            seed ^= seed << 13
            seed ^= seed >> 7
            seed ^= seed << 17
            return Double(seed % 1000) / 1000.0
        }
        let n = max(2, samples)
        for i in stride(from: n, through: 0, by: -1) {
            let phase = Double(n - i) / Double(n)
            let t = base - Double(i)
            var w = [0.0, 0.0, 0.0, 0.0]
            if c3Only {
                let solo = 9 + 5 * sin(phase * 9.0) + unit() * 0.6
                w[2] = (max(0.6, solo) * 10).rounded() / 10
            } else {
                let baseW = 42 + 28 * sin(phase * .pi * 2.1)
                w[0] = ((baseW + unit() * 4 - 2) * 10).rounded() / 10
                if w[0] < 0 { w[0] = 0 }
                w[2] = (phase > 0.35 && phase < 0.82) ? ((16 + 7 * sin(phase * 11)) * 10).rounded() / 10 : 0
                w[3] = -1
            }
            h.points.append(PowerPoint(t: t, watts: w))
            h.lastT = t
            h.revision = UUID()
        }
        return h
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
    }

    private var entry: (key: Key, projection: PowerChartProjection)?

    public init() {}

    public mutating func projection(for history: PowerHistory, deviceID: String?, seconds: Int,
                                    at now: Double = PowerHistory.now) -> PowerChartProjection {
        let key = Key(deviceID: deviceID, contentRevision: history.count == 0 ? nil : history.contentRevision,
                      historyCount: history.count, latestTime: history.latestTime,
                      seconds: seconds, second: Int(now))
        if let entry, entry.key == key { return entry.projection }
        let projection = history.chartProjection(Double(seconds), at: now)
        entry = (key, projection)
        return projection
    }

    public mutating func clear() { entry = nil }
}
