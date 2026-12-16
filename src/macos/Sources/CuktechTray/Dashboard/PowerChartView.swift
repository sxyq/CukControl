import SwiftUI
import Charts
import CuktechCore

private enum LiveMetric: String, CaseIterable {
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
        let raw = max(0.1, maximum * 1.12) / 3
        let magnitude = pow(10.0, floor(log10(raw)))
        step = [1.0, 2, 2.5, 5, 10].first { $0 * magnitude >= raw }! * magnitude
        upper = ceil(max(0.1, maximum * 1.12) / step) * step
        ticks = stride(from: 0.0, through: upper + step * 0.01, by: step).map { $0 }
    }

    init(values: [Double], minimumRange: Double) {
        guard !values.isEmpty else {
            lower = 0
            upper = minimumRange
            step = minimumRange / 2
            ticks = [0, minimumRange / 2, minimumRange]
            return
        }
        let sorted = values.sorted()
        let low = sorted.count >= 20 ? sorted[Int(Double(sorted.count - 1) * 0.02)] : sorted[0]
        let high = sorted.count >= 20 ? sorted[Int(Double(sorted.count - 1) * 0.98)] : sorted[sorted.count - 1]
        let center = (low + high) / 2
        let span = max(high - low, abs(center) * 0.06, minimumRange)
        let padding = span * 0.12
        let paddedLow = low - padding
        let paddedHigh = high + padding
        let rawStep = (paddedHigh - paddedLow) / 4
        let magnitude = pow(10.0, floor(log10(rawStep)))
        step = [1.0, 2, 2.5, 5, 10].first { $0 * magnitude >= rawStep }! * magnitude
        lower = max(0, floor(paddedLow / step) * step)
        upper = ceil(paddedHigh / step) * step
        ticks = stride(from: lower, through: upper + step * 0.01, by: step).map { $0 }
    }
}

struct PowerChartView: View {
    @ObservedObject private var model: PanelModel
    let compact: Bool
    private let projection: PowerChartProjection
    private let availablePorts: [Int]
    private let portNames: [String]
    private let seconds: Int
    private let connected: Bool
    private let now: Double
    private let wallClockOffset: Double
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ViewState private var visiblePorts: Set<Int>?
    private var shownPorts: [Int] {
        let visible = visiblePorts ?? Set(availablePorts)
        return availablePorts.filter { visible.contains($0) }
    }
    private var tracks: [[PowerChartReading]] { projection.readings[metric.index] }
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
    private var axis: PowerAxis {
        let portValues = shownPorts.map { tracks[$0].map(\.value).filter(\.isFinite) }
        let activePorts = portValues.filter { $0.contains { $0 != 0 } }
        return PowerAxis(values: (activePorts.isEmpty ? portValues : activePorts).flatMap { $0 },
                         minimumRange: metric.minimumRange)
    }
    private var zeroPortsOutsideAxis: [Int] {
        guard axis.lower > 0 else { return [] }
        return shownPorts.filter { port in
            tracks[port].contains { $0.value == 0 }
        }
    }
    private var zeroPortsNote: String? {
        guard !zeroPortsOutsideAxis.isEmpty else { return nil }
        let ports = zeroPortsOutsideAxis.map { "\(portNames[$0]) 0 \(metric.unit)" }
        return "视窗外零值采样：" + ports.joined(separator: " · ")
    }
    @ViewState private var selectedTime: Double?
    @ViewState private var metric = LiveMetric.power
    @ViewState private var selectedRange: ClosedRange<Double>?

    init(model: PanelModel, compact: Bool = false) {
        _model = ObservedObject(wrappedValue: model)
        self.compact = compact
        let seconds = model.chartSeconds
        self.seconds = seconds
        connected = model.snapshot.connected
        let projection = model.chartProjection()
        self.projection = projection
        now = projection.now
        wallClockOffset = Date().timeIntervalSince1970 - projection.now
        availablePorts = Array(0..<4)
        portNames = (1...4).map { PortData.portName($0) }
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
        return selectedTime - reading.time <= projection.maximumSampleAge ? reading : nil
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
            if let zeroPortsNote {
                Text(zeroPortsNote).font(Theme.small.monospacedDigit()).foregroundStyle(.secondary)
                    .accessibilityLabel(zeroPortsNote + "；悬停仍显示真实采样值")
            }
            plot
            if !compact, selectedRange != nil {
                Button("清除选区") { selectedRange = nil }.buttonStyle(.plain)
            }
        }
        .onChange(of: seconds) { _, _ in selectedRange = nil; selectedTime = nil }
        .onDisappear { model.clearChartProjection() }
    }

    private func metricButton(_ item: LiveMetric) -> some View {
        Button { metric = item; selectedRange = nil } label: {
            Text(item.rawValue).font(Theme.small.weight(.medium))
                .padding(.horizontal, 9).padding(.vertical, 6)
                .background(metric == item ? Color.accentColor.opacity(0.10) : .clear, in: Capsule())
                .overlay(Capsule().stroke(metric == item ? Color.accentColor.opacity(0.25) : .clear, lineWidth: 1))
        }.buttonStyle(.plain)
    }

    private func legendButton(_ title: String, port: Int?, color: Color) -> some View {
        let enabled = port.map { shownPorts.contains($0 - 1) } ?? (shownPorts.count == availablePorts.count)
        return Button {
            if let port {
                var visible = Set(shownPorts)
                if !visible.insert(port - 1).inserted { visible.remove(port - 1) }
                visiblePorts = visible
            } else {
                visiblePorts = Set(availablePorts)
            }
        } label: {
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
        return Chart {
            if let selectedRange {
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
                       now - last.time <= projection.maximumSampleAge {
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
                                let reading = selectedReading(port: port)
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
                if let reading = selectedReading(port: port) {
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
        .chartXSelection(range: $selectedRange)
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

