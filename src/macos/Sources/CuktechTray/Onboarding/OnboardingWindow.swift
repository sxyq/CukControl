#if os(macOS)
import AppKit
import Charts
import SwiftUI
import CuktechCore

// MARK: - 步骤定义

enum OnboardingStep: Int, CaseIterable, Identifiable {
    case welcome = 0
    case menuBar
    case entity3D
    case chartsAndHistory
    case preferences

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .welcome: "欢迎使用 \(BuildInfo.appName)"
        case .menuBar: "菜单栏速览与固定面板"
        case .entity3D: "3D 机身交互与端口控制"
        case .chartsAndHistory: "实时曲线、洞察图表与历史归档"
        case .preferences: "线材样式、定时与通知提醒"
        }
    }

    var subtitle: String {
        switch self {
        case .welcome: "本地蓝牙直连酷态科 10 号 Ultra，实时读数与控制全部留在你的 Mac 本机。"
        case .menuBar: "菜单栏实时点亮四口状态与总功率，点开浮窗即可展开单口明细与迷你趋势。"
        case .entity3D: "真实比例 3D 模型与实体屏幕同步，支持手势操控、端口断通电与充电模式切换。"
        case .chartsAndHistory: "追踪整机负载分配、累计能量与分口曲线，并把每次充电自动归档对比。"
        case .preferences: "可为四口标记常用线材样式、安排本机定时断电并订阅关键事件通知。"
        }
    }

    var highlights: [(icon: String, tint: Color, text: String)] {
        switch self {
        case .welcome:
            return [
                ("antenna.radiowaves.left.and.right", .blue, "本地 BLE 直连通信，实时监测功率、电压、电流与握手协议"),
                ("lock.shield.fill", .teal, "配对凭据、日志与采集归档均保存在本机，不上传任何用电数据"),
                ("qrcode.viewfinder", .indigo, "扫码仅向小米云获取蓝牙密钥，支持同一台 Mac 管理多台设备"),
            ]
        case .menuBar:
            return [
                ("menubar.rectangle", .blue, "四口面板微缩图标随真实输出点亮对应端口配色，可选固定宽度防抖动"),
                ("list.bullet.rectangle.portrait", .teal, "左键打开控制中心风浮窗，点击任一端口整行即可平滑展开实时参数"),
                ("pin.fill", .orange, "底栏「图钉」可固定面板防止失焦收起，状态栏右键可直达常用功能"),
            ]
        case .entity3D:
            return [
                ("cube.transparent.fill", .blue, "左键拖动自由旋转机身、双击模型复位视角，点击插脚可展开或收纳"),
                ("hand.tap.fill", .teal, "轻点机身下方触摸键切换四页屏幕，长按触摸键支持屏幕方向旋转"),
                ("slider.horizontal.3", .purple, "右上角切换标准/笔记本/手机/智能充电模式，或单口开关实时供电"),
            ]
        case .chartsAndHistory:
            return [
                ("chart.pie.fill", .blue, "首页底部展示 120W 负载占比环与本时段/全部归档累计能耗柱状图"),
                ("waveform.path.ecg", .teal, "支持功率/电压/电流/综合曲线与选区放大，长时记录自动呈现趋势包络"),
                ("clock.arrow.circlepath", .orange, "开启自动摘要或手动采集后，侧栏支持筛选对比、管理模式或左滑删档"),
            ]
        case .preferences:
            return [
                ("cable.connector", .blue, "「端口与记录」可为 C1/C2/C3/A 预设尼龙编织、亲肤硅胶等线材样式"),
                ("timer", .orange, "支持设备硬件倒计时与无需联网的 Mac 本机定时关闭日程"),
                ("bell.badge.fill", .pink, "7 类独立系统通知与 GitHub Release 新版本同步，随时保持掌握"),
            ]
        }
    }
}

// MARK: - 引导交互状态

@MainActor
final class OnboardingModel: ObservableObject {
    @Published var step: OnboardingStep = .welcome
    @Published var isForward = true

    func go(to next: OnboardingStep) {
        guard next != step else { return }
        isForward = next.rawValue >= step.rawValue
        step = next
    }

    func move(by delta: Int) {
        let target = step.rawValue + delta
        guard let next = OnboardingStep(rawValue: target) else { return }
        go(to: next)
    }
}

