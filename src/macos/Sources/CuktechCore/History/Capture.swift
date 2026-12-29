import Foundation

/// 一次「单口采集」的累计过程：每秒一个采样点，按实际时间间隔积分成 Wh。
///
/// 关于电压档位切换：设备会随协议协商在 5V/9V/15V/20V 之间跳，同一个 1 秒区间里
/// 前后两点电压可能差好几伏。这时候**不能**按梯形平均——5V→20V 的算术平均是
/// 12.5V，而设备其实是一瞬间切过去的，直接平均会把这一秒的能量算高一倍多。
/// 所以只在「同档位」（电压差 < 0.35V，留出 0.1V 分辨率的抖动余量）时用梯形，
/// 电压明显跳变的那一段按跳变**前**的功率走完，等下一段再按新档位累计。
///
/// 一个逐秒采样点，供采集曲线、记录与 CSV 使用。
///
/// `t` 是相对采集开始的秒数（不是绝对时间）：导出去做图时横轴从 0 起最省事，
/// 绝对时间只出现在文件名和摘要里。
public struct CaptureSample: Sendable, Equatable, Codable, Identifiable {
    public var id: Double { t }
    public let t: Double
    public let voltage: Double
    public let current: Double
    public let power: Double
    /// 这一秒是否真的在输出。空载样本也记下来 —— 曲线要靠它断开，而不是补成 0 瓦。
    public let live: Bool
    /// 原始端口状态；旧记录缺此字段。0x11 表示 C3+A 共用读数，无法拆分到单口。
    public let state: UInt8?
    /// 同轮四口中共用通道的非代表端口：保留原始 V/A/W，不参与独立曲线与累计。
    public let sharedPassenger: Bool?
    /// 自动记录沿用本次读数的采样间隔。0 表示前一个区间缺测。
    public let maximumInterval: Double?
    private enum CodingKeys: String, CodingKey {
        case t, voltage, current, power, live, state, sharedPassenger, maximumInterval
    }

    public init(t: Double, voltage: Double, current: Double, power: Double, live: Bool, state: UInt8? = nil,
                sharedPassenger: Bool? = nil, maximumInterval: Double? = nil) {
        self.t = t
        self.voltage = voltage
        self.current = current
        self.power = power
        self.live = live
        self.state = state
        self.sharedPassenger = sharedPassenger
        self.maximumInterval = maximumInterval
    }

    public var isSharedChannel: Bool { state == 0x11 || sharedPassenger == true }

    /// 同档线性积分；跨档保持前值。maximumGap 为 nil 时由样本中的断点限定区间。
    public func integral(to next: CaptureSample, in range: ClosedRange<Double>? = nil,
                         maximumGap: Double?) -> (seconds: Double, wh: Double, vs: Double, amps: Double)? {
        let dt = next.t - t
        guard sharedPassenger != true, next.sharedPassenger != true,
              dt > 0, (next.maximumInterval ?? maximumGap).map({ dt <= $0 }) ?? true,
              power >= 0, next.power >= 0,
              (state == 0x11) == (next.state == 0x11) else { return nil }
        let lower = max(t, range?.lowerBound ?? t)
        let upper = min(next.t, range?.upperBound ?? next.t)
        guard upper > lower else { return nil }
        let seconds = upper - lower
        guard next.live else { return (seconds, 0, 0, 0) }
        let fraction = abs(next.voltage - voltage) < 0.35 ? ((lower + upper) / 2 - t) / dt : 0
        return (seconds, (power + (next.power - power) * fraction) * seconds / 3600,
                (voltage + (next.voltage - voltage) * fraction) * seconds,
                (current + (next.current - current) * fraction) * seconds)
    }
}

/// 所选相对秒数区间的实测输出；缺测、负值断点与输出/共用通道切换之间不补值。
public struct CaptureStatistics: Sendable, Equatable {
    public private(set) var outputEnergyWh: Double = 0
    public private(set) var outputChargeMAh: Double = 0
    public private(set) var observedSeconds: Double = 0
    public private(set) var effectiveSeconds: Double = 0
    public private(set) var totalSeconds: Double = 0
    public private(set) var sampleCount = 0
    public private(set) var peakPower: Double = 0
    public private(set) var containsSharedChannel = false
    public var missingSeconds: Double { max(0, totalSeconds - observedSeconds) }
    public var idleSeconds: Double { max(0, observedSeconds - effectiveSeconds) }
    /// 带载平均功率，W；已观测的空载时段不计入分母。
    public var averagePower: Double { effectiveSeconds > 0 ? outputEnergyWh * 3600 / effectiveSeconds : 0 }

