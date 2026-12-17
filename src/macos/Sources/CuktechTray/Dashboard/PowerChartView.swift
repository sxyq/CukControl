import SwiftUI
import Charts
import CuktechCore

enum LiveMetric: String, CaseIterable, Equatable {
    case power = "功率", voltage = "电压", current = "电流", energy = "Wh", charge = "mAh"
    var unit: String { switch self { case .power: "W"; case .voltage: "V"; case .current: "A"; case .energy: "Wh"; case .charge: "mAh" } }
    var index: Int { switch self { case .power: 0; case .voltage: 1; case .current: 2; case .energy: 3; case .charge: 4 } }
    var minimumRange: Double { switch self { case .power: 0.01; case .voltage: 0.01; case .current: 0.001; case .energy: 0.001; case .charge: 0.1 } }
}

/// 悬停只寻找最近的真实采样，不重新扫描全部曲线。
func nearestSampleIndex<T>(_ samples: [T], to time: Double, at: (T) -> Double, isOrdered: Bool = true) -> Int? {
    guard !samples.isEmpty else { return nil }
    if !isOrdered {
        return samples.indices.min { abs(at(samples[$0]) - time) < abs(at(samples[$1]) - time) }
    }
    var low = 0, high = samples.count
    while low < high {
        let middle = (low + high) / 2
        if at(samples[middle]) < time { low = middle + 1 } else { high = middle }
    }
    if low == 0 { return 0 }
    if low == samples.count { return low - 1 }
    return abs(at(samples[low]) - time) < abs(at(samples[low - 1]) - time) ? low : low - 1
}

struct PowerAxis: Equatable {
    let lower: Double
    let upper: Double
    let step: Double
    let ticks: [Double]
    var decimalPlaces: Int {
        step >= 1 ? (step == floor(step) ? 0 : 1) : min(6, Int(ceil(-log10(step))) + 1)
    }

    init(maximum: Double) {
        lower = 0
        step = Self.niceStep(max(0.1, maximum * 1.12) / 3)
        upper = ceil(max(0.1, maximum * 1.12) / step) * step
        ticks = stride(from: 0.0, through: upper + step * 0.01, by: step).map { $0 }
    }

    private static func niceStep(_ raw: Double) -> Double {
        let magnitude = pow(10.0, floor(log10(raw)))
        return [1.0, 2, 2.5, 5, 10].first { $0 * magnitude >= raw }! * magnitude
    }

    init(values: [Double], minimumRange: Double) {
        var low = Double.infinity, high = -Double.infinity
        var positiveLow = Double.infinity, positiveHigh = -Double.infinity
        for value in values where value.isFinite && value >= 0 {
            low = min(low, value)
            high = max(high, value)
            if value > 0 {
                positiveLow = min(positiveLow, value)
                positiveHigh = max(positiveHigh, value)
            }
        }
        self.init(minimum: positiveHigh.isFinite ? positiveLow : low,
                  maximum: positiveHigh.isFinite ? positiveHigh : high,
                  minimumRange: minimumRange)
    }

    init<T>(tracks: [[T]], ports: [Int], window: ClosedRange<Double>, minimumRange: Double,
            reading: (T) -> (time: Double, value: Double)) {
        var low = Double.infinity, high = -Double.infinity
        var positiveLow = Double.infinity, positiveHigh = -Double.infinity
        for port in ports {
            for point in tracks[port] {
                let (time, value) = reading(point)
                if window.contains(time) && value.isFinite && value >= 0 {
                    low = min(low, value)
                    high = max(high, value)
                    if value > 0 {
                        positiveLow = min(positiveLow, value)
                        positiveHigh = max(positiveHigh, value)
                    }
                }
            }
        }
        self.init(minimum: positiveHigh.isFinite ? positiveLow : low,
                  maximum: positiveHigh.isFinite ? positiveHigh : high,
                  minimumRange: minimumRange)
    }

    private init(minimum low: Double, maximum high: Double, minimumRange: Double) {
        let minimumRange = max(minimumRange.isFinite ? minimumRange : 0.01, 0.000001)
        guard high.isFinite else {
            let step = Self.niceStep(minimumRange / 4)
            lower = 0
            upper = ceil(minimumRange / step) * step
            self.step = step
            ticks = stride(from: 0.0, through: upper + step * 0.01, by: step).map { $0 }
            return
        }
        let center = low + (high - low) / 2
        let span = max(high - low, minimumRange)
        let padding = span * 0.12
        let paddedLow = max(0, center - span / 2 - padding)
        let paddedHigh = center + span / 2 + padding
        let step = Self.niceStep(max((paddedHigh - paddedLow) / 4, minimumRange / 4))
        let lower = max(0, floor(paddedLow / step) * step)
        var upper = max(lower + step, ceil(paddedHigh / step) * step)
        if upper - lower < minimumRange {
            upper = lower + ceil(minimumRange / step) * step
        }
        self.lower = lower
        self.upper = upper
        self.step = step
        ticks = stride(from: lower, through: upper + step * 0.01, by: step).map { $0 }
    }
}

