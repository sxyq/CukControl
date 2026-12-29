#if os(macOS)
import SwiftUI
import Charts
import CuktechCore

/// 历史报告内的两张深化洞察图表：累计能耗增长曲线与功率区间 / 电压档位分布。
struct CaptureReportInsightsView: View {
    let selectedRecord: CaptureResult
    let records: [CaptureResult]
    let ports: [CaptureReportPort]
    let range: ClosedRange<Date>
    @ViewState private var containerWidth: CGFloat = 720

    var body: some View {
        Group {
            if containerWidth >= 680 {
                HStack(alignment: .top, spacing: 12) {
                    CumulativeEnergyGrowthCard(records: records, ports: ports, range: range)
                    PowerAndVoltageDistributionCard(records: records, ports: ports, range: range)
                }
                .fixedSize(horizontal: false, vertical: true)
            } else {
                VStack(spacing: 12) {
                    CumulativeEnergyGrowthCard(records: records, ports: ports, range: range)
                    PowerAndVoltageDistributionCard(records: records, ports: ports, range: range)
                }
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width in
            if width > 0, abs(containerWidth - width) > 2 { containerWidth = width }
        }
    }
}

private struct CumulativeGrowthPoint: Identifiable {
    let id: Int
    let elapsedSeconds: Double
    let energyWh: Double
}

private struct CumulativeEnergyGrowthCard: View {
    let records: [CaptureResult]
    let ports: [CaptureReportPort]
    let range: ClosedRange<Date>

    var body: some View {
        let totals = ports.map { $0.totals(in: range) }
        let totalEnergyWh = totals.reduce(0.0) { $0 + $1.energyWh }
        let totalChargeMAh = totals.reduce(0.0) { $0 + $1.chargeMAh }
        let effectiveSeconds = totals.map(\.effectiveSeconds).max() ?? 0
        let span = max(1.0, range.upperBound.timeIntervalSince(range.lowerBound))
        let dutyPercent = min(100, Int(((effectiveSeconds / span) * 100).rounded()))
        let avgWatts = effectiveSeconds > 0 ? totalEnergyWh * 3600 / effectiveSeconds : nil
        let points = buildGrowthSeries(span: span)
        let peakWh = points.last?.energyWh ?? totalEnergyWh
        let upper = max(0.05, peakWh * 1.15)
        let xTicks = [0.0, span / 2.0, span]

        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Label("累计能耗增长", systemImage: "chart.line.uptrend.xyaxis")
                    .font(Theme.medium.weight(.semibold))
                Spacer(minLength: 4)
                Text(captureEnergyText(totalEnergyWh))
                    .font(.system(size: 11.5, weight: .semibold).monospacedDigit())
                    .foregroundStyle(Color.accentColor)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.accentColor.opacity(0.12), in: Capsule())
            }

            HStack(spacing: 10) {
                metricPill("输出电量", totalChargeMAh > 0 ? String(format: "%.0f mAh", totalChargeMAh) : "—")
                metricPill("带载占比", effectiveSeconds > 0 ? "\(dutyPercent)%" : "—")
                metricPill("带载均功", avgWatts.map(WattStyle.text) ?? "—")
            }

