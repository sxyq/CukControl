#if os(macOS)
import AppKit
import QuartzCore
import SwiftUI

enum DashboardGuideTarget: String, Hashable, CaseIterable {
    case totalPower
    case modeAndPreview
    case entity3D
    case portInspector
    case trendChart
    case sidebar
}

enum DashboardGuideStep: Int, CaseIterable, Identifiable {
    case totalPower = 0
    case modeAndPreview
    case entity3D
    case portInspector
    case trendChart
    case sidebarAndSettings

    var id: Int { rawValue }

    var target: DashboardGuideTarget {
        switch self {
        case .totalPower: .totalPower
        case .modeAndPreview: .modeAndPreview
        case .entity3D: .entity3D
        case .portInspector: .portInspector
        case .trendChart: .trendChart
        case .sidebarAndSettings: .sidebar
        }
    }

    var iconName: String {
        switch self {
        case .totalPower: "bolt.fill"
        case .modeAndPreview: "slider.horizontal.3"
        case .entity3D: "cube.transparent"
        case .portInspector: "cable.connector"
        case .trendChart: "chart.xyaxis.line"
        case .sidebarAndSettings: "clock.arrow.circlepath"
        }
    }

    var title: String {
        switch self {
        case .totalPower: "整机实时功率"
        case .modeAndPreview: "充电模式与 3D 预览"
        case .entity3D: "3D 实体与端口选择"
        case .portInspector: "单口详情与供电控制"
        case .trendChart: "实时输出趋势与洞察"
        case .sidebarAndSettings: "历史归档与设备设置"
        }
    }

    var message: String {
        switch self {
        case .totalPower:
            "汇总显示 C1 / C2 / C3 / A 的当前整机总输出及活跃端口。你也可以随时点击顶部菜单栏图标展开快捷面板。"
        case .modeAndPreview:
            "点击右侧模式入口可切换标准、笔记本、手机或智能充电模式；点击「展开预览」可将 3D 机身全屏放大查看。"
        case .entity3D:
            "支持左键拖动自由旋转、双击机身复位、点击插脚展开收纳、轻点触摸键翻页及长按旋屏；点击接口或卡片可切换选中端口。"
        case .portInspector:
            "集中展示所选端口的实时功率、电压、电流、协商协议与最近应答时间，底部开关可直接控制真实端口通断电。"
        case .trendChart:
            "支持按功率、电压、电流、综合与累计 Wh / mAh 切换曲线并拖选看区；下方卡片同步展示 120 W 额定负载占比与累计能耗。"
        case .sidebarAndSettings:
            "「历史记录」自动按充电分段留存全部四口报告，支持重命名、相邻合并、对比、左滑与右上角管理删除；底部支持多设备切换及「设备设置」。"
        }
    }
}

struct DashboardGuideAnchorKey: PreferenceKey {
    static var defaultValue: [DashboardGuideTarget: Anchor<CGRect>] { [:] }
    static func reduce(value: inout [DashboardGuideTarget: Anchor<CGRect>],
                       nextValue: () -> [DashboardGuideTarget: Anchor<CGRect>]) {
        value.merge(nextValue(), uniquingKeysWith: { $1 })
    }
}

