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
                    HStack(alignment: .top, spacing: 12) {
                        PowerAllocationCard(model: model)
                        EnergyInsightCard(model: model)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                } else {
                    VStack(spacing: 12) {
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

        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Label("功率分配与负载", systemImage: "chart.pie.fill")
                    .font(Theme.medium.weight(.semibold))
                Spacer(minLength: 4)
                Text("额定 \(Int(Self.ratedWatts)) W")
                    .font(.system(size: 11, weight: .medium).monospacedDigit())
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Theme.cardOn, in: Capsule())
            }

            HStack(alignment: .center, spacing: 14) {
                Chart(slices) { slice in
                    SectorMark(
                        angle: .value("功率", slice.watts),
                        innerRadius: .ratio(0.66),
                        angularInset: 1.8
                    )
                    .cornerRadius(4)
                    .foregroundStyle(slice.color)
                }
                .chartLegend(.hidden)
                .frame(width: 116, height: 116)
                .overlay {
                    VStack(spacing: 1) {
                        HStack(alignment: .firstTextBaseline, spacing: 1) {
                            Text(snap.connected ? "\(loadPercent)" : "—")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(totalWatts > 0.05 ? Color.primary : .secondary)
                                .monospacedDigit()
                            if snap.connected {
                                Text("%")
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundStyle(.secondary)
                            }
                        }
                        Text(snap.connected ? (totalWatts > 0.05 ? "额定负载" : "待机") : "未连接")
                            .font(.system(size: 10))
                            .foregroundStyle(.secondary)
                    }
                }

                VStack(alignment: .leading, spacing: 7) {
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

                        HStack(spacing: 6) {
                            RealisticPortSocket(portIndex: port.index, active: active, color: color, scale: 0.58)
                            Text(snap.rowName(port))
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(active ? .primary : .secondary)
                                .lineLimit(1)
                            if let protocolText {
                                Text(protocolText)
                                    .font(.system(size: 10, weight: .medium).monospacedDigit())
                                    .foregroundStyle(color)
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 1)
                                    .background(color.opacity(0.12), in: Capsule())
                                    .lineLimit(1)
                            }
                            Spacer(minLength: 4)
                            if let share {
                                Text("\(share)%")
                                    .font(.system(size: 10.5).monospacedDigit())
                                    .foregroundStyle(.secondary)
                            }
                            Text(snap.connected ? (passenger ? "共用" : WattStyle.text(active ? port.watts : 0)) : "—")
                                .font(.system(size: 12, weight: active ? .semibold : .regular).monospacedDigit())
                                .foregroundStyle(active ? color : .secondary)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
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
    let label: String
    let energyWh: Double
}

private struct EnergyInsightCard: View {
    @ObservedObject var model: PanelModel
    @ViewState private var scope = EnergyInsightScope.window
    @Namespace private var scopeNamespace
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let springAnim: Animation? = reduceMotion ? nil : .spring(response: 0.24, dampingFraction: 0.84)
        let insight = model.windowInsights(seconds: model.chartSeconds)

        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Label("累计能耗", systemImage: "bolt.batteryblock.fill")
                    .font(Theme.medium.weight(.semibold))
                Spacer(minLength: 4)
                HStack(spacing: 2) {
                    ForEach(EnergyInsightScope.allCases, id: \.self) { item in
                        let selected = scope == item
                        Button {
                            scope = item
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
                                            .matchedGeometryEffect(id: "energyScopePill", in: scopeNamespace)
                                    }
                                }
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(2)
                .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 8))
                .animation(springAnim, value: scope)
            }

            if scope == .window {
                windowContent(insight)
            } else {
                archiveContent
            }
        }
        .padding(14)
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
        let hasBarEnergy = items.contains { $0.energyWh > 0 }
        let kpiEnergy = insight.hasSamples ? CaptureResult.formatEnergy(insight.totalEnergyWh) + " Wh" : "—"
        let kpiCharge = insight.hasSamples ? String(format: "%.0f mAh", insight.totalChargeMAh) : "—"
        let kpiTime = insight.effectiveSeconds > 0 ? CaptureResult.duration(insight.effectiveSeconds) : "—"
        let kpiAvg = insight.averagePower.map(WattStyle.text) ?? "—"

        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                miniKPI("累计能量", kpiEnergy)
                miniKPI("累计电量", kpiCharge)
                miniKPI("带载时长", kpiTime)
                miniKPI("时段均功", kpiAvg)
            }

            Chart(items) { item in
                BarMark(
                    x: .value("端口", item.name),
                    y: .value("Wh", item.energyWh)
                )
                .cornerRadius(6)
                .foregroundStyle(item.color.gradient)
                .annotation(position: .top, spacing: 3) {
                    if item.energyWh > 0 {
                        Text(CaptureResult.formatEnergy(item.energyWh))
                            .font(.system(size: 10).monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading, values: .automatic(desiredCount: 3)) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [3, 4]))
                        .foregroundStyle(.primary.opacity(0.08))
                    AxisValueLabel {
                        if let v = value.as(Double.self) {
                            Text(String(format: "%.2f", v))
                                .font(.system(size: 10.5).monospacedDigit())
                        }
                    }
                }
            }
            .chartXAxis {
                AxisMarks { value in
                    AxisValueLabel {
                        if let name = value.as(String.self) {
                            Text(name).font(.system(size: 11, weight: .medium))
                        }
                    }
                }
            }
            .chartPlotStyle { plotArea in
                plotArea
                    .clipped()
                    .chartBarReveal(trigger: "\(EnergyInsightScope.window.rawValue)-\(model.chartSeconds)-\(model.deviceAddress)", duration: 0.40)
            }
            .frame(height: 100)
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
            let format: Date.FormatStyle = sameDaySpan ? .dateTime.hour().minute() : .dateTime.month(.twoDigits).day(.twoDigits)
            return SessionEnergyBarItem(
                id: group.id,
                label: group.startedAt.formatted(format),
                energyWh: group.energyWh
            )
        }

        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                miniKPI("归档累计", groups.isEmpty ? "—" : CaptureResult.formatEnergy(totalWh) + " Wh")
                miniKPI("总时长", totalSec > 0 ? CaptureResult.duration(totalSec) : "—")
                miniKPI("归档次数", "\(groups.count) 次")
                miniKPI("综合均功", avgWatts.map(WattStyle.text) ?? "—")
            }

            Chart(sessionBars) { item in
                BarMark(
                    x: .value("场次", item.label),
                    y: .value("Wh", item.energyWh)
                )
                .cornerRadius(6)
                .foregroundStyle(Color.accentColor.gradient)
                .annotation(position: .top, spacing: 3) {
                    if item.energyWh > 0 {
                        Text(CaptureResult.formatEnergy(item.energyWh))
                            .font(.system(size: 10).monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading, values: .automatic(desiredCount: 3)) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [3, 4]))
                        .foregroundStyle(.primary.opacity(0.08))
                    AxisValueLabel {
                        if let v = value.as(Double.self) {
                            Text(String(format: "%.1f", v))
                                .font(.system(size: 10.5).monospacedDigit())
                        }
                    }
                }
            }
            .chartXAxis {
                AxisMarks { value in
                    AxisValueLabel {
                        if let text = value.as(String.self) {
                            Text(text).font(.system(size: 10).monospacedDigit())
                        }
                    }
                }
            }
            .chartPlotStyle { plotArea in
                plotArea
                    .clipped()
                    .chartBarReveal(trigger: "\(EnergyInsightScope.archive.rawValue)-\(model.deviceAddress)", duration: 0.40)
            }
            .frame(height: 100)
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
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.system(size: 13, weight: .semibold).monospacedDigit())
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
#endif
