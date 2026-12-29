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

private final class RevealClockState {
    var startTime: Double = 0
    var settled = false
    var currentProgress: CGFloat = 1
}

private struct UnifiedChartRevealModifier<Trigger: Equatable>: ViewModifier {
    let direction: ChartRevealDirection
    let trigger: Trigger
    let duration: Double
    let delay: Double
    let revealOnAppear: Bool
    @ViewState private var animating = false
    @ViewState private var clock = RevealClockState()

    init(direction: ChartRevealDirection, trigger: Trigger, duration: Double, delay: Double, revealOnAppear: Bool) {
        self.direction = direction
        self.trigger = trigger
        self.duration = duration
        self.delay = delay
        self.revealOnAppear = revealOnAppear
    }

    private func computeProgress(at now: Double) -> CGFloat {
        guard !clock.settled else { return 1 }
        let elapsed = now - (clock.startTime + delay)
        if elapsed <= 0 { return 0.001 }
        let t = min(1.0, elapsed / max(0.05, duration))
        let eased = 1.0 - pow(1.0 - t, 3.0)
        if t >= 1.0 {
            clock.settled = true
            clock.currentProgress = 1
            DispatchQueue.main.async { [clock] in
                if clock.settled && animating {
                    animating = false
                }
            }
            return 1
        }
        let clamped = CGFloat(max(0.001, min(1.0, eased)))
        clock.currentProgress = clamped
        return clamped
    }