struct PowerChartView: View {
    @ObservedObject var model: PanelModel
    var compact = false
    var active = true
    @ViewState private var visibleInScroll = true
    @ViewState private var contentHeight: CGFloat?

    init(model: PanelModel, compact: Bool = false, active: Bool = true) {
        _model = ObservedObject(wrappedValue: model)
        self.compact = compact
        self.active = active
    }

    var body: some View {
        Group {
            if active && (visibleInScroll || contentHeight == nil) {
                TimelineView(.periodic(from: .now, by: 1)) { _ in
                    let projection = model.chartProjection()
                    PowerChartContent(model: model, compact: compact, projection: projection)
                }
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { contentHeight = $0 }
                .transition(.opacity)
            } else {
                Color.clear.frame(height: contentHeight)
            }
        }
        .onScrollVisibilityChange(threshold: 0.01) { visibleInScroll = $0 }
    }
}

private struct PowerChartContent: View {
    @ObservedObject private var model: PanelModel
    let compact: Bool
    private let projection: PowerChartProjection
    private let availablePorts: [Int]
    private let portNames: [String]
    private let shownPorts: [Int]
    private let metric: LiveMetric
    private let axis: PowerAxis
    private let seconds: Int
    private let connected: Bool
    private let now: Double
    private let wallClockOffset: Double
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private var tracks: [[PowerChartReading]] { projection.readings[metric.index] }
    private var zeroPortsOutsideAxis: [Int] {
        guard axis.lower > 0 else { return [] }
        return shownPorts.filter { tracks[$0].contains { $0.value == 0 } }
    }
    private var retentionNote: String? {
        let limited = shownPorts.compactMap { port -> String? in
            let retained = projection.retainedSeconds[port]
            guard !tracks[port].isEmpty, retained < Double(seconds) else { return nil }
            let whole = Int(retained)
            let duration = whole < 60 ? "\(whole) 秒" : "\(whole / 60) 分 \(whole % 60) 秒"
            return "\(portNames[port]) \(duration)"
        }
        return limited.isEmpty ? nil : "历史实测跨度：" + limited.joined(separator: " · ")
    }
    @ViewState private var selectedTime: Double?

    init(model: PanelModel, compact: Bool, projection: PowerChartProjection) {
        _model = ObservedObject(wrappedValue: model)
        self.compact = compact
        self.projection = projection
        seconds = model.chartSeconds
        connected = model.snapshot.connected
        now = projection.now
        wallClockOffset = Date().timeIntervalSince1970 - PowerHistory.now
        let availablePorts = Array(0..<4)
        let visible = model.chartVisiblePorts ?? Set(availablePorts)
        let shownPorts = availablePorts.filter { visible.contains($0) }
        let metric = model.chartMetric
        self.availablePorts = availablePorts
        portNames = (1...4).map { PortData.portName($0) }
        self.shownPorts = shownPorts
        self.metric = metric
        axis = model.chartAxis(for: projection, metric: metric, ports: shownPorts)
    }

    private func selectedReading(port: Int) -> PowerChartReading? {
        guard let selectedTime else { return nil }
        let readings = tracks[port]
        var low = 0, high = readings.count
        while low < high {
            let middle = (low + high) / 2
            if readings[middle].time <= selectedTime { low = middle + 1 } else { high = middle }
        }
        guard low > 0 else { return nil }
        let reading = readings[low - 1]
        let boundaries = projection.boundaries[port]
        var boundaryLow = 0, boundaryHigh = boundaries.count
        while boundaryLow < boundaryHigh {
            let middle = (boundaryLow + boundaryHigh) / 2
            if boundaries[middle] <= reading.time { boundaryLow = middle + 1 } else { boundaryHigh = middle }
        }
        guard boundaryLow == boundaries.count || boundaries[boundaryLow] > selectedTime else { return nil }
        return selectedTime - reading.time <= reading.maximumInterval ? reading : nil
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !compact {
                ScrollView(.horizontal) {
                    HStack(spacing: 4) {
                        ForEach(LiveMetric.allCases, id: \.self) { item in metricButton(item) }
                    }
                }.scrollIndicators(.hidden)
                HStack(spacing: 4) {
                    legendButton("全部", port: nil, color: .secondary)
                    ForEach(availablePorts, id: \.self) { port in
                        legendButton(portNames[port], port: port + 1, color: Theme.portColors[port])
                    }
                }
            }
            if let retentionNote {
                Text(retentionNote).font(Theme.small).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !zeroPortsOutsideAxis.isEmpty {
                let names = zeroPortsOutsideAxis.map { portNames[$0] }.joined(separator: "、")
                Text("空载端口：\(names) 0 \(metric.unit)（视窗外，悬停仍显示真实读数）")
                    .font(Theme.small).foregroundStyle(.secondary)
            }
            plot
            if !compact, model.chartSelectedRange != nil {
                Button("清除选区") { model.chartSelectedRange = nil }.buttonStyle(.plain)
            }
        }
        .onChange(of: seconds) { _, _ in selectedTime = nil }
    }

