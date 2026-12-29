#if os(macOS)
import SwiftUI

private struct AnimatableHeightClipModifier: ViewModifier, Animatable {
    var progress: CGFloat
    let drift: CGFloat
    let measuredHeight: CGFloat
    let onHeightMeasured: (CGFloat) -> Void

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func body(content: Content) -> some View {
        let clamped = max(0, min(1, progress))
        let targetHeight: CGFloat? = measuredHeight > 0
            ? measuredHeight * clamped
            : (clamped > 0.5 ? nil : 0)

        content
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height in
                if height > 0 {
                    onHeightMeasured(height)
                }
            }
            .offset(y: -drift * (1 - clamped))
            .scaleEffect(y: 0.96 + 0.04 * clamped, anchor: .top)
            .opacity(Double(clamped))
            .frame(height: targetHeight, alignment: .top)
            .clipped()
    }
}

/// 基于 `ViewModifier + Animatable` 逐帧驱动高度裁切与揭幕，采用 `AppleMotion` 平滑弹簧曲线且保留缓存高度避免二次点击卡顿。
struct SmoothCollapsible<Content: View>: View {
    let isExpanded: Bool
    var openDuration: Double = AppleMotion.disclosureOpenDuration
    var closeDuration: Double = AppleMotion.disclosureCloseDuration
    var drift: CGFloat = 6
    @ViewBuilder let content: () -> Content

    @ViewState private var mounted: Bool
    @ViewState private var progress: CGFloat
    @ViewState private var measuredHeight: CGFloat = 0
    @ViewState private var unmountTask: Task<Void, Never>?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var openAnimation: Animation? {
        reduceMotion ? nil : .smooth(duration: openDuration, extraBounce: 0)
    }

    private var closeAnimation: Animation? {
        reduceMotion ? nil : .smooth(duration: closeDuration, extraBounce: 0)
    }

    init(isExpanded: Bool, openDuration: Double = AppleMotion.disclosureOpenDuration, closeDuration: Double = AppleMotion.disclosureCloseDuration, drift: CGFloat = 6,
         @ViewBuilder content: @escaping () -> Content) {
        self.isExpanded = isExpanded
        self.openDuration = openDuration
        self.closeDuration = closeDuration
        self.drift = drift
        self.content = content
        _mounted = ViewState(initialValue: isExpanded)
        _progress = ViewState(initialValue: isExpanded ? 1 : 0)
    }

    var body: some View {
        Group {
            if mounted {
                content()
                    .modifier(AnimatableHeightClipModifier(
                        progress: progress,
                        drift: drift,
                        measuredHeight: measuredHeight,
                        onHeightMeasured: handleMeasuredHeight
                    ))
                    .allowsHitTesting(isExpanded)
                    .accessibilityHidden(!isExpanded)
            }
        }
        .onChange(of: isExpanded) { _, expanded in
            handleToggle(expanded)
        }
        .onDisappear {
            unmountTask?.cancel()
            unmountTask = nil
        }
    }

    private func handleMeasuredHeight(_ height: CGFloat) {
        guard abs(measuredHeight - height) > 0.5 else { return }
        measuredHeight = height
        if isExpanded && progress < 0.05 {
            DispatchQueue.main.async {
                guard isExpanded, progress < 0.05 else { return }
                withAnimation(openAnimation) {
                    progress = 1
                }
            }
        }
    }

    private func handleToggle(_ expanded: Bool) {
        unmountTask?.cancel()
        unmountTask = nil

        if reduceMotion {
            mounted = expanded
            progress = expanded ? 1 : 0
            return
        }

        if expanded {
            if !mounted {
                progress = 0
                mounted = true
                if measuredHeight > 0 {
                    DispatchQueue.main.async {
                        guard isExpanded else { return }
                        withAnimation(openAnimation) {
                            progress = 1
                        }
                    }
                }
            } else {
                withAnimation(openAnimation) {
                    progress = 1
                }
            }
        } else {
            guard mounted else { return }
            withAnimation(closeAnimation) {
                progress = 0
            }
            let delayMs = Int((closeDuration * 1000).rounded()) + 140
            unmountTask = Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(delayMs))
                guard !Task.isCancelled, !isExpanded else { return }
                mounted = false
            }
        }
    }
}
#endif
