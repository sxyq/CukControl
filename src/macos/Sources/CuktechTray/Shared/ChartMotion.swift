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
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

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

        if reduceMotion {
            progress = 1
            return
        }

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