    public init(samples: [CaptureSample], in range: ClosedRange<Double>? = nil,
                maximumGap: Double? = CaptureAccumulator.maximumSampleGap) {
        var earliest = 0.0, latest = 0.0
        var isOrdered = true
        if let first = samples.first {
            earliest = first.t
            latest = first.t
            for index in samples.indices.dropFirst() {
                let time = samples[index].t
                earliest = min(earliest, time)
                latest = max(latest, time)
                if samples[index - 1].t > time { isOrdered = false }
            }
        }
        let selected = range ?? (earliest...latest)
        totalSeconds = selected.upperBound - selected.lowerBound
        var lower = 0, upper = samples.count
        if isOrdered {
            while lower < upper {
                let middle = (lower + upper) / 2
                if samples[middle].t < selected.lowerBound { lower = middle + 1 } else { upper = middle }
            }
            let firstSelected = lower
            lower = 0
            upper = samples.count
            while lower < upper {
                let middle = (lower + upper) / 2
                if samples[middle].t <= selected.upperBound { lower = middle + 1 } else { upper = middle }
            }
            let afterSelected = lower
            for sample in samples[firstSelected..<afterSelected] {
                containsSharedChannel = containsSharedChannel || sample.isSharedChannel
                if selected.contains(sample.t), sample.power >= 0, sample.sharedPassenger != true {
                    sampleCount += 1
                    peakPower = max(peakPower, sample.power)
                }
            }
            let firstIntervalEnd = max(1, firstSelected)
            let afterIntervalEnd = min(samples.count, afterSelected + 1)
            if firstIntervalEnd < afterIntervalEnd {
                for index in firstIntervalEnd..<afterIntervalEnd {
                    accumulate(samples, index: index, in: selected, maximumGap: maximumGap)
                }
            }
        } else {
            for sample in samples where selected.contains(sample.t) {
                containsSharedChannel = containsSharedChannel || sample.isSharedChannel
                if sample.power >= 0, sample.sharedPassenger != true {
                    sampleCount += 1
                    peakPower = max(peakPower, sample.power)
                }
            }
            for index in samples.indices.dropFirst() {
                accumulate(samples, index: index, in: selected, maximumGap: maximumGap)
            }
        }
    }

    private mutating func accumulate(_ samples: [CaptureSample], index: Int, in range: ClosedRange<Double>,
                                     maximumGap: Double?) {
        let sample = samples[index]
        guard let part = samples[index - 1].integral(to: sample, in: range, maximumGap: maximumGap) else { return }
        observedSeconds += part.seconds
        outputEnergyWh += part.wh
        outputChargeMAh += part.amps / 3.6
        if sample.live { effectiveSeconds += part.seconds }
        containsSharedChannel = containsSharedChannel || sample.isSharedChannel
    }
}

public struct CaptureOutputPoint: Sendable, Equatable, Identifiable {
    public var id: Double { t }
    public let t: Double
    public let outputEnergyWh: Double
    public let outputChargeMAh: Double
    /// false 时曲线应断开，累计值只携带此前实测总量。
    public let hasMeasuredInterval: Bool

    static func accumulating(samples: [CaptureSample], maximumGap: Double?) -> [CaptureOutputPoint] {
        var isOrdered = true
        return accumulating(samples: samples, maximumGap: maximumGap, isOrdered: &isOrdered)
    }

    static func accumulating(samples: [CaptureSample], maximumGap: Double?,
                             isOrdered: inout Bool) -> [CaptureOutputPoint] {
        isOrdered = true
        var output: [CaptureOutputPoint] = []
        output.reserveCapacity(samples.count)
        var wh = 0.0, mah = 0.0
        for (index, sample) in samples.enumerated() {
            if index > 0, samples[index - 1].t > sample.t { isOrdered = false }
            let part = index > 0 ? samples[index - 1].integral(to: sample, maximumGap: maximumGap) : nil
            wh += part?.wh ?? 0
            mah += (part?.amps ?? 0) / 3.6
            output.append(CaptureOutputPoint(t: sample.t, outputEnergyWh: wh, outputChargeMAh: mah,
                                             hasMeasuredInterval: part != nil))
        }
        return output
    }
}

