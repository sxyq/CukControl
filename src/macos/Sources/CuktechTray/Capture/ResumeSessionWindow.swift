#if os(macOS)
import AppKit
import QuartzCore
import SwiftUI
import CuktechCore

final class ModalRevealClock: ObservableObject {
    enum Phase {
        case opening
        case open
        case closing
        case closed
    }

    @Published private(set) var animating = false

    private var phase: Phase = .closed
    private var progress: Double = 0
    private var fromProgress: Double = 0
    private var startTime: CFTimeInterval = 0
    private var duration: Double = 0.26
    private var closeCompletion: (() -> Void)?

    var isClosingOrClosed: Bool { phase == .closing || phase == .closed }

    func startOpen(duration: Double = 0.26) {
        fromProgress = 0
        progress = 0
        self.duration = max(0.05, duration)
        startTime = CACurrentMediaTime()
        phase = .opening
        closeCompletion = nil
        animating = true
    }

    func startClose(duration: Double = 0.20, completion: @escaping () -> Void) {
        guard phase != .closing, phase != .closed else { return }
        fromProgress = progress
        self.duration = max(0.05, duration)
        startTime = CACurrentMediaTime()
        phase = .closing
        closeCompletion = completion
        if !animating {
            animating = true
        }
    }

    func sample(at now: CFTimeInterval) -> (scrimOpacity: Double, cardOpacity: Double, scale: CGFloat, offsetY: CGFloat) {
        switch phase {
        case .opening:
            let elapsed = max(0, now - startTime)
            let u = min(1.0, elapsed / duration)
            let eased = 1.0 - pow(1.0 - u, 3.0)
            let p = max(0.0, min(1.0, fromProgress + (1.0 - fromProgress) * eased))
            progress = p
            if u >= 1.0 {
                progress = 1.0
                phase = .open
                DispatchQueue.main.async { [weak self] in
                    guard let self, self.phase == .open else { return }
                    self.animating = false
                }
                return (0.32, 1.0, 1.0, 0.0)
            }
            return (0.32 * p, p, CGFloat(0.93 + 0.07 * p), CGFloat(10.0 * (1.0 - p)))

        case .closing:
            let elapsed = max(0, now - startTime)
            let u = min(1.0, elapsed / duration)
            let eased = 1.0 - pow(1.0 - u, 2.4)
            let p = max(0.0, min(1.0, fromProgress * (1.0 - eased)))
            progress = p
            if u >= 1.0 {
                progress = 0.0
                phase = .closed
                let completion = closeCompletion
                closeCompletion = nil
                DispatchQueue.main.async { [weak self] in
                    if let self, self.phase == .closed {
                        self.animating = false
                    }
                    completion?()
                }
                return (0.0, 0.0, 0.94, 8.0)
            }
            return (0.32 * p, p, CGFloat(0.94 + 0.06 * p), CGFloat(8.0 * (1.0 - p)))

        case .open:
            return (0.32, 1.0, 1.0, 0.0)

        case .closed:
            return (0.0, 0.0, 0.94, 8.0)
        }
    }
}

struct InAppModalOverlay<Content: View>: View {
    private let onDefaultDismiss: () -> Void
    private let content: (@escaping (@escaping () -> Void) -> Void) -> Content

    @StateObject private var clock = ModalRevealClock()
    @ViewState private var keyMonitor: Any?
    @ViewState private var resolved = false

