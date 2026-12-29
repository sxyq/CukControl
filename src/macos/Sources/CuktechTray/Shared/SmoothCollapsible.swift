#if os(macOS)
import QuartzCore
import SwiftUI

private final class CollapsibleClockState {
    var progress: CGFloat
    var fromProgress: CGFloat
    var targetProgress: CGFloat
    var startTime: CFTimeInterval = 0
    var duration: Double = AppleMotion.disclosureOpenDuration
    var measuredHeight: CGFloat = 0
    var isOpening: Bool = true
    var isRunning: Bool = false

    init(initialProgress: CGFloat) {
        self.progress = initialProgress
        self.fromProgress = initialProgress
        self.targetProgress = initialProgress
    }
}

/// 基于 `TimelineView + CACurrentMediaTime()` 逐帧驱动高度裁切与揭幕，不受系统 Reduce Motion 影响且避免异步测量丢失。
struct SmoothCollapsible<Content: View>: View {
    let isExpanded: Bool
    var openDuration: Double = AppleMotion.disclosureOpenDuration
    var closeDuration: Double = AppleMotion.disclosureCloseDuration
    var drift: CGFloat = 6
    @ViewBuilder let content: () -> Content

    @ViewState private var mounted: Bool
    @ViewState private var animating: Bool = false
    @ViewState private var clock: CollapsibleClockState

    init(
        isExpanded: Bool,
        openDuration: Double = AppleMotion.disclosureOpenDuration,
        closeDuration: Double = AppleMotion.disclosureCloseDuration,
        drift: CGFloat = 6,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.isExpanded = isExpanded
        self.openDuration = openDuration
        self.closeDuration = closeDuration
        self.drift = drift
        self.content = content
        _mounted = ViewState(initialValue: isExpanded)
        _clock = ViewState(initialValue: CollapsibleClockState(initialProgress: isExpanded ? 1 : 0))
    }

    var body: some View {
        Group {
            if mounted {
                TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: !animating)) { _ in
                    let p = currentProgress(at: CACurrentMediaTime())
                    let heightToApply: CGFloat? = clock.measuredHeight > 0
                        ? clock.measuredHeight * p
                        : (p > 0.5 ? nil : 0)

                    content()
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .topLeading)
                        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height in
                            if height > 0, abs(clock.measuredHeight - height) > 0.5 {
                                clock.measuredHeight = height
                            }
                        }
                        .offset(y: -drift * (1 - p))
                        .scaleEffect(y: 0.96 + 0.04 * p, anchor: .top)
                        .opacity(Double(p))
                        .frame(height: heightToApply, alignment: .top)
                        .clipped()
                }
                .allowsHitTesting(isExpanded)
                .accessibilityHidden(!isExpanded)
            }
        }
        .onChange(of: isExpanded) { _, expanded in
            handleToggle(expanded)
        }
        .onDisappear {
            clock.isRunning = false
            animating = false
        }
    }

    private func currentProgress(at now: CFTimeInterval) -> CGFloat {
        guard clock.isRunning else {
            return max(0, min(1, clock.progress))
        }
        let elapsed = max(0, now - clock.startTime)
        let rawT = min(1.0, elapsed / max(0.01, clock.duration))
        let eased = clock.isOpening ? (1.0 - pow(1.0 - rawT, 3.2)) : (1.0 - pow(1.0 - rawT, 2.8))
        let value = clock.fromProgress + (clock.targetProgress - clock.fromProgress) * CGFloat(eased)
        let clamped = max(0, min(1, rawT >= 1.0 ? clock.targetProgress : value))
        clock.progress = clamped

        if rawT >= 1.0 {
            clock.isRunning = false
            let expandedNow = isExpanded
            DispatchQueue.main.async {
                guard !clock.isRunning else { return }
                animating = false
                if !expandedNow && clock.progress <= 0.001 {
                    mounted = false
                }
            }
        }
        return clamped
    }

    private func handleToggle(_ expanded: Bool) {
        if expanded {
            mounted = true
            clock.fromProgress = clock.progress
            clock.targetProgress = 1
            clock.duration = max(0.01, openDuration)
            clock.startTime = CACurrentMediaTime()
            clock.isOpening = true
            clock.isRunning = true
            animating = true
        } else {
            guard mounted else { return }
            clock.fromProgress = clock.progress
            clock.targetProgress = 0
            clock.duration = max(0.01, closeDuration)
            clock.startTime = CACurrentMediaTime()
            clock.isOpening = false
            clock.isRunning = true
            animating = true
        }
    }
}
#endif