public struct CaptureAccumulator: Sendable, Codable {
    /// 采样次数（含空载样本）。
    public private(set) var sampleCount = 0
    /// 端口累计输出能量（Wh），保留旧存储键。
    public private(set) var energyWh: Double = 0
    public var outputEnergyWh: Double { energyWh }
    /// 端口输出电量（mAh）：A·s / 3.6，不换算成未知电池侧容量。
    public var outputChargeMAh: Double { ampSeconds / 3.6 }
    /// 峰值功率（W）。
    public private(set) var peakPower: Double = 0
    /// 有效时长：真正在输出的秒数（空载的那些秒不计）。
    public private(set) var effectiveSeconds: Double = 0
    /// 电压档位跳变次数（差值 ≥ 0.5V 记一次）。
    public private(set) var voltageChanges = 0
    public private(set) var minVoltage: Double?
    public private(set) var maxVoltage: Double?
    /// 峰值电流（A）：只统计带载样本，拔线瞬间的 0A 不参与。
    public private(set) var peakCurrent: Double = 0
    /// 「电压 × 秒」的积分，除以 effectiveSeconds 就是平均电压。
    public private(set) var voltSeconds: Double = 0
    /// 「电流 × 秒」的积分，同上。
    public private(set) var ampSeconds: Double = 0
    public private(set) var lastVoltage: Double = 0
    public private(set) var lastCurrent: Double = 0
    public private(set) var lastPower: Double = 0
    public private(set) var lastSampleAt: Date?
    public private(set) var firstActiveAt: Date?
    public private(set) var lastActiveAt: Date?
    /// 可选以读取旧 Codable 记录；仅在见到共用通道时写入 true。
    public private(set) var sharedChannelSeen: Bool?
    public var containsSharedChannel: Bool { sharedChannelSeen == true }

    /// 逐秒采样点，最多 `sampleCap` 个，结束后随采集记录保存。
    public private(set) var samples: [CaptureSample] = []
    /// 约 2 小时（每秒一个点）。再长就让导出文件大得没人愿意打开；
    /// 采集本身不受影响，只是前 2 小时之后的点不再记，统计数字照常累计。
    public static let sampleCap = 7200
    /// 单口固定 1 Hz 采集允许半秒调度偏差；更长的间隔按缺测处理。
    public static let maximumSampleGap: Double = 1.5
    public var hasCompleteSamples: Bool { samples.count == sampleCount }

    /// 上一个采样点。带 active 是因为「换档」只能在前后都带载时才算：
    /// 拔线那一刻电压从 9V 掉到 0V，差值够大，但那是拔线不是换档。
    fileprivate var prev: CaptureSample?
    /// 第一个采样点的时刻，用来把 `samples` 里的时间换成「相对开始多少秒」。
    private var firstSampleAt: Date?

    private enum CodingKeys: String, CodingKey {
        case sampleCount, energyWh, peakPower, effectiveSeconds, voltageChanges, minVoltage, maxVoltage
        case peakCurrent, voltSeconds, ampSeconds, lastVoltage, lastCurrent, lastPower
        case lastSampleAt, firstActiveAt, lastActiveAt, samples, firstSampleAt, sharedChannelSeen
    }

    /// 按已有样本流重算各端口累计能量、电量、带载时长及峰值，保持离线断点不积分。
    public static func rebuild(startedAt: Date, samples: [CaptureSample], bridgeNextAsGap: Bool = false) -> CaptureAccumulator {
        var acc = CaptureAccumulator(startedAt: startedAt)
        acc.firstSampleAt = startedAt
        let ordered = samples.sorted { $0.t < $1.t }
        acc.sampleCount = ordered.count
        if ordered.count > Self.sampleCap {
            acc.samples = Array(ordered.suffix(Self.sampleCap))
        } else {
            acc.samples = ordered
        }
        var previous: CaptureSample?
        for sample in ordered {
            let wall = startedAt.addingTimeInterval(sample.t)
            acc.lastSampleAt = wall
            acc.lastVoltage = sample.voltage
            acc.lastCurrent = sample.current
            acc.lastPower = max(0, sample.power)
            if sample.isSharedChannel { acc.sharedChannelSeen = true }
            if sample.live && sample.power > 0.05 && sample.sharedPassenger != true {
                acc.peakPower = max(acc.peakPower, sample.power)
                acc.peakCurrent = max(acc.peakCurrent, sample.current)
                acc.minVoltage = min(acc.minVoltage ?? sample.voltage, sample.voltage)
                acc.maxVoltage = max(acc.maxVoltage ?? sample.voltage, sample.voltage)
                if acc.firstActiveAt == nil { acc.firstActiveAt = wall }
                acc.lastActiveAt = wall
            }
            if let p = previous, let part = p.integral(to: sample, maximumGap: Self.maximumSampleGap) {
                acc.energyWh += part.wh
                acc.voltSeconds += part.vs
                acc.ampSeconds += part.amps
                if sample.live {
                    acc.effectiveSeconds += part.seconds
                    if abs(sample.voltage - p.voltage) >= 0.5 { acc.voltageChanges += 1 }
                }
            }
            previous = sample
        }
        acc.prev = bridgeNextAsGap ? nil : previous
        return acc
    }