/// 保证引导气泡不遮挡高亮控件且不超出可视区域。
private func placeDashboardGuideBubble(targetRect: CGRect?,
                                       target: DashboardGuideTarget,
                                       bubbleSize: CGSize,
                                       viewportSize: CGSize) -> CGPoint {
    let margin: CGFloat = 14
    let gap: CGFloat = 16
    let halfW = bubbleSize.width / 2
    let halfH = bubbleSize.height / 2

    func clampCenter(_ center: CGPoint) -> CGPoint {
        let minX = margin + halfW
        let maxX = max(minX, viewportSize.width - margin - halfW)
        let minY = margin + halfH
        let maxY = max(minY, viewportSize.height - margin - halfH)
        return CGPoint(
            x: min(max(center.x, minX), maxX),
            y: min(max(center.y, minY), maxY)
        )
    }

    guard let rect = targetRect, rect.width > 1, rect.height > 1 else {
        return clampCenter(CGPoint(x: viewportSize.width / 2, y: viewportSize.height / 2))
    }

    if target == .sidebar {
        let rightSpace = viewportSize.width - rect.maxX - gap - margin
        if rightSpace >= bubbleSize.width {
            return clampCenter(CGPoint(x: rect.maxX + gap + halfW, y: max(rect.midY, viewportSize.height * 0.42)))
        }
    }

    if target == .entity3D || target == .portInspector {
        let leftSpace = rect.minX - gap - margin
        let rightSpace = viewportSize.width - rect.maxX - gap - margin
        let belowSpace = viewportSize.height - rect.maxY - gap - margin
        let aboveSpace = rect.minY - gap - margin
        if target == .portInspector && leftSpace >= bubbleSize.width {
            return clampCenter(CGPoint(x: rect.minX - gap - halfW, y: rect.midY))
        }
        if target == .entity3D && rightSpace >= bubbleSize.width {
            return clampCenter(CGPoint(x: rect.maxX + gap + halfW, y: rect.midY))
        }
        if belowSpace >= bubbleSize.height {
            return clampCenter(CGPoint(x: rect.midX, y: rect.maxY + gap + halfH))
        }
        if aboveSpace >= bubbleSize.height {
            return clampCenter(CGPoint(x: rect.midX, y: rect.minY - gap - halfH))
        }
    }

    let belowSpace = viewportSize.height - rect.maxY - gap - margin
    let aboveSpace = rect.minY - gap - margin
    let putAbove = bubbleSize.height > belowSpace && aboveSpace > belowSpace
    let desiredY = putAbove ? (rect.minY - gap - halfH) : (rect.maxY + gap + halfH)
    return clampCenter(CGPoint(x: rect.midX, y: desiredY))
}

private final class GuideMotionClock: ObservableObject {
    @Published private(set) var animating = false

    private var initialized = false
    private var lastStep: DashboardGuideStep?
    private var fromCutout: CGRect = .zero
    private var targetCutout: CGRect = .zero
    private var currentCutout: CGRect = .zero
    private var fromCenter: CGPoint = .zero
    private var targetCenter: CGPoint = .zero
    private var currentCenter: CGPoint = .zero
    private var startTime: CFTimeInterval = 0
    private let duration: Double = 0.34
    private var isRunning = false

    func updateTargets(step: DashboardGuideStep, cutout: CGRect, center: CGPoint) {
        if !initialized {
            initialized = true
            lastStep = step
            fromCutout = cutout
            targetCutout = cutout
            currentCutout = cutout
            fromCenter = center
            targetCenter = center
            currentCenter = center
            return
        }

        let stepChanged = lastStep != step
        let geometryChanged = abs(targetCutout.minX - cutout.minX) > 1
            || abs(targetCutout.minY - cutout.minY) > 1
            || abs(targetCutout.width - cutout.width) > 1
            || abs(targetCutout.height - cutout.height) > 1
            || abs(targetCenter.x - center.x) > 1
            || abs(targetCenter.y - center.y) > 1

        guard stepChanged || geometryChanged else { return }

        if stepChanged {
            lastStep = step
            fromCutout = currentCutout
            targetCutout = cutout
            fromCenter = currentCenter
            targetCenter = center
            startTime = CACurrentMediaTime()
            isRunning = true
            if !animating {
                DispatchQueue.main.async { [weak self] in
                    self?.animating = true
                }
            }
        } else {
            targetCutout = cutout
            targetCenter = center
            if !isRunning {
                currentCutout = cutout
                currentCenter = center
            }
        }
    }

