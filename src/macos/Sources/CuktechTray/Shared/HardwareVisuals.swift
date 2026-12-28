#if os(macOS)
import AppKit
import SwiftUI

enum ChargerHardwareAsset {
    static let deviceImage: NSImage? = {
        guard let url = Bundle.main.url(forResource: "UltraTree-device", withExtension: "png") else { return nil }
        return NSImage(contentsOf: url)
    }()
}

/// 写实充电器机身缩略图（直接复用安装包内实体图，零额外 3D/Metal 内存开销）。
struct ChargerThumbnailView: View {
    var activePorts: Set<Int> = []
    var width: CGFloat = 46
    var height: CGFloat = 62
    var showLivePulse = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ViewState private var pulsing = false

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            if let image = ChargerHardwareAsset.deviceImage {
                Image(nsImage: image)
                    .resizable()
                    .interpolation(.high)
                    .aspectRatio(contentMode: .fit)
                    .frame(width: width, height: height)
                    .shadow(color: .black.opacity(0.24), radius: 5, y: 2)
            } else {
                RoundedRectangle(cornerRadius: max(6, width * 0.18))
                    .fill(LinearGradient(
                        colors: [Color(white: 0.86), Color(white: 0.62)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: width * 0.78, height: height * 0.88)
                    .overlay(
                        RoundedRectangle(cornerRadius: max(6, width * 0.18))
                            .strokeBorder(Color.white.opacity(0.45), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.2), radius: 4, y: 2)
            }

            if showLivePulse {
                ZStack {
                    if !reduceMotion && NSApp.isActive {
                        Circle()
                            .stroke(Color.red.opacity(pulsing ? 0 : 0.6), lineWidth: 1.8)
                            .frame(width: 9, height: 9)
                            .scaleEffect(pulsing ? 2.1 : 1.0)
                    }
                    Circle()
                        .fill(Color.red)
                        .frame(width: 8, height: 8)
                        .overlay(Circle().stroke(Color.white.opacity(0.85), lineWidth: 1.2))
                }
                .frame(width: 14, height: 14)
                .offset(x: 2, y: 1)
                .onAppear {
                    guard !reduceMotion else { return }
                    withAnimation(.easeOut(duration: 1.4).repeatForever(autoreverses: false)) {
                        pulsing = true
                    }
                }
            } else if !activePorts.isEmpty {
                Circle()
                    .fill(Theme.ok)
                    .frame(width: 7, height: 7)
                    .overlay(Circle().stroke(Color.white.opacity(0.85), lineWidth: 1))
                    .shadow(color: Theme.ok.opacity(0.6), radius: 3)
                    .offset(x: 1, y: 1)
            }
        }
        .frame(width: width, height: height)
        .accessibilityHidden(true)
    }
}

/// 拟真金属 USB-C / USB-A 物理接口，呼应 CUKTECH 10 Ultra 面板质感。
struct RealisticPortSocket: View {
    let portIndex: Int
    let active: Bool
    let color: Color
    var scale: CGFloat = 1.0

    private var isUSBA: Bool { portIndex == 4 }

    var body: some View {
        let width = 28 * scale
        let height = (isUSBA ? 13 : 12) * scale
        let bezelGradient = LinearGradient(
            colors: [
                Color(white: 0.78),
                Color(white: 0.48),
                Color(white: 0.66)
            ],
            startPoint: .top,
            endPoint: .bottom
        )

        Group {
            if isUSBA {
                let corner = max(1.5, 2.6 * scale)
                RoundedRectangle(cornerRadius: corner)
                    .fill(bezelGradient)
                    .frame(width: width, height: height)
                    .overlay {
                        RoundedRectangle(cornerRadius: corner)
                            .strokeBorder(Color.white.opacity(0.45), lineWidth: max(0.5, 0.7 * scale))
                    }
                    .overlay {
                        let inset = 1.6 * scale
                        let innerCorner = max(1.0, corner - 0.8 * scale)
                        RoundedRectangle(cornerRadius: innerCorner)
                            .fill(Color(white: 0.08))
                            .padding(inset)
                            .overlay(alignment: .top) {
                                // USB-A 上半部胶舌 + 金属触点
                                let tongueHeight = max(2.2, (height - inset * 2) * 0.42)
                                ZStack(alignment: .bottom) {
                                    RoundedRectangle(cornerRadius: max(0.6, 1.0 * scale))
                                        .fill(active ? color : Color.white.opacity(0.24))
                                        .shadow(color: active ? color.opacity(0.65) : .clear, radius: 2.5 * scale)
                                    HStack(spacing: max(1.2, 2.8 * scale)) {
                                        ForEach(0..<4, id: \.self) { _ in
                                            Rectangle()
                                                .fill(Color(red: 0.94, green: 0.83, blue: 0.52).opacity(active ? 0.9 : 0.45))
                                                .frame(width: max(0.8, 1.8 * scale), height: max(0.8, 1.4 * scale))
                                        }
                                    }
                                }
                                .frame(height: tongueHeight)
                                .padding(.horizontal, inset + 1.4 * scale)
                                .padding(.top, inset + 0.7 * scale)
                            }
                    }
            } else {
                Capsule()
                    .fill(bezelGradient)
                    .frame(width: width, height: height)
                    .overlay {
                        Capsule()
                            .strokeBorder(Color.white.opacity(0.45), lineWidth: max(0.5, 0.7 * scale))
                    }
                    .overlay {
                        let inset = 1.8 * scale
                        Capsule()
                            .fill(Color(white: 0.08))
                            .padding(inset)
                            .overlay {
                                Capsule()
                                    .fill(active ? color : Color.white.opacity(0.24))
                                    .frame(width: width * 0.54, height: max(1.6, 3.0 * scale))
                                    .overlay {
                                        if active {
                                            Capsule()
                                                .fill(Color.white.opacity(0.45))
                                                .frame(width: width * 0.42, height: max(0.7, 1.0 * scale))
                                        }
                                    }
                                    .shadow(color: active ? color.opacity(0.7) : .clear, radius: 2.5 * scale)
                            }
                    }
            }
        }
        .shadow(color: .black.opacity(0.18), radius: 1.5 * scale, y: 0.8 * scale)
        .accessibilityHidden(true)
    }
}

/// 侧栏列表使用的微缩四口面板槽位，用真实接口点亮状态替代纯文字列表。
struct MiniPortBayIndicator: View {
    let ports: [(portIndex: Int, active: Bool)]
    var isSelected = false

    var body: some View {
        HStack(spacing: 2.5) {
            ForEach(ports, id: \.portIndex) { item in
                let color = Theme.portColors[max(0, min(3, item.portIndex - 1))]
                RealisticPortSocket(portIndex: item.portIndex, active: item.active, color: color, scale: 0.44)
            }
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 2.5)
        .background(
            isSelected ? Color.black.opacity(0.32) : Color(white: 0.14).opacity(0.82),
            in: RoundedRectangle(cornerRadius: 5)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 5)
                .strokeBorder(isSelected ? Color.white.opacity(0.36) : Color.white.opacity(0.14), lineWidth: 0.8)
        )
        .accessibilityHidden(true)
    }
}
#endif