    public mutating func clearBridgePrev() {
        prev = nil
    }

    public init(startedAt: Date? = nil) { firstSampleAt = startedAt }

    /// t 与原始 samples 相同，从首个样本起算；累计仅覆盖保留下来的采样区间。
    public func statistics(in range: ClosedRange<Double>? = nil) -> CaptureStatistics {
        CaptureStatistics(samples: samples, in: range)
    }

    /// 一次遍历生成 Wh / mAh 累计曲线，原始样本与 CSV 不做舍入或重采样。
    public func cumulativeOutput() -> [CaptureOutputPoint] {
        CaptureOutputPoint.accumulating(samples: samples, maximumGap: Self.maximumSampleGap)
    }

    /// 平均功率按「有效时长」算：energy / 有输出的时间，而不是从开始到结束的总时长，
    /// 否则最后那 30 秒空载等待会把平均值拉低。
    public var averagePower: Double {
        guard effectiveSeconds > 0, energyWh > 0 else { return 0 }
        return energyWh / (effectiveSeconds / 3600)
    }

    /// 平均电压 / 平均电流：跟能量同口径——都用「有效秒数」做分母，
    /// 跨档那一秒按跳变前的档位记，与能量积分一致。
    public var averageVoltage: Double {
        guard effectiveSeconds > 0, voltSeconds > 0 else { return 0 }
        return voltSeconds / effectiveSeconds
    }

    public var averageCurrent: Double {
        guard effectiveSeconds > 0, ampSeconds > 0 else { return 0 }
        return ampSeconds / effectiveSeconds
    }

    /// 最近一次采样是否还在输出。
    public var isActive: Bool {
        lastVoltage * lastCurrent > 0.05 && lastVoltage > 0.05
    }

    public var hasAnyData: Bool { sampleCount > 0 }
    public var hasMeasuredOutput: Bool {
        hasAnyData && (!containsSharedChannel || firstActiveAt != nil || samples.contains { $0.sharedPassenger != true })
    }

    public mutating func add(_ d: PortData, at t: Date, elapsed: Double? = nil, sharedPassenger: Bool = false,
                             maximumInterval: Double? = nil, enabled: Bool = true) {
        let power = d.voltage * d.current
        let active = enabled && !sharedPassenger && d.state != 0x00 && power > 0.05

        sampleCount += 1
        lastSampleAt = t
        lastVoltage = d.voltage
        lastCurrent = d.current
        lastPower = power
        if d.state == 0x11 || sharedPassenger { sharedChannelSeen = true }

        // 逐秒留一份原始读数，供「导出 CSV」用。空载样本也记，不然曲线会连成一条假直线。
        if firstSampleAt == nil { firstSampleAt = t }
        let sample = CaptureSample(t: elapsed ?? t.timeIntervalSince(firstSampleAt ?? t), voltage: d.voltage,
                                   current: d.current, power: power, live: active, state: d.state,
                                   sharedPassenger: sharedPassenger ? true : nil, maximumInterval: maximumInterval)
        if samples.count < Self.sampleCap {
            samples.append(sample)
        }

        // 电压区间/峰值电流只在带载时更新：拔线后设备会报 0V，
        // 把那个 0V 记进区间会让「电压区间」显示成 0–9V，看着像掉压。
        if active {
            peakPower = max(peakPower, power)
            peakCurrent = max(peakCurrent, d.current)
            minVoltage = min(minVoltage ?? d.voltage, d.voltage)
            maxVoltage = max(maxVoltage ?? d.voltage, d.voltage)
            if firstActiveAt == nil { firstActiveAt = t }
            lastActiveAt = t
        }

        if let p = prev, let part = p.integral(to: sample, maximumGap: Self.maximumSampleGap) {
            energyWh += part.wh
            voltSeconds += part.vs
            ampSeconds += part.amps
            if active {
                effectiveSeconds += part.seconds
                if abs(d.voltage - p.voltage) >= 0.5 { voltageChanges += 1 }
            }
        }
        prev = sample
    }
}