    func sample(at now: CFTimeInterval) -> (cutout: CGRect, center: CGPoint) {
        guard isRunning else {
            return (currentCutout, currentCenter)
        }
        let elapsed = max(0, now - startTime)
        let rawT = min(1.0, elapsed / duration)
        let eased = CGFloat(1.0 - pow(1.0 - rawT, 3.0))

        func lerp(_ a: CGFloat, _ b: CGFloat) -> CGFloat {
            a + (b - a) * eased
        }

        let cutout = CGRect(
            x: lerp(fromCutout.origin.x, targetCutout.origin.x),
            y: lerp(fromCutout.origin.y, targetCutout.origin.y),
            width: max(0, lerp(fromCutout.size.width, targetCutout.size.width)),
            height: max(0, lerp(fromCutout.size.height, targetCutout.size.height))
        )
        let center = CGPoint(
            x: lerp(fromCenter.x, targetCenter.x),
            y: lerp(fromCenter.y, targetCenter.y)
        )
        currentCutout = cutout
        currentCenter = center

        if rawT >= 1.0 {
            isRunning = false
            currentCutout = targetCutout
            currentCenter = targetCenter
            DispatchQueue.main.async { [weak self] in
                guard let self, !self.isRunning else { return }
                self.animating = false
            }
            return (targetCutout, targetCenter)
        }
        return (cutout, center)
    }
}

private struct SpotlightBackdropShape: Shape {
    let cutoutRect: CGRect
    let hasCutout: Bool
    let cornerRadius: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        // 向上扩展 80pt 覆盖 fullSizeContentView 透明标题栏区域，确保整窗无接缝变暗。
        path.addRect(CGRect(x: rect.minX - 20, y: rect.minY - 80, width: rect.width + 40, height: rect.height + 100))
        if hasCutout, cutoutRect.width > 1, cutoutRect.height > 1 {
            path.addRoundedRect(in: cutoutRect, cornerSize: CGSize(width: cornerRadius, height: cornerRadius), style: .continuous)
        }
        return path
    }
}

struct DashboardGuideOverlay: View {
    @ObservedObject var model: PanelModel
    @Binding var step: DashboardGuideStep
    let anchors: [DashboardGuideTarget: Anchor<CGRect>]
    let onFinish: () -> Void
    @StateObject private var motion = GuideMotionClock()
    @ViewState private var bubbleSize = CGSize(width: 344, height: 184)
    @ViewState private var keyMonitor: Any?

