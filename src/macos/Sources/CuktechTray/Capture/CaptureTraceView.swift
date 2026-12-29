import AppKit
import SwiftUI
import Charts
import Combine
import UniformTypeIdentifiers
import CuktechCore

extension CaptureSample {
    var statusText: String {
        power < 0 ? "缺测" : isSharedChannel ? "C3+A 共用计量" : live ? "输出" : "空载"
    }

    func reading(_ value: Double) -> String {
        power < 0 || value < 0 ? "—" : String(format: "%.1f", value)
    }
}

private extension CaptureReportMetric {
    func value(_ sample: CaptureSample) -> Double {
        switch self {
        case .power: sample.power; case .voltage: sample.voltage; case .current: sample.current
        case .energy, .charge: -1
        }
    }
    var digits: Int { self == .energy ? 2 : 1 }
    var isCumulative: Bool { self == .energy || self == .charge }

    func label(_ value: Double) -> String {
        value < 0 ? "—" : String(format: "%.*f %@", digits, value, unit)
    }

    func axis(maximum: Double) -> PowerAxis {
        PowerAxis(maximum: maximum, resolution: self == .energy ? 0.01 : 0.1)
    }
}

private func formatElapsedClock(_ totalSeconds: Int) -> String {
    let clamped = max(0, totalSeconds)
    if clamped < 60 { return "\(clamped)s" }
    if clamped >= 3600 {
        return String(format: "%d:%02d:%02d", clamped / 3600, (clamped % 3600) / 60, clamped % 60)
    }
    return String(format: "%d:%02d", clamped / 60, clamped % 60)
}

private enum CaptureCurveMode: String, CaseIterable {
    case trend = "趋势"
    case raw = "原始"
}

private struct CaptureCurveNode: Identifiable {
    let id: Int
    let segment: String
    let t: Double
    let mean: Double
    let minValue: Double
    let maxValue: Double
    let isolated: Bool
    let hasBand: Bool

    var date: Date { Date(timeIntervalSince1970: t) }
}

private enum CaptureCurveAggregator {
    struct InputPoint {
        let segment: String
        let t: Double
        let value: Double
    }

    static func aggregate(_ points: [InputPoint], plotWidth: CGFloat, isCumulative: Bool, mode: CaptureCurveMode) -> [CaptureCurveNode] {
        guard !points.isEmpty else { return [] }
        var runs: [[InputPoint]] = []
        for point in points {
            if runs.isEmpty || runs[runs.count - 1][0].segment != point.segment {
                runs.append([point])
            } else {
                runs[runs.count - 1].append(point)
            }
        }

        if isCumulative {
            return thinUniform(runs, maxNodes: 180)
        }
        if mode == .raw {
            if points.count <= 900 {
                return emitRaw(runs)
            }
            return thinMinMax(runs, targetBuckets: 200)
        }

        let targetBuckets = max(48, min(92, Int(max(240, plotWidth) / 7.5)))
        if points.count <= targetBuckets {
            return emitRaw(runs)
        }

        let totalSpan = max(1.0, (points.last?.t ?? 0) - (points.first?.t ?? 0))
        let bucketSize = max(2.0, totalSpan / Double(targetBuckets))
        var result: [CaptureCurveNode] = []
        var nextID = 0

        for run in runs {
            if run.count <= 2 {
                for pt in run {
                    result.append(CaptureCurveNode(
                        id: nextID, segment: pt.segment, t: pt.t,
                        mean: pt.value, minValue: pt.value, maxValue: pt.value,
                        isolated: run.count == 1, hasBand: false
                    ))
                    nextID += 1
                }
                continue
            }

            let origin = run[0].t
            struct Bucket {
                var sum = 0.0
                var sumTime = 0.0
                var count = 0
                var minV = Double.infinity
                var maxV = -Double.infinity
                var firstT = 0.0
                var lastT = 0.0
            }
            var buckets: [Bucket] = []
            var lastKey = -1
            for pt in run {
                let key = max(0, Int(floor((pt.t - origin) / bucketSize)))
                if buckets.isEmpty || key != lastKey {
                    buckets.append(Bucket(sum: pt.value, sumTime: pt.t, count: 1, minV: pt.value, maxV: pt.value, firstT: pt.t, lastT: pt.t))
                    lastKey = key
                } else {
                    var last = buckets[buckets.count - 1]
                    last.sum += pt.value
                    last.sumTime += pt.t
                    last.count += 1
                    last.minV = min(last.minV, pt.value)
                    last.maxV = max(last.maxV, pt.value)
                    last.lastT = pt.t
                    buckets[buckets.count - 1] = last
                }
            }

            let rawMeans = buckets.map { $0.sum / Double($0.count) }
            var smoothedMeans = rawMeans
            if buckets.count >= 3 {
                for i in 1..<(buckets.count - 1) {
                    let blended = 0.2 * rawMeans[i - 1] + 0.6 * rawMeans[i] + 0.2 * rawMeans[i + 1]
                    smoothedMeans[i] = min(buckets[i].maxV, max(buckets[i].minV, blended))
                }
            }

            let seg = run[0].segment
            for i in buckets.indices {
                let b = buckets[i]
                let t = i == 0 ? b.firstT : (i == buckets.count - 1 ? b.lastT : b.sumTime / Double(b.count))
                let band = (b.maxV - b.minV) > 0.05
                result.append(CaptureCurveNode(
                    id: nextID, segment: seg, t: t,
                    mean: smoothedMeans[i], minValue: b.minV, maxValue: b.maxV,
                    isolated: buckets.count == 1, hasBand: band
                ))
                nextID += 1
            }
        }
        return result
    }

    private static func emitRaw(_ runs: [[InputPoint]]) -> [CaptureCurveNode] {
        var result: [CaptureCurveNode] = []
        var nextID = 0
        for run in runs {
            let isolated = run.count == 1
            for pt in run {
                result.append(CaptureCurveNode(
                    id: nextID, segment: pt.segment, t: pt.t,
                    mean: pt.value, minValue: pt.value, maxValue: pt.value,
                    isolated: isolated, hasBand: false
                ))
                nextID += 1
            }
        }
        return result
    }

    private static func thinUniform(_ runs: [[InputPoint]], maxNodes: Int) -> [CaptureCurveNode] {
        let total = runs.reduce(0) { $0 + $1.count }
        guard total > maxNodes else { return emitRaw(runs) }
        var result: [CaptureCurveNode] = []
        var nextID = 0
        let strideStep = max(2, Int(ceil(Double(total) / Double(maxNodes))))
        for run in runs {
            if run.count <= 2 {
                for pt in run {
                    result.append(CaptureCurveNode(id: nextID, segment: pt.segment, t: pt.t, mean: pt.value, minValue: pt.value, maxValue: pt.value, isolated: run.count == 1, hasBand: false))
                    nextID += 1
                }
                continue
            }
            for i in run.indices {
                if i == 0 || i == run.count - 1 || i % strideStep == 0 {
                    let pt = run[i]
                    result.append(CaptureCurveNode(id: nextID, segment: pt.segment, t: pt.t, mean: pt.value, minValue: pt.value, maxValue: pt.value, isolated: false, hasBand: false))
                    nextID += 1
                }
            }
        }
        return result
    }

    private static func thinMinMax(_ runs: [[InputPoint]], targetBuckets: Int) -> [CaptureCurveNode] {
        let total = runs.reduce(0) { $0 + $1.count }
        guard total > targetBuckets * 4 else { return emitRaw(runs) }
        var result: [CaptureCurveNode] = []
        var nextID = 0
        let step = max(4, total / targetBuckets)
        for run in runs {
            if run.count <= step {
                for pt in run {
                    result.append(CaptureCurveNode(id: nextID, segment: pt.segment, t: pt.t, mean: pt.value, minValue: pt.value, maxValue: pt.value, isolated: run.count == 1, hasBand: false))
                    nextID += 1
                }
                continue
            }
            var start = 0
            while start < run.count {
                let end = min(run.count, start + step)
                let slice = run[start..<end]
                let minIdx = slice.indices.min { run[$0].value < run[$1].value } ?? start
                let maxIdx = slice.indices.max { run[$0].value < run[$1].value } ?? start
                var picks = [start, minIdx, maxIdx, end - 1]
                picks.sort()
                var lastPicked = -1
                for idx in picks where idx != lastPicked {
                    lastPicked = idx
                    let pt = run[idx]
                    result.append(CaptureCurveNode(id: nextID, segment: pt.segment, t: pt.t, mean: pt.value, minValue: pt.value, maxValue: pt.value, isolated: false, hasBand: false))
                    nextID += 1
                }
                start = end
            }
        }
        return result
    }
}

