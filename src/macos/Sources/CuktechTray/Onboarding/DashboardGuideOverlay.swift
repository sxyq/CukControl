#if os(macOS)
import AppKit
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
            "此处管理四口采集历史与自动摘要（点击列表右上角管理图标或左滑可删除报告），底部支持多设备切换及「设备设置」。"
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

/// 参考 cockpit-tools placement.ts 的避让规则，确保浮窗气泡不遮挡高亮控件且不超出可视区域。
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

private struct SpotlightBackdropShape: Shape {
    var cutoutRect: CGRect
    var hasCutout: Bool
    var cornerRadius: CGFloat

    var animatableData: AnimatablePair<AnimatablePair<CGFloat, CGFloat>, AnimatablePair<CGFloat, CGFloat>> {
        get {
            AnimatablePair(
                AnimatablePair(cutoutRect.origin.x, cutoutRect.origin.y),
                AnimatablePair(cutoutRect.size.width, cutoutRect.size.height)
            )
        }
        set {
            cutoutRect = CGRect(
                x: newValue.first.first,
                y: newValue.first.second,
                width: max(0, newValue.second.first),
                height: max(0, newValue.second.second)
            )
        }
    }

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
    @ViewState private var bubbleSize = CGSize(width: 344, height: 176)
    @ViewState private var keyMonitor: Any?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let spotlightAnim: Animation? = reduceMotion ? nil : .smooth(duration: 0.34, extraBounce: 0)
        let lastIndex = DashboardGuideStep.allCases.count - 1

        GeometryReader { proxy in
            let viewport = proxy.size
            let rawRect = anchors[step.target].map { proxy[$0] }
            let paddedRect: CGRect = {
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
            let hasCutout = paddedRect.width > 2 && paddedRect.height > 2
            let bubbleCenter = placeDashboardGuideBubble(
                targetRect: hasCutout ? paddedRect : nil,
                target: step.target,
                bubbleSize: bubbleSize,
                viewportSize: viewport
            )

            ZStack {
                SpotlightBackdropShape(cutoutRect: paddedRect, hasCutout: hasCutout, cornerRadius: 12)
                    .fill(Color.black.opacity(0.62), style: FillStyle(eoFill: true))
                    .contentShape(Rectangle())
                    .onTapGesture {} // 引导开启时拦截底层误点击

                if hasCutout {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.accentColor, lineWidth: 2)
                        .shadow(color: Color.accentColor.opacity(0.45), radius: 8)
                        .frame(width: paddedRect.width, height: paddedRect.height)
                        .position(x: paddedRect.midX, y: paddedRect.midY)
                        .allowsHitTesting(false)
                }

                guideBubble(lastIndex: lastIndex, anim: spotlightAnim)
                    .frame(width: min(344, max(240, viewport.width - 28)))
                    .onGeometryChange(for: CGSize.self) { $0.size } action: { size in
                        if size.width > 10, size.height > 10 { bubbleSize = size }
                    }
                    .position(bubbleCenter)
            }
            .animation(spotlightAnim, value: step)
            .animation(spotlightAnim, value: paddedRect)
        }
        .onAppear(perform: installKeyMonitor)
        .onDisappear(perform: removeKeyMonitor)
    }

    private func guideBubble(lastIndex: Int, anim: Animation?) -> some View {
        let isFirst = step.rawValue == 0
        let isLast = step.rawValue == lastIndex

        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Text(step.title)
                    .font(.system(size: 15, weight: .semibold))
                Spacer(minLength: 4)
                Text("\(step.rawValue + 1) / \(DashboardGuideStep.allCases.count)")
                    .font(.system(size: 12, weight: .semibold).monospacedDigit())
                    .foregroundStyle(Color.accentColor)
                Button(action: onFinish) {
                    Image(systemName: "xmark")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .frame(width: 24, height: 24)
                        .background(Color.primary.opacity(0.06), in: Circle())
                }
                .buttonStyle(.plain)
                .help("关闭新手引导")
                .accessibilityLabel("关闭新手引导")
            }

            Text(step.message)
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
                .lineSpacing(3)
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

            HStack(spacing: 8) {
                if !isLast {
                    Button("跳过引导") {
                        onFinish()
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 4)
                    .contentShape(Rectangle())
                }

                Spacer(minLength: 4)

                if !isFirst {
                    Button("上一步") {
                        moveStep(by: -1, anim: anim)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }

                Button(isLast ? "完成引导" : "下一步") {
                    if isLast {
                        onFinish()
                    } else {
                        moveStep(by: 1, anim: anim)
                    }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
            }
            .padding(.top, 2)
        }
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.white.opacity(0.22), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.32), radius: 22, y: 10)
        .font(Theme.small)
    }

    private func moveStep(by delta: Int, anim: Animation?) {
        let nextRaw = step.rawValue + delta
        guard let next = DashboardGuideStep(rawValue: nextRaw) else { return }
        withAnimation(anim) {
            step = next
        }
    }

    private func installKeyMonitor() {
        removeKeyMonitor()
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            let reduce = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
            let anim: Animation? = reduce ? nil : .smooth(duration: 0.34, extraBounce: 0)
            switch event.keyCode {
            case 123: // Left arrow
                moveStep(by: -1, anim: anim)
                return nil
            case 124: // Right arrow
                if step.rawValue == DashboardGuideStep.allCases.count - 1 {
                    onFinish()
                } else {
                    moveStep(by: 1, anim: anim)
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
