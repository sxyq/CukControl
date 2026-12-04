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
    private var lastT: Double = -.infinity
    private var lastReadAt: [Date?] = Array(repeating: nil, count: 4)

    public init() {}

    /// 当前单调时钟（秒）。
    public static var now: Double { ProcessInfo.processInfo.systemUptime }

    public var count: Int { points.count }

    public mutating func clear() {
        points.removeAll(keepingCapacity: true)
        lastT = -.infinity
        lastReadAt = Array(repeating: nil, count: 4)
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
            guard Self.value(snap, index) >= 0,
                  let slot = snap.ports.first(where: { $0.index == index + 1 }),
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
        if points.count > Self.capacity {
            points.removeFirst(points.count - Self.capacity)
        }
        lastT = t
    }

    /// 某一拍这一路的瓦数。-1 = 这一点不存在。
    static func value(_ snap: DeviceSnapshot, _ index: Int) -> Double {
        guard snap.connected else { return -1 }
        guard let slot = snap.ports.first(where: { $0.index == index + 1 }) else { return -1 }
        guard slot.hasData else { return -1 }
        // 合并时搭车的 C3 或 A 没有自己的数字，画出来会跟 owner 那条重合
        if snap.isMergedPassenger(slot) { return -1 }
        return max(0, slot.watts)
    }

    /// 取最近 windowSeconds 秒内的点（窗口右端可以指定，方便测试）。
    public func snapshot(_ windowSeconds: Double, at now: Double? = nil) -> [PowerPoint] {
        let window = max(1, windowSeconds)
        let from = (now ?? Self.now) - window
        var low = 0, high = points.count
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

    public func cumulativeOutput(port: Int, maximumGap: Double = .infinity) -> [CaptureOutputPoint] {
        CaptureOutputPoint.accumulating(samples: portSamples(port), maximumGap: maximumGap)
    }

    private func portSamples(_ port: Int) -> [CaptureSample] {
        points.map { point in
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
        }
        return h
    }
}