private struct CaptureChartAxes<X: Plottable>: ViewModifier {
    let metric: CaptureReportMetric
    let axis: PowerAxis
    let duration: Double
    var offsetSeconds: Double = 0
    let time: (Double) -> X
    @ViewState private var intervals = 1

    func body(content: Content) -> some View {
        let totalSeconds = max(1, Int(duration.rounded()))
        let count = min(intervals, totalSeconds)
        let offsets = (0...count).map { duration * Double($0) / Double(max(1, count)) }
        content
            .chartXAxis {
                AxisMarks(values: offsets.map { time($0) }) { value in
                    let anchor: UnitPoint = value.index == 0 ? .topLeading : value.index == value.count - 1 ? .topTrailing : .top
                    AxisValueLabel(anchor: anchor, collisionResolution: .greedy(minimumSpacing: 10), orientation: .horizontal) {
                        let tick = Int((offsetSeconds + offsets[value.index]).rounded())
                        Text(formatElapsedClock(tick))
                            .font(Theme.small.monospacedDigit())
                    }
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading, values: axis.ticks) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [3, 4]))
                        .foregroundStyle(.primary.opacity(0.09))
                    AxisValueLabel {
                        if let number = value.as(Double.self) {
                            Text(metric.label(number)).font(Theme.small.monospacedDigit())
                        }
                    }
                }
            }
            .chartYScale(domain: 0...axis.upper, range: .plotDimension(startPadding: 4, endPadding: 8))
            .chartLegend(.hidden)
            .chartGesture { proxy in
                DragGesture().onChanged { value in
                    proxy.selectXRange(from: value.startLocation.x, to: value.location.x)
                }
            }
            .onGeometryChange(for: Int.self) { geometry in
                max(1, min(5, Int(geometry.size.width / 120)))
            } action: { intervals = $0 }
    }
}

@MainActor
@ChartContentBuilder
private func captureEnvelopeReading<X: Plottable, S: Plottable>(x: X, node: CaptureCurveNode, metric: CaptureReportMetric,
                                                               series: S, color: Color, muted: Bool = false,
                                                               showArea: Bool = false, lineWidth: CGFloat = 2.1,
                                                               dash: [CGFloat] = []) -> some ChartContent {
    if node.isolated {
        PointMark(x: .value("时间", x), y: .value(metric.rawValue, node.mean))
            .foregroundStyle(color).symbolSize(muted ? 8 : 16).zIndex(muted ? 0 : 1)
    } else {
        if node.hasBand && !muted {
            AreaMark(x: .value("时间", x), yStart: .value("下包络", node.minValue), yEnd: .value("上包络", node.maxValue),
                     series: .value("包络", "\(series)-band"))
                .foregroundStyle(color.opacity(showArea ? 0.16 : 0.11))
                .interpolationMethod(.monotone)
                .zIndex(0)
        }
        if showArea && !metric.isCumulative && !muted {
            let fillTop = node.hasBand ? node.minValue : node.mean
            AreaMark(x: .value("时间", x), yStart: .value("下界", 0), yEnd: .value(metric.rawValue, fillTop),
                     series: .value("连续采样", series))
                .foregroundStyle(LinearGradient(colors: [color.opacity(node.hasBand ? 0.09 : 0.15), color.opacity(0.01)],
                                                startPoint: .top, endPoint: .bottom))
                .interpolationMethod(.monotone)
                .zIndex(0)
        }
        LineMark(x: .value("时间", x), y: .value(metric.rawValue, node.mean), series: .value("连续采样", series))
            .foregroundStyle(color)
            .lineStyle(StrokeStyle(lineWidth: muted ? 1.1 : lineWidth, lineCap: .round, lineJoin: .round, dash: dash))
            .interpolationMethod(metric.isCumulative ? .linear : .monotone)
            .zIndex(muted ? 0 : 1)
    }
}

private struct CaptureMetricPicker: View {
    let metrics: [CaptureReportMetric]
    var compact = false
    @Binding var selection: CaptureReportMetric

    init(selection: Binding<CaptureReportMetric>, metrics: [CaptureReportMetric] = CaptureReportMetric.allCases, compact: Bool = false) {
        _selection = selection
        self.metrics = metrics
        self.compact = compact
    }

    var body: some View {
        UnifiedSegmentedControl(
            items: metrics,
            selection: selection,
            horizontalPadding: compact ? 7 : 10,
            fontSize: compact ? 11.5 : 12,
            label: \.rawValue
        ) { item in
            selection = item
        }
    }
}

private struct CaptureCurveModePicker: View {
    @Binding var selection: CaptureCurveMode

    var body: some View {
        UnifiedSegmentedControl(
            items: CaptureCurveMode.allCases,
            selection: selection,
            horizontalPadding: 8,
            fontSize: 11.5,
            label: \.rawValue
        ) { item in
            selection = item
        }
        .help("「趋势」平滑长时毛刺并保留峰谷包络；「原始」查看逐点采样")
    }
}

private struct CaptureLiveDot: View {
    let color: Color
    @ViewState private var pulsing = false

    var body: some View {
        ZStack {
            if NSApp.isActive {
                Circle()
                    .stroke(color.opacity(pulsing ? 0 : 0.45), lineWidth: 1.5)
                    .frame(width: 7, height: 7)
                    .scaleEffect(pulsing ? 2.2 : 1.0)
            }
            Circle()
                .fill(color)
                .frame(width: 6, height: 6)
        }
        .frame(width: 16, height: 16)
        .onAppear {
            withAnimation(.easeOut(duration: 1.35).repeatForever(autoreverses: false)) {
                pulsing = true
            }
        }
    }
}

private struct TraceGap: Identifiable {
    let start: Double
    let end: Double
    var id: Double { start }
}

private struct TraceHoverSnapshot {
    let sampleTime: Double
    let value: Double
    let statusText: String
    let vaText: String
    let valueText: String?
}

struct CaptureTraceView: View {
    let accumulator: CaptureAccumulator
    let samples: [CaptureSample]
    let port: Int
    let portName: String
    let isLive: Bool
    @ViewState private var metric = CaptureReportMetric.power
    @ViewState private var curveMode = CaptureCurveMode.trend
    @ViewState private var chartWidth: CGFloat = 620
    @ViewState private var selectedTime: Double?
    @ViewState private var selectedRange: ClosedRange<Double>?
    @ViewState private var rangeStatistics: CaptureStatistics?
    @ViewState private var lastHoverX: CGFloat = 0
    @ViewState private var lastHoverSnapshot: TraceHoverSnapshot?
    private let fullStatistics: CaptureStatistics
    private let cumulative: [CaptureOutputPoint]
    private let segments: [Int]
    private let gaps: [TraceGap]
    private let axes: [PowerAxis]
    private let samplesAreOrdered: Bool
    private let maximumSampleTime: Double