/// 自动分段采集：记录四口实测时间与样本，带载时长取各口有效区间的并集。
public struct FourPortCapture: Sendable {
    public let startedAt: Date
    public let startedUptime: Double
    public private(set) var ports: [CaptureAccumulator]
    public private(set) var peakPower: Double?
    public private(set) var lastGood: Double
    public private(set) var lastActive: Double
    private var sceneMode: Int?
    private var cableLabels: [Int: String]?
    private var activeIntervals: [ClosedRange<Double>] = []
    private var priorEffectiveSeconds: Double = 0
    private var observedProtocols: [[String]] = Array(repeating: [], count: 4)

    public init(startedAt: Date, uptime: Double, sceneMode: Int = 0, cableLabels: [Int: String]? = nil) {
        self.startedAt = startedAt
        startedUptime = uptime
        self.sceneMode = (1...4).contains(sceneMode) ? sceneMode : nil
        self.cableLabels = cableLabels
        lastGood = uptime
        lastActive = uptime
        ports = (0..<4).map { _ in CaptureAccumulator(startedAt: startedAt) }
    }

    /// 从历史中断段恢复继续采集（uptime 对齐为 `startedAt` 至当前时刻的偏移，跨中断段自动断开不积分）。
    public init(resuming results: [CaptureResult], uptimeNow: Double, sceneMode: Int? = nil, cableLabels: [Int: String]? = nil) {
        let sorted = results.sorted { $0.portIndex < $1.portIndex }
        let start = sorted.first?.startedAt ?? Date()
        self.startedAt = start
        self.startedUptime = uptimeNow - max(0, Date().timeIntervalSince(start))
        self.sceneMode = sceneMode.flatMap { (1...4).contains($0) ? $0 : nil } ?? sorted.first?.sceneMode
        if let cableLabels {
            self.cableLabels = cableLabels
        } else {
            var mergedLabels: [Int: String] = [:]
            for r in sorted {
                if let l = r.cableLabel, !l.isEmpty { mergedLabels[r.portIndex] = l }
            }
            self.cableLabels = mergedLabels.isEmpty ? nil : mergedLabels
        }
        self.lastGood = uptimeNow
        self.lastActive = uptimeNow
        self.peakPower = sorted.compactMap(\.groupPeakPower).max() ?? sorted.map(\.stats.peakPower).max()
        self.priorEffectiveSeconds = sorted.compactMap(\.groupEffectiveSeconds).max() ?? 0
        self.ports = (1...4).map { portIndex in
            if let existing = sorted.first(where: { $0.portIndex == portIndex }) {
                return CaptureAccumulator.rebuild(startedAt: start, samples: existing.stats.samples, bridgeNextAsGap: true)
            }
            return CaptureAccumulator(startedAt: start)
        }
        for r in sorted {
            if let proto = r.protocolLabel, !proto.isEmpty {
                observedProtocols[r.portIndex - 1] = [proto]
            }
        }
    }

    public mutating func updateSceneAndCables(sceneMode: Int?, cableLabels: [Int: String]?) {
        if let sceneMode, (1...4).contains(sceneMode) { self.sceneMode = sceneMode }
        if let cableLabels { self.cableLabels = cableLabels }
    }

    public mutating func record(_ round: DeviceSnapshot, maximumInterval: Double? = nil) {
        _ = recordRound(round, maximumInterval: maximumInterval)
    }

    @discardableResult
    public mutating func recordRound(_ round: DeviceSnapshot, maximumInterval: Double? = nil) -> [(portIndex: Int, sample: CaptureSample)] {
        var received = false
        var appended: [(portIndex: Int, sample: CaptureSample)] = []
        for slot in round.ports {
            let i = slot.zeroBasedIndex
            guard slot.hasData, let uptime = slot.sampledUptime, let date = slot.sampledAt else {
                ports[i].clearBridgePrev()
                continue
            }
            let elapsed = uptime - startedUptime
            guard elapsed >= 0, elapsed > (ports[i].prev?.t ?? -.infinity) else { continue }
            received = true
            let previous = ports[i].prev
            let gap = previous == nil && ports[i].hasAnyData ? 0 : maximumInterval
            let data = PortData(state: slot.state, code: slot.code, current: slot.current, voltage: slot.voltage)
            let before = ports[i].effectiveSeconds
            ports[i].add(data, at: date, elapsed: elapsed, sharedPassenger: round.isMergedPassenger(slot),
                         maximumInterval: gap, enabled: slot.enabled)
            if let added = ports[i].prev {
                appended.append((slot.index, added))
            }
            lastGood = max(lastGood, uptime)
            if ports[i].prev?.live == true {
                lastActive = max(lastActive, uptime)
                if !round.isMergedPassenger(slot),
                   let neg = round.negotiations[i], neg.isKnown,
                   observedProtocols[i].last != neg.text {
                    observedProtocols[i].append(neg.text)
                }
            }
            if ports[i].effectiveSeconds > before, let previous {
                includeActiveTime(previous.t...elapsed)
            }
        }
        if received, let watts = round.measuredTotalWatts { peakPower = max(peakPower ?? watts, watts) }
        return appended
    }

