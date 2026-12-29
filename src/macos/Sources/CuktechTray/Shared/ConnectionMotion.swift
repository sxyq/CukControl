#if os(macOS)
import SwiftUI

struct AnimatedCheckmarkShape: Shape {
    var progress: CGFloat

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let start = CGPoint(x: rect.minX + rect.width * 0.22, y: rect.minY + rect.height * 0.53)
        let mid = CGPoint(x: rect.minX + rect.width * 0.43, y: rect.minY + rect.height * 0.74)
        let end = CGPoint(x: rect.minX + rect.width * 0.79, y: rect.minY + rect.height * 0.28)
        path.move(to: start)
        path.addLine(to: mid)
        path.addLine(to: end)
        return path.trimmedPath(from: 0, to: max(0, min(1, progress)))
    }
}

/// 配对成功专属动画舞台：双层扩散涟漪 + 硬件入场 + 矢量对勾勾勒 + 错拍文字。
struct PairingSuccessHero: View {
    let deviceLabel: String
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ViewState private var outerRipple = false
    @ViewState private var innerRipple = false
    @ViewState private var badgeShown = false
    @ViewState private var checkProgress: CGFloat = 0
    @ViewState private var textStep = 0
    @ViewState private var animationTask: Task<Void, Never>?

    private let particleAngles: [Double] = [-145, -95, -45, 25, 130, 175]

    var body: some View {
        VStack(spacing: 18) {
            ZStack {
                Circle()
                    .stroke(Color.teal.opacity(outerRipple ? 0 : 0.34), lineWidth: 2)
                    .frame(width: 118, height: 118)
                    .scaleEffect(outerRipple ? 1.52 : 0.62)

                Circle()
                    .stroke(Theme.ok.opacity(innerRipple ? 0 : 0.42), lineWidth: 2.5)
                    .frame(width: 102, height: 102)
                    .scaleEffect(innerRipple ? 1.38 : 0.66)

                ForEach(Array(particleAngles.enumerated()), id: \.offset) { idx, deg in
                    let rad = deg * .pi / 180
                    let dist: CGFloat = innerRipple ? 66 : 26
                    Circle()
                        .fill(idx.isMultiple(of: 2) ? Color.teal : Theme.ok)
                        .frame(width: idx.isMultiple(of: 2) ? 5 : 4, height: idx.isMultiple(of: 2) ? 5 : 4)
                        .offset(x: cos(rad) * dist, y: sin(rad) * dist)
                        .opacity(innerRipple ? 0 : 0.85)
                        .scaleEffect(innerRipple ? 0.5 : 1.0)
                }

                ChargerThumbnailView(activePorts: [1, 2, 3, 4], width: 76, height: 104)
                    .scaleEffect(badgeShown ? 1.0 : 0.90)
                    .offset(y: badgeShown ? 0 : 12)
                    .opacity(badgeShown ? 1.0 : 0.0)
                    .overlay(alignment: .bottomTrailing) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Theme.ok, Color.teal],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 34, height: 34)
                                .overlay(Circle().stroke(Color.white.opacity(0.85), lineWidth: 1.6))
                                .shadow(color: Color.teal.opacity(0.35), radius: 6, y: 2)

                            AnimatedCheckmarkShape(progress: checkProgress)
                                .stroke(Color.white, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                                .frame(width: 24, height: 24)
                        }
                        .scaleEffect(badgeShown ? 1.0 : 0.45)
                        .opacity(badgeShown ? 1.0 : 0.0)
                        .offset(x: 8, y: 6)
                    }
            }
            .frame(height: 152)

            VStack(spacing: 8) {
                Text("配对成功")
                    .font(.system(size: 22, weight: .bold))
                    .opacity(textStep >= 1 ? 1 : 0)
                    .offset(y: textStep >= 1 ? 0 : 8)

                Text("凭据已安全保存至本机，正在建立蓝牙直连")
                    .font(Theme.medium)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .opacity(textStep >= 1 ? 1 : 0)
                    .offset(y: textStep >= 1 ? 0 : 8)

                if !deviceLabel.isEmpty {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(Theme.ok)
                            .frame(width: 6, height: 6)
                        Text(deviceLabel)
                            .font(.system(size: 12, weight: .medium).monospacedDigit())
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(Theme.cardOn, in: Capsule())
                    .overlay(Capsule().stroke(Theme.border, lineWidth: 1))
                    .padding(.top, 4)
                    .opacity(textStep >= 2 ? 1 : 0)
                    .offset(y: textStep >= 2 ? 0 : 8)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 34)
        .onAppear(perform: playCelebration)
        .onDisappear {
            animationTask?.cancel()
            animationTask = nil
        }
    }

    private func playCelebration() {
        animationTask?.cancel()
        if reduceMotion {
            outerRipple = true
            innerRipple = true
            badgeShown = true
            checkProgress = 1
            textStep = 2
            return
        }

        outerRipple = false
        innerRipple = false
        badgeShown = false
        checkProgress = 0
        textStep = 0

        animationTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(30))
            guard !Task.isCancelled else { return }
            withAnimation(.spring(duration: 0.48, bounce: 0.18)) {
                badgeShown = true
            }
            withAnimation(.easeOut(duration: 0.95)) {
                innerRipple = true
            }

            try? await Task.sleep(for: .milliseconds(130))
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 1.05)) {
                outerRipple = true
            }
            withAnimation(.smooth(duration: 0.34, extraBounce: 0)) {
                textStep = 1
            }

            try? await Task.sleep(for: .milliseconds(90))
            guard !Task.isCancelled else { return }
            withAnimation(.timingCurve(0.22, 1.0, 0.36, 1.0, duration: 0.34)) {
                checkProgress = 1
            }

            try? await Task.sleep(for: .milliseconds(70))
            guard !Task.isCancelled else { return }
            withAnimation(.smooth(duration: 0.32, extraBounce: 0)) {
                textStep = 2
            }
        }
    }
}

