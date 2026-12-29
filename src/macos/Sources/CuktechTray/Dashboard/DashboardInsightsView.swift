#if os(macOS)
import SwiftUI
import Charts
import CuktechCore

/// 主监测窗口底部的两张汇总洞察卡片：实时功率分配与累计能耗统计。
struct DashboardInsightsView: View {
    @ObservedObject var model: PanelModel
    let active: Bool
    @ViewState private var containerWidth: CGFloat = 760

    var body: some View {
        Group {
            if active {
                if containerWidth >= 680 {
                    HStack(alignment: .top, spacing: 14) {
                        PowerAllocationCard(model: model)
                        EnergyInsightCard(model: model)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                } else {
                    VStack(spacing: 14) {
                        PowerAllocationCard(model: model)
                        EnergyInsightCard(model: model)
                    }
                }
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width in
            if width > 0, abs(containerWidth - width) > 2 { containerWidth = width }
        }
    }
}

private struct PowerAllocationSlice: Identifiable {
    let id: String
    let label: String
    let watts: Double
    let color: Color
}

private struct PowerAllocationCard: View {
    @ObservedObject var model: PanelModel
    private static let ratedWatts: Double = 120.0

    var body: some View {
        let snap = model.snapshot
        let totalWatts = max(0, snap.measuredTotalWatts ?? snap.totalWatts)
        let loadRatio = min(1.0, totalWatts / Self.ratedWatts)
        let loadPercent = Int((loadRatio * 100).rounded())

        let activeSlices: [PowerAllocationSlice] = snap.ports.compactMap { port in
            guard snap.connected, port.enabled, port.hasData, !port.idle,
                  !snap.isMergedPassenger(port), port.watts > 0.05 else { return nil }
            return PowerAllocationSlice(
                id: "port-\(port.index)",
                label: snap.rowName(port),
                watts: port.watts,
                color: Theme.portColors[max(0, min(3, port.index - 1))]
            )
        }
        let headroom = max(0.01, Self.ratedWatts - activeSlices.reduce(0) { $0 + $1.watts })
        let slices = activeSlices + [
            PowerAllocationSlice(
                id: "headroom",
                label: "余量",
                watts: headroom,
                color: Color.primary.opacity(0.08)
            )
        ]

        return VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Label("功率分配与负载", systemImage: "chart.pie.fill")
                    .font(Theme.medium.weight(.semibold))
                Spacer(minLength: 4)
                Text("额定 \(Int(Self.ratedWatts)) W")
                    .font(.system(size: 11.5, weight: .medium).monospacedDigit())
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 3.5)
                    .background(Theme.cardOn, in: Capsule())
            }

            Spacer(minLength: 0)

            HStack(alignment: .center, spacing: 18) {
                Chart(slices) { slice in
                    SectorMark(
                        angle: .value("功率", slice.watts),
                        innerRadius: .ratio(0.64),
                        angularInset: 2.0
                    )
                    .cornerRadius(5)
                    .foregroundStyle(slice.color)
                }
                .chartLegend(.hidden)
                .frame(width: 152, height: 152)
                .overlay {
                    VStack(spacing: 2) {
                        HStack(alignment: .firstTextBaseline, spacing: 1) {
                            Text(snap.connected ? "\(loadPercent)" : "—")
                                .font(.system(size: 26, weight: .semibold))
                                .foregroundStyle(totalWatts > 0.05 ? Color.primary : .secondary)
                                .monospacedDigit()
                            if snap.connected {
                                Text("%")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundStyle(.secondary)
                            }
                        }
                        Text(snap.connected ? (totalWatts > 0.05 ? "额定负载" : "待机") : "未连接")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }
                }

                VStack(alignment: .leading, spacing: 11) {
                    ForEach(snap.ports, id: \.index) { port in
                        let idx = max(0, min(3, port.index - 1))
                        let color = Theme.portColors[idx]
                        let passenger = snap.isMergedPassenger(port)
                        let active = snap.connected && port.enabled && port.hasData && !port.idle && !passenger && port.watts > 0.05
                        let share = (active && totalWatts > 0.05) ? Int((port.watts / totalWatts * 100).rounded()) : nil
                        let protocolText: String? = {
                            guard active, let neg = snap.negotiations[idx], neg.code != 0 else { return nil }
                            return neg.watts > 0 ? "\(ChargeProtocol.name(neg.code)) \(neg.watts)W" : ChargeProtocol.name(neg.code)
                        }()

                        HStack(spacing: 8) {
                            RealisticPortSocket(portIndex: port.index, active: active, color: color, scale: 0.72)
                            Text(snap.rowName(port))
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(active ? .primary : .secondary)
                                .lineLimit(1)
                            if let protocolText {
                                Text(protocolText)
                                    .font(.system(size: 10.5, weight: .medium).monospacedDigit())
                                    .foregroundStyle(color)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(color.opacity(0.12), in: Capsule())
                                    .lineLimit(1)
                            }
                            Spacer(minLength: 4)
                            if let share {
                                Text("\(share)%")
                                    .font(.system(size: 11.5).monospacedDigit())
                                    .foregroundStyle(.secondary)
                            }
                            Text(snap.connected ? (passenger ? "共用" : WattStyle.text(active ? port.watts : 0)) : "—")
                                .font(.system(size: 13, weight: active ? .semibold : .regular).monospacedDigit())
                                .foregroundStyle(active ? color : .secondary)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1))
    }
}

private enum EnergyInsightScope: String, CaseIterable {
    case window = "本时段"
    case archive = "全部归档"
}

private struct PortEnergyBarItem: Identifiable {
    let id: Int
    let name: String
    let energyWh: Double
    let color: Color
}

private struct SessionEnergyBarItem: Identifiable {
    let id: String
    let dateLabel: String
    let timeLabel: String
    let energyWh: Double
}

private struct EnergyInsightCard: View {
    @ObservedObject var model: PanelModel
    @ViewState private var scope = EnergyInsightScope.window
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let contentAnim = AppleMotion.surface(reduceMotion)
        let insight = model.windowInsights(seconds: model.chartSeconds)

        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Label("累计能耗", systemImage: "bolt.batteryblock.fill")
                    .font(Theme.medium.weight(.semibold))
                Spacer(minLength: 4)
                UnifiedSegmentedControl(
                    items: EnergyInsightScope.allCases,
                    selection: scope,
                    horizontalPadding: 9,
                    height: 24,
                    fontSize: 11.5,
                    label: \.rawValue
                ) { item in
                    scope = item
                }
            }

            Group {
                if scope == .window {
                    windowContent(insight)
                        .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 6)), removal: .opacity))
                } else {
                    archiveContent
                        .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 6)), removal: .opacity))
                }
            }
            .animation(contentAnim, value: scope)
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1))
    }

    private func windowContent(_ insight: WindowInsightSummary) -> some View {
        let items = (0..<4).map { idx in
            PortEnergyBarItem(
                id: idx + 1,
                name: PortData.portName(idx + 1),
                energyWh: max(0, insight.portEnergies[idx]),
                color: Theme.portColors[idx]
            )
        }
        let maxWh = max(0.05, items.map(\.energyWh).max() ?? 0.05)
        let hasBarEnergy = items.contains { $0.energyWh > 0 }
        let kpiEnergy = insight.hasSamples ? CaptureResult.formatEnergy(insight.totalEnergyWh) + " Wh" : "—"
        let kpiCharge = insight.hasSamples ? String(format: "%.0f mAh", insight.totalChargeMAh) : "—"
        let kpiTime = insight.effectiveSeconds > 0 ? CaptureResult.duration(insight.effectiveSeconds) : "—"
        let kpiAvg = insight.averagePower.map(WattStyle.text) ?? "—"

        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                miniKPI("累计能量", kpiEnergy)
                miniKPI("累计电量", kpiCharge)
                miniKPI("带载时长", kpiTime)
                miniKPI("时段均功", kpiAvg)
            }

            Chart(items) { item in
                BarMark(
                    x: .value("端口", item.name),
                    y: .value("Wh", item.energyWh),
                    width: .ratio(0.46)
                )
                .cornerRadius(7)
                .foregroundStyle(item.color.gradient)
                .annotation(position: .top, spacing: 4) {
                    if item.energyWh > 0 {
                        Text(CaptureResult.formatEnergy(item.energyWh))
                            .font(.system(size: 10.5, weight: .medium).monospacedDigit())
                            .foregroundStyle(.primary.opacity(0.78))
                    }
                }
            }
            .chartYScale(domain: 0...(maxWh * 1.28))
            .chartYAxis {
                AxisMarks(position: .leading, values: .automatic(desiredCount: 4)) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [3, 4]))
                        .foregroundStyle(.primary.opacity(0.08))
                    AxisValueLabel {
                        if let v = value.as(Double.self) {
                            Text(String(format: maxWh < 2 ? "%.2f" : "%.1f", v))
                                .font(.system(size: 11).monospacedDigit())
                        }
                    }
                }
            }
            .chartXAxis {
                AxisMarks { value in
                    AxisValueLabel {
                        if let name = value.as(String.self) {
                            Text(name).font(.system(size: 11.5, weight: .medium))
                        }
                    }
                }
            }
            .chartPlotStyle { plotArea in
                plotArea
                    .clipped()
                    .chartBarReveal(trigger: "\(EnergyInsightScope.window.rawValue)-\(model.chartSeconds)-\(model.deviceAddress)")
            }
            .frame(height: 156)
            .overlay {
                if !hasBarEnergy {
                    Text("最近 \(PanelModel.spanLabel(model.chartSeconds)) 暂无输出能量")
                        .font(.system(size: 11.5))
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var archiveContent: some View {
        let filtered = model.archiveSummaries.filter {
            model.deviceAddress.isEmpty || $0.deviceAddress == model.deviceAddress || $0.deviceAddress == nil
        }
        let groups = Dictionary(grouping: filtered, by: \.archiveGroupID)
            .values
            .map { records -> (id: String, startedAt: Date, endedAt: Date, energyWh: Double) in
                let sorted = records.sorted { $0.startedAt < $1.startedAt }
                let start = sorted.first?.startedAt ?? Date()
                let end = records.map(\.endedAt).max() ?? start
                let wh = records.reduce(0.0) { $0 + $1.energyWh }
                return (sorted.first?.archiveGroupID ?? UUID().uuidString, start, end, wh)
            }
            .sorted { $0.startedAt < $1.startedAt }

        let totalWh = groups.reduce(0.0) { $0 + $1.energyWh }
        let totalSec = groups.reduce(0.0) { $0 + max(0, $1.endedAt.timeIntervalSince($1.startedAt)) }
        let avgWatts = totalSec > 0 ? totalWh * 3600 / totalSec : nil

        let recent = Array(groups.suffix(7))
        let calendar = Calendar.current
        let sameDaySpan = recent.allSatisfy { calendar.isDateInToday($0.startedAt) }
        let sessionBars: [SessionEnergyBarItem] = recent.map { group in
            SessionEnergyBarItem(
                id: group.id,
                dateLabel: group.startedAt.formatted(.dateTime.month(.twoDigits).day(.twoDigits)),
                timeLabel: group.startedAt.formatted(.dateTime.hour().minute()),
                energyWh: group.energyWh
            )
        }
        let barByID = Dictionary(uniqueKeysWithValues: sessionBars.map { ($0.id, $0) })
        let maxWh = max(0.2, sessionBars.map(\.energyWh).max() ?? 0.2)
        let barWidth: MarkDimension = sessionBars.count <= 3 ? .fixed(38) : .ratio(0.56)

        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                miniKPI("归档累计", groups.isEmpty ? "—" : CaptureResult.formatEnergy(totalWh) + " Wh")
                miniKPI("总时长", totalSec > 0 ? CaptureResult.duration(totalSec) : "—")
                miniKPI("归档次数", "\(groups.count) 次")
                miniKPI("综合均功", avgWatts.map(WattStyle.text) ?? "—")
            }

            Chart(sessionBars) { item in
                BarMark(
                    x: .value("场次", item.id),
                    y: .value("Wh", item.energyWh),
                    width: barWidth
                )
                .cornerRadius(7)
                .foregroundStyle(Color.accentColor.gradient)
                .annotation(position: .top, spacing: 4) {
                    if item.energyWh > 0 {
                        Text(CaptureResult.formatEnergy(item.energyWh))
                            .font(.system(size: 10.5, weight: .medium).monospacedDigit())
                            .foregroundStyle(.primary.opacity(0.78))
                    }
                }
            }
            .chartYScale(domain: 0...(maxWh * 1.28))
            .chartYAxis {
                AxisMarks(position: .leading, values: .automatic(desiredCount: 4)) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [3, 4]))
                        .foregroundStyle(.primary.opacity(0.08))
                    AxisValueLabel {
                        if let v = value.as(Double.self) {
                            Text(String(format: maxWh >= 1 ? "%.1f" : "%.2f", v))
                                .font(.system(size: 11).monospacedDigit())
                        }
                    }
                }
            }
            .chartXAxis {
                AxisMarks(values: sessionBars.map(\.id)) { value in
                    AxisValueLabel {
                        if let id = value.as(String.self), let item = barByID[id] {
                            if sameDaySpan {
                                Text(item.timeLabel)
                                    .font(.system(size: 10.5, weight: .medium).monospacedDigit())
                                    .foregroundStyle(.secondary)
                            } else {
                                VStack(spacing: 1) {
                                    Text(item.dateLabel)
                                        .font(.system(size: 10, weight: .medium).monospacedDigit())
                                        .foregroundStyle(.primary.opacity(0.82))
                                    Text(item.timeLabel)
                                        .font(.system(size: 9.5).monospacedDigit())
                                        .foregroundStyle(.secondary)
                                }
                                .multilineTextAlignment(.center)
                            }
                        }
                    }
                }
            }
            .chartPlotStyle { plotArea in
                plotArea
                    .clipped()
                    .chartBarReveal(trigger: "\(EnergyInsightScope.archive.rawValue)-\(model.deviceAddress)")
            }
            .frame(height: 156)
            .overlay {
                if sessionBars.isEmpty {
                    Text("暂无历史归档记录")
                        .font(.system(size: 11.5))
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private func miniKPI(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.system(size: 14.5, weight: .semibold).monospacedDigit())
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
#endif