    @ViewBuilder
    func body(content: Content) -> some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: !animating)) { _ in
            let progress = animating ? computeProgress(at: CACurrentMediaTime()) : (clock.settled ? 1 : clock.currentProgress)
            let base = content.opacity(Double(0.28 + 0.72 * progress))
            Group {
                switch direction {
                case .horizontal:
                    base.mask { FeatheredHorizontalRevealMask(progress: progress) }
                case .vertical:
                    base.mask { VerticalRevealMaskShape(progress: progress) }
                }
            }
        }
        .onAppear {
            guard revealOnAppear else {
                clock.settled = true
                clock.currentProgress = 1
                animating = false
                return
            }
            startReveal()
        }
        .onChange(of: trigger) { _, _ in
            startReveal()
        }
    }

    private func startReveal() {
        clock.startTime = CACurrentMediaTime()
        clock.settled = false
        clock.currentProgress = 0.001
        animating = true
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

private final class HoverLineClockState {
    var displayX: CGFloat = 0
    var targetX: CGFloat = 0
    var opacity: Double = 0
    var targetOpacity: Double = 0
    var displayDots: [ChartHoverDot] = []
    var targetDotYs: [Int: CGFloat] = [:]
    var currentDotYs: [Int: CGFloat] = [:]
    var wasActive = false
    var initialized = false
    var lastFrameTime: Double = 0
    var isSettled = true

    func syncTargets(isActive: Bool, x: CGFloat, dots: [ChartHoverDot]) {
        targetX = x
        targetOpacity = isActive ? 1 : 0
        if isActive {
            displayDots = dots
            var nextTargets: [Int: CGFloat] = [:]
            for dot in dots {
                nextTargets[dot.id] = dot.y
                if !wasActive || currentDotYs[dot.id] == nil {
                    currentDotYs[dot.id] = dot.y
                }
            }
            targetDotYs = nextTargets
        }
        if !wasActive && isActive {
            displayX = x
            currentDotYs = Dictionary(uniqueKeysWithValues: dots.map { ($0.id, $0.y) })
            initialized = true
        } else if !initialized {
            displayX = x
            currentDotYs = Dictionary(uniqueKeysWithValues: dots.map { ($0.id, $0.y) })
            initialized = true
        }
        wasActive = isActive
        lastFrameTime = CACurrentMediaTime()
        isSettled = false
    }

    func step(at now: Double) {
        let dt = lastFrameTime > 0 ? min(0.05, max(0.001, now - lastFrameTime)) : (1.0 / 60.0)
        lastFrameTime = now
        let alphaPos = 1.0 - exp(-dt / 0.055)
        let alphaFade = 1.0 - exp(-dt / 0.065)

        displayX += (targetX - displayX) * CGFloat(alphaPos)
        opacity += (targetOpacity - opacity) * alphaFade

        var maxDotDelta: CGFloat = 0
        for (id, targetY) in targetDotYs {
            let curY = currentDotYs[id] ?? targetY
            let nextY = curY + (targetY - curY) * CGFloat(alphaPos)
            currentDotYs[id] = nextY
            maxDotDelta = max(maxDotDelta, abs(targetY - nextY))
        }

        if abs(targetX - displayX) < 0.15 { displayX = targetX }
        if abs(targetOpacity - opacity) < 0.004 { opacity = targetOpacity }

        isSettled = abs(targetX - displayX) < 0.15
            && abs(targetOpacity - opacity) < 0.004
            && maxDotDelta < 0.15
    }
}

/// 图表悬停准星与节点高亮：帧驱动连续插值（不受系统减少动态效果影响），入场零飞入定位、拖拽弹性跟手、退场原地淡出。
struct ChartHoverLineView: View {
    let isActive: Bool
    let cursorX: CGFloat
    let plotRect: CGRect
    let dots: [ChartHoverDot]

    @ViewState private var animating = false
    @ViewState private var clock = HoverLineClockState()

    var body: some View {
        let clampedX = plotRect.width > 1 ? min(max(cursorX, plotRect.minX), plotRect.maxX) : cursorX

        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: !animating)) { _ in
            let _ = {
                if animating {
                    clock.step(at: CACurrentMediaTime())
                    if clock.isSettled {
                        DispatchQueue.main.async { [clock] in
                            if clock.isSettled && animating {
                                animating = false
                            }
                        }
                    }
                }
            }()
            let resolvedX = plotRect.width > 1 ? min(max(clock.displayX, plotRect.minX), plotRect.maxX) : clock.displayX
            let effectiveOpacity = plotRect.width > 1 ? clock.opacity : 0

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

                ForEach(clock.displayDots) { dot in
                    let rawY = clock.currentDotYs[dot.id] ?? dot.y
                    let clampedY = min(max(rawY, plotRect.minY), plotRect.maxY)
                    Circle()
                        .fill(dot.color)
                        .frame(width: 8, height: 8)
                        .overlay(Circle().stroke(Color(nsColor: .windowBackgroundColor), lineWidth: 1.5))
                        .shadow(color: dot.color.opacity(0.35), radius: 3)
                        .position(x: resolvedX, y: clampedY)
                }
            }
            .opacity(effectiveOpacity)
        }
        .onAppear {
            clock.syncTargets(isActive: isActive, x: clampedX, dots: dots)
            animating = true
        }
        .onChange(of: HoverTrackInput(isActive: isActive, x: clampedX)) { _, new in
            clock.syncTargets(isActive: new.isActive, x: new.x, dots: dots)
            animating = true
        }
        .onChange(of: dots) { _, newDots in
            clock.syncTargets(isActive: isActive, x: clampedX, dots: newDots)
            animating = true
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

private final class TooltipClockState {
    var displayX: CGFloat = 0
    var targetX: CGFloat = 0
    var opacity: Double = 0
    var targetOpacity: Double = 0
    var placeOnLeft = false
    var wasActive = false
    var initialized = false
    var lastFrameTime: Double = 0
    var isSettled = true

    func step(at now: Double) {
        let dt = lastFrameTime > 0 ? min(0.05, max(0.001, now - lastFrameTime)) : (1.0 / 60.0)
        lastFrameTime = now
        let alphaPos = 1.0 - exp(-dt / 0.060)
        let alphaFade = 1.0 - exp(-dt / 0.065)

        displayX += (targetX - displayX) * CGFloat(alphaPos)
        opacity += (targetOpacity - opacity) * alphaFade

        if abs(targetX - displayX) < 0.15 { displayX = targetX }
        if abs(targetOpacity - opacity) < 0.004 { opacity = targetOpacity }

        isSettled = abs(targetX - displayX) < 0.15 && abs(targetOpacity - opacity) < 0.004
    }
}

/// 悬浮读数卡片容器：帧驱动连续动效（不受系统减少动态效果影响），自动在准星左右智能避让曲线与边界，入场即现不飞线、退场原地淡收。
struct ChartFloatingTooltipContainer<Content: View>: View {
    let isActive: Bool
    let cursorX: CGFloat
    let plotRect: CGRect
    @ViewBuilder let content: () -> Content

    @ViewState private var tipSize = CGSize(width: 174, height: 84)
    @ViewState private var animating = false
    @ViewState private var clock = TooltipClockState()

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

    private func sync(isActive: Bool, x: CGFloat) {
        let entering = !clock.wasActive && isActive
        if entering || !clock.initialized {
            let side = resolveSide(for: x, currentLeft: clock.placeOnLeft, snap: true)
            clock.placeOnLeft = side
            let center = clampedCenterX(for: x, onLeft: side)
            clock.targetX = center
            clock.displayX = center
            clock.initialized = true
        } else if isActive {
            let side = resolveSide(for: x, currentLeft: clock.placeOnLeft, snap: false)
            clock.placeOnLeft = side
            clock.targetX = clampedCenterX(for: x, onLeft: side)
        }
        clock.targetOpacity = isActive ? 1 : 0
        clock.wasActive = isActive
        clock.lastFrameTime = CACurrentMediaTime()
        clock.isSettled = false
        animating = true
    }

    var body: some View {
        let halfH = tipSize.height * 0.5
        let minCenterY = plotRect.minY + margin + halfH
        let maxCenterY = max(minCenterY, plotRect.maxY - margin - halfH)
        let targetY = min(max(plotRect.minY + margin + halfH, minCenterY), maxCenterY)

        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: !animating)) { _ in
            let _ = {
                if animating {
                    clock.step(at: CACurrentMediaTime())
                    if clock.isSettled {
                        DispatchQueue.main.async { [clock] in
                            if clock.isSettled && animating {
                                animating = false
                            }
                        }
                    }
                }
            }()
            let fade = plotRect.width > 1 ? clock.opacity : 0
            let scale = 0.95 + 0.05 * fade
            let offsetY = (1.0 - fade) * 4.0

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
                .position(x: clock.displayX, y: targetY)
                .scaleEffect(scale)
                .offset(y: offsetY)
                .opacity(fade)
        }
        .onAppear {
            sync(isActive: isActive, x: cursorX)
        }
        .onChange(of: TooltipTrackInput(
            isActive: isActive,
            x: cursorX,
            width: tipSize.width,
            plotMinX: plotRect.minX,
            plotMaxX: plotRect.maxX
        )) { _, new in
            sync(isActive: new.isActive, x: new.x)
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
