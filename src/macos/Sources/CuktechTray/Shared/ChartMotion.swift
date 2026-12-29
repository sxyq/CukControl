#if os(macOS)
import SwiftUI

private struct HorizontalRevealMaskShape: Shape, Animatable {
    var progress: CGFloat

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let clamped = max(0.001, min(1, progress))
        let revealRect = CGRect(
            x: rect.minX,
            y: rect.minY - 8,
            width: rect.width * clamped,
            height: rect.height + 16
        )
        return Path(revealRect)
    }
}

private struct VerticalRevealMaskShape: Shape, Animatable {
    var progress: CGFloat

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let clamped = max(0.001, min(1, progress))
        let visibleHeight = rect.height * clamped
        let revealRect = CGRect(
            x: rect.minX - 6,
            y: rect.maxY - visibleHeight,
            width: rect.width + 12,
            height: visibleHeight + 8
        )
        return Path(revealRect)
    }
}

private enum ChartRevealDirection {
    case horizontal
    case vertical
}

private struct UnifiedChartRevealModifier<Trigger: Equatable>: ViewModifier {
    let direction: ChartRevealDirection
    let trigger: Trigger
    let duration: Double
    let delay: Double
    let revealOnAppear: Bool
    @ViewState private var progress: CGFloat
    @ViewState private var revealTask: Task<Void, Never>?

    init(direction: ChartRevealDirection, trigger: Trigger, duration: Double, delay: Double, revealOnAppear: Bool) {
        self.direction = direction
        self.trigger = trigger
        self.duration = duration
        self.delay = delay
        self.revealOnAppear = revealOnAppear
        _progress = ViewState(initialValue: revealOnAppear ? 0 : 1)
    }

    @ViewBuilder
    func body(content: Content) -> some View {
        let clamped = max(0, min(1, progress))
        let base = content.opacity(Double(0.28 + 0.72 * clamped))

        switch direction {
        case .horizontal:
            base
                .mask { HorizontalRevealMaskShape(progress: progress) }
                .onAppear {
                    guard revealOnAppear else { return }
                    startReveal()
                }
                .onChange(of: trigger) { _, _ in
                    startReveal()
                }
                .onDisappear {
                    revealTask?.cancel()
                    revealTask = nil
                }
        case .vertical:
            base
                .mask { VerticalRevealMaskShape(progress: progress) }
                .onAppear {
                    guard revealOnAppear else { return }
                    startReveal()
                }
                .onChange(of: trigger) { _, _ in
                    startReveal()
                }
                .onDisappear {
                    revealTask?.cancel()
                    revealTask = nil
                }
        }
    }

    private func startReveal() {
        revealTask?.cancel()
        revealTask = nil

        var instant = Transaction()
        instant.disablesAnimations = true
        withTransaction(instant) {
            progress = 0.001
        }

        let delayMs = max(16, Int((delay * 1000).rounded()))
        revealTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(delayMs))
            guard !Task.isCancelled else { return }
            withAnimation(AppleMotion.chartReveal(duration: duration)) {
                progress = 1
            }
        }
    }
}

/// 悬停准星上的端口数据高亮点，渲染于平滑覆盖层内避免图表原生标注闪跳与压字。
struct ChartHoverDot: Identifiable, Equatable {
    let id: Int
    let y: CGFloat
    let color: Color
}

/// 图表悬停准星与节点高亮：进出场渐隐、横向平滑跟随，彻底替代 Swift Charts 原生 `RuleMark`。
struct ChartHoverLineView: View {
    let isActive: Bool
    let cursorX: CGFloat
    let plotRect: CGRect
    let dots: [ChartHoverDot]