// MARK: - 视图主体

struct OnboardingView: View {
    @ObservedObject var onboarding: OnboardingModel
    @ObservedObject var panel: PanelModel
    let onSkip: () -> Void
    let onPair: () -> Void
    let onOpenDashboard: () -> Void
    let onOpenSettings: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let step = onboarding.step
        let transitionAnim: Animation? = reduceMotion ? nil : .smooth(duration: 0.28, extraBounce: 0)
        let isLast = step == .preferences

        VStack(alignment: .leading, spacing: 0) {
            topBar(step: step, anim: transitionAnim)
                .padding(.top, 14)
                .padding(.horizontal, 24)
                .padding(.bottom, 14)

            Divider().opacity(0.65)

            stageBody(step: step)
                .id(step.id)
                .transition(stepTransition)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .padding(.horizontal, 24)
                .padding(.top, 18)
                .padding(.bottom, 14)
                .clipped()

            Divider().opacity(0.65)

            bottomBar(step: step, isLast: isLast, anim: transitionAnim)
                .padding(.horizontal, 24)
                .padding(.vertical, 14)
        }
        .frame(width: 680, height: 520)
        .background(
            WindowBackdrop(material: .underWindowBackground, blendingMode: .behindWindow)
                .ignoresSafeArea()
        )
        .font(Theme.small)
    }

    private var stepTransition: AnyTransition {
        if reduceMotion { return .opacity }
        let offset: CGFloat = onboarding.isForward ? 20 : -20
        return .asymmetric(
            insertion: .opacity.combined(with: .offset(x: offset)),
            removal: .opacity.combined(with: .offset(x: -offset))
        )
    }

    private func topBar(step: OnboardingStep, anim: Animation?) -> some View {
        HStack(spacing: 12) {
            Text("新手引导 · \(step.rawValue + 1) / \(OnboardingStep.allCases.count)")
                .font(.system(size: 12, weight: .semibold).monospacedDigit())
                .foregroundStyle(.secondary)
                .frame(width: 112, alignment: .leading)

            Spacer(minLength: 8)

            HStack(spacing: 6) {
                ForEach(OnboardingStep.allCases) { item in
                    let active = item == step
                    let passed = item.rawValue < step.rawValue
                    Button {
                        withAnimation(anim) { onboarding.go(to: item) }
                    } label: {
                        Capsule()
                            .fill(active ? Color.accentColor : (passed ? Color.accentColor.opacity(0.45) : Color.primary.opacity(0.12)))
                            .frame(width: active ? 28 : 14, height: 6)
                            .padding(.vertical, 6)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .help(item.title)
                    .accessibilityLabel("第 \(item.rawValue + 1) 步：\(item.title)")
                }
            }
            .animation(anim, value: step)

            Spacer(minLength: 8)

            Button("跳过") {
                onSkip()
            }
            .buttonStyle(.plain)
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .contentShape(Rectangle())
            .frame(width: 112, alignment: .trailing)
        }
    }

    private func stageBody(step: OnboardingStep) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            visualCard(for: step)
                .frame(height: 214)
                .frame(maxWidth: .infinity)
                .background(Theme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Theme.border, lineWidth: 1)
                )

            VStack(alignment: .leading, spacing: 5) {
                Text(step.title)
                    .font(.system(size: 20, weight: .semibold))
                Text(step.subtitle)
                    .font(Theme.small)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            VStack(alignment: .leading, spacing: 8) {
                ForEach(Array(step.highlights.enumerated()), id: \.offset) { _, item in
                    HStack(alignment: .center, spacing: 10) {
                        Image(systemName: item.icon)
                            .font(.system(size: 12.5, weight: .semibold))
                            .foregroundStyle(item.tint)
                            .frame(width: 24, height: 24)
                            .background(item.tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 7))
                        Text(item.text)
                            .font(.system(size: 12.5))
                            .foregroundStyle(.primary.opacity(0.88))
                            .lineLimit(1)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func visualCard(for step: OnboardingStep) -> some View {
        switch step {
        case .welcome:
            OnboardingWelcomeHero(panel: panel, onPair: onPair)
        case .menuBar:
            OnboardingMenuBarHero()
        case .entity3D:
            OnboardingEntity3DHero()
        case .chartsAndHistory:
            OnboardingChartsHistoryHero()
        case .preferences:
            OnboardingPreferencesHero()
        }
    }

    private func bottomBar(step: OnboardingStep, isLast: Bool, anim: Animation?) -> some View {
        HStack(spacing: 10) {
            if step.rawValue > 0 {
                Button("上一步") {
                    withAnimation(anim) { onboarding.move(by: -1) }
                }
                .buttonStyle(.bordered)
                .controlSize(.regular)
            } else {
                Text("键盘 ← / → 可切换步骤")
                    .font(.system(size: 11.5))
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 8)

            if isLast {
                Button("打开设置") {
                    onOpenSettings()
                }
                .buttonStyle(.bordered)
                .controlSize(.regular)

                Button("进入设备控制台") {
                    onOpenDashboard()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.regular)
            } else {
                Button("下一步") {
                    withAnimation(anim) { onboarding.move(by: 1) }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.regular)
            }
        }
    }
}

// MARK: - 各步骤实时微缩演示组件

private struct OnboardingWelcomeHero: View {
    @ObservedObject var panel: PanelModel
    let onPair: () -> Void

    var body: some View {
        let snap = panel.snapshot
        let paired = !panel.deviceAddress.isEmpty
        let activePorts = Set(snap.ports.filter { $0.enabled && $0.hasData && !$0.idle && $0.watts > 0.05 }.map(\.index))

        HStack(spacing: 24) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.accentColor.opacity(0.18), .clear],
                            center: .center,
                            startRadius: 12,
                            endRadius: 88
                        )
                    )
                    .frame(width: 170, height: 170)
                ChargerThumbnailView(activePorts: snap.connected ? activePorts : [1, 2], width: 102, height: 142)
            }
            .padding(.leading, 8)

            VStack(alignment: .leading, spacing: 11) {
                HStack(spacing: 8) {
                    Text(panel.device?.profile.displayName ?? "CUKTECH 10 Ultra")
                        .font(.system(size: 16, weight: .semibold))
                    ConnectionBadge(connected: snap.connected)
                }

                if snap.connected, let watts = snap.measuredTotalWatts {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(WattStyle.text(watts))
                            .font(.system(size: 28, weight: .semibold).monospacedDigit())
                        Text("正在实时监测本机输出")
                            .font(Theme.small)
                            .foregroundStyle(.secondary)
                    }
                } else if paired {
                    Text("已完成本地配对（\(panel.deviceAddress)），等待充电器蓝牙就绪")
                        .font(Theme.small)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    Text("尚未配对充电器。可现在通过小米云扫码写入本机密钥，或先浏览教程。")
                        .font(Theme.small)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Button {
                        onPair()
                    } label: {
                        Label("立即扫码配对", systemImage: "qrcode.viewfinder")
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                }

                MiniPortBayIndicator(ports: [
                    (1, snap.connected ? activePorts.contains(1) : true),
                    (2, snap.connected ? activePorts.contains(2) : true),
                    (3, snap.connected ? activePorts.contains(3) : false),
                    (4, snap.connected ? activePorts.contains(4) : false),
                ])
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 22)
    }
}