    init(
        onDefaultDismiss: @escaping () -> Void,
        @ViewBuilder content: @escaping (_ dismissWith: @escaping (@escaping () -> Void) -> Void) -> Content
    ) {
        self.onDefaultDismiss = onDefaultDismiss
        self.content = content
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: !clock.animating)) { _ in
            let frame = clock.sample(at: CACurrentMediaTime())

            ZStack {
                Color.black.opacity(frame.scrimOpacity)
                    .ignoresSafeArea(edges: .top)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        dismiss(onDefaultDismiss)
                    }

                content { completion in
                    dismiss(completion)
                }
                .scaleEffect(frame.scale)
                .offset(y: frame.offsetY)
                .opacity(frame.cardOpacity)
            }
        }
        .onAppear {
            resolved = false
            clock.startOpen()
            installKeyMonitor()
        }
        .onDisappear {
            removeKeyMonitor()
        }
    }

    private func dismiss(_ completion: @escaping () -> Void) {
        guard !resolved, !clock.isClosingOrClosed else { return }
        resolved = true
        removeKeyMonitor()
        clock.startClose {
            completion()
        }
    }

    private func installKeyMonitor() {
        removeKeyMonitor()
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            if event.keyCode == 53 {
                dismiss(onDefaultDismiss)
                return nil
            }
            return event
        }
    }

    private func removeKeyMonitor() {
        if let keyMonitor {
            NSEvent.removeMonitor(keyMonitor)
            self.keyMonitor = nil
        }
    }
}

struct ResumeSessionModalOverlay: View {
    let info: ResumableSessionInfo
    let onFinish: (Bool) -> Void

    @ViewState private var chosenResume = false

    var body: some View {
        InAppModalOverlay(onDefaultDismiss: {
            onFinish(false)
        }) { dismissWith in
            ResumeSessionPromptView(info: info) { resume in
                chosenResume = resume
                dismissWith {
                    onFinish(chosenResume)
                }
            }
        }
        .onAppear {
            chosenResume = false
        }
    }
}

struct ResumeSessionPromptView: View {
    let info: ResumableSessionInfo
    let onResolve: (Bool) -> Void

    var body: some View {
        let gapMinutes = max(1, Int(Date().timeIntervalSince(info.endedAt) / 60))
        let name = info.customTitle ?? info.endedAt.formatted(.dateTime.hour().minute())
        let endedText = info.endedAt.formatted(.dateTime.hour().minute())

        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center, spacing: 12) {
                Image(systemName: "clock.arrow.2.circlepath")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color.accentColor)
                    .frame(width: 36, height: 36)
                    .background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 9))

                Text("发现未封存的充电记录")
                    .font(Theme.large.weight(.semibold))
                    .foregroundStyle(.primary)
                Spacer(minLength: 4)
                Button {
                    onResolve(false)
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 10.5, weight: .semibold))
                        .foregroundStyle(.primary.opacity(0.68))
                        .frame(width: 24, height: 24)
                        .background(Color.primary.opacity(0.08), in: Circle())
                }
                .buttonStyle(.plain)
                .keyboardShortcut(.cancelAction)
                .help("关闭（暂不续接，默认开启新一段）")
                .accessibilityLabel("关闭")
            }

            VStack(alignment: .leading, spacing: 10) {
                summaryRow("记录名称", value: name, emphasized: true)
                Divider().opacity(0.75)
                summaryRow("中断时间", value: "\(endedText) · 距今约 \(gapMinutes) 分钟", emphasized: false)
                Divider().opacity(0.75)
                summaryRow("已累计能量", value: captureEnergyText(info.energyWh), emphasized: true)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.border, lineWidth: 1))

            HStack(spacing: 10) {
                Spacer(minLength: 0)
                Button("开启新一段") {
                    onResolve(false)
                }
                .buttonStyle(.bordered)
                .controlSize(.regular)
                .fixedSize()
                Button("继续上一段") {
                    onResolve(true)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.regular)
                .fixedSize()
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(20)
        .frame(width: 420)
        .fixedSize(horizontal: false, vertical: true)
        .background(Color(nsColor: .windowBackgroundColor).opacity(0.96), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.14), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.32), radius: 22, x: 0, y: 10)
        .shadow(color: .black.opacity(0.10), radius: 4, x: 0, y: 1)
        .tint(.blue)
        .font(Theme.small)
    }

    private func summaryRow(_ title: String, value: String, emphasized: Bool) -> some View {
        HStack(spacing: 12) {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer(minLength: 8)
            Text(value)
                .font(.system(size: 12.5, weight: emphasized ? .semibold : .regular).monospacedDigit())
                .foregroundStyle(.primary)
                .lineLimit(1)
        }
    }
}
#endif