    private func metricButton(_ item: LiveMetric) -> some View {
        Button { model.setChartMetric(item) } label: {
            Text(item.rawValue).font(Theme.small.weight(.medium))
                .padding(.horizontal, 9).padding(.vertical, 6)
                .background(metric == item ? Color.accentColor.opacity(0.10) : .clear, in: Capsule())
                .overlay(Capsule().stroke(metric == item ? Color.accentColor.opacity(0.25) : .clear, lineWidth: 1))
        }.buttonStyle(.plain)
    }

    private func legendButton(_ title: String, port: Int?, color: Color) -> some View {
        let enabled = port.map { shownPorts.contains($0 - 1) } ?? (shownPorts.count == availablePorts.count)
        return Button { model.toggleChartPort(port.map { $0 - 1 }) } label: {
            HStack(spacing: 5) {
                if port != nil {
                    Image(systemName: enabled ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(enabled ? color : .secondary).font(Theme.small)
                }
                Text(title).font(Theme.small.weight(.medium))
            }
            .padding(.horizontal, 9).padding(.vertical, 6)
            .background(enabled ? color.opacity(0.10) : .clear, in: Capsule())
            .overlay(Capsule().stroke(enabled ? color.opacity(0.22) : .clear, lineWidth: 1))
        }.buttonStyle(.plain)
        .accessibilityLabel((enabled && port != nil ? "隐藏" : "显示") + title + "曲线")
        .accessibilityAddTraits(enabled ? .isSelected : [])
    }

    private var plot: some View {
        let shownPorts = shownPorts
        let tracks = tracks
        let axis = axis
        let hasReadings = shownPorts.contains { !tracks[$0].isEmpty }
        let hovered = (0..<4).map { port in
            !compact && selectedTime != nil && shownPorts.contains(port) ? selectedReading(port: port) : nil
        }
        return Chart {
            if let selectedRange = model.chartSelectedRange {
                RectangleMark(xStart: .value("选区开始", selectedRange.lowerBound),
                              xEnd: .value("选区结束", selectedRange.upperBound),
                              yStart: .value("下界", axis.lower), yEnd: .value("上界", axis.upper))
                    .foregroundStyle(.secondary.opacity(0.07))
            }
            ForEach(shownPorts, id: \.self) { port in
              ForEach(tracks[port].indices, id: \.self) { index in
                let point = tracks[port][index]
                if shownPorts.count == 1 && metric != .energy && metric != .charge {
                    let time = point.time
                    let value = point.value
                    let series = point.series
                    AreaMark(x: .value("时间", time),
                             yStart: .value("视窗下界", axis.lower),
                             yEnd: .value(metric.rawValue, value),
                             series: .value("连续采样", series))
                        .foregroundStyle(LinearGradient(colors: [Theme.portColors[point.port].opacity(0.15),
                                                                 Theme.portColors[point.port].opacity(0.012)],
                                                        startPoint: .top, endPoint: .bottom))
                        .interpolationMethod(.monotone)
                }
                LineMark(x: .value("时间", point.time), y: .value(metric.rawValue, point.value),
                         series: .value("连续采样", point.series))
                    .foregroundStyle(Theme.portColors[point.port])
                    .lineStyle(StrokeStyle(lineWidth: compact ? 1.8 : 2.3, lineCap: .round, lineJoin: .round))
                    .interpolationMethod(.monotone)
                if (index == 0 || tracks[port][index - 1].segment != point.segment) &&
                   (index == tracks[port].count - 1 || tracks[port][index + 1].segment != point.segment) {
                    PointMark(x: .value("时间", point.time), y: .value(metric.rawValue, point.value))
                        .foregroundStyle(Theme.portColors[port])
                        .symbolSize(compact ? 9 : 16)
                }
              }
            }
            if !compact, selectedTime == nil {
                ForEach(shownPorts, id: \.self) { port in
                    if let last = tracks[port].last, projection.latest[port] != nil,
                       now - last.time <= last.maximumInterval {
                        PointMark(x: .value("时间", last.time), y: .value(metric.rawValue, last.value))
                            .symbol {
                                FreshSampleDot(color: Theme.portColors[port])
                                    .id("\(port):\(last.time)")
                            }
                    }
                }
            }
            if let selectedTime, !compact {
                RuleMark(x: .value("时间", selectedTime))
                    .foregroundStyle(.secondary.opacity(0.35))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 4]))
                    .annotation(position: .top, spacing: 6, overflowResolution: .init(x: .fit(to: .chart), y: .fit(to: .chart))) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(Date(timeIntervalSince1970: wallClockOffset + selectedTime), format: .dateTime.hour().minute().second())
                            ForEach(shownPorts, id: \.self) { port in
                                let reading = hovered[port]
                                let name = reading?.sharedOwner == port + 1
                                    ? DeviceSnapshot.mergedPairName + " · " + portNames[port] : portNames[port]
                                Text(name + "  " + (reading.map {
                                    $0.wallTime.formatted(date: .omitted, time: .standard) + " · " +
                                    $0.value.formatted(.number.precision(.fractionLength(0...3))) + " " + metric.unit
                                } ?? "缺测"))
                                .foregroundStyle(Theme.portColors[port]).fontWeight(.semibold)
                            }
                        }.font(Theme.small.monospacedDigit()).padding(9)
                            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 9))
                    }
                ForEach(shownPorts, id: \.self) { port in
                if let reading = hovered[port] {
                        PointMark(x: .value("时间", reading.time), y: .value(metric.rawValue, reading.value))
                            .foregroundStyle(Theme.portColors[port]).symbolSize(32)
                    }
                }
            }
        }
        .chartXScale(domain: (now - Double(seconds))...now, range: .plotDimension(startPadding: 4, endPadding: 5))
        .chartYScale(domain: axis.lower...axis.upper, range: .plotDimension(startPadding: 4, endPadding: 8))
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.24), value: axis)
        .chartPlotStyle { $0.clipped() }
        .chartYAxis {
            AxisMarks(position: .leading, values: axis.ticks) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [3, 4]))
                    .foregroundStyle(.primary.opacity(0.09))
                AxisValueLabel {
                    if let watts = value.as(Double.self) {
                        Text(watts.formatted(.number.precision(.fractionLength(0...axis.decimalPlaces))))
                            .font(Theme.small.monospacedDigit())
                    }
                }
            }
        }
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: compact ? 3 : 5)) { value in
                AxisValueLabel {
                    if let time = value.as(Double.self) {
                        Text(Date(timeIntervalSince1970: wallClockOffset + time), format: .dateTime.hour().minute().second())
                            .font(Theme.small.monospacedDigit()).fixedSize()
                    }
                }
            }
        }
        .chartLegend(.hidden)
        .chartXAxis(hasReadings ? .visible : .hidden)
        .chartYAxis(hasReadings ? .visible : .hidden)
        .chartXSelection(range: $model.chartSelectedRange)
        .chartOverlay { proxy in
            GeometryReader { geometry in
                Color.clear.contentShape(Rectangle()).onContinuousHover { phase in
                    switch phase {
                    case .active(let location):
                        if let frame = proxy.plotFrame, geometry[frame].contains(location),
                           let time: Double = proxy.value(atX: location.x - geometry[frame].minX) {
                            if selectedTime != time { selectedTime = time }
                        } else { selectedTime = nil }
                    case .ended: selectedTime = nil
                    }
                }
            }
        }
        .overlay {
            if !hasReadings {
                VStack(spacing: 8) {
                    Image(systemName: "waveform.path").font(Theme.large)
                    Text(shownPorts.isEmpty ? "选择上方端口显示曲线" : connected ? "等待\(metric.rawValue)采样" : "连接后显示曲线").font(Theme.small)
                }.foregroundStyle(.secondary).frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .chartYAxisLabel {
            Text(metric.unit).font(Theme.small)
        }
        .frame(height: compact ? 90 : 190)
        .padding(.top, 8)
        .accessibilityLabel("端口\(metric.rawValue)曲线，最近 \(seconds / 60) 分钟")
    }

}

/// 只淡入新采样标记，历史阶梯、零值与缺测位置保持原样。
private struct FreshSampleDot: View {
    let color: Color
    @ViewState private var appeared = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var body: some View {
        Circle().fill(color).frame(width: 5, height: 5)
            .opacity(appeared ? 1 : 0)
            .onAppear {
                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) { appeared = true }
            }
    }
}