    var body: some View {
        let clampedX = min(max(cursorX, plotRect.minX), plotRect.maxX)

        ZStack {
            Path { path in
                path.move(to: CGPoint(x: clampedX, y: plotRect.minY))
                path.addLine(to: CGPoint(x: clampedX, y: plotRect.maxY))
            }
            .stroke(Color.secondary.opacity(0.42), style: StrokeStyle(lineWidth: 1, dash: [3, 4]))

            ForEach(dots) { dot in
                let clampedY = min(max(dot.y, plotRect.minY), plotRect.maxY)
                Circle()
                    .fill(dot.color)
                    .frame(width: 7.5, height: 7.5)
                    .overlay(Circle().stroke(Color(nsColor: .windowBackgroundColor), lineWidth: 1.5))
                    .shadow(color: dot.color.opacity(0.35), radius: 2.5)
                    .position(x: clampedX, y: clampedY)
            }
        }
        .opacity(isActive && plotRect.width > 1 ? 1 : 0)
        .animation(.interactiveSpring(response: 0.16, dampingFraction: 0.88), value: clampedX)
        .animation(.interactiveSpring(response: 0.16, dampingFraction: 0.88), value: dots)
        .animation(.smooth(duration: 0.18, extraBounce: 0), value: isActive)
        .allowsHitTesting(false)
    }
}

/// 悬浮读数卡片容器：始终位于图表最上层（zIndex 5），自动限位在 `plotRect` 内不裁边、渐显平滑跟手。
struct ChartFloatingTooltipContainer<Content: View>: View {
    let isActive: Bool
    let cursorX: CGFloat
    let plotRect: CGRect
    @ViewBuilder let content: () -> Content

    @ViewState private var tipSize = CGSize(width: 150, height: 72)

    var body: some View {
        let margin: CGFloat = 8
        let halfW = tipSize.width * 0.5
        let minCenterX = plotRect.minX + margin + halfW
        let maxCenterX = max(minCenterX, plotRect.maxX - margin - halfW)
        let targetX = min(max(cursorX, minCenterX), maxCenterX)
        let targetY = plotRect.minY + margin + tipSize.height * 0.5

        content()
            .fixedSize()
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.28), lineWidth: 0.8)
            )
            .shadow(color: .black.opacity(0.14), radius: 8, y: 3)
            .materialActiveAppearance(.active)
            .onGeometryChange(for: CGSize.self) { $0.size } action: { size in
                if size.width > 1, abs(tipSize.width - size.width) > 1 || abs(tipSize.height - size.height) > 1 {
                    tipSize = size
                }
            }
            .position(x: targetX, y: targetY)
            .scaleEffect(isActive ? 1.0 : 0.94)
            .offset(y: isActive ? 0 : -6)
            .opacity(isActive && plotRect.width > 1 ? 1 : 0)
            .animation(.interactiveSpring(response: 0.17, dampingFraction: 0.86), value: targetX)
            .animation(.smooth(duration: 0.18, extraBounce: 0), value: isActive)
            .allowsHitTesting(false)
            .zIndex(5)
    }
}

extension View {
    /// 当指标、模式、端口过滤或时间范围切换时，为曲线图提供统一的从左到右逐帧揭幕动画（作用于外层 `Chart`）。
    func chartCurveReveal<Trigger: Equatable>(
        trigger: Trigger,
        duration: Double = AppleMotion.chartCurveDuration,
        delay: Double = 0,
        revealOnAppear: Bool = true
    ) -> some View {
        modifier(UnifiedChartRevealModifier(
            direction: .horizontal,
            trigger: trigger,
            duration: duration,
            delay: delay,
            revealOnAppear: revealOnAppear
        ))
    }

    /// 为柱状统计图提供统一的由基线向上生长的揭幕动画（作用于外层 `Chart`）。
    func chartBarReveal<Trigger: Equatable>(
        trigger: Trigger,
        duration: Double = AppleMotion.chartBarDuration,
        delay: Double = 0,
        revealOnAppear: Bool = true
    ) -> some View {
        modifier(UnifiedChartRevealModifier(
            direction: .vertical,
            trigger: trigger,
            duration: duration,
            delay: delay,
            revealOnAppear: revealOnAppear
        ))
    }
}
#endif