private struct OnboardingMenuBarHero: View {
    @ViewState private var pinnedPreview = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 12) {
            // 模拟顶部菜单栏条目
            HStack(spacing: 8) {
                HStack(spacing: 6) {
                    MiniPortBayIndicator(ports: [(1, true), (2, true), (3, false), (4, false)])
                    Text("32.0 W")
                        .font(.system(size: 12, weight: .semibold).monospacedDigit())
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(.background.opacity(0.85), in: RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.border, lineWidth: 1))

                Image(systemName: "arrow.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)

                Text("左键开浮窗 · 右键快捷菜单")
                    .font(.system(size: 11.5))
                    .foregroundStyle(.secondary)
            }

            // 模拟紧凑面板卡片
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    demoPortRow(index: 1, title: "C1", watts: "30.2 W", active: true)
                    demoPortRow(index: 2, title: "C2", watts: "1.8 W", active: true)
                    demoPortRow(index: 3, title: "C3", watts: "0.0 W", active: false)
                }
                .frame(width: 248)

                VStack(spacing: 8) {
                    Button {
                        withAnimation(reduceMotion ? nil : .spring(response: 0.28, dampingFraction: 0.72)) {
                            pinnedPreview.toggle()
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: pinnedPreview ? "pin.fill" : "pin")
                                .foregroundStyle(pinnedPreview ? Color.accentColor : .primary)
                                .rotationEffect(.degrees(pinnedPreview ? -18 : 0))
                            Text(pinnedPreview ? "已固定面板" : "点击体验固定")
                                .font(.system(size: 11.5, weight: .medium))
                        }
                        .padding(.horizontal, 11)
                        .padding(.vertical, 7)
                        .background(
                            (pinnedPreview ? Color.accentColor.opacity(0.14) : Color.primary.opacity(0.06)),
                            in: Capsule()
                        )
                    }
                    .buttonStyle(.plain)

                    Text("固定后点窗外不收起")
                        .font(.system(size: 10.5))
                        .foregroundStyle(.secondary)
                }
            }
            .padding(12)
            .background(.background.opacity(0.75), in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.border, lineWidth: 1))
        }
        .padding(.horizontal, 18)
    }

    private func demoPortRow(index: Int, title: String, watts: String, active: Bool) -> some View {
        let color = Theme.portColors[index - 1]
        return HStack(spacing: 8) {
            RealisticPortSocket(portIndex: index, active: active, color: color, scale: 0.65)
            Text(title)
                .font(.system(size: 12, weight: .semibold))
            Spacer()
            Text(watts)
                .font(.system(size: 12, weight: active ? .semibold : .regular).monospacedDigit())
                .foregroundStyle(active ? color : .secondary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(active ? color.opacity(0.08) : .clear, in: RoundedRectangle(cornerRadius: 6))
    }
}

private struct OnboardingEntity3DHero: View {
    @ViewState private var selectedPort = 1
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 18) {
            ChargerThumbnailView(activePorts: [1, 2], width: 84, height: 116)

            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 6) {
                    ForEach(1...4, id: \.self) { port in
                        let selected = selectedPort == port
                        let color = Theme.portColors[port - 1]
                        Button {
                            withAnimation(reduceMotion ? nil : .smooth(duration: 0.22, extraBounce: 0)) {
                                selectedPort = port
                            }
                        } label: {
                            HStack(spacing: 5) {
                                RealisticPortSocket(portIndex: port, active: port <= 2, color: color, scale: 0.56)
                                Text(PortData.portName(port))
                                    .font(.system(size: 11.5, weight: selected ? .semibold : .medium))
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .background(selected ? color.opacity(0.14) : Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 8))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(selected ? color.opacity(0.55) : Color.clear, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }

                LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                    gestureBadge("hand.draw.fill", "拖动旋转 · 双击机身复位")
                    gestureBadge("powerplug.portrait", "点击插脚展开 / 收纳")
                    gestureBadge("rotate.right", "触控键轻点翻页 / 长按旋屏")
                    gestureBadge("slider.horizontal.3", "模式卡片切换与单口开关")
                }
            }
        }
        .padding(.horizontal, 18)
    }

    private func gestureBadge(_ icon: String, _ text: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 11))
                .foregroundStyle(Color.accentColor)
                .frame(width: 16)
            Text(text)
                .font(.system(size: 11.5))
                .foregroundStyle(.primary.opacity(0.86))
                .lineLimit(1)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 6)
        .background(.background.opacity(0.65), in: RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.border, lineWidth: 1))
    }
}