            Chart {
                ForEach(points) { pt in
                    AreaMark(
                        x: .value("时间", pt.elapsedSeconds),
                        yStart: .value("基准", 0),
                        yEnd: .value("Wh", pt.energyWh)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.blue.opacity(0.22), Color.teal.opacity(0.03)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .interpolationMethod(.monotone)

                    LineMark(
                        x: .value("时间", pt.elapsedSeconds),
                        y: .value("Wh", pt.energyWh)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.blue, .teal],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .lineStyle(StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
                    .interpolationMethod(.monotone)
                }
                if let last = points.last, last.energyWh > 0 {
                    PointMark(
                        x: .value("时间", last.elapsedSeconds),
                        y: .value("Wh", last.energyWh)
                    )
                    .foregroundStyle(.teal)
                    .symbolSize(34)
                }
            }
            .chartXScale(domain: 0...span, range: .plotDimension(startPadding: 6, endPadding: 12))
            .chartYScale(domain: 0...upper)
            .chartXAxis {
                AxisMarks(values: xTicks) { value in
                    let anchor: UnitPoint = value.index == 0 ? .topLeading : (value.index == value.count - 1 ? .topTrailing : .top)
                    AxisValueLabel(anchor: anchor) {
                        if let sec = value.as(Double.self) {
                            Text(formatClock(Int(sec.rounded())))
                                .font(.system(size: 10.5).monospacedDigit())
                        }
                    }
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading, values: .automatic(desiredCount: 3)) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [3, 4]))
                        .foregroundStyle(.primary.opacity(0.09))
                    AxisValueLabel {
                        if let val = value.as(Double.self) {
                            Text(String(format: "%.2f Wh", val))
                                .font(.system(size: 10.5).monospacedDigit())
                        }
                    }
                }
            }
            .chartPlotStyle { plotArea in
                plotArea
                    .clipped()
                    .chartCurveReveal(
                        trigger: "\(records.first?.id ?? "")-\(range.lowerBound.timeIntervalSince1970)-\(range.upperBound.timeIntervalSince1970)",
                        duration: 0.46
                    )
            }
            .frame(height: 132)
            .overlay {
                if totalEnergyWh <= 0 && points.count <= 2 {
                    Text("所选时段无累计能量增长")
                        .font(.system(size: 11.5))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1))
    }

    private func buildGrowthSeries(span: Double) -> [CumulativeGrowthPoint] {
        let portTracks: [(base: Double, samples: [(t: Double, wh: Double)])] = ports.compactMap { port in
            let valid = port.points.filter { $0.sample.sharedPassenger != true && $0.sample.power >= 0 }
            guard !valid.isEmpty else { return nil }
            let base = valid.last(where: { $0.time <= range.lowerBound })?.energyWh ?? 0
            let mapped = valid.compactMap { pt -> (t: Double, wh: Double)? in
                let dt = pt.time.timeIntervalSince(range.lowerBound)
                guard dt >= 0, dt <= span else { return nil }
                return (dt, max(0, pt.energyWh - base))
            }
            guard !mapped.isEmpty else { return nil }
            return (base, mapped)
        }
        let steps = min(56, max(12, Int(span / 4.0)))
        var result: [CumulativeGrowthPoint] = []
        var cursors = Array(repeating: 0, count: portTracks.count)
        for idx in 0...steps {
            let t = span * Double(idx) / Double(steps)
            var sumWh = 0.0
            for pIndex in portTracks.indices {
                let list = portTracks[pIndex].samples
                while cursors[pIndex] + 1 < list.count && list[cursors[pIndex] + 1].t <= t {
                    cursors[pIndex] += 1
                }
                if list[cursors[pIndex]].t <= t {
                    sumWh += list[cursors[pIndex]].wh
                }
            }
            result.append(CumulativeGrowthPoint(id: idx, elapsedSeconds: t, energyWh: sumWh))
        }
        return result
    }

    private func metricPill(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.system(size: 12.5, weight: .semibold).monospacedDigit())
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func formatClock(_ total: Int) -> String {
        if total < 60 { return "\(total)s" }
        if total >= 3600 {
            return String(format: "%d:%02d:%02d", total / 3600, (total % 3600) / 60, total % 60)
        }
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}

private enum DistributionChartMode: String, CaseIterable {
    case powerTier = "功率区间"
    case voltageRail = "电压档位"
}

private struct DistributionBucketItem: Identifiable {
    let id: String
    let label: String
    let seconds: Double
    let percent: Int
    let color: Color
}