/// 蓝牙连接成功时的顶部确认提示胶囊：带勾勒对勾与脉冲波纹，2.6 秒后自动滑出。
struct ConnectionEstablishedBanner: View {
    let deviceName: String
    let firmware: String?
    let pulseID: UUID?
    let connectedAt: Date?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ViewState private var visible = false
    @ViewState private var checkProgress: CGFloat = 0
    @ViewState private var rippleExpanded = false
    @ViewState private var lastHandledID: UUID?
    @ViewState private var lifecycleTask: Task<Void, Never>?

    var body: some View {
        Group {
            if visible {
                HStack(spacing: 9) {
                    ZStack {
                        Circle()
                            .stroke(Theme.ok.opacity(rippleExpanded ? 0 : 0.6), lineWidth: 1.6)
                            .frame(width: 18, height: 18)
                            .scaleEffect(rippleExpanded ? 2.1 : 1.0)
                        Circle()
                            .fill(Theme.ok.opacity(0.16))
                            .frame(width: 20, height: 20)
                        AnimatedCheckmarkShape(progress: checkProgress)
                            .stroke(Theme.ok, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                            .frame(width: 14, height: 14)
                    }
                    Text("蓝牙已连接")
                        .font(.system(size: 12.5, weight: .semibold))
                    Text("· \(deviceName)")
                        .font(.system(size: 12.5))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    if let firmware, !firmware.isEmpty {
                        Text(firmware)
                            .font(.system(size: 11, weight: .medium).monospacedDigit())
                            .foregroundStyle(Theme.ok)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(Theme.ok.opacity(0.12), in: Capsule())
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial, in: Capsule())
                .materialActiveAppearance(.active)
                .overlay(Capsule().strokeBorder(Theme.ok.opacity(0.32), lineWidth: 1))
                .shadow(color: .black.opacity(0.16), radius: 12, y: 5)
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .move(edge: .top)).combined(with: .scale(scale: 0.94)),
                    removal: .opacity.combined(with: .move(edge: .top))
                ))
            }
        }
        .onAppear {
            if let pulseID, lastHandledID != pulseID,
               let connectedAt, Date().timeIntervalSince(connectedAt) < 1.6 {
                trigger(for: pulseID)
            }
        }
        .onChange(of: pulseID) { _, next in
            guard let next, next != lastHandledID else { return }
            trigger(for: next)
        }
        .onDisappear {
            lifecycleTask?.cancel()
            lifecycleTask = nil
        }
    }

    private func trigger(for id: UUID) {
        lastHandledID = id
        lifecycleTask?.cancel()

        if reduceMotion {
            visible = true
            checkProgress = 1
            rippleExpanded = true
            lifecycleTask = Task { @MainActor in
                try? await Task.sleep(for: .seconds(2.4))
                guard !Task.isCancelled else { return }
                visible = false
            }
            return
        }

        checkProgress = 0
        rippleExpanded = false
        withAnimation(.spring(duration: 0.38, bounce: 0.14)) {
            visible = true
        }

        lifecycleTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(40))
            guard !Task.isCancelled else { return }
            withAnimation(.timingCurve(0.22, 1.0, 0.36, 1.0, duration: 0.30)) {
                checkProgress = 1
            }
            withAnimation(.easeOut(duration: 0.85)) {
                rippleExpanded = true
            }

            try? await Task.sleep(for: .seconds(2.6))
            guard !Task.isCancelled else { return }
            withAnimation(.smooth(duration: 0.28, extraBounce: 0)) {
                visible = false
            }
        }
    }
}

/// 带连接瞬时确认波纹的状态小圆点。
struct ConnectionStatusDot: View {
    let connected: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ViewState private var pulsing = false
    @ViewState private var pulseTask: Task<Void, Never>?

    var body: some View {
        ZStack {
            if connected && !reduceMotion {
                Circle()
                    .stroke(Theme.ok.opacity(pulsing ? 0 : 0.65), lineWidth: 1.5)
                    .frame(width: 7, height: 7)
                    .scaleEffect(pulsing ? 2.6 : 1.0)
            }
            Circle()
                .fill(connected ? Theme.ok : Color.secondary)
                .frame(width: 6, height: 6)
                .scaleEffect(connected && !pulsing ? 1.18 : 1.0)
        }
        .frame(width: 12, height: 12)
        .onChange(of: connected) { oldValue, newValue in
            guard !oldValue, newValue, !reduceMotion else { return }
            pulseTask?.cancel()
            pulsing = false
            pulseTask = Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(20))
                guard !Task.isCancelled else { return }
                withAnimation(.easeOut(duration: 0.90)) {
                    pulsing = true
                }
            }
        }
        .onDisappear {
            pulseTask?.cancel()
            pulseTask = nil
        }
    }
}
#endif
