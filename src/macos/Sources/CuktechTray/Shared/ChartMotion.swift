#if os(macOS)
import SwiftUI

private struct FeatheredHorizontalRevealMask: View, Animatable {
    var progress: CGFloat

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    @ViewBuilder
    var body: some View {
        let clamped = max(0.001, min(1, progress))
        if clamped >= 0.999 {
            Color.black.padding(.vertical, -10)
        } else {
            GeometryReader { geometry in
                let totalWidth = max(1, geometry.size.width)
                let featherWidth = min(28, totalWidth * 0.14)
                let head = (totalWidth + featherWidth) * clamped
                let solidStop = Double(max(0, min(1, (head - featherWidth) / totalWidth)))
                let clearStop = Double(max(solidStop, min(1, head / totalWidth)))

                LinearGradient(
                    stops: [
                        .init(color: .black, location: 0),
                        .init(color: .black, location: solidStop),
                        .init(color: .clear, location: clearStop),
                        .init(color: .clear, location: 1)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            }
            .padding(.vertical, -10)
        }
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
                .mask { FeatheredHorizontalRevealMask(progress: progress) }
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

private struct HoverTrackInput: Equatable {
    let isActive: Bool
    let x: CGFloat
}

/// 图表悬停准星与节点高亮：入场零飞入定位、拖拽弹性跟手、退场原地淡出，彻底替代 Swift Charts 原生 `RuleMark`。
struct ChartHoverLineView: View {
    let isActive: Bool
    let cursorX: CGFloat
    let plotRect: CGRect
    let dots: [ChartHoverDot]

    @ViewState private var displayX: CGFloat = 0
    @ViewState private var displayDots: [ChartHoverDot] = []

    var body: some View {
        let clampedX = plotRect.width > 1 ? min(max(cursorX, plotRect.minX), plotRect.maxX) : cursorX
        let resolvedX = plotRect.width > 1 ? min(max(displayX, plotRect.minX), plotRect.maxX) : displayX

        ZStack {
            Path { path in
                path.move(to: CGPoint(x: resolvedX, y: plotRect.minY))
                path.addLine(to: CGPoint(x: resolvedX, y: plotRect.maxY))
            }
            .stroke(
                LinearGradient(
                    stops: [
                        .init(color: .clear, location: 0),
                        .init(color: .secondary.opacity(0.45), location: 0.08),
                        .init(color: .secondary.opacity(0.45), location: 0.92),
                        .init(color: .clear, location: 1)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                ),
                style: StrokeStyle(lineWidth: 1, dash: [3, 4])
            )

            ForEach(displayDots) { dot in
                let clampedY = min(max(dot.y, plotRect.minY), plotRect.maxY)
                Circle()
                    .fill(dot.color)
                    .frame(width: 8, height: 8)
                    .overlay(Circle().stroke(Color(nsColor: .windowBackgroundColor), lineWidth: 1.5))
                    .shadow(color: dot.color.opacity(0.35), radius: 3)
                    .position(x: resolvedX, y: clampedY)
            }
        }
        .opacity(isActive && plotRect.width > 1 ? 1 : 0)
        .animation(.smooth(duration: 0.22, extraBounce: 0), value: isActive)
        .onAppear {
            displayX = clampedX
            displayDots = dots
        }
        .onChange(of: HoverTrackInput(isActive: isActive, x: clampedX)) { old, new in
            if !old.isActive && new.isActive {
                var instant = Transaction()
                instant.animation = nil
                withTransaction(instant) {
                    displayX = new.x
                    displayDots = dots
                }
            } else if new.isActive {
                withAnimation(.interactiveSpring(response: 0.24, dampingFraction: 0.88)) {
                    displayX = new.x
                    displayDots = dots
                }
            }
        }
        .onChange(of: dots) { _, newDots in
            guard isActive else { return }
            withAnimation(.interactiveSpring(response: 0.24, dampingFraction: 0.88)) {
                displayDots = newDots
            }
        }
        .allowsHitTesting(false)
    }
}

private struct TooltipTrackInput: Equatable {
    let isActive: Bool
    let x: CGFloat
    let width: CGFloat
    let plotMinX: CGFloat
    let plotMaxX: CGFloat
}

/// 悬浮读数卡片容器：位于图表最上层（zIndex 5），自动在准星左右智能避让曲线与边界，入场即现不飞线、退场原地淡收。
struct ChartFloatingTooltipContainer<Content: View>: View {
    let isActive: Bool
    let cursorX: CGFloat
    let plotRect: CGRect
    @ViewBuilder let content: () -> Content

    @ViewState private var tipSize = CGSize(width: 156, height: 84)
    @ViewState private var displayX: CGFloat = 0
    @ViewState private var placeOnLeft = false

    private let gap: CGFloat = 14
    private let margin: CGFloat = 10

    private func resolveSide(for x: CGFloat, currentLeft: Bool, snap: Bool) -> Bool {
        guard plotRect.width > 1 else { return currentLeft }
        let roomRight = (plotRect.maxX - margin) - (x + gap)
        let roomLeft = (x - gap) - (plotRect.minX + margin)
        if snap {
            return roomRight < tipSize.width && roomLeft >= roomRight
        }
        let hysteresis: CGFloat = 10
        if currentLeft {
            if roomLeft < tipSize.width - hysteresis && roomRight > roomLeft {
                return false
            }
            return true
        } else {
            if roomRight < tipSize.width - hysteresis && roomLeft > roomRight {
                return true
            }
            return false
        }
    }

    private func clampedCenterX(for x: CGFloat, onLeft: Bool) -> CGFloat {
        let halfW = tipSize.width * 0.5
        let rawX = onLeft ? (x - gap - halfW) : (x + gap + halfW)
        guard plotRect.width > 1 else { return rawX }
        let minCenterX = plotRect.minX + margin + halfW
        let maxCenterX = max(minCenterX, plotRect.maxX - margin - halfW)
        return min(max(rawX, minCenterX), maxCenterX)
    }

    var body: some View {
        let halfH = tipSize.height * 0.5
        let minCenterY = plotRect.minY + margin + halfH
        let maxCenterY = max(minCenterY, plotRect.maxY - margin - halfH)
        let targetY = min(max(plotRect.minY + margin + halfH, minCenterY), maxCenterY)
        let resolvedCenterX = plotRect.width > 1 ? clampedCenterX(for: cursorX, onLeft: placeOnLeft) : cursorX
        let effectiveX = (isActive && displayX <= 0 && plotRect.width > 1) ? resolvedCenterX : displayX

        content()
            .fixedSize()
            .padding(.horizontal, 11)
            .padding(.vertical, 9)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 11, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.32), lineWidth: 0.8)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.08), lineWidth: 0.5)
            )
            .shadow(color: .black.opacity(0.14), radius: 10, y: 4)
            .materialActiveAppearance(.active)
            .onGeometryChange(for: CGSize.self) { $0.size } action: { size in
                if size.width > 1, abs(tipSize.width - size.width) > 1 || abs(tipSize.height - size.height) > 1 {
                    tipSize = size
                }
            }
            .position(x: effectiveX, y: targetY)
            .scaleEffect(isActive ? 1.0 : 0.95)
            .offset(y: isActive ? 0 : 4)
            .opacity(isActive && plotRect.width > 1 ? 1 : 0)
            .animation(.smooth(duration: isActive ? 0.24 : 0.22, extraBounce: 0), value: isActive)
            .onAppear {
                let side = resolveSide(for: cursorX, currentLeft: placeOnLeft, snap: true)
                placeOnLeft = side
                displayX = clampedCenterX(for: cursorX, onLeft: side)
            }
            .onChange(of: TooltipTrackInput(
                isActive: isActive,
                x: cursorX,
                width: tipSize.width,
                plotMinX: plotRect.minX,
                plotMaxX: plotRect.maxX
            )) { old, new in
                if !old.isActive && new.isActive {
                    let side = resolveSide(for: new.x, currentLeft: placeOnLeft, snap: true)
                    var instant = Transaction()
                    instant.animation = nil
                    withTransaction(instant) {
                        placeOnLeft = side
                        displayX = clampedCenterX(for: new.x, onLeft: side)
                    }
                } else if new.isActive {
                    let side = resolveSide(for: new.x, currentLeft: placeOnLeft, snap: false)
                    withAnimation(.interactiveSpring(response: 0.24, dampingFraction: 0.88)) {
                        placeOnLeft = side
                        displayX = clampedCenterX(for: new.x, onLeft: side)
                    }
                }
            }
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