private struct PowerAndVoltageDistributionCard: View {
    let records: [CaptureResult]
    let ports: [CaptureReportPort]
    let range: ClosedRange<Date>
    @ViewState private var mode = DistributionChartMode.powerTier
    @Namespace private var modeNamespace
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let pillAnim: Animation? = reduceMotion ? nil : .spring(duration: 0.34, bounce: 0.14)
        let powerBuckets = computePowerTiers()
        let voltageResult = computeVoltageRails()
        let protocolTags: [(port: Int, label: String)] = ports.compactMap { port in
            guard let proto = records.first(where: { $0.portIndex == port.port })?.protocolLabel,
                  !proto.isEmpty else { return nil }
            return (port.port, proto)
        }

        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Label("充电阶段分布", systemImage: "chart.bar.xaxis")
                    .font(Theme.medium.weight(.semibold))
                Spacer(minLength: 4)
                HStack(spacing: 2) {
                    ForEach(DistributionChartMode.allCases, id: \.self) { item in
                        let selected = mode == item
                        Button {
                            withAnimation(pillAnim) { mode = item }
                        } label: {
                            Text(item.rawValue)
                                .font(.system(size: 11.5, weight: selected ? .semibold : .medium))
                                .foregroundStyle(selected ? .primary : .secondary)
                                .padding(.horizontal, 8)
                                .frame(height: 22)
                                .background {
                                    if selected {
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(.background)
                                            .shadow(color: .black.opacity(0.14), radius: 1, y: 0.5)
                                            .matchedGeometryEffect(id: "distModePill", in: modeNamespace)
                                    }
                                }
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(2)
                .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 8))
                .animation(pillAnim, value: mode)
            }

