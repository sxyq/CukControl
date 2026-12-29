import SwiftUI
import CuktechCore

struct ConnectionBadge: View {
    let connected: Bool
    var connecting: Bool = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ViewState private var justConnected = false
    @ViewState private var rippleExpanded = false
    @ViewState private var spinning = false
    @ViewState private var animTask: Task<Void, Never>?

    var body: some View {
        let isConnecting = !connected && connecting
        let tint: Color = connected ? Theme.ok : (isConnecting ? Color.accentColor : .secondary)
        HStack(spacing: 5) {
            ZStack {
                if (connected || isConnecting) && !reduceMotion {
                    Circle()
                        .stroke(tint.opacity(rippleExpanded ? 0 : 0.60), lineWidth: 1.5)
                        .frame(width: 12, height: 12)
                        .scaleEffect(rippleExpanded ? 1.9 : 1.0)
                }
                if connected {
                    Image(systemName: "wave.3.right.circle.fill")
                        .scaleEffect(justConnected ? 1.18 : 1.0)
                } else if isConnecting {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .rotationEffect(.degrees(spinning ? 360 : 0))
                } else {
                    Image(systemName: "circle.dashed")
                }
            }
            Text(connected ? "已连接" : (isConnecting ? "连接中" : "未连接"))
        }
        .font(Theme.small.weight(.semibold))
        .foregroundStyle(tint)
        .padding(.horizontal, 11)
        .padding(.vertical, 7)
        .background(tint.opacity(0.11), in: Capsule())
        .overlay(Capsule().stroke(tint.opacity(justConnected || isConnecting ? 0.42 : 0.18), lineWidth: 1))
        .animation(AppleMotion.surface(reduceMotion), value: connected)
        .animation(AppleMotion.surface(reduceMotion), value: isConnecting)
        .accessibilityLabel(connected ? "充电器已连接" : (isConnecting ? "充电器连接中" : "充电器未连接"))
        .onAppear {
            guard !connected, isConnecting, !reduceMotion else { return }
            DispatchQueue.main.async {
                withAnimation(.linear(duration: 1.05).repeatForever(autoreverses: false)) { spinning = true }
                withAnimation(.easeOut(duration: 1.2).repeatForever(autoreverses: false)) { rippleExpanded = true }
            }
        }
        .onChange(of: isConnecting) { _, active in
            guard !reduceMotion, !connected else { return }
            if active {
                spinning = false
                rippleExpanded = false
                DispatchQueue.main.async {
                    withAnimation(.linear(duration: 1.05).repeatForever(autoreverses: false)) { spinning = true }
                    withAnimation(.easeOut(duration: 1.2).repeatForever(autoreverses: false)) { rippleExpanded = true }
                }
            } else {
                withAnimation(AppleMotion.surface(false)) {
                    spinning = false
                    rippleExpanded = false
                }
            }
        }
        .onChange(of: connected) { oldValue, newValue in
            guard !oldValue, newValue, !reduceMotion else { return }
            animTask?.cancel()
            spinning = false
            rippleExpanded = false
            withAnimation(AppleMotion.celebration(false)) {
                justConnected = true
            }
            animTask = Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(20))
                guard !Task.isCancelled else { return }
                withAnimation(.easeOut(duration: 0.85)) {
                    rippleExpanded = true
                }
                try? await Task.sleep(for: .milliseconds(360))
                guard !Task.isCancelled else { return }
                withAnimation(AppleMotion.surface(false)) {
                    justConnected = false
                }
            }
        }
        .onDisappear {
            animTask?.cancel()
            animTask = nil
        }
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

    var body: some View {
        let peak = summary.peakPower.map(WattStyle.text) ?? "—"
        let average = summary.averagePower.map(WattStyle.text) ?? "—"
        let energy = summary.energyWh.map { String(format: "%.2f Wh", $0) } ?? "—"
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: 14) {
                item("整机峰值", peak)
                Divider().frame(height: 12)
                item("带载平均", average)
                Divider().frame(height: 12)
                item("输出能量", energy)
            }.fixedSize()
            Menu("四口合计") {
                Text("峰值功率  \(peak)")
                Text("带载平均功率  \(average)")
                Text("输出能量  \(energy)")
            }.menuStyle(.borderlessButton).fixedSize()
        }
        .font(.system(size: 12)).monospacedDigit()
        .help("统计所选时段的全部端口，C3+A 共用读数只计一次。图例和选区仅改变曲线。")
    }

    private func item(_ label: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(label).foregroundStyle(.secondary)
            Text(value).font(Theme.small.weight(.semibold))
        }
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
    private var negotiationRequest: String? {
        guard model.monitorVisible, readable, port.hasData, !port.idle,
              snapshot.negotiations[portIndex - 1] == nil else { return nil }
        return "\(model.deviceAddress)/\(portIndex)/\(port.state)/\(port.code)"
    }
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
                    .monospacedDigit().lineLimit(1).minimumScaleFactor(0.7)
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
            if let cable = CablePresets.option(
                matching: model.device?.profile.charging?.cableLabels?[portIndex],
                port: portIndex
            ) {
                HStack(spacing: 8) {
                    Text("线材样式").foregroundStyle(.secondary)
                    Spacer(minLength: 4)
                    RealisticCableSwatch(kind: cable.materialKind)
                        .frame(width: 34, height: 14)
                    Text("\(cable.material) · \(cable.spec)")
                        .fontWeight(.medium)
                        .lineLimit(1)
                }
            }
            Divider()
            HStack {
                if snapshot.connected, !merged || !port.enabled {
                    Toggle("端口供电", isOn: Binding(get: { port.enabled }, set: { model.setPort(port.zeroBasedIndex, $0) }))
                        .toggleStyle(.switch).controlSize(.small).disabled(model.busy || (port.enabled && !port.hasData))
                        .help("切换真实充电器的 \(port.name) 供电")
                } else if merged {
                    Text("共用读数").foregroundStyle(.secondary)
                }
                Spacer(minLength: 2)
                if snapshot.connected, let sampledAt = port.sampledAt {
                    Text("采样 \(sampledAt.formatted(date: .omitted, time: .standard))")
                        .monospacedDigit().foregroundStyle(.secondary).help("\(port.name) 最近一次实际应答时间")
                }
            }
            if shared, port.enabled {
                Text("C3+A 合计一次" + (merged ? " · 读数来自 \(reading.name)" : "")).foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border))
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(model.displayPortName(portIndex)) 端口详情")
        .task(id: negotiationRequest) {
            if negotiationRequest != nil { await model.device?.session?.readNegotiation(for: port) }
        }
    }

    private func metric(_ title: String, value: Double, unit: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).foregroundStyle(.secondary)
            Text(readable ? String(format: "%.1f %@", value, unit) : "—")
                .font(Theme.medium.weight(.medium)).monospacedDigit()
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct PortMonitorRow: View {
    @ObservedObject var model: PanelModel
    let port: PortSlot
    var expanded = false
    var compact = false
    var onExpand: () -> Void = {}
    @ViewState private var isHovered = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var snapshot: DeviceSnapshot { model.snapshot }
    private var merged: Bool { snapshot.isMergedPassenger(port) }
    private var title: String { snapshot.pairMerged && port.index == snapshot.mergedOwner ? DeviceSnapshot.mergedPairName : model.displayPortName(port.index) }
    private var color: Color { Theme.portColors[(port.index - 1) % Theme.portColors.count] }
    private var isActiveOutput: Bool {
        snapshot.connected && port.enabled && port.hasData && !merged && !port.idle && port.watts > 0.05
    }
    private var negotiation: Negotiation? {
        guard isActiveOutput, let neg = snapshot.negotiations[port.zeroBasedIndex], neg.isKnown else { return nil }
        return neg
    }

    var body: some View {
        let expandAnim = expanded ? AppleMotion.disclosureOpen(reduceMotion) : AppleMotion.disclosureClose(reduceMotion)
        let rowBg: Color = {
            guard compact else { return Theme.card }
            if expanded { return color.opacity(0.065) }
            return isHovered ? Color.primary.opacity(0.04) : Color.clear
        }()

        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: compact ? 8 : 12) {
                Button(action: onExpand) {
                    HStack(spacing: compact ? 9 : 12) {
                        if compact {
                            RealisticPortSocket(portIndex: port.index, active: isActiveOutput, color: color, scale: 0.78)
                        } else {
                            RoundedRectangle(cornerRadius: 2).fill(color).frame(width: 4, height: 46)
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 6) {
                                Text(title)
                                    .font(compact ? Theme.medium.weight(.semibold) : Theme.large.weight(.semibold))
                                    .lineLimit(1)
                                    .fixedSize(horizontal: true, vertical: false)
                                    .layoutPriority(1)
                                    .help(title)
                                statusLabel
                                if let negotiation {
                                    Text(negotiation.protocolName)
                                        .font(.system(size: 10, weight: .semibold))
                                        .foregroundStyle(color)
                                        .padding(.horizontal, 5)
                                        .padding(.vertical, 1.5)
                                        .background(color.opacity(0.12), in: Capsule())
                                        .lineLimit(1)
                                        .fixedSize(horizontal: true, vertical: false)
                                }
                            }
                            Text(snapshot.connected ? snapshot.rowDetail(port) : "等待连接")
                                .font(Theme.small)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                        Spacer(minLength: 6)
                        Text(snapshot.connected ? snapshot.rowWattsText(port) : "—")
                            .font(.system(size: compact ? 15 : 16, weight: .semibold).monospacedDigit())
                            .foregroundStyle(isActiveOutput ? color : .primary)
                            .contentTransition(.numericText())
                            .lineLimit(1)
                            .fixedSize(horizontal: true, vertical: false)
                            .layoutPriority(1)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(TactilePressButtonStyle(scale: 0.985))
                if !merged || !port.enabled {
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
                    Image(systemName: "chevron.down")
                        .font(Theme.small.weight(.semibold))
                        .foregroundStyle(expanded ? color : .secondary)
                        .rotationEffect(.degrees(expanded ? 180 : 0))
                        .animation(expandAnim, value: expanded)
                        .frame(width: 28, height: 28)
                        .background((expanded ? color.opacity(0.14) : Color.primary.opacity(0.05)), in: Circle())
                }
                .buttonStyle(TactilePressButtonStyle(scale: 0.90))
                .help(expanded ? "收起端口详情" : "查看端口详情")
                .accessibilityLabel(expanded ? "收起\(title)详情" : "查看\(title)详情")
            }
            .padding(.horizontal, compact ? 10 : 16)
            .padding(.vertical, compact ? 9 : 14)

            SmoothCollapsible(isExpanded: expanded, drift: 5) {
                expandedDetails
                    .padding(.horizontal, compact ? 10 : 16)
                    .padding(.bottom, compact ? 12 : 16)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: compact ? 10 : 15)
                .fill(rowBg)
                .animation(expandAnim, value: expanded)
        }
        .overlay {
            if !compact {
                RoundedRectangle(cornerRadius: 15).stroke(Theme.border, lineWidth: 1)
            }
        }
        .onHover { hovering in
            guard compact else { return }
            withAnimation(AppleMotion.hover(reduceMotion)) {
                isHovered = hovering
            }
        }
    }

    private var statusLabel: some View {
        let text = !snapshot.connected ? "未连接" : !port.enabled ? "已关闭" : merged ? "共用读数" : !port.hasData ? port.detail : port.idle ? "空载" : "输出中"
        let tint: Color = !snapshot.connected ? .secondary : merged ? .secondary : !port.enabled ? .secondary : !port.hasData ? .orange : port.idle ? .secondary : Theme.ok
        return Text(text)
            .font(.system(size: 10.5, weight: .medium))
            .foregroundStyle(tint)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(tint.opacity(0.10), in: Capsule())
            .lineLimit(1)
            .fixedSize(horizontal: true, vertical: false)
    }

    private var expandedDetails: some View {
        let readable = snapshot.connected && port.enabled && port.hasData && !merged
        return VStack(alignment: .leading, spacing: 11) {
            Divider()
            HStack(alignment: .top, spacing: 0) {
                metric("电压", readable ? String(format: "%.1f V", port.voltage) : "—")
                metric("电流", readable ? String(format: "%.1f A", port.current) : "—")
                metric("功率", readable ? snapshot.rowWattsText(port) : "—")
                metric("协议", readable ? (negotiation?.text ?? "—") : "—")
            }
        }
        .padding(.top, 8)
    }

    private func metric(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(Theme.small).foregroundStyle(.secondary)
            Text(value).font(Theme.medium.weight(.medium)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.78)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
