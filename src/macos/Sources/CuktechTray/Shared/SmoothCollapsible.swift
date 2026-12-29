import SwiftUI

private struct CollapsibleRevealLayout: Layout {
    var progress: CGFloat
    var drift: CGFloat

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let first = subviews.first else { return .zero }
        let clamped = max(0, min(1, progress))
        let fitted = first.sizeThatFits(ProposedViewSize(width: proposal.width, height: nil))
        let width = proposal.width ?? fitted.width
        return CGSize(width: width, height: clamped <= 0.001 ? 0 : fitted.height * clamped)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let first = subviews.first else { return }
        let clamped = max(0, min(1, progress))
        let childProposal = ProposedViewSize(width: bounds.width, height: nil)
        let yOffset = -drift * (1 - clamped)
        first.place(at: CGPoint(x: bounds.minX, y: bounds.minY + yOffset),
                    anchor: .topLeading,
                    proposal: childProposal)
    }
}

/// 临界阻尼、按高度实际裁切揭幕的折叠容器，避免 `.move(edge: .top)` 跨标题滑出和内容挤压。
struct SmoothCollapsible<Content: View>: View {
    let isExpanded: Bool
    var openDuration: Double = 0.36
    var closeDuration: Double = 0.26
    var drift: CGFloat = 6
    @ViewBuilder let content: () -> Content

    @ViewState private var mounted: Bool
    @ViewState private var progress: CGFloat
    @ViewState private var pendingTask: Task<Void, Never>?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(isExpanded: Bool, openDuration: Double = 0.36, closeDuration: Double = 0.26, drift: CGFloat = 6,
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
                CollapsibleRevealLayout(progress: progress, drift: drift) {
                    content()
                        .opacity(Double(max(0, min(1, progress))))
                }
                .clipped()
                .allowsHitTesting(isExpanded)
                .accessibilityHidden(!isExpanded)
            }
        }
        .onChange(of: isExpanded) { _, expanded in
            handleToggle(expanded)
        }
        .onDisappear {
            pendingTask?.cancel()
            pendingTask = nil
        }
    }

    private func handleToggle(_ expanded: Bool) {
        pendingTask?.cancel()
        pendingTask = nil

        if reduceMotion {
            mounted = expanded
            progress = expanded ? 1 : 0
            return
        }

        if expanded {
            if !mounted {
                mounted = true
                progress = 0
            }
            pendingTask = Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(16))
                guard !Task.isCancelled else { return }
                withAnimation(.smooth(duration: openDuration, extraBounce: 0)) {
                    progress = 1
                }
            }
        } else {
            withAnimation(.smooth(duration: closeDuration, extraBounce: 0)) {
                progress = 0
            }
            let delayMs = Int((closeDuration * 1000).rounded()) + 40
            pendingTask = Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(delayMs))
                guard !Task.isCancelled, !isExpanded else { return }
                mounted = false
            }
        }
    }
}
