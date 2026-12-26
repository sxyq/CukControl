import SwiftUI
import CuktechCore

struct ConnectionBadge: View {
    let connected: Bool

    var body: some View {
        Label(connected ? "已连接" : "未连接", systemImage: connected ? "wave.3.right.circle.fill" : "circle.dashed")
            .font(Theme.small.weight(.semibold))
            .foregroundStyle(connected ? Theme.ok : Color.secondary)
            .padding(.horizontal, 11)
            .padding(.vertical, 7)
            .background((connected ? Theme.ok : Color.secondary).opacity(0.11), in: Capsule())
            .overlay(Capsule().stroke((connected ? Theme.ok : Color.secondary).opacity(0.18), lineWidth: 1))
            .accessibilityLabel(connected ? "充电器已连接" : "充电器未连接")
    }
}

struct OutputSummary: Equatable {
    let peakPower: Double?
    let averagePower: Double?
    let energyWh: Double?

    static let empty = OutputSummary(peakPower: nil, averagePower: nil, energyWh: nil)
}

struct OutputSummaryView: View {
    let summary: OutputSummary
    let seconds: Int

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 20) {
                scope
                Spacer(minLength: 0)
                item("时段峰值功率", summary.peakPower)
                item("带载平均功率", summary.averagePower)
                item("时段输出能量", summary.energyWh, energy: true)
            }
            VStack(alignment: .leading, spacing: 6) {
                scope
                HStack(spacing: 12) {
                    smallItem("时段峰值", summary.peakPower)
                    smallItem("带载平均", summary.averagePower)
                    smallItem("时段能量", summary.energyWh, energy: true)
                }
            }
        }
        .monospacedDigit()
        .padding(.horizontal, 12).padding(.vertical, 9)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 10))
        .help("统计最近 \(PanelModel.spanLabel(seconds)) 的全部端口，C3+A 共用读数只计一次。图例和选区仅改变曲线。")
    }

    private var scope: some View {
        Text("四口合计 · 最近 \(PanelModel.spanLabel(seconds))")
            .font(Theme.small.weight(.medium)).fixedSize()
    }

    private func valueText(_ value: Double?, energy: Bool) -> Text {
        Text(value.map { energy ? String(format: "%.2f Wh", $0) : WattStyle.text($0) } ?? "—")
            .font(Theme.medium.weight(.medium))
    }

    private func item(_ title: String, _ value: Double?, energy: Bool = false) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(title).foregroundStyle(.secondary)
            valueText(value, energy: energy)
        }.fixedSize()
    }

    private func smallItem(_ title: String, _ value: Double?, energy: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).foregroundStyle(.secondary)
            valueText(value, energy: energy).lineLimit(1).minimumScaleFactor(0.75)
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct PortInspectorView: View {
    @ObservedObject var model: PanelModel
    let portIndex: Int
    private var snapshot: DeviceSnapshot { model.snapshot }
    private var port: PortSlot { snapshot.ports[portIndex - 1] }
    private var reading: PortSlot { merged ? snapshot.ports[snapshot.mergedOwner - 1] : port }
    private var color: Color { Theme.portColors[reading.index - 1] }
    private var merged: Bool { snapshot.isMergedPassenger(port) }
    private var shared: Bool { snapshot.pairMerged && portIndex >= 3 }
    private var readable: Bool { snapshot.connected && port.enabled && reading.hasData }
    private var status: String {
        if !snapshot.connected { return snapshot.status }
        if !port.enabled { return "输出已关闭" }
        if !reading.hasData { return reading.detail }
        if shared { return "C3+A 共用计量" }
        return reading.idle ? "空载" : "正在输出"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Circle().fill(color).frame(width: 8, height: 8)
                Text(model.displayPortName(portIndex)).font(Theme.medium.weight(.semibold)).lineLimit(1)
                    .help(model.displayPortName(portIndex))
                Spacer(minLength: 4)
                Text(portIndex == 4 ? "USB-A" : "USB-C").foregroundStyle(.secondary).fixedSize()
            }
            HStack(alignment: .firstTextBaseline) {
                Text(readable ? WattStyle.text(reading.idle ? 0 : reading.watts) : "—")
                    .font(.system(size: 30, weight: .medium)).foregroundStyle(color)
                    .monospacedDigit().contentTransition(.numericText()).lineLimit(1).minimumScaleFactor(0.7)
                Spacer(minLength: 6)
                Text(status).foregroundStyle(.secondary).lineLimit(2)
            }
            HStack {
                metric("电压", value: reading.voltage, unit: "V")
                metric("电流", value: reading.current, unit: "A")
            }
            if readable, let negotiated = snapshot.negotiations[portIndex - 1], negotiated.code != 0 {
                HStack {
                    Text("协商协议").foregroundStyle(.secondary)
                    Text(ChargeProtocol.name(negotiated.code)).fontWeight(.medium)
                    Spacer(minLength: 4)
                    if negotiated.watts > 0 { Text("协商功率 \(negotiated.watts) W").monospacedDigit() }
                }
            }
            Divider()
            HStack {
                if snapshot.connected, !merged {
                    Toggle("端口供电", isOn: Binding(get: { port.enabled }, set: { model.setPort(port.zeroBasedIndex, $0) }))
                        .toggleStyle(.switch).controlSize(.small).disabled(model.busy || (port.enabled && !port.hasData))
                        .help("切换真实充电器的 \(port.name) 供电")
                } else if merged {
                    Text("共用读数").foregroundStyle(.secondary)
                }
                Spacer(minLength: 2)
                if snapshot.connected, let sampledAt = reading.sampledAt {
                    Text("\(merged ? reading.name : "采样") \(sampledAt.formatted(date: .omitted, time: .standard))")
                        .monospacedDigit().foregroundStyle(.secondary).help("\(reading.name) 最近一次实际应答时间")
                }
            }
            if shared { Text("C3 与 A 的输出合计一次。").foregroundStyle(.secondary) }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border))
        .animation(.easeOut(duration: 0.25), value: reading.watts)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(model.displayPortName(portIndex)) 端口详情")
    }

    private func metric(_ title: String, value: Double, unit: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).foregroundStyle(.secondary)
            Text(readable ? String(format: "%.1f %@", value, unit) : "—")
                .font(Theme.medium.weight(.medium)).monospacedDigit().contentTransition(.numericText())
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct PortMonitorRow: View {
    @ObservedObject var model: PanelModel
    let port: PortSlot
    var expanded = false
    var compact = false
    var onExpand: () -> Void = {}

    private var snapshot: DeviceSnapshot { model.snapshot }
    private var merged: Bool { snapshot.isMergedPassenger(port) }
    private var title: String { snapshot.pairMerged && port.index == snapshot.mergedOwner ? DeviceSnapshot.mergedPairName : model.displayPortName(port.index) }
    private var color: Color { Theme.portColors[(port.index - 1) % Theme.portColors.count] }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 13) {
                RoundedRectangle(cornerRadius: 2).fill(color).frame(width: 4, height: compact ? 38 : 46)
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        Text(title).font(compact ? Theme.medium.weight(.semibold) : Theme.large.weight(.semibold)).lineLimit(1).help(title)
                        statusLabel
                    }
                    Text(snapshot.connected ? snapshot.rowDetail(port) : "等待连接")
                        .font(Theme.small)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Spacer(minLength: 8)
                Text(snapshot.connected ? snapshot.rowWattsText(port) : "—")
                    .font(Theme.large.weight(.semibold))
                    .monospacedDigit().contentTransition(.numericText())
                if !merged {
                    Toggle("\(title) 输出", isOn: Binding(
                        get: { port.enabled },
                    set: { model.setPort(port.zeroBasedIndex, $0) }
                    ))
                    .labelsHidden().toggleStyle(.switch)
                    .controlSize(compact ? .mini : .small)
                    .disabled(!snapshot.connected || (port.enabled && !port.hasData) || model.busy)
                    .help("\(title) 输出开关")
                }
                Button(action: onExpand) {
                    Image(systemName: expanded ? "chevron.up" : "chevron.down")
                        .font(Theme.small.weight(.semibold)).foregroundStyle(.secondary)
                        .frame(width: 28, height: 28)
                        .background(Color.primary.opacity(0.05), in: Circle())
                }
                .buttonStyle(.plain)
                .help(expanded ? "收起端口详情" : "查看端口详情")
                .accessibilityLabel(expanded ? "收起\(title)详情" : "查看\(title)详情")
            }
            .padding(.horizontal, compact ? 12 : 16)
            .padding(.vertical, compact ? 10 : 14)

            if expanded {
                expandedDetails
                    .padding(.horizontal, compact ? 12 : 16)
                    .padding(.bottom, compact ? 12 : 16)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(compact ? Color.clear : Theme.card, in: RoundedRectangle(cornerRadius: compact ? 10 : 15))
        .overlay {
            if !compact {
                RoundedRectangle(cornerRadius: 15).stroke(Theme.border, lineWidth: 1)
            }
        }
    }

    private var statusLabel: some View {
        let text = !snapshot.connected ? "未连接" : merged ? "共用读数" : !port.enabled ? "已关闭" : !port.hasData ? port.detail : port.idle ? "空载" : "输出中"
        let tint: Color = !snapshot.connected ? .secondary : merged ? .secondary : !port.enabled ? .secondary : !port.hasData ? .orange : port.idle ? .secondary : Theme.ok
        return Text(text)
            .font(Theme.small.weight(.medium)).foregroundStyle(tint)
            .padding(.horizontal, 7).padding(.vertical, 3)
            .background(tint.opacity(0.10), in: Capsule())
    }

    private var expandedDetails: some View {
        let readable = snapshot.connected && port.enabled && port.hasData && !merged
        return VStack(alignment: .leading, spacing: 11) {
            Divider()
            HStack(alignment: .top, spacing: 0) {
                metric("电压", readable ? String(format: "%.1f V", port.voltage) : "—")
                metric("电流", readable ? String(format: "%.1f A", port.current) : "—")
                metric("功率", readable ? snapshot.rowWattsText(port) : "—")
                Spacer(minLength: 0)
            }
        }
        .padding(.top, 8)
    }

    private func metric(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(Theme.small).foregroundStyle(.secondary)
            Text(value).font(Theme.medium.weight(.medium)).monospacedDigit()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