    init(accumulator: CaptureAccumulator, port: Int, portName: String? = nil, isLive: Bool = false) {
        self.accumulator = accumulator
        let samples = accumulator.samples
        self.samples = samples
        self.port = port
        self.portName = portName ?? PortData.portName(port + 1)
        self.isLive = isLive
        var segments: [Int] = [], missing: [TraceGap] = []
        segments.reserveCapacity(samples.count)
        var maxima = [0.0, 0.0, 0.0, 0.0, 0.0], segment = 0, maximumSampleTime = 0.0
        let cumulative = accumulator.cumulativeOutput()
        self.cumulative = cumulative
        var samplesAreOrdered = true
        for (index, sample) in samples.enumerated() {
            maximumSampleTime = max(maximumSampleTime, sample.t)
            if index > 0 {
                let previousTime = samples[index - 1].t
                if sample.t < previousTime { samplesAreOrdered = false }
                if sample.t - previousTime > (sample.maximumInterval ?? CaptureAccumulator.maximumSampleGap) {
                    missing.append(TraceGap(start: previousTime, end: sample.t))
                }
            }
            if !cumulative[index].hasMeasuredInterval { segment += 1 }
            segments.append(segment)
            if sample.sharedPassenger != true && sample.power >= 0 {
                maxima[0] = max(maxima[0], sample.power)
                maxima[1] = max(maxima[1], sample.voltage)
                maxima[2] = max(maxima[2], sample.current)
                maxima[3] = max(maxima[3], cumulative[index].outputEnergyWh)
                maxima[4] = max(maxima[4], cumulative[index].outputChargeMAh)
            }
        }
        self.segments = segments
        gaps = missing
        axes = CaptureReportMetric.allCases.map { $0.axis(maximum: maxima[$0.index]) }
        self.samplesAreOrdered = samplesAreOrdered
        self.maximumSampleTime = maximumSampleTime
        fullStatistics = accumulator.statistics()
    }

    private var color: Color { Theme.portColors[port] }
    private var upperBound: Double { axes[metric.index].upper }
    private var selectedIndex: Int? {
        selectedTime.flatMap { time in nearestSampleIndex(samples, to: time, at: { $0.t }, isOrdered: samplesAreOrdered) }
    }
    private var selectedStatistics: CaptureStatistics {
        rangeStatistics ?? fullStatistics
    }
    private func value(at index: Int) -> Double {
        if samples[index].sharedPassenger == true || samples[index].power < 0 { return -1 }
        return metric == .energy ? cumulative[index].outputEnergyWh : metric == .charge ? cumulative[index].outputChargeMAh : metric.value(samples[index])
    }

    var body: some View {
        let duration = max(1, maximumSampleTime)
        let latestValidIndex = isLive && selectedTime == nil ? samples.indices.last(where: { value(at: $0) >= 0 }) : nil
        let showModeToggle = !isLive && !metric.isCumulative && samples.count > 85
        let effectiveMode: CaptureCurveMode = isLive ? .raw : curveMode
        let inputPoints: [CaptureCurveAggregator.InputPoint] = samples.indices.compactMap { index in
            let v = value(at: index)
            guard v >= 0 else { return nil }
            return CaptureCurveAggregator.InputPoint(segment: String(segments[index]), t: samples[index].t, value: v)
        }
        let plotNodes = CaptureCurveAggregator.aggregate(
            inputPoints, plotWidth: chartWidth, isCumulative: metric.isCumulative, mode: effectiveMode
        )
        let traceLineWidth: CGFloat = (effectiveMode == .raw && samples.count > 180) ? 1.4 : 2.1
        let activeHoverSnapshot: TraceHoverSnapshot? = selectedIndex.map { index in
            let sample = samples[index]
            let val = value(at: index)
            let vaText = sample.power < 0 ? "—" : String(format: "%.1f V  ·  %.1f A", sample.voltage, sample.current)
            let valText = val >= 0 ? (metric == .energy ? captureEnergyText(val) : metric.label(val)) : nil
            return TraceHoverSnapshot(sampleTime: sample.t, value: val, statusText: sample.statusText, vaText: vaText, valueText: valText)
        }

        VStack(alignment: .leading, spacing: 12) {
            let coverage = accumulator.hasCompleteSamples ? "\(samples.count) 个采样"
                : "保留前 \(samples.count)/\(accumulator.sampleCount) 个采样"
            let titleBlock = VStack(alignment: .leading, spacing: 3) {
                if !isLive {
                    HStack(spacing: 7) {
                        RealisticPortSocket(portIndex: port + 1, active: !samples.isEmpty, color: color, scale: 0.72)
                        Text(portName + " · 采集曲线").font(Theme.medium.weight(.semibold))
                    }
                }
                Text(coverage + (gaps.isEmpty ? "" : " · 灰带为缺测"))
                    .font(Theme.small).foregroundStyle(.secondary)
            }
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .center, spacing: 8) {
                    titleBlock
                    Spacer(minLength: 8)
                    if showModeToggle { CaptureCurveModePicker(selection: $curveMode) }
                    CaptureMetricPicker(selection: $metric)
                }
                VStack(alignment: .leading, spacing: 8) {
                    titleBlock
                    HStack(spacing: 8) {
                        CaptureMetricPicker(selection: $metric, compact: true)
                        if showModeToggle { CaptureCurveModePicker(selection: $curveMode) }
                    }
                }
            }
            Chart {
                if let selectedRange {
                    RectangleMark(xStart: .value("选区开始", selectedRange.lowerBound),
                                  xEnd: .value("选区结束", selectedRange.upperBound),
                                  yStart: .value("下界", 0), yEnd: .value("上界", upperBound))
                        .foregroundStyle(color.opacity(0.07))
                }
                ForEach(gaps) { gap in
                    RectangleMark(xStart: .value("缺测开始", gap.start), xEnd: .value("缺测结束", gap.end),
                                  yStart: .value("下界", 0), yEnd: .value("上界", upperBound))
                        .foregroundStyle(.secondary.opacity(0.07))
                }
                ForEach(plotNodes) { node in
                    captureEnvelopeReading(x: node.t, node: node, metric: metric, series: node.segment,
                                           color: color, showArea: true, lineWidth: traceLineWidth)
                }
                if let latestValidIndex {
                    let latestSample = samples[latestValidIndex]
                    let latestValue = value(at: latestValidIndex)
                    PointMark(x: .value("时间", latestSample.t), y: .value(metric.rawValue, latestValue))
                        .foregroundStyle(color)
                        .symbol { CaptureLiveDot(color: color).id(latestSample.t) }
                        .zIndex(2)
                }
            }
            .chartXScale(domain: 0...duration, range: .plotDimension(startPadding: 8, endPadding: 14))
            .modifier(CaptureChartAxes(metric: metric, axis: axes[metric.index], duration: duration, time: { $0 }))
            .chartPlotStyle { plotArea in
                plotArea.clipped()
            }
            .chartCurveReveal(
                trigger: "\(port)-\(metric.rawValue)-\(curveMode.rawValue)"
            )
            .chartXSelection(range: $selectedRange)
            .chartOverlay { proxy in
                GeometryReader { geometry in
                    let plotRect = proxy.plotFrame.map { geometry[$0] } ?? .zero
                    let liveX = activeHoverSnapshot.flatMap { proxy.position(forX: $0.sampleTime) }.map { plotRect.minX + $0 }
                    let resolvedX = liveX ?? (lastHoverX > 0 ? lastHoverX : plotRect.minX)
                    let dots: [ChartHoverDot] = {
                        guard let activeHoverSnapshot, activeHoverSnapshot.value >= 0,
                              let py = proxy.position(forY: activeHoverSnapshot.value) else { return [] }
                        return [ChartHoverDot(id: port, y: plotRect.minY + py, color: color)]
                    }()
                    let shownSnapshot = activeHoverSnapshot ?? lastHoverSnapshot

                    ZStack {
                        Color.clear.contentShape(Rectangle())
                            .onGeometryChange(for: CGFloat.self) { _ in
                                proxy.plotFrame.map { geometry[$0].width } ?? chartWidth
                            } action: { width in
                                if width > 40, abs(chartWidth - width) > 4 { chartWidth = width }
                            }
                            .onContinuousHover { phase in
                                switch phase {
                                case .active(let location):
                                    if let frame = proxy.plotFrame, geometry[frame].contains(location),
                                       let time: Double = proxy.value(atX: location.x - geometry[frame].minX),
                                       let index = nearestSampleIndex(samples, to: time, at: { $0.t },
                                                                      isOrdered: samplesAreOrdered) {
                                        let sampleTime = samples[index].t
                                        if selectedTime != sampleTime { selectedTime = sampleTime }
                                    } else { selectedTime = nil }
                                case .ended: selectedTime = nil
                                }
                            }
                            .gesture(
                                DragGesture(minimumDistance: 4).onChanged { value in
                                    guard let frame = proxy.plotFrame else { return }
                                    let plot = geometry[frame]
                                    let startX = min(max(value.startLocation.x - plot.minX, 0), plot.width)
                                    let endX = min(max(value.location.x - plot.minX, 0), plot.width)
                                    if let a: Double = proxy.value(atX: startX), let b: Double = proxy.value(atX: endX) {
                                        selectedTime = nil
                                        let lower = max(0, min(a, b))
                                        let upper = min(duration, max(a, b))
                                        if upper > lower { selectedRange = lower...upper }
                                    }
                                }
                            )

                        ChartHoverLineView(
                            isActive: activeHoverSnapshot != nil,
                            cursorX: resolvedX,
                            plotRect: plotRect,
                            dots: dots
                        )

                        if let shownSnapshot {
                            ChartFloatingTooltipContainer(
                                isActive: activeHoverSnapshot != nil,
                                cursorX: resolvedX,
                                plotRect: plotRect
                            ) {
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack(spacing: 12) {
                                        Text(String(format: "%.1f s", shownSnapshot.sampleTime))
                                            .foregroundStyle(.secondary)
                                        Spacer(minLength: 12)
                                        Text(shownSnapshot.statusText)
                                            .foregroundStyle(.secondary)
                                    }
                                    .lineLimit(1)

                                    Rectangle()
                                        .fill(Color.primary.opacity(0.08))
                                        .frame(height: 0.5)

                                    Text(shownSnapshot.vaText)
                                        .lineLimit(1)
                                        .contentTransition(.numericText())
                                    if let text = shownSnapshot.valueText {
                                        Text(text)
                                            .foregroundStyle(color).fontWeight(.semibold)
                                            .lineLimit(1)
                                            .contentTransition(.numericText())
                                    }
                                }
                                .font(Theme.small.monospacedDigit())
                            }
                        }
                    }
                    .onChange(of: liveX) { _, nextX in
                        if let nextX { lastHoverX = nextX }
                    }
                    .onChange(of: selectedIndex) { _, _ in
                        if let activeHoverSnapshot { lastHoverSnapshot = activeHoverSnapshot }
                    }
                }
            }
            .padding(.trailing, 4)
            .frame(height: 238)
            .overlay {
                if samples.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "waveform.path").font(Theme.large)
                        Text("等待采样数据").font(Theme.small)
                    }.foregroundStyle(.secondary)
                }
            }
            if selectedRange != nil || selectedStatistics.missingSeconds > 0 || selectedStatistics.containsSharedChannel || metric.isCumulative || !isLive {
                HStack(spacing: 12) {
                    if let selectedRange {
                        Label(String(format: "选区 %.1f–%.1f s", selectedRange.lowerBound, selectedRange.upperBound),
                              systemImage: "selection.pin.in.out")
                    } else if !isLive {
                        Label("保留采样区间", systemImage: "clock.badge.checkmark")
                    }
                    if selectedStatistics.missingSeconds > 0 || !isLive {
                        Label(String(format: "缺测 %.1f s", selectedStatistics.missingSeconds)
                              + (selectedStatistics.containsSharedChannel ? " · 含 C3+A 共用通道" : "")
                              + (metric.isCumulative ? " · 从采样起点累计" : ""),
                              systemImage: selectedStatistics.missingSeconds > 0 ? "exclamationmark.triangle" : "checkmark.circle")
                    } else if selectedStatistics.containsSharedChannel || metric.isCumulative {
                        Text((selectedStatistics.containsSharedChannel ? "含 C3+A 共用通道" : "")
                             + (selectedStatistics.containsSharedChannel && metric.isCumulative ? " · " : "")
                             + (metric.isCumulative ? "从采样起点累计" : ""))
                    }
                    Spacer(minLength: 4)
                    if selectedRange != nil {
                        Button {
                            selectedRange = nil
                        } label: {
                            Label("清除选区", systemImage: "xmark.circle.fill")
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }
                }
                .font(Theme.small.monospacedDigit()).foregroundStyle(.secondary)
            }
        }
        .accessibilityLabel("\(portName) \(metric.rawValue)采集曲线，\(samples.count) 个采样")
        .font(Theme.small)
        .onChange(of: selectedRange) { _, range in
            rangeStatistics = range.map { accumulator.statistics(in: $0) }
        }
    }
}