private struct OnboardingChartsHistoryHero: View {
    private struct DemoSlice: Identifiable {
        let id: String
        let value: Double
        let color: Color
    }

    private struct DemoPoint: Identifiable {
        let id: Int
        let watts: Double
    }

    private let slices = [
        DemoSlice(id: "C1", value: 44.2, color: Theme.portColors[0]),
        DemoSlice(id: "C2", value: 25.8, color: Theme.portColors[1]),
        DemoSlice(id: "余量", value: 50.0, color: Color.primary.opacity(0.08)),
    ]

    private let points: [DemoPoint] = [
        DemoPoint(id: 0, watts: 18),
        DemoPoint(id: 1, watts: 42),
        DemoPoint(id: 2, watts: 66),
        DemoPoint(id: 3, watts: 61),
        DemoPoint(id: 4, watts: 48),
        DemoPoint(id: 5, watts: 32),
    ]

    var body: some View {
        HStack(spacing: 14) {
            // 左卡：实时负荷与曲线缩略
            HStack(spacing: 12) {
                Chart(slices) { slice in
                    SectorMark(angle: .value("W", slice.value), innerRadius: .ratio(0.66), angularInset: 1.5)
                        .cornerRadius(3)
                        .foregroundStyle(slice.color)
                }
                .chartLegend(.hidden)
                .frame(width: 78, height: 78)
                .overlay {
                    Text("58%")
                        .font(.system(size: 13, weight: .semibold).monospacedDigit())
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("负荷占比与趋势包络")
                        .font(.system(size: 11.5, weight: .semibold))
                    Chart(points) { pt in
                        AreaMark(x: .value("T", pt.id), y: .value("W", pt.watts))
                            .interpolationMethod(.monotone)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Theme.portColors[0].opacity(0.28), .clear],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                        LineMark(x: .value("T", pt.id), y: .value("W", pt.watts))
                            .interpolationMethod(.monotone)
                            .foregroundStyle(Theme.portColors[0])
                            .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round))
                    }
                    .chartXAxis(.hidden)
                    .chartYAxis(.hidden)
                    .frame(height: 54)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, maxHeight: 152)
            .background(.background.opacity(0.75), in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.border, lineWidth: 1))

            // 右卡：侧栏历史记录缩略
            VStack(alignment: .leading, spacing: 7) {
                HStack(spacing: 6) {
                    Label("历史记录", systemImage: "clock.arrow.circlepath")
                        .font(.system(size: 11.5, weight: .semibold))
                    Spacer()
                    Image(systemName: "trash")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
                demoArchiveRow(time: "05:28:57–05:35:47", energy: "4.92 Wh", auto: true, selected: true)
                demoArchiveRow(time: "05:17:41–05:28:57", energy: "8.19 Wh", auto: false, selected: false)
                Text("管理模式两步删 / 列表左滑删")
                    .font(.system(size: 10.5))
                    .foregroundStyle(.secondary)
            }
            .padding(12)
            .frame(width: 244, height: 152)
            .background(.background.opacity(0.75), in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.border, lineWidth: 1))
        }
        .padding(.horizontal, 18)
    }

    private func demoArchiveRow(time: String, energy: String, auto: Bool, selected: Bool) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(time)
                .font(.system(size: 11, weight: .semibold).monospacedDigit())
            HStack(spacing: 5) {
                Text(energy)
                    .font(.system(size: 10.5).monospacedDigit())
                    .foregroundStyle(selected ? .white.opacity(0.9) : .secondary)
                if auto {
                    Text("自动")
                        .font(.system(size: 9.5, weight: .medium))
                        .padding(.horizontal, 4)
                        .padding(.vertical, 1)
                        .background(selected ? Color.white.opacity(0.22) : Theme.cardOn, in: Capsule())
                }
                Spacer(minLength: 0)
                MiniPortBayIndicator(ports: [(1, true), (2, true), (3, false), (4, false)], isSelected: selected)
            }
        }
        .foregroundStyle(selected ? .white : .primary)
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(selected ? Color.accentColor : Theme.card, in: RoundedRectangle(cornerRadius: 8))
    }
}

