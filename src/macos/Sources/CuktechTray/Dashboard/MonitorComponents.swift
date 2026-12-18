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
    let totalPower: Double?
    let peakPower: Double?
    let averagePower: Double?
    let energyWh: Double?

    static let empty = OutputSummary(totalPower: nil, peakPower: nil, averagePower: nil, energyWh: nil)
}

struct OutputSummaryView: View {
    let summary: OutputSummary

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("实时输出概览").font(Theme.medium.weight(.semibold))
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                item("当前功率", summary.totalPower, unit: "W")
                item("窗口峰值", summary.peakPower, unit: "W")
                item("窗口平均", summary.averagePower, unit: "W")
                item("累计电量", summary.energyWh, unit: "Wh")
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.border, lineWidth: 1))
    }

    private func item(_ title: String, _ value: Double?, unit: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(Theme.small).foregroundStyle(.secondary)
            Text(value.map { String(format: "%.2f", $0) + " " + unit } ?? "—")
                .font(Theme.medium.weight(.medium)).monospacedDigit()
        }
    }
}

struct PortInspectorView: View {
    @ObservedObject var model: PanelModel
    let portIndex: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private var snapshot: DeviceSnapshot { model.snapshot }
    private var port: PortSlot { snapshot.ports.first { $0.index == portIndex }! }
    private var readingPort: PortSlot {
        snapshot.pairMerged && portIndex >= 3 ? snapshot.ports.first { $0.index == snapshot.mergedOwner }! : port
    }
    private var color: Color { Theme.portColors[readingPort.index - 1] }
    private var merged: Bool { snapshot.isMergedPassenger(port) }
    private var readable: Bool { snapshot.connected && readingPort.hasData }
    private var status: String {
        if !snapshot.connected { return snapshot.status }
        if !readingPort.hasData { return "等待端口数据" }
        if snapshot.pairMerged, portIndex >= 3 { return "C3+A 共用通道 · " + (readingPort.idle ? "空载" : "正在输出") }
        if !port.enabled { return "输出已关闭" }
        return port.idle ? "空载" : "正在输出"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                HStack(spacing: 8) {
                    Circle().fill(color).frame(width: 8, height: 8)
                    Text(snapshot.rowName(port)).font(Theme.medium.weight(.semibold))
                }
                Spacer()
                Text(portIndex == 4 ? "USB-A" : "USB-C").font(Theme.small).foregroundStyle(.secondary)
            }
            HStack(alignment: .bottom, spacing: 18) {
              VStack(alignment: .leading, spacing: 4) {
                Text(status).font(Theme.small).foregroundStyle(.secondary).lineLimit(2)
                HStack(alignment: .firstTextBaseline, spacing: 7) {
                    Text(readable ? String(format: "%.3f", readingPort.watts) : "—")
                        .font(Theme.large.weight(.light))
                        .monospacedDigit().contentTransition(.numericText())
                        .lineLimit(1)
                    Text("W").font(Theme.medium).foregroundStyle(.secondary).fixedSize()
                }.foregroundStyle(color)
              }.layoutPriority(1)
              Spacer(minLength: 0)
              VStack(alignment: .leading, spacing: 7) {
                metric("电压", value: readingPort.voltage, unit: "V")
                metric("电流", value: readingPort.current, unit: "A")
              }
            }
            Divider()
            HStack {
                Text("端口供电").font(Theme.medium)
                Spacer()
                if readable && !merged {
                    Toggle("\(port.name) 端口供电", isOn: Binding(
                        get: { port.enabled }, set: { model.setPort(port.zeroBasedIndex, $0) }))
                        .labelsHidden().toggleStyle(.switch).controlSize(.small)
                        .disabled(model.busy)
                } else {
                    Text(merged ? "共用读数" : "—").font(Theme.small).foregroundStyle(.secondary)
                }
            }
            if snapshot.connected {
                Text(snapshot.at.formatted(date: .omitted, time: .standard))
                    .font(Theme.small.monospacedDigit()).foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            if snapshot.pairMerged, portIndex >= 3 {
                Text("C3 与 A 共用读数，合计计入一次。")
                    .font(Theme.small).foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .animation(reduceMotion ? nil : .easeOut(duration: 0.25), value: readingPort.watts)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(port.name) 端口详情")
    }

    private func metric(_ title: String, value: Double, unit: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(Theme.small).foregroundStyle(.secondary)
            Text(readable ? String(format: "%.3f %@", value, unit) : "—")
                .font(Theme.medium.weight(.medium))
                .monospacedDigit().contentTransition(.numericText())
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
    private var title: String { snapshot.rowName(port) }
    private var color: Color { Theme.portColors[(port.index - 1) % Theme.portColors.count] }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 13) {
                RoundedRectangle(cornerRadius: 2).fill(color).frame(width: 4, height: compact ? 38 : 46)
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        Text(title).font(compact ? Theme.medium.weight(.semibold) : Theme.large.weight(.semibold))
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
                    .disabled(!snapshot.connected || !port.hasData || model.busy)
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
        let text = !snapshot.connected ? "未连接" : merged ? "共用读数" : !port.enabled ? "已关闭" : !port.hasData ? "等待数据" : port.idle ? "空载" : "输出中"
        let tint: Color = !snapshot.connected ? .secondary : merged ? .secondary : !port.enabled ? .secondary : !port.hasData ? .orange : port.idle ? .secondary : Theme.ok
        return Text(text)
            .font(Theme.small.weight(.medium)).foregroundStyle(tint)
            .padding(.horizontal, 7).padding(.vertical, 3)
            .background(tint.opacity(0.10), in: Capsule())
    }

    private var expandedDetails: some View {
        VStack(alignment: .leading, spacing: 11) {
            Divider()
            HStack(alignment: .top, spacing: 0) {
                metric("电压", port.hasData ? String(format: "%.3f V", port.voltage) : "—")
                metric("电流", port.hasData ? String(format: "%.3f A", port.current) : "—")
                metric("功率", port.hasData ? String(format: "%.3f W", port.watts) : "—")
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