    private mutating func includeActiveTime(_ interval: ClosedRange<Double>) {
        var start = interval.lowerBound, end = interval.upperBound
        var index = activeIntervals.endIndex
        while index > 0, activeIntervals[index - 1].lowerBound > end { index -= 1 }
        let after = index
        while index > 0, activeIntervals[index - 1].upperBound >= start {
            index -= 1
            start = min(start, activeIntervals[index].lowerBound)
            end = max(end, activeIntervals[index].upperBound)
        }
        activeIntervals.replaceSubrange(index..<after, with: [start...end])
    }

    public var currentEffectiveSeconds: Double {
        priorEffectiveSeconds + activeIntervals.reduce(0.0) { $0 + ($1.upperBound - $1.lowerBound) }
    }

    public func results(endedAt: Date, reason: CaptureEndReason, firmware: String?) -> [CaptureResult] {
        let duration = currentEffectiveSeconds
        return ports.enumerated().map { index, stats in
            var record = CaptureResult(portIndex: index + 1, startedAt: startedAt, endedAt: endedAt,
                                       stats: stats, reason: reason, firmware: firmware)
            record.sceneMode = sceneMode
            let label = cableLabels?[index + 1]?.trimmingCharacters(in: .whitespacesAndNewlines)
            record.cableLabel = label == "" ? nil : label
            record.protocolLabel = formattedProtocolLabel(for: index)
            record.groupPeakPower = peakPower
            record.groupEffectiveSeconds = duration
            return record
        }
    }

    public func formattedProtocolLabel(for index: Int) -> String? {
        var unique: [String] = []
        for entry in observedProtocols[index] where !unique.contains(entry) {
            unique.append(entry)
        }
        guard !unique.isEmpty else { return nil }
        let compact: [String] = unique.count > 3 ? [unique[0], unique[1], unique[unique.count - 1]] : unique
        return compact.joined(separator: " → ")
    }
}

/// 采集为什么结束。
public enum CaptureEndReason: String, Sendable, Codable {
    /// 四口连续无输出超时。
    case noLoad
    /// 连续 30 秒读不到端口数据（蓝牙链路还在但设备不应答）。
    case noData
    /// 蓝牙断开。
    case disconnected
    /// 用户手动切段。
    case stopped
    case automatic

    public var text: String {
        switch self {
        case .noLoad: return "四口连续空载超时，分段结束"
        case .noData: return "30 秒读不到数据，分段结束"
        case .disconnected: return "蓝牙断开了，分段结束"
        case .stopped: return "手动切段"
        case .automatic: return "自动分段记录"
        }
    }

    public var shortText: String {
        switch self {
        case .noLoad: return "空载切段"
        case .noData: return "无数据"
        case .disconnected: return "已断开"
        case .stopped: return "手动切段"
        case .automatic: return "自动分段"
        }
    }
}

/// 采集结束后的结果，可保存在本地并重新查看。
public struct CaptureResult: Sendable, Codable, Identifiable {
    public var id: String {
        if let sessionID { return "\(sessionID)-\(portIndex)" }
        let suffix = "\(startedAt.timeIntervalSince1970)-\(portIndex)"
        return deviceAddress.map { "\($0.filter(\.isHexDigit))-\(suffix)" } ?? suffix
    }
    public var archiveGroupID: String {
        if let sessionID { return sessionID }
        let period = "\(startedAt.timeIntervalSince1970)-\(endedAt.timeIntervalSince1970)"
        return deviceAddress.map { "\($0)-\(period)" } ?? period
    }

    public static func orderedArchiveGroups(_ records: [CaptureResult], by preferredIDs: [String]) -> [[CaptureResult]] {
        let groups = Dictionary(grouping: records, by: \.archiveGroupID)
        var orderIndex: [String: Int] = [:]
        for (index, id) in preferredIDs.enumerated() where orderIndex[id] == nil { orderIndex[id] = index }
        var ordered = groups.map { (id: $0.key, records: $0.value.sorted { $0.portIndex < $1.portIndex }) }
        ordered.sort {
                let left = orderIndex[$0.id] ?? -1
                let right = orderIndex[$1.id] ?? -1
                if left != right { return left < right }
                if $0.records[0].startedAt != $1.records[0].startedAt {
                    return $0.records[0].startedAt > $1.records[0].startedAt
                }
                return $0.records[0].endedAt > $1.records[0].endedAt
            }
        return ordered.map(\.records)
    }