private struct OnboardingPreferencesHero: View {
    var body: some View {
        let styles = Array(CablePresets.usbC.prefix(3))
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 7) {
                Label("四口线材样式", systemImage: "cable.connector")
                    .font(.system(size: 11.5, weight: .semibold))
                ForEach(Array(styles.enumerated()), id: \.element.id) { idx, item in
                    let tint = Color(red: item.tintRGB.0, green: item.tintRGB.1, blue: item.tintRGB.2)
                    HStack(spacing: 7) {
                        RealisticPortSocket(portIndex: idx + 1, active: true, color: tint, scale: 0.56)
                        Text(PortData.portName(idx + 1))
                            .font(.system(size: 11, weight: .semibold))
                        Text(item.material)
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                        Spacer(minLength: 0)
                        Text(item.spec)
                            .font(.system(size: 10.5, weight: .medium).monospacedDigit())
                            .foregroundStyle(tint)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 1.5)
                            .background(tint.opacity(0.12), in: Capsule())
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Theme.card, in: RoundedRectangle(cornerRadius: 7))
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, maxHeight: 156)
            .background(.background.opacity(0.75), in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.border, lineWidth: 1))

            VStack(alignment: .leading, spacing: 8) {
                Label("定时与通知同步", systemImage: "bell.badge.fill")
                    .font(.system(size: 11.5, weight: .semibold))
                featurePill("timer", .orange, "本机定时 & 硬件倒计时")
                featurePill("bell.and.waves.left.and.right.fill", .pink, "低功率 / 起停 / 断连通知")
                featurePill("arrow.down.circle.fill", .indigo, "GitHub Release 更新提醒")
            }
            .padding(12)
            .frame(width: 244, height: 156)
            .background(.background.opacity(0.75), in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.border, lineWidth: 1))
        }
        .padding(.horizontal, 18)
    }

    private func featurePill(_ icon: String, _ tint: Color, _ text: String) -> some View {
        HStack(spacing: 7) {
            Image(systemName: icon)
                .font(.system(size: 11))
                .foregroundStyle(tint)
                .frame(width: 16)
            Text(text)
                .font(.system(size: 11.5))
                .lineLimit(1)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 6)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 8))
    }
}