            if mode == .powerTier {
                bucketList(powerBuckets, emptyText: "所选时段无功率区间样本")
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    bucketList(voltageResult.buckets, emptyText: "所选时段无带载电压档位样本")
                    Spacer(minLength: 0)
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 12) {
                            Text("换档 \(voltageResult.voltageChanges) 次")
                            if let minV = voltageResult.minVoltage, let maxV = voltageResult.maxVoltage {
                                Text(String(format: "实测电压 %.1f–%.1f V", minV, maxV))
                            }
                        }
                        .font(.system(size: 11).monospacedDigit())
                        .foregroundStyle(.secondary)
                        if !protocolTags.isEmpty {
                            HStack(spacing: 6) {
                                ForEach(protocolTags, id: \.port) { item in
                                    let c = Theme.portColors[item.port - 1]
                                    Text("\(PortData.portName(item.port)) \(item.label)")
                                        .font(.system(size: 10, weight: .semibold).monospacedDigit())
                                        .foregroundStyle(c)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(c.opacity(0.12), in: Capsule())
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.8)
                                }
                            }
                        }
                    }
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1))
    }

    @ViewBuilder
    private func bucketList(_ items: [DistributionBucketItem], emptyText: String) -> some View {
        let maxSeconds = max(1.0, items.map(\.seconds).max() ?? 1.0)
        if items.isEmpty {
            Text(emptyText)
                .font(.system(size: 11.5))
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, minHeight: 132, alignment: .center)
        } else {
            VStack(alignment: .leading, spacing: 9) {
                ForEach(items) { item in
                    let ratio = max(0, min(1, item.seconds / maxSeconds))
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 6) {
                            Circle()
                                .fill(item.color)
                                .frame(width: 7, height: 7)
                            Text(item.label)
                                .font(.system(size: 11.5, weight: .medium))
                                .lineLimit(1)
                            Spacer(minLength: 8)
                            Text("\(CaptureResult.duration(item.seconds)) · \(item.percent)%")
                                .font(.system(size: 11).monospacedDigit())
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.85)
                        }
                        GeometryReader { proxy in
                            Capsule()
                                .fill(Theme.cardOn)
                                .overlay(alignment: .leading) {
                                    if item.seconds > 0 {
                                        Capsule()
                                            .fill(item.color.gradient)
                                            .frame(width: max(6, proxy.size.width * CGFloat(ratio)))
                                            .animation(reduceMotion ? nil : .smooth(duration: 0.34, extraBounce: 0), value: item.seconds)
                                    }
                                }
                        }
                        .frame(height: 8)
                        .accessibilityHidden(true)
                    }
                }
            }
            .padding(.top, 2)
        }
    }

    private func computePowerTiers() -> [DistributionBucketItem] {
        // 按 1 秒槽位聚合全部非共用口整机总功率，计算各功率区间累计持续时长
        var slotTotals: [Int: Double] = [:]
        for port in ports {
            for pt in port.points where range.contains(pt.time) && !pt.isBoundary && pt.sample.power >= 0 && pt.sample.sharedPassenger != true {
                let sec = Int(pt.time.timeIntervalSince(range.lowerBound).rounded())
                let w = pt.sample.live ? pt.sample.power : 0.0
                slotTotals[sec, default: 0.0] += w
            }
        }
        guard !slotTotals.isEmpty else { return [] }

        var ultra = 0.0, high = 0.0, fast = 0.0, trickle = 0.0, idle = 0.0
        for w in slotTotals.values {
            if w > 65 { ultra += 1 }
            else if w > 35 { high += 1 }
            else if w > 15 { fast += 1 }
            else if w > 0.5 { trickle += 1 }
            else { idle += 1 }
        }
        let total = max(1.0, Double(slotTotals.count))
        let defs: [(String, Double, Color)] = [
            ("极速 >65W", ultra, Color(red: 0.92, green: 0.36, blue: 0.36)),
            ("高功 35–65W", high, Color.orange),
            ("快充 15–35W", fast, Color.teal),
            ("涓流 0.5–15W", trickle, Color.blue),
            ("空载 <0.5W", idle, Color.secondary.opacity(0.55)),
        ]
        return defs.compactMap { label, sec, color in
            guard sec > 0 else { return nil }
            return DistributionBucketItem(
                id: label,
                label: label,
                seconds: sec,
                percent: Int(((sec / total) * 100).rounded()),
                color: color
            )
        }
    }

    private func computeVoltageRails() -> (buckets: [DistributionBucketItem], voltageChanges: Int, minVoltage: Double?, maxVoltage: Double?) {
        var r28 = 0.0, r20 = 0.0, r15 = 0.0, r12 = 0.0, r9 = 0.0, r5 = 0.0
        var minV: Double?
        var maxV: Double?
        var changes = 0

        for record in records {
            changes += record.stats.voltageChanges
        }

        for port in ports {
            let valid = port.points.filter {
                range.contains($0.time) && !$0.isBoundary && $0.sample.live && $0.sample.power > 0.5 && $0.sample.voltage > 0 && $0.sample.sharedPassenger != true
            }
            for (idx, pt) in valid.enumerated() {
                let v = pt.sample.voltage
                minV = minV.map { min($0, v) } ?? v
                maxV = maxV.map { max($0, v) } ?? v
                var dt = 1.0
                if idx + 1 < valid.count {
                    let gap = valid[idx + 1].time.timeIntervalSince(pt.time)
                    if gap > 0 && gap <= 2.5 { dt = gap }
                }
                if v >= 24 { r28 += dt }
                else if v >= 17.5 { r20 += dt }
                else if v >= 13.5 { r15 += dt }
                else if v >= 11.0 { r12 += dt }
                else if v >= 7.0 { r9 += dt }
                else { r5 += dt }
            }
        }
        let defs: [(String, Double, Color)] = [
            ("28V+ 档", r28, Color.purple),
            ("20V 档", r20, Color.blue),
            ("15V 档", r15, Color.teal),
            ("12V 档", r12, Color.orange),
            ("9V 档", r9, Color.green),
            ("5V 档", r5, Color.secondary),
        ]
        let total = max(1.0, defs.reduce(0.0) { $0 + $1.1 })
        let items = defs.compactMap { label, sec, color -> DistributionBucketItem? in
            guard sec > 0 else { return nil }
            return DistributionBucketItem(
                id: label,
                label: label,
                seconds: sec,
                percent: Int(((sec / total) * 100).rounded()),
                color: color
            )
        }
        return (items, changes, minV, maxV)
    }
}
#endif