private struct ChargingTrace: Identifiable {
    let id: String
    let color: Color
    let points: [CaptureReportPoint]
    let origin: Double
    let duration: Double
    let shared: Bool

    init(_ record: CaptureResult, title: String, color: Color) {
        id = title
        self.color = color
        let report = CaptureReportPort.build(port: record.portIndex, selectedRecord: record, records: [record],
                                             window: record.startedAt...record.endedAt)
        shared = report.points.contains { $0.sample.isSharedChannel }
        let valid = report.points.filter { !$0.isBoundary && $0.sample.power >= 0 && $0.sample.sharedPassenger != true }
        points = Array(valid.drop { !$0.sample.live || $0.sample.power <= 0 })
        origin = points.first?.sample.t ?? 0
        duration = (points.last?.sample.t ?? 0) - origin
    }
}

private struct ChargingTotals {
    var energy = 0.0
    var active = 0.0
    var peak: Double?

    mutating func add(_ trace: ChargingTrace, index: Int, range: ClosedRange<Double>) {
        let start = trace.points[index - 1].sample, end = trace.points[index].sample
        let interval = (trace.origin + range.lowerBound)...(trace.origin + range.upperBound)
        guard let part = start.integral(to: end, in: interval, maximumGap: CaptureAccumulator.maximumSampleGap) else { return }
        energy += part.wh
        if end.live { active += part.seconds }
        if range.contains(start.t - trace.origin) { peak = max(peak ?? 0, start.power) }
        if range.contains(end.t - trace.origin) { peak = max(peak ?? 0, end.power) }
    }
}

struct CaptureComparisonChart: View {
    private let traces: [ChargingTrace]
    private let duration: Double
    private let axes: [PowerAxis]
    private let fullTotals: (seconds: Double, values: [ChargingTotals])
    @ViewState private var metric = CaptureReportMetric.power
    @ViewState private var selection: ClosedRange<Double>?

    init(_ first: CaptureResult, _ second: CaptureResult) {
        let a = ChargingTrace(first, title: "本次", color: .blue)
        let b = ChargingTrace(second, title: "对比", color: .orange)
        let traces = [a, b]
        let duration = min(a.duration, b.duration)
        self.traces = traces
        self.duration = duration
        axes = CaptureReportMetric.allCases.map { metric in
            let maximum = traces.reduce(0.0) { result, trace in
                trace.points.reduce(result) { value, point in
                    point.sample.t - trace.origin <= duration ? max(value, metric.value(point)) : value
                }
            }
            return metric.axis(maximum: maximum)
        }
        fullTotals = Self.totals(in: 0...duration, traces: traces)
    }

    // 按相对时间同时推进两组采样，只累计两侧均有连续读数的交集。
    private static func totals(in range: ClosedRange<Double>, traces: [ChargingTrace]) -> (seconds: Double, values: [ChargingTotals]) {
        let a = traces[0], b = traces[1]
        var i = 1, j = 1, seconds = 0.0
        var values = [ChargingTotals(), ChargingTotals()]
        while i < a.points.count && j < b.points.count {
            let x = a.points[i], y = b.points[j]
            let endA = x.sample.t - a.origin, endB = y.sample.t - b.origin
            let lower = max(range.lowerBound, a.points[i - 1].sample.t - a.origin, b.points[j - 1].sample.t - b.origin)
            let upper = min(range.upperBound, endA, endB)
            if lower < upper, a.points[i - 1].segment == x.segment, b.points[j - 1].segment == y.segment {
                seconds += upper - lower
                values[0].add(a, index: i, range: lower...upper)
                values[1].add(b, index: j, range: lower...upper)
            }
            if endA <= endB { i += 1 }
            if endB <= endA { j += 1 }
        }
        return (seconds, values)
    }