// MARK: - 原生窗口宿主与控制器

private final class OnboardingHostWindow: NSWindow {
    var onMoveStep: ((Int) -> Void)?
    var onSkip: (() -> Void)?

    override func keyDown(with event: NSEvent) {
        switch event.keyCode {
        case 123: onMoveStep?(-1)
        case 124: onMoveStep?(1)
        case 53: onSkip?()
        default: super.keyDown(with: event)
        }
    }

    override func cancelOperation(_ sender: Any?) {
        onSkip?()
    }
}

@MainActor
final class OnboardingController: NSObject, NSWindowDelegate {
    static let shared = OnboardingController()

    private var window: OnboardingHostWindow?
    private var hosting: NSHostingView<OnboardingView>?
    private let onboarding = OnboardingModel()
    private var finishHandler: (() -> Void)?
    private var hasFinished = false

    func show(model: PanelModel,
              onPair: @escaping () -> Void,
              onOpenDashboard: @escaping () -> Void,
              onOpenSettings: @escaping () -> Void,
              onFinish: @escaping () -> Void) {
        finishHandler = onFinish
        hasFinished = false
        onboarding.isForward = true
        onboarding.step = .welcome

        if let existing = window {
            existing.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let view = OnboardingView(
            onboarding: onboarding,
            panel: model,
            onSkip: { [weak self] in self?.dismiss(then: {}) },
            onPair: { [weak self] in self?.dismiss(then: onPair) },
            onOpenDashboard: { [weak self] in self?.dismiss(then: onOpenDashboard) },
            onOpenSettings: { [weak self] in self?.dismiss(then: onOpenSettings) }
        )
        let host = NSHostingView(rootView: view)
        host.frame = NSRect(x: 0, y: 0, width: 680, height: 520)

        let win = OnboardingHostWindow(
            contentRect: NSRect(x: 0, y: 0, width: 680, height: 520),
            styleMask: [.titled, .closable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        win.title = "\(BuildInfo.appName) · 新手引导"
        win.titleVisibility = .hidden
        win.titlebarAppearsTransparent = true
        win.isMovableByWindowBackground = true
        win.isReleasedWhenClosed = false
        win.collectionBehavior = [.moveToActiveSpace]
        win.delegate = self
        win.contentView = host
        win.onMoveStep = { [weak self] delta in
            guard let self else { return }
            let reduceMotion = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
            withAnimation(reduceMotion ? nil : .smooth(duration: 0.28, extraBounce: 0)) {
                self.onboarding.move(by: delta)
            }
        }
        win.onSkip = { [weak self] in
            self?.dismiss(then: {})
        }

        hosting = host
        window = win
        win.center()
        win.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    static func closeAll() {
        shared.window?.close()
    }

    private func dismiss(then action: @escaping () -> Void) {
        markFinished()
        window?.close()
        action()
    }

    private func markFinished() {
        guard !hasFinished else { return }
        hasFinished = true
        let handler = finishHandler
        finishHandler = nil
        handler?()
    }

    func windowWillClose(_ notification: Notification) {
        guard let closing = notification.object as? NSWindow, window === closing else { return }
        markFinished()
        closing.delegate = nil
        closing.contentView = nil
        window = nil
        hosting = nil
    }
}
#endif