    var body: some View {
        let lastIndex = DashboardGuideStep.allCases.count - 1

        GeometryReader { proxy in
            let viewport = proxy.size
            let rawRect = anchors[step.target].map { proxy[$0] }
            let targetCutout: CGRect = {
                guard let rawRect, rawRect.width > 1, rawRect.height > 1 else {
                    return CGRect(x: viewport.width / 2, y: viewport.height / 2, width: 0, height: 0)
                }
                let inset = rawRect.insetBy(dx: -7, dy: -7)
                return CGRect(
                    x: max(4, inset.minX),
                    y: max(4, inset.minY),
                    width: min(max(0, viewport.width - 8 - max(4, inset.minX)), inset.width),
                    height: min(max(0, viewport.height - 8 - max(4, inset.minY)), inset.height)
                )
            }()
            let hasTargetCutout = targetCutout.width > 2 && targetCutout.height > 2
            let targetCenter = placeDashboardGuideBubble(
                targetRect: hasTargetCutout ? targetCutout : nil,
                target: step.target,
                bubbleSize: bubbleSize,
                viewportSize: viewport
            )

            let _ = motion.updateTargets(step: step, cutout: targetCutout, center: targetCenter)

            TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: !motion.animating)) { _ in
                let frame = motion.sample(at: CACurrentMediaTime())
                let hasCutout = frame.cutout.width > 2 && frame.cutout.height > 2

                ZStack {
                    SpotlightBackdropShape(cutoutRect: frame.cutout, hasCutout: hasCutout, cornerRadius: 14)
                        .fill(Color.black.opacity(0.62), style: FillStyle(eoFill: true))
                        .contentShape(Rectangle())
                        .onTapGesture {} // 引导开启时拦截底层误点击

                    if hasCutout {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(Color.accentColor, lineWidth: 2)
                            .shadow(color: Color.accentColor.opacity(0.45), radius: 8)
                            .frame(width: frame.cutout.width, height: frame.cutout.height)
                            .position(x: frame.cutout.midX, y: frame.cutout.midY)
                            .allowsHitTesting(false)
                    }

                    guideBubble(lastIndex: lastIndex)
                        .frame(width: min(344, max(240, viewport.width - 28)))
                        .onGeometryChange(for: CGSize.self) { $0.size } action: { size in
                            if size.width > 10, size.height > 10 { bubbleSize = size }
                        }
                        .position(frame.center)
                }
            }
        }
        .onAppear(perform: installKeyMonitor)
        .onDisappear(perform: removeKeyMonitor)
    }

    private func guideBubble(lastIndex: Int) -> some View {
        let isFirst = step.rawValue == 0
        let isLast = step.rawValue == lastIndex
        let total = DashboardGuideStep.allCases.count

        return VStack(alignment: .leading, spacing: 11) {
            HStack(spacing: 8) {
                Image(systemName: step.iconName)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color.accentColor)
                    .frame(width: 24, height: 24)
                    .background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 7))

                Text(step.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                Spacer(minLength: 4)

                Text("\(step.rawValue + 1) / \(total)")
                    .font(.system(size: 11.5, weight: .semibold).monospacedDigit())
                    .foregroundStyle(Color.accentColor)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2.5)
                    .background(Color.accentColor.opacity(0.10), in: Capsule())

                Button(action: onFinish) {
                    Image(systemName: "xmark")
                        .font(.system(size: 10.5, weight: .semibold))
                        .foregroundStyle(.primary.opacity(0.68))
                        .frame(width: 24, height: 24)
                        .background(Color.primary.opacity(0.08), in: Circle())
                }
                .buttonStyle(.plain)
                .help("关闭新手引导")
                .accessibilityLabel("关闭新手引导")
            }

            HStack(spacing: 4) {
                ForEach(0..<total, id: \.self) { index in
                    Capsule()
                        .fill(index <= step.rawValue ? Color.accentColor : Color.primary.opacity(0.16))
                        .frame(height: 3)
                }
            }

            Text(step.message)
                .font(.system(size: 13))
                .foregroundStyle(.primary.opacity(0.84))
                .lineSpacing(3.5)
                .fixedSize(horizontal: false, vertical: true)

            if isFirst && model.deviceAddress.isEmpty {
                Button {
                    onFinish()
                    model.onPair?()
                } label: {
                    Label("去扫码配对设备", systemImage: "qrcode.viewfinder")
                        .font(.system(size: 12, weight: .medium))
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }

            Divider().opacity(0.75)

            HStack(spacing: 8) {
                if !isLast {
                    Button("跳过引导") {
                        onFinish()
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.primary.opacity(0.68))
                    .padding(.vertical, 4)
                    .contentShape(Rectangle())
                }

                Spacer(minLength: 4)

                if !isFirst {
                    Button("上一步") {
                        moveStep(by: -1)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                    .fixedSize()
                }

                Button(isLast ? "完成引导" : "下一步") {
                    if isLast {
                        onFinish()
                    } else {
                        moveStep(by: 1)
                    }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
                .fixedSize()
            }
        }
        .padding(16)
        .background(Color(nsColor: .windowBackgroundColor).opacity(0.95), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.14), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.32), radius: 22, x: 0, y: 10)
        .shadow(color: .black.opacity(0.10), radius: 4, x: 0, y: 1)
        .font(Theme.small)
    }

    private func moveStep(by delta: Int) {
        let nextRaw = step.rawValue + delta
        guard let next = DashboardGuideStep(rawValue: nextRaw) else { return }
        step = next
    }

    private func installKeyMonitor() {
        removeKeyMonitor()
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            switch event.keyCode {
            case 123: // Left arrow
                moveStep(by: -1)
                return nil
            case 124: // Right arrow
                if step.rawValue == DashboardGuideStep.allCases.count - 1 {
                    onFinish()
                } else {
                    moveStep(by: 1)
                }
                return nil
            case 53: // Esc
                onFinish()
                return nil
            default:
                return event
            }
        }
    }

    private func removeKeyMonitor() {
        if let keyMonitor {
            NSEvent.removeMonitor(keyMonitor)
            self.keyMonitor = nil
        }
    }
}
#endif