    var body: some View {
        let range = selection?.clamped(to: 0...duration) ?? 0...duration
        let result = selection == nil ? fullTotals : Self.totals(in: range, traces: traces)
        if duration > 0 {
            HStack {
                Text("首次带载为 0 秒 · 统计共同实测区间").foregroundStyle(.secondary)
                Spacer()
                CaptureMetricPicker(selection: $metric, metrics: [.power, .voltage, .current])
            }
            chart
            HStack {
                Text(String(format: "%.1f–%.1f s · 共同实测 %.1f s · 缺测 %.1f s", range.lowerBound, range.upperBound,
                            result.seconds, max(0, range.upperBound - range.lowerBound - result.seconds)))
                Spacer()
                if selection != nil { Button("清除选区") { selection = nil } }
            }.monospacedDigit()
            if result.seconds > 0 {
                ForEach(traces.indices, id: \.self) { index in
                    let item = result.values[index]
                    let average = item.active > 0 ? CaptureReportMetric.power.label(item.energy * 3600 / item.active) : "—"
                    HStack {
                        Text(traces[index].id).foregroundStyle(traces[index].color).fontWeight(.medium)
                        Spacer()
                        Text(captureEnergyText(item.energy) + String(format: " · 带载 %.1f s", item.active))
                        Text("· 带载平均 \(average) · 峰值 \(item.peak.map(CaptureReportMetric.power.label) ?? "—")")
                    }.monospacedDigit()
                }
            } else {
                Text("该时段没有共同实测区间").foregroundStyle(.secondary)
            }
        } else {
            let names = traces.filter { $0.duration <= 0 }.map(\.id).joined(separator: "、")
            Text("\(names)端口的带载起点或后续采样缺失，请选择其他端口或记录。")
        }
        let shared = traces.filter(\.shared).map(\.id).joined(separator: "、")
        if !shared.isEmpty {
            Text("\(shared)记录含 C3+A 共用计量，共用读数仅在代表端口统计。")
                .foregroundStyle(.secondary)
        }
    }

    private var chart: some View {
        let axis = axes[metric.index]
        return Chart {
            if let selection {
                RectangleMark(xStart: .value("选区开始", selection.lowerBound), xEnd: .value("选区结束", selection.upperBound),
                              yStart: .value("下界", 0), yEnd: .value("上界", axis.upper))
                    .foregroundStyle(Color.accentColor.opacity(0.08))
            }
            ForEach(traces) { trace in
                let raw = trace.points.compactMap { point -> CaptureCurveAggregator.InputPoint? in
                    let seconds = point.sample.t - trace.origin
                    let value = metric.value(point)
                    guard seconds <= duration, value >= 0 else { return nil }
                    return CaptureCurveAggregator.InputPoint(segment: trace.id + point.segment, t: seconds, value: value)
                }
                let nodes = CaptureCurveAggregator.aggregate(raw, plotWidth: 620, isCumulative: false, mode: .trend)
                ForEach(nodes) { node in
                    captureEnvelopeReading(x: node.t, node: node, metric: metric, series: node.segment,
                                           color: trace.color, dash: trace.id == "本次" ? [] : [5, 3])
                }
            }
        }
        .chartXScale(domain: 0...duration, range: .plotDimension(startPadding: 8, endPadding: 14))
        .modifier(CaptureChartAxes(metric: metric, axis: axis, duration: duration, time: { $0 }))
        .padding(.trailing, 4)
        .chartXSelection(range: $selection)
        .frame(height: 210)
    }
}

private struct ReportHoverRow: Identifiable {
    let id: Int
    let name: String
    let valueText: String
    let isActive: Bool
    let color: Color
}

private struct ReportHoverSnapshot {
    let time: Date
    let rows: [ReportHoverRow]
}

struct CapturePortReportView: View {
    private let model: PanelModel
    let selectedRecord: CaptureResult
    private let retainedWindow: ClosedRange<Date>
    private let records: [CaptureResult]
    private let ports: [CaptureReportPort]
    private let plotIndices: [[[Int]]]
    private let zeroPortsByMetric: [Set<Int>]
    private let hasTruncatedSamples: Bool
    private let exportDirectory: URL?
    private let onPortNameChange: ((String) -> Void)?
    @ViewState private var labels: ArchivePortLabels
    @ViewState private var metric = CaptureReportMetric.power
    @ViewState private var curveMode = CaptureCurveMode.trend
    @ViewState private var visiblePorts: Set<Int>?
    @ViewState private var hoveredTime: Date?
    @ViewState private var selectedRange: ClosedRange<Date>?
    @ViewState private var zoomedWindow: ClosedRange<Date>?
    @ViewState private var reportWidth: CGFloat = 760
    @ViewState private var chartWidth: CGFloat = 640
    @ViewState private var sampleRecord: CaptureResult?
    @ViewState private var showSamplesPopover = false
    @ViewState private var comparing = false
    @ViewState private var exportedPath: String?
    @ViewState private var exportError: String?
    @ViewState private var lastHoverX: CGFloat = 0
    @ViewState private var lastReportHover: ReportHoverSnapshot?

    init(selectedRecord: CaptureResult, records: [CaptureResult], model: PanelModel, exportDirectory: URL? = nil,
         onPortNameChange: ((String) -> Void)? = nil) {
        self.model = model
        self.selectedRecord = selectedRecord
        self.records = records
        self.exportDirectory = exportDirectory
        self.onPortNameChange = onPortNameChange
        _labels = ViewState(initialValue: Self.portLabels(model.devices, selectedRecord))
        let window = selectedRecord.startedAt...selectedRecord.endedAt
        var first = window.upperBound, last = window.lowerBound
        for record in records {
            for sample in record.stats.samples {
                let time = record.startedAt.addingTimeInterval(sample.t)
                first = min(first, time)
                last = max(last, time)
            }
        }
        first = max(window.lowerBound, first)
        last = min(window.upperBound, last)
        retainedWindow = first < last ? first...last : window
        let ports = (1...4).map { CaptureReportPort.build(port: $0, selectedRecord: selectedRecord, records: records, window: window) }
        self.ports = ports
        let plotIndices = CaptureReportMetric.allCases.map { metric in
            ports.map { port in
                port.points.indices.filter { index in
                    let point = port.points[index]
                    return point.sample.power >= 0 && metric.value(point) >= 0 && (!point.isBoundary || metric.isCumulative)
                }
            }
        }
        self.plotIndices = plotIndices
        zeroPortsByMetric = CaptureReportMetric.allCases.map { metric in
            Set(ports.compactMap { port in
                let indices = plotIndices[metric.index][port.port - 1]
                return !indices.isEmpty && indices.allSatisfy { metric.value(port.points[$0]) == 0 } ? port.port : nil
            })
        }
        hasTruncatedSamples = records.contains { !$0.stats.hasCompleteSamples }
    }

    private var availablePorts: [CaptureReportPort] {
        let filtered = ports.filter { record(for: $0.port) != nil || !plotIndices[metric.index][$0.port - 1].isEmpty }
        return filtered.isEmpty ? ports : filtered
    }

    private var shownPorts: [CaptureReportPort] {
        let available = availablePorts
        guard let visiblePorts else { return available }
        return available.filter { visiblePorts.contains($0.port) }
    }

    private func togglePort(_ port: Int?) {
        let all = Set(availablePorts.map(\.port))
        guard let port else {
            visiblePorts = nil
            return
        }
        var current = visiblePorts ?? all
        if !current.insert(port).inserted { current.remove(port) }
        visiblePorts = current == all ? nil : current
    }

    private var activeWindow: ClosedRange<Date> {
        zoomedWindow?.clamped(to: retainedWindow) ?? retainedWindow
    }

    private func axis(for shown: [CaptureReportPort]) -> PowerAxis {
        let targets = shown.isEmpty ? availablePorts : shown
        let window = activeWindow
        if zoomedWindow == nil {
            return metric.axis(maximum: targets.reduce(0) { max($0, $1.maxima[metric.index]) })
        }
        let indices = plotIndices[metric.index]
        var maximum = 0.0
        for port in targets {
            for idx in indices[port.port - 1] {
                let point = port.points[idx]
                if window.contains(point.time) {
                    maximum = max(maximum, metric.value(point))
                }
            }
        }
        return metric.axis(maximum: maximum > 0 ? maximum : targets.reduce(0) { max($0, $1.maxima[metric.index]) })
    }

    private func record(for port: Int) -> CaptureResult? {
        records.first { $0.portIndex == port }
    }

