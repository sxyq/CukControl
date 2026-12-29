#if os(macOS)
import SwiftUI

private struct ChartCurveRevealModifier<Trigger: Equatable>: ViewModifier {
    let trigger: Trigger
    let duration: Double
    let delay: Double
    let revealOnAppear: Bool
    @ViewState private var progress: CGFloat
    @ViewState private var revealTask: Task<Void, Never>?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(trigger: Trigger, duration: Double, delay: Double, revealOnAppear: Bool) {
        self.trigger = trigger
        self.duration = duration
        self.delay = delay
        self.revealOnAppear = revealOnAppear
        _progress = ViewState(initialValue: revealOnAppear ? 0.001 : 1)
    }

    func body(content: Content) -> some View {
        content
            .opacity(Double(0.25 + 0.75 * max(0, min(1, progress))))
            .offset(y: (1 - max(0, min(1, progress))) * 5)
            .mask(alignment: .leading) {
                GeometryReader { proxy in
                    let clamped = max(0, min(1, progress))
                    let finished = clamped >= 0.999
                    Rectangle()
                        .frame(width: finished ? proxy.size.width + 16 : max(1, proxy.size.width * clamped))
                        .offset(x: finished ? -8 : 0)
                }
            }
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

    private func startReveal() {
        revealTask?.cancel()
        revealTask = nil

        if reduceMotion {
            progress = 1
            return
        }

        progress = 0.001
        let delayMs = max(16, Int((delay * 1000).rounded()))
        revealTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(delayMs))
            guard !Task.isCancelled else { return }
            withAnimation(.timingCurve(0.22, 1.0, 0.36, 1.0, duration: duration)) {
                progress = 1
            }
        }
    }
}

extension View {
    /// 当指标、模式或时间范围切换时，为新曲线提供从左到右流畅绘制的揭幕动画。
    func chartCurveReveal<Trigger: Equatable>(
        trigger: Trigger,
        duration: Double = 0.46,
        delay: Double = 0,
        revealOnAppear: Bool = true
    ) -> some View {
        modifier(ChartCurveRevealModifier(
            trigger: trigger,
            duration: duration,
            delay: delay,
            revealOnAppear: revealOnAppear
        ))
    }
}
#endif