    public static func reportCandidates(_ records: [CaptureResult], port: Int, selected: CaptureResult,
                                        within window: ClosedRange<Date>) -> [CaptureResult] {
        let selectedID = selected.id
        var preferred: [CaptureResult] = []
        var remaining: [(record: CaptureResult, id: String)] = []
        for record in records where record.deviceAddress == selected.deviceAddress && record.portIndex == port &&
                                    record.startedAt <= window.upperBound && record.endedAt >= window.lowerBound {
            let id = record.id
            if id == selectedID { preferred.append(record) }
            else { remaining.append((record, id)) }
        }
        remaining.sort {
            if $0.record.startedAt != $1.record.startedAt { return $0.record.startedAt < $1.record.startedAt }
            return $0.id < $1.id
        }
        return preferred + remaining.map(\.record)
    }
    public var sessionID: String?
    public var portIndex: Int
    public var portName: String
    public var startedAt: Date
    public var endedAt: Date
    public var stats: CaptureAccumulator
    public var reason: CaptureEndReason
    public var firmware: String?
    public var deviceAddress: String?
    public var deviceName: String?
    public var sceneMode: Int?
    public var cableLabel: String?
    public var protocolLabel: String?
    public var groupPeakPower: Double?
    public var groupEffectiveSeconds: Double?
    public var customTitle: String?
    public var isResumed: Bool?

    public mutating func setMetadata(
        sessionID: String? = nil,
        sceneMode: Int? = nil,
        cableLabel: String? = nil,
        protocolLabel: String? = nil,
        groupPeakPower: Double? = nil,
        groupEffectiveSeconds: Double? = nil,
        customTitle: String? = nil,
        isResumed: Bool? = nil
    ) {
        if let sessionID { self.sessionID = sessionID }
        if let sceneMode { self.sceneMode = sceneMode }
        if let cableLabel { self.cableLabel = cableLabel }
        if let protocolLabel { self.protocolLabel = protocolLabel }
        if let groupPeakPower { self.groupPeakPower = groupPeakPower }
        if let groupEffectiveSeconds { self.groupEffectiveSeconds = groupEffectiveSeconds }
        if let customTitle { self.customTitle = customTitle }
        if let isResumed { self.isResumed = isResumed }
    }
    public var deviceLabel: String {
        guard let deviceAddress else { return "旧记录 · 设备未记录" }
        if let deviceName, !deviceName.isEmpty { return "\(deviceName) · \(deviceAddress)" }
        return deviceAddress
    }

    public init(portIndex: Int, startedAt: Date, endedAt: Date,
                stats: CaptureAccumulator, reason: CaptureEndReason, firmware: String?) {
        self.portIndex = portIndex
        self.portName = PortData.portName(portIndex)
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.stats = stats
        self.reason = reason
        self.firmware = firmware
    }

    public var totalSeconds: Double { endedAt.timeIntervalSince(startedAt) }

    /// 积分覆盖的带载秒数。
    public var activeSeconds: Double {
        stats.effectiveSeconds
    }

    /// 平均电压/电流：没带载过就给「—」，别显示 0.00 让人以为坏了。
    public var averageVoltageText: String {
        stats.averageVoltage > 0.05 ? String(format: "%.1f", stats.averageVoltage) : "—"
    }

    public var peakVoltageText: String {
        guard let hi = stats.maxVoltage else { return "—" }
        return String(format: "%.1f", hi)
    }

    public var peakCurrentText: String {
        stats.peakCurrent > 0.005 ? String(format: "%.1f", stats.peakCurrent) : "—"
    }

    public var averageCurrentText: String {
        stats.averageCurrent > 0.005 ? String(format: "%.1f", stats.averageCurrent) : "—"
    }

    /// 电压区间有没有跨档（跨了才值得写成「5.0–20.0V」）。
    public var spansRails: Bool {
        guard let lo = stats.minVoltage, let hi = stats.maxVoltage else { return false }
        return abs(hi - lo) >= 0.3
    }

    public var voltageDetailText: String {
        guard let lo = stats.minVoltage, let hi = stats.maxVoltage else { return "—" }
        return String(format: "%.1f V（最大 %.1f V）", lo, hi)
    }

    public var currentDetailText: String {
        guard stats.peakCurrent > 0.005 else { return "—" }
        return String(format: "%.1f A（最大 %.1f A）", stats.averageCurrent, stats.peakCurrent)
    }

