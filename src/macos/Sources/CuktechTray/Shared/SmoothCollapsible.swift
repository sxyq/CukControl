#if os(macOS)
import SwiftUI

private struct AnimatableHeightClip<Content: View>: View, Animatable {
    var progress: CGFloat
    let drift: CGFloat
    let measuredHeight: CGFloat
    let onHeightMeasured: (CGFloat) -> Void
    @ViewBuilder let content: () -> Content

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        let clamped = max(0, min(1, progress))
        let targetHeight: CGFloat? = measuredHeight > 0
            ? measuredHeight * clamped
            : (clamped > 0.5 ? nil : 0)

        content()
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height in
                if height > 0 {
                    onHeightMeasured(height)
                }
            }
            .offset(y: -drift * (1 - clamped))
            .opacity(Double(clamped))
            .frame(height: targetHeight, alignment: .top)
            .clipped()
    }
}

/// 基于 `View + Animatable` 逐帧驱动高度裁切与揭幕，确保 SwiftUI 在不同窗口与容器中稳定插值、不瞬跳。
struct SmoothCollapsible<Content: View>: View {
    let isExpanded: Bool
    var openDuration: Double = 0.34
    var closeDuration: Double = 0.24
    var drift: CGFloat = 6
    @ViewBuilder let content: () -> Content

    @ViewState private var mounted: Bool
    @ViewState private var progress: CGFloat
    @ViewState private var measuredHeight: CGFloat = 0
    @ViewState private var unmountTask: Task<Void, Never>?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(isExpanded: Bool, openDuration: Double = 0.34, closeDuration: Double = 0.24, drift: CGFloat = 6,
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
        let activeAnimation: Animation? = reduceMotion
            ? nil
            : .smooth(duration: isExpanded ? openDuration : closeDuration, extraBounce: 0)

        Group {
            if mounted {
                AnimatableHeightClip(
                    progress: progress,
                    drift: drift,
                    measuredHeight: measuredHeight,
                    onHeightMeasured: handleMeasuredHeight
                ) {
                    content()
                }
                .animation(activeAnimation, value: progress)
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
        if isExpanded && progress < 1 {
            DispatchQueue.main.async {
                guard isExpanded else { return }
                progress = 1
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
                measuredHeight = 0
                progress = 0
                mounted = true
            } else if measuredHeight > 0 {
                progress = 1
            }
        } else {
            guard mounted else { return }
            progress = 0
            let delayMs = Int((closeDuration * 1000).rounded()) + 50
            unmountTask = Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(delayMs))
                guard !Task.isCancelled, !isExpanded else { return }
                mounted = false
                measuredHeight = 0
            }
        }
    }
}
#endif