    private static func portLabels(_ devices: [DeviceChoice], _ record: CaptureResult) -> ArchivePortLabels {
        ArchivePortLabels(PanelModel.archiveProfile(in: devices, address: record.deviceAddress))
    }

    private func portName(_ port: Int) -> String {
        record(for: port).map(labels.name) ?? PortData.portName(port)
    }

    private func reportActions(iconOnly: Bool) -> some View {
        HStack(spacing: 6) {
            OptionPopoverTrigger(isPresented: $showSamplesPopover) {
                if iconOnly {
                    Image(systemName: "tablecells")
                        .font(.system(size: 12))
                } else {
                    Label("明细", systemImage: "tablecells")
                        .font(.system(size: 12, weight: .medium))
                }
            }
            .help("查看各端口采样明细")
            .popover(isPresented: $showSamplesPopover, arrowEdge: .bottom) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("选择端口查看采样明细")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 6)
                    Divider()
                    ForEach(records.sorted { $0.portIndex < $1.portIndex }) { item in
                        let color = Theme.portColors[max(0, min(3, item.portIndex - 1))]
                        let active = item.stats.outputEnergyWh > 0
                        OptionPopoverRow(
                            title: labels.name(item),
                            badge: item.stats.hasMeasuredOutput ? captureEnergyText(item.stats.outputEnergyWh) : "—",
                            selected: sampleRecord?.id == item.id
                        ) {
                            showSamplesPopover = false
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.04) {
                                openSampleDetail(item)
                            }
                        } leading: {
                            RealisticPortSocket(portIndex: item.portIndex, active: active, color: color, scale: 0.72)
                        }
                    }
                }
                .padding(12)
                .popoverGlassContainer(width: 236)
            }

            Button(action: exportCSV) {
                if iconOnly {
                    Image(systemName: "square.and.arrow.up")
                } else {
                    Label("导出", systemImage: "square.and.arrow.up")
                }
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .help(records.count == 4 ? "导出四口 CSV" : "导出 CSV")
        }
        .fixedSize()
    }

    private func portControls(available: [CaptureReportPort], shown: [CaptureReportPort], zeroPorts: Set<Int>, compact: Bool) -> some View {
        let shownIDs = Set(shown.map(\.port))
        let allVisible = shown.count == available.count
        let portAnim = AppleMotion.control
        let restore = Button {
            withAnimation(portAnim) {
                togglePort(nil)
            }
        } label: {
            HStack(spacing: 3) {
                Image(systemName: "arrow.counterclockwise")
                if !compact { Text("全部") }
            }
            .padding(.horizontal, compact ? 6 : 8)
            .frame(height: 25)
            .foregroundStyle(Color.accentColor)
            .contentShape(Rectangle())
        }
        .buttonStyle(TactilePressButtonStyle(scale: 0.92))
        .help("显示全部端口曲线")
        .accessibilityLabel("显示全部端口曲线")
        .transition(.scale(scale: 0.86).combined(with: .opacity))

        return HStack(spacing: 4) {
            if !allVisible { restore }
            ForEach(available) { port in
                let enabled = shownIDs.contains(port.port)
                let color = Theme.portColors[port.port - 1]
                let fullName = portName(port.port)
                let shortName = compact ? PortData.portName(port.port) : fullName
                let isZero = zeroPorts.contains(port.port)
                ReportPortFilterChip(
                    port: port.port,
                    title: shortName,
                    color: color,
                    enabled: enabled,
                    isZero: isZero,
                    compact: compact,
                    helpText: (enabled ? "隐藏 " : "显示 ") + fullName + " 曲线" + (isZero ? "（实测值均为 0）" : ""),
                    accessibilityText: (enabled ? "隐藏 " : "显示 ") + fullName + " 曲线"
                ) {
                    togglePort(port.port)
                }
            }
        }
        .font(.system(size: compact ? 11.5 : 12, weight: .medium))
        .fixedSize()
        .animation(portAnim, value: shownIDs)
    }

    private struct ReportPortFilterChip: View {
        let port: Int
        let title: String
        let color: Color
        let enabled: Bool
        let isZero: Bool
        let compact: Bool
        let helpText: String
        let accessibilityText: String
        let action: () -> Void

        @ViewState private var isHovered = false
        var body: some View {
            let controlAnim = AppleMotion.control
            let hoverAnim = AppleMotion.hover

            Button {
                withAnimation(controlAnim) {
                    action()
                }
            } label: {
                HStack(spacing: compact ? 4 : 5) {
                    RealisticPortSocket(
                        portIndex: port,
                        active: enabled && !isZero,
                        color: color,
                        scale: compact ? 0.52 : 0.60
                    )
                    Text(title)
                        .foregroundStyle(enabled ? .primary : .secondary)
                        .lineLimit(1)
                }
                .padding(.horizontal, compact ? 6 : 8)
                .frame(height: 25)
                .background(
                    enabled
                        ? color.opacity(isHovered ? 0.17 : 0.10)
                        : (isHovered ? Theme.cardOn : Theme.card),
                    in: RoundedRectangle(cornerRadius: 7)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 7)
                        .strokeBorder(
                            enabled
                                ? color.opacity(isHovered ? 0.52 : 0.30)
                                : (isHovered ? color.opacity(0.24) : Theme.border)
                        )
                )
                .contentShape(Rectangle())
            }
            .buttonStyle(TactilePressButtonStyle(scale: 0.93))
            .animation(controlAnim, value: enabled)
            .onHover { inside in
                withAnimation(hoverAnim) {
                    isHovered = inside
                }
            }
            .help(helpText)
            .accessibilityLabel(accessibilityText)
            .accessibilityAddTraits(enabled ? .isSelected : [])
        }
    }

    private func hoveredPoint(for port: CaptureReportPort, at time: Date, indices: [Int], tolerance: Double) -> CaptureReportPoint? {
        guard !indices.isEmpty,
              let idxPos = nearestSampleIndex(indices, to: time.timeIntervalSince1970,
                                              at: { port.points[$0].time.timeIntervalSince1970 },
                                              isOrdered: true) else { return nil }
        let point = port.points[indices[idxPos]]
        guard abs(point.time.timeIntervalSince(time)) <= tolerance else { return nil }
        return point
    }

    private func chart(shown: [CaptureReportPort], axis: PowerAxis, zeroPorts: Set<Int>) -> some View {
        let window = activeWindow
        let start = window.lowerBound
        let duration = max(1, window.upperBound.timeIntervalSince(start))
        let offsetSeconds = max(0, start.timeIntervalSince(retainedWindow.lowerBound))
        let indices = plotIndices[metric.index]
        let tolerance = max(3.0, duration * 0.05)
        let hoveredPoints: [Int: CaptureReportPoint] = hoveredTime.map { target in
            Dictionary(uniqueKeysWithValues: shown.compactMap { port in
                hoveredPoint(for: port, at: target, indices: indices[port.port - 1], tolerance: tolerance).map { (port.port, $0) }
            })
        } ?? [:]
        let singleArea = shown.count == 1
        let hasAnyVisibleReading = shown.contains { port in
            indices[port.port - 1].contains { window.contains(port.points[$0].time) }
        }
        let portNodes: [(port: CaptureReportPort, nodes: [CaptureCurveNode])] = shown.map { port in
            let raw = indices[port.port - 1].compactMap { idx -> CaptureCurveAggregator.InputPoint? in
                let pt = port.points[idx]
                guard window.contains(pt.time) else { return nil }
                return CaptureCurveAggregator.InputPoint(segment: pt.segment, t: pt.time.timeIntervalSince1970, value: metric.value(pt))
            }
            let aggregated = CaptureCurveAggregator.aggregate(
                raw, plotWidth: chartWidth, isCumulative: metric.isCumulative, mode: curveMode
            )
            return (port, aggregated)
        }
        let lineWidth: CGFloat = (curveMode == .raw && portNodes.contains { $0.nodes.count > 180 }) ? 1.4 : 2.1
        let hoverActive = hoveredTime.map { window.contains($0) && !shown.isEmpty && hasAnyVisibleReading } ?? false
        let activeReportHover: ReportHoverSnapshot? = hoverActive ? hoveredTime.map { t in
            let rows = shown.map { port in
                let point = hoveredPoints[port.port]
                let val = point.map { metric.value($0) }
                let valueText = val.map {
                    $0 >= 0 ? (metric == .energy ? captureEnergyText($0) : metric.label($0)) : "缺测"
                } ?? "—"
                let isActive = (val ?? -1) > 0.01
                return ReportHoverRow(id: port.port, name: portName(port.port), valueText: valueText, isActive: isActive, color: Theme.portColors[port.port - 1])
            }
            return ReportHoverSnapshot(time: t, rows: rows)
        } : nil

        return Chart {
            if let selectedRange {
                let clamped = selectedRange.clamped(to: window)
                RectangleMark(xStart: .value("选区开始", clamped.lowerBound),
                              xEnd: .value("选区结束", clamped.upperBound),
                              yStart: .value("下界", 0), yEnd: .value("上界", axis.upper))
                    .foregroundStyle(Color.accentColor.opacity(0.08))
            }
            ForEach(portNodes, id: \.port.id) { item in
                let muted = zeroPorts.contains(item.port.port)
                let color = muted ? Color.secondary.opacity(0.45) : Theme.portColors[item.port.port - 1]
                ForEach(item.nodes) { node in
                    captureEnvelopeReading(x: node.date, node: node, metric: metric, series: node.segment,
                                           color: color, muted: muted, showArea: singleArea, lineWidth: lineWidth)
                }
            }
        }
        .chartXScale(domain: window, range: .plotDimension(startPadding: 8, endPadding: 14))
        .modifier(CaptureChartAxes(metric: metric, axis: axis, duration: duration, offsetSeconds: offsetSeconds,
                                   time: { start.addingTimeInterval($0) }))
        .chartPlotStyle { plotArea in
            plotArea.clipped()
        }
        .chartCurveReveal(
            trigger: "\(records.first?.id ?? "")-\(metric.rawValue)-\(curveMode.rawValue)-\(shown.map(\.port))-\(zoomedWindow?.lowerBound.timeIntervalSince1970 ?? 0)"
        )
        .chartXSelection(range: $selectedRange)
        .chartOverlay { proxy in
            GeometryReader { geometry in
                let plotRect = proxy.plotFrame.map { geometry[$0] } ?? .zero
                let liveX = hoverActive ? hoveredTime.flatMap { proxy.position(forX: $0) }.map { plotRect.minX + $0 } : nil
                let resolvedX = liveX ?? (lastHoverX > 0 ? lastHoverX : plotRect.minX)
                let dots: [ChartHoverDot] = hoverActive ? shown.compactMap { port in
                    guard let point = hoveredPoints[port.port] else { return nil }
                    let val = metric.value(point)
                    guard val >= 0, let py = proxy.position(forY: val) else { return nil }
                    return ChartHoverDot(id: port.port, y: plotRect.minY + py, color: Theme.portColors[port.port - 1])
                } : []
                let shownReportHover = activeReportHover ?? lastReportHover

                ZStack {
                    Color.clear.contentShape(Rectangle())
                        .onGeometryChange(for: CGFloat.self) { _ in
                            proxy.plotFrame.map { geometry[$0].width } ?? chartWidth
                        } action: { width in
                            if width > 40, abs(chartWidth - width) > 4 { chartWidth = width }
                        }
                        .onContinuousHover { phase in
                            switch phase {
                            case .active(let location):
                                if let frame = proxy.plotFrame, geometry[frame].contains(location),
                                   let date: Date = proxy.value(atX: location.x - geometry[frame].minX) {
                                    if hoveredTime != date { hoveredTime = date }
                                } else {
                                    hoveredTime = nil
                                }
                            case .ended:
                                hoveredTime = nil
                            }
                        }
                        .gesture(
                            DragGesture(minimumDistance: 4).onChanged { value in
                                guard let frame = proxy.plotFrame else { return }
                                let plot = geometry[frame]
                                let startX = min(max(value.startLocation.x - plot.minX, 0), plot.width)
                                let endX = min(max(value.location.x - plot.minX, 0), plot.width)
                                if let a: Date = proxy.value(atX: startX), let b: Date = proxy.value(atX: endX) {
                                    hoveredTime = nil
                                    let lower = max(window.lowerBound, min(a, b))
                                    let upper = min(window.upperBound, max(a, b))
                                    if upper.timeIntervalSince(lower) >= 0.5 { selectedRange = lower...upper }
                                }
                            }
                        )

                    ChartHoverLineView(
                        isActive: hoverActive,
                        cursorX: resolvedX,
                        plotRect: plotRect,
                        dots: dots
                    )

                    if let shownReportHover {
                        ChartFloatingTooltipContainer(
                            isActive: hoverActive,
                            cursorX: resolvedX,
                            plotRect: plotRect
                        ) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(shownReportHover.time, format: .dateTime.hour().minute().second())
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)

                                Rectangle()
                                    .fill(Color.primary.opacity(0.08))
                                    .frame(height: 0.5)

                                VStack(alignment: .leading, spacing: 4) {
                                    ForEach(shownReportHover.rows) { row in
                                        HStack(spacing: 6) {
                                            if row.isActive {
                                                Circle().fill(row.color).frame(width: 6.5, height: 6.5)
                                            } else {
                                                Circle().stroke(row.color.opacity(0.45), lineWidth: 1.2).frame(width: 6.5, height: 6.5)
                                            }
                                            Text(row.name)
                                                .foregroundStyle(row.isActive ? .primary : .secondary)
                                                .lineLimit(1)
                                            Spacer(minLength: 16)
                                            Text(row.valueText)
                                                .fontWeight(row.isActive ? .semibold : .regular)
                                                .foregroundStyle(row.isActive ? row.color : .secondary)
                                                .lineLimit(1)
                                                .contentTransition(.numericText())
                                        }
                                    }
                                }
                            }
                            .frame(minWidth: 150, alignment: .leading)
                            .font(Theme.small.monospacedDigit())
                        }
                    }
                }
                .onChange(of: liveX) { _, nextX in
                    if let nextX { lastHoverX = nextX }
                }
                .onChange(of: hoveredTime) { _, _ in
                    if let activeReportHover { lastReportHover = activeReportHover }
                }
            }
        }
        .padding(.trailing, 4)
        .frame(height: 300)
        .overlay {
            if shown.isEmpty {
                Label("曲线已隐藏，点按「全部」恢复", systemImage: "eye.slash")
                    .font(Theme.small).foregroundStyle(.secondary)
            } else if !hasAnyVisibleReading {
                VStack(spacing: 8) {
                    Image(systemName: "waveform.path").font(Theme.large)
                    Text("此时段没有可绘制样本").font(Theme.small)
                }.foregroundStyle(.secondary)
            }
        }
    }

    private var detailTransitionAnimation: Animation? {
        AppleMotion.navigation
    }

    private func openSampleDetail(_ record: CaptureResult) {
        withAnimation(detailTransitionAnimation) {
            sampleRecord = record
        }
    }

    private func closeSampleDetail() {
        withAnimation(detailTransitionAnimation) {
            sampleRecord = nil
        }
    }

    var body: some View {
        let zeroPorts = zeroPortsByMetric[metric.index]
        let available = availablePorts
        let shown = shownPorts
        let activeAxis = axis(for: shown)
        let isCompactWidth = reportWidth < 640
        let isSingleRowToolbar = reportWidth >= 780
        let hasDenseSamples = !metric.isCumulative && available.contains { plotIndices[metric.index][$0.port - 1].count > 85 }
        let springAnim = AppleMotion.surface
        let showingDetail = sampleRecord != nil

        ZStack {
            ScrollView {
                VStack(alignment: .leading, spacing: isCompactWidth ? 12 : 16) {
                    CaptureReportHeader(selectedRecord: selectedRecord, records: records, labels: labels) { comparing = true }
                    VStack(alignment: .leading, spacing: 12) {
                        if isSingleRowToolbar {
                            HStack(spacing: 8) {
                                CaptureMetricPicker(selection: $metric)
                                if hasDenseSamples {
                                    CaptureCurveModePicker(selection: $curveMode)
                                }
                                Spacer(minLength: 4)
                                portControls(available: available, shown: shown, zeroPorts: zeroPorts, compact: false)
                                reportActions(iconOnly: reportWidth < 860)
                            }
                        } else {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack(spacing: 6) {
                                    CaptureMetricPicker(selection: $metric, compact: isCompactWidth)
                                    Spacer(minLength: 4)
                                    if hasDenseSamples {
                                        CaptureCurveModePicker(selection: $curveMode)
                                    }
                                    reportActions(iconOnly: true)
                                }
                                portControls(available: available, shown: shown, zeroPorts: zeroPorts, compact: isCompactWidth)
                            }
                        }

                        if hasTruncatedSamples {
                            Label("曲线与选区统计仅使用已保留样本", systemImage: "info.circle")
                                .font(.system(size: 11)).foregroundStyle(.secondary)
                                .help("累计能量、电量、带载时长及峰值覆盖全程；图表与选区统计仅使用已保留样本")
                        }
                        if let exportedPath {
                            Label("已导出：\(URL(fileURLWithPath: exportedPath).lastPathComponent)", systemImage: "checkmark.circle.fill")
                                .font(Theme.small).foregroundStyle(Theme.ok).help(exportedPath)
                        }
                        if let exportError {
                            Label("导出失败：\(exportError)", systemImage: "exclamationmark.triangle.fill")
                                .font(Theme.small).foregroundStyle(Theme.bad)
                        }
                        chart(shown: shown, axis: activeAxis, zeroPorts: zeroPorts)

                        if selectedRange != nil || zoomedWindow != nil {
                            HStack(spacing: 8) {
                                if let zoomed = zoomedWindow {
                                    let zStart = Int(max(0, zoomed.lowerBound.timeIntervalSince(retainedWindow.lowerBound)).rounded())
                                    let zEnd = Int(max(Double(zStart), zoomed.upperBound.timeIntervalSince(retainedWindow.lowerBound)).rounded())
                                    Label("缩放 \(formatElapsedClock(zStart))–\(formatElapsedClock(zEnd))", systemImage: "magnifyingglass")
                                        .font(.system(size: 11, weight: .medium).monospacedDigit())
                                        .foregroundStyle(.secondary)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 3)
                                        .background(Theme.cardOn, in: Capsule())
                                }
                                Spacer(minLength: 4)
                                if let sel = selectedRange {
                                    Button {
                                        withAnimation(springAnim) {
                                            zoomedWindow = sel
                                            selectedRange = nil
                                        }
                                    } label: {
                                        Label("放大选区", systemImage: "plus.magnifyingglass")
                                    }
                                    .buttonStyle(.bordered)
                                    .controlSize(.small)

                                    Button {
                                        withAnimation(springAnim) {
                                            selectedRange = nil
                                        }
                                    } label: {
                                        Label("清除选区", systemImage: "xmark.circle.fill")
                                    }
                                    .buttonStyle(.bordered)
                                    .controlSize(.small)
                                }
                                if zoomedWindow != nil {
                                    Button {
                                        withAnimation(springAnim) {
                                            zoomedWindow = nil
                                            selectedRange = nil
                                        }
                                    } label: {
                                        Label("重置缩放", systemImage: "arrow.uturn.backward")
                                    }
                                    .buttonStyle(.bordered)
                                    .controlSize(.small)
                                }
                            }
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        }
                    }
                    .padding(isCompactWidth ? 12 : 16)
                    .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1))
                    .animation(springAnim, value: selectedRange != nil || zoomedWindow != nil)

                    CaptureReportInsightsView(selectedRecord: selectedRecord, records: records, ports: ports,
                                              range: selectedRange?.clamped(to: activeWindow) ?? activeWindow)

                    CaptureReportStatistics(selectedRecord: selectedRecord, records: records, ports: ports,
                                            labels: labels, selectedRange: $selectedRange, zoomedRange: zoomedWindow)
                }
                .padding(isCompactWidth ? 14 : 20)
            }
            .scaleEffect(showingDetail ? 0.965 : 1.0)
            .offset(x: showingDetail ? -28 : 0)
            .opacity(showingDetail ? 0 : 1)
            .allowsHitTesting(!showingDetail)
            .accessibilityHidden(showingDetail)
            .animation(detailTransitionAnimation, value: showingDetail)

            if let record = sampleRecord {
                let sortedRecords = records.sorted { $0.portIndex < $1.portIndex }
                VStack(spacing: 0) {
                    HStack(spacing: 10) {
                        Button(action: closeSampleDetail) {
                            HStack(spacing: 5) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 11.5, weight: .semibold))
                                Text("返回四口报告")
                                    .font(.system(size: 12.5, weight: .medium))
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(.thinMaterial, in: Capsule())
                            .overlay(Capsule().strokeBorder(Theme.border, lineWidth: 1))
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(TactilePressButtonStyle())
                        .keyboardShortcut(.cancelAction)
                        .help("返回四口综合报告 (Esc)")

                        Spacer(minLength: 8)

                        if sortedRecords.count > 1 {
                            UnifiedSegmentedControl(
                                items: sortedRecords.map(\.portIndex),
                                selection: record.portIndex,
                                horizontalPadding: 9,
                                height: 24,
                                fontSize: 12,
                                label: { PortData.portName($0) }
                            ) { nextPort in
                                guard let target = sortedRecords.first(where: { $0.portIndex == nextPort }) else { return }
                                withAnimation(AppleMotion.control) {
                                    sampleRecord = target
                                }
                            }
                        }
                    }
                    .padding(.horizontal, isCompactWidth ? 16 : 24)
                    .padding(.vertical, 10)
                    .background(.ultraThinMaterial.opacity(0.75))

                    Divider()

                    CaptureResultView(result: record, portName: labels.name(record), onClose: closeSampleDetail)
                        .id(record.id)
                        .transition(.opacity)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .transition(
                    .asymmetric(
                        insertion: .opacity.combined(with: .offset(x: 36)).combined(with: .scale(scale: 0.975)),
                        removal: .opacity.combined(with: .offset(x: 36)).combined(with: .scale(scale: 0.975))
                    )
                )
                .zIndex(2)
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { reportWidth = $0 }
        .onReceive(model.$devices.map { Self.portLabels($0, selectedRecord) }.removeDuplicates()) { updated in
            labels = updated
            onPortNameChange?(updated.name(selectedRecord))
        }
        .onChange(of: selectedRecord.id) { _, _ in
            sampleRecord = nil
        }
        .onChange(of: metric) { _, _ in
            selectedRange = nil
            hoveredTime = nil
        }
        .sheet(isPresented: $comparing) {
            CaptureComparisonSheet(model: model, records: records, selected: selectedRecord)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .font(Theme.small)
    }

    private func exportCSV() {
        do {
            var lines = ["端口,时间(s),电压(V),电流(A),功率(W),带载"]
            for record in records.sorted(by: { $0.portIndex < $1.portIndex }) {
                let port = record.portName
                lines += record.csvText().components(separatedBy: "\r\n").dropFirst()
                    .filter { !$0.isEmpty }.map { "\(port),\($0)" }
            }
            var data = Data([0xEF, 0xBB, 0xBF])
            data.append(Data((lines.joined(separator: "\r\n") + "\r\n").utf8))
            let name = selectedRecord.defaultFileName.replacingOccurrences(of: ".csv", with: "-four-port.csv")
            let url: URL
            if let exportDirectory {
                try FileManager.default.createDirectory(at: exportDirectory, withIntermediateDirectories: true)
                url = exportDirectory.appendingPathComponent(name)
            } else {
                let panel = NSSavePanel()
                panel.title = "导出四口采样读数"
                panel.message = "导出本次报告中四口当前保留的采样"
                panel.nameFieldStringValue = name
                panel.allowedContentTypes = [.commaSeparatedText]
                panel.canCreateDirectories = true
                guard panel.runModal() == .OK, let selectedURL = panel.url else { return }
                url = selectedURL
            }
            try data.write(to: url, options: .atomic)
            exportedPath = url.path
            exportError = nil
        } catch {
            exportedPath = nil
            exportError = error.localizedDescription
        }
    }
}