    public static func formatEnergy(_ wh: Double) -> String {
        wh > 0 && wh < 0.01 ? "<0.01" : String(format: "%.2f", wh)
    }

    public var energyText: String { stats.hasMeasuredOutput ? Self.formatEnergy(stats.energyWh) : "—" }
    public var outputChargeText: String { stats.hasMeasuredOutput ? String(format: "%.1f", stats.outputChargeMAh) : "—" }
    public var containsSharedChannel: Bool { stats.containsSharedChannel }
    public var measurementName: String { containsSharedChannel ? DeviceSnapshot.mergedPairName : portName }
    public var averageText: String { activeSeconds > 0 ? WattStyle.format(stats.averagePower) : "—" }
    public var peakText: String { stats.hasMeasuredOutput ? WattStyle.format(stats.peakPower) : "—" }

    public var voltageText: String {
        guard let lo = stats.minVoltage, let hi = stats.maxVoltage else { return "—" }
        if abs(hi - lo) < 0.15 { return String(format: "%.1f V", hi) }
        return String(format: "%.1f–%.1f V", lo, hi)
    }

    /// 「1 分 12 秒」这种。超过 1 小时给「1 小时 03 分」。
    public static func duration(_ seconds: Double) -> String {
        let s = max(0, Int(seconds.rounded()))
        if s < 60 { return "\(s) 秒" }
        if s < 3600 {
            let m = s / 60, r = s % 60
            return r == 0 ? "\(m) 分" : "\(m) 分 \(r) 秒"
        }
        let h = s / 3600, m = (s % 3600) / 60
        return String(format: "%d 小时 %02d 分", h, m)
    }

    public var activeDurationText: String { Self.duration(activeSeconds) }
    public var totalDurationText: String { Self.duration(totalSeconds) }

    /// 导出 CSV 默认使用应用品牌、端口与采集开始时间。
    /// 端口名使用 C1、C2、C3、A。
    public var defaultFileName: String {
        var port = portName.isEmpty ? "P\(portIndex)" : portName
        for bad in ["/", "\\", ":", "?", "*", "|", "\"", "<", ">"] {
            port = port.replacingOccurrences(of: bad, with: "_")
        }
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone.current
        f.dateFormat = "yyyyMMdd-HHmmss"
        return "\(BuildInfo.appName.lowercased())-capture-\(port)-\(f.string(from: startedAt)).csv"
    }

    /// 逐秒数据导成 CSV：一行表头，之后每秒一行，行尾 CRLF。
    ///
    /// 数值一律按 `en_US_POSIX` 格式化。跟着系统区域走的话，法语/德语系统会把小数点
    /// 写成逗号，整张表从这一行开始错列 —— 这种文件发给别人，Excel 一打开就是一团。
    /// 固定列顺序、精度和表头文字，避免受系统区域设置影响。
    public func csvText() -> String {
        func num(_ v: Double, _ digits: Int) -> String {
            String(format: "%.\(digits)f", locale: Locale(identifier: "en_US_POSIX"), v)
        }
        var out = "时间(s),电压(V),电流(A),功率(W),带载\r\n"
        for s in stats.samples {
            out += num(s.t, 1) + ","
            out += num(s.voltage, 2) + ","
            out += num(s.current, 3) + ","
            out += num(s.power, 2) + ","
            out += (s.live ? "1" : "0") + "\r\n"
        }
        return out
    }

    /// 复制到剪贴板用的纯文本摘要。
    public var summaryText: String {
        var lines: [String] = []
        lines.append("酷态科 10 号 Ultra · \(measurementName) 采集结果")
        lines.append("输出能量：\(energyText) Wh")
        lines.append("输出电量：\(outputChargeText) mAh")
        if containsSharedChannel { lines.append("包含 C3+A 共用读数，无法拆分到单口") }
        lines.append("带载平均功率：\(averageText) W")
        lines.append("峰值功率：\(peakText) W")
        if let proto = protocolLabel, !proto.isEmpty {
            lines.append("协商协议：\(proto)")
        }
        lines.append("平均电压：\(averageVoltageText) V（最大 \(peakVoltageText) V）")
        lines.append("平均电流：\(averageCurrentText) A（最大 \(peakCurrentText) A）")
        lines.append("有效时长：\(activeDurationText)（总 \(totalDurationText)）")
        lines.append("电压区间：\(voltageText)，换档 \(stats.voltageChanges) 次")
        lines.append("采样：\(stats.sampleCount) 次")
        lines.append("结束原因：\(reason.text)")
        return lines.joined(separator: "\n")
    }
}
