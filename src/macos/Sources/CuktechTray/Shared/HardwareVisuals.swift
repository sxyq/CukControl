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

// MARK: - 写实线材材质渲染

private struct CableMaterialSpec {
    let shellColors: [Color]
    let shellAccent: Color?
    let ribbedCollar: Bool
    let bodyColors: [Color]
    let weavePrimary: Color?
    let weaveSecondary: Color?
    let weavePitch: CGFloat
    let highGloss: Bool
    let matteDiffuse: Bool
    let borderColor: Color
}

private func cableMaterialSpec(_ kind: CableMaterialKind) -> CableMaterialSpec {
    switch kind {
    case .nylonBraided:
        return CableMaterialSpec(
            shellColors: [Color(red: 0.34, green: 0.45, blue: 0.62), Color(red: 0.19, green: 0.27, blue: 0.40), Color(red: 0.13, green: 0.19, blue: 0.30)],
            shellAccent: Color(red: 0.52, green: 0.72, blue: 0.96),
            ribbedCollar: true,
            bodyColors: [Color(red: 0.24, green: 0.43, blue: 0.72), Color(red: 0.18, green: 0.34, blue: 0.60), Color(red: 0.10, green: 0.19, blue: 0.36)],
            weavePrimary: Color(red: 0.52, green: 0.73, blue: 0.98).opacity(0.75),
            weaveSecondary: Color(red: 0.08, green: 0.13, blue: 0.24).opacity(0.72),
            weavePitch: 4.2,
            highGloss: false,
            matteDiffuse: false,
            borderColor: Color.black.opacity(0.24)
        )
    case .softSilicone:
        return CableMaterialSpec(
            shellColors: [Color(red: 0.24, green: 0.67, blue: 0.61), Color(red: 0.14, green: 0.53, blue: 0.48), Color(red: 0.09, green: 0.38, blue: 0.34)],
            shellAccent: nil,
            ribbedCollar: false,
            bodyColors: [Color(red: 0.29, green: 0.74, blue: 0.68), Color(red: 0.16, green: 0.60, blue: 0.54), Color(red: 0.09, green: 0.42, blue: 0.38)],
            weavePrimary: nil,
            weaveSecondary: nil,
            weavePitch: 0,
            highGloss: false,
            matteDiffuse: true,
            borderColor: Color.black.opacity(0.18)
        )
    case .kevlarBraided:
        return CableMaterialSpec(
            shellColors: [Color(white: 0.24), Color(white: 0.13), Color(white: 0.08)],
            shellAccent: Color(red: 0.90, green: 0.64, blue: 0.20),
            ribbedCollar: true,
            bodyColors: [Color(white: 0.22), Color(white: 0.14), Color(white: 0.07)],
            weavePrimary: Color(red: 0.92, green: 0.66, blue: 0.22).opacity(0.88),
            weaveSecondary: Color(white: 0.05).opacity(0.85),
            weavePitch: 3.8,
            highGloss: false,
            matteDiffuse: false,
            borderColor: Color.black.opacity(0.32)
        )
    case .liquidSilicone:
        return CableMaterialSpec(
            shellColors: [Color(red: 0.66, green: 0.55, blue: 0.85), Color(red: 0.51, green: 0.40, blue: 0.71), Color(red: 0.36, green: 0.26, blue: 0.54)],
            shellAccent: Color.white.opacity(0.55),
            ribbedCollar: false,
            bodyColors: [Color(red: 0.72, green: 0.61, blue: 0.90), Color(red: 0.55, green: 0.43, blue: 0.75), Color(red: 0.38, green: 0.27, blue: 0.58)],
            weavePrimary: nil,
            weaveSecondary: nil,
            weavePitch: 0,
            highGloss: true,
            matteDiffuse: false,
            borderColor: Color.black.opacity(0.20)
        )
    case .matteTPE:
        return CableMaterialSpec(
            shellColors: [Color(white: 0.93), Color(white: 0.83), Color(white: 0.70)],
            shellAccent: nil,
            ribbedCollar: true,
            bodyColors: [Color(white: 0.94), Color(white: 0.84), Color(white: 0.68)],
            weavePrimary: nil,
            weaveSecondary: nil,
            weavePitch: 0,
            highGloss: false,
            matteDiffuse: true,
            borderColor: Color.black.opacity(0.24)
        )
    case .alloyBraided:
        return CableMaterialSpec(
            shellColors: [Color(white: 0.84), Color(white: 0.58), Color(white: 0.72)],
            shellAccent: Color.white.opacity(0.75),
            ribbedCollar: true,
            bodyColors: [Color(white: 0.74), Color(white: 0.50), Color(white: 0.32)],
            weavePrimary: Color(white: 0.92).opacity(0.84),
            weaveSecondary: Color(white: 0.24).opacity(0.72),
            weavePitch: 3.6,
            highGloss: false,
            matteDiffuse: false,
            borderColor: Color.black.opacity(0.26)
        )
    }
}

private func drawCableCord(in context: inout GraphicsContext, rect: CGRect,
                           spec: CableMaterialSpec, pitchScale: CGFloat = 1.0,
                           roundLeft: Bool = false, roundRight: Bool = true) {
    let r = rect.height * 0.5
    let path: Path
    if roundLeft && roundRight {
        path = Path(roundedRect: rect, cornerRadius: r)
    } else {
        path = Path(roundedRect: rect, cornerRadii: RectangleCornerRadii(
            topLeading: roundLeft ? r : 1,
            bottomLeading: roundLeft ? r : 1,
            bottomTrailing: roundRight ? r : 1,
            topTrailing: roundRight ? r : 1
        ))
    }

    context.drawLayer { layer in
        layer.clip(to: path)
        layer.fill(
            Path(rect),
            with: .linearGradient(
                Gradient(colors: spec.bodyColors),
                startPoint: CGPoint(x: rect.midX, y: rect.minY),
                endPoint: CGPoint(x: rect.midX, y: rect.maxY)
            )
        )

        if let weaveA = spec.weavePrimary, let weaveB = spec.weaveSecondary, spec.weavePitch > 0 {
            let pitch = spec.weavePitch * pitchScale
            let slope = rect.height * 0.88
            let lineWidth = max(1.0, 1.35 * pitchScale)
            var x = rect.minX - slope
            while x <= rect.maxX + slope {
                var slash = Path()
                slash.move(to: CGPoint(x: x - slope * 0.5, y: rect.maxY + 1))
                slash.addLine(to: CGPoint(x: x + slope * 0.5, y: rect.minY - 1))
                layer.stroke(slash, with: .color(weaveB), lineWidth: lineWidth)

                var back = Path()
                back.move(to: CGPoint(x: x - slope * 0.5, y: rect.minY - 1))
                back.addLine(to: CGPoint(x: x + slope * 0.5, y: rect.maxY + 1))
                layer.stroke(back, with: .color(weaveA), lineWidth: lineWidth * 0.92)
                x += pitch
            }
            // 上高光与下暗边，强化圆柱立体包覆感
            layer.fill(
                Path(CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: rect.height * 0.34)),
                with: .linearGradient(
                    Gradient(colors: [Color.white.opacity(0.28), .clear]),
                    startPoint: CGPoint(x: rect.midX, y: rect.minY),
                    endPoint: CGPoint(x: rect.midX, y: rect.minY + rect.height * 0.34)
                )
            )
            layer.fill(
                Path(CGRect(x: rect.minX, y: rect.maxY - rect.height * 0.36, width: rect.width, height: rect.height * 0.36)),
                with: .linearGradient(
                    Gradient(colors: [.clear, Color.black.opacity(0.32)]),
                    startPoint: CGPoint(x: rect.midX, y: rect.maxY - rect.height * 0.36),
                    endPoint: CGPoint(x: rect.midX, y: rect.maxY)
                )
            )
        } else if spec.highGloss {
            // 液态硅胶：锐利玻璃态高光带 + 底部微反光
            let bandY = rect.minY + rect.height * 0.22
            layer.fill(
                Path(CGRect(x: rect.minX, y: bandY - 1.2, width: rect.width, height: max(2.0, rect.height * 0.26))),
                with: .color(Color.white.opacity(0.34))
            )
            var gloss = Path()
            gloss.move(to: CGPoint(x: rect.minX, y: bandY))
            gloss.addLine(to: CGPoint(x: rect.maxX, y: bandY))
            layer.stroke(gloss, with: .color(Color.white.opacity(0.86)), lineWidth: max(1.1, rect.height * 0.14))
            layer.fill(
                Path(CGRect(x: rect.minX, y: rect.maxY - rect.height * 0.2, width: rect.width, height: rect.height * 0.2)),
                with: .color(Color.white.opacity(0.16))
            )
        } else if spec.matteDiffuse {
            // 亲肤硅胶 / 原装 TPE：柔雾漫反射高光带
            let bandRect = CGRect(x: rect.minX, y: rect.minY + rect.height * 0.14, width: rect.width, height: rect.height * 0.36)
            layer.fill(
                Path(bandRect),
                with: .linearGradient(
                    Gradient(colors: [Color.white.opacity(0.24), .clear]),
                    startPoint: CGPoint(x: bandRect.midX, y: bandRect.minY),
                    endPoint: CGPoint(x: bandRect.midX, y: bandRect.maxY)
                )
            )
        }
    }

    context.stroke(path, with: .color(spec.borderColor), lineWidth: 0.75)
}

/// 设置页卡片内使用的整条拟真线材组装预览（金属插头 → 材质外壳 → 应力网尾 → 线身纹理）。
struct RealisticCableAssemblyView: View {
    let kind: CableMaterialKind
    var isUSBA: Bool = false

    var body: some View {
        let spec = cableMaterialSpec(kind)
        Canvas { context, size in
            let midY = size.height * 0.5
            let plugWidth: CGFloat = isUSBA ? 14 : 10
            let plugHeight: CGFloat = isUSBA ? 11.5 : 8.5
            let shellWidth: CGFloat = 21
            let shellHeight: CGFloat = 15.5
            let collarWidth: CGFloat = 7
            let cordHeight: CGFloat = 10.5

            let plugRect = CGRect(x: 2, y: midY - plugHeight * 0.5, width: plugWidth, height: plugHeight)
            let shellRect = CGRect(x: plugRect.maxX - 1, y: midY - shellHeight * 0.5, width: shellWidth, height: shellHeight)
            let collarRect = CGRect(x: shellRect.maxX - 0.5, y: midY - (cordHeight + 2) * 0.5, width: collarWidth, height: cordHeight + 2)
            let cordStart = collarRect.maxX - 1
            let cordRect = CGRect(x: cordStart, y: midY - cordHeight * 0.5, width: max(20, size.width - cordStart - 2), height: cordHeight)

            // 1. 线身主体（先绘制在网尾后方）
            drawCableCord(in: &context, rect: cordRect, spec: spec, pitchScale: 1.0, roundLeft: false, roundRight: true)

            // 2. 金属插头舌片 / 外壳
            let plugPath = Path(roundedRect: plugRect, cornerRadius: isUSBA ? 1.8 : 3.2)
            context.fill(
                plugPath,
                with: .linearGradient(
                    Gradient(colors: [Color(white: 0.88), Color(white: 0.62), Color(white: 0.78)]),
                    startPoint: CGPoint(x: plugRect.midX, y: plugRect.minY),
                    endPoint: CGPoint(x: plugRect.midX, y: plugRect.maxY)
                )
            )
            context.stroke(plugPath, with: .color(Color.black.opacity(0.28)), lineWidth: 0.65)
            if isUSBA {
                let holeY1 = midY - plugHeight * 0.24
                let holeY2 = midY + plugHeight * 0.10
                for y in [holeY1, holeY2] {
                    context.fill(
                        Path(roundedRect: CGRect(x: plugRect.minX + 3.5, y: y, width: 3.4, height: 1.8), cornerRadius: 0.5),
                        with: .color(Color(white: 0.22))
                    )
                }
            }

            // 3. 应力护套 / 网尾
            let collarPath = Path(roundedRect: collarRect, cornerRadius: 2.2)
            context.fill(
                collarPath,
                with: .linearGradient(
                    Gradient(colors: spec.shellColors),
                    startPoint: CGPoint(x: collarRect.midX, y: collarRect.minY),
                    endPoint: CGPoint(x: collarRect.midX, y: collarRect.maxY)
                )
            )
            if spec.ribbedCollar {
                for offset in [2.2, 4.4] {
                    var groove = Path()
                    groove.move(to: CGPoint(x: collarRect.minX + offset, y: collarRect.minY + 1))
                    groove.addLine(to: CGPoint(x: collarRect.minX + offset, y: collarRect.maxY - 1))
                    context.stroke(groove, with: .color(Color.black.opacity(0.30)), lineWidth: 0.85)
                }
            }

            // 4. 材质适配接头壳体
            let shellPath = Path(roundedRect: shellRect, cornerRadius: 3.4)
            context.fill(
                shellPath,
                with: .linearGradient(
                    Gradient(colors: spec.shellColors),
                    startPoint: CGPoint(x: shellRect.midX, y: shellRect.minY),
                    endPoint: CGPoint(x: shellRect.midX, y: shellRect.maxY)
                )
            )
            if let accent = spec.shellAccent {
                let ring = CGRect(x: shellRect.minX + 3.2, y: shellRect.minY + 1, width: 1.8, height: shellRect.height - 2)
                context.fill(Path(ring), with: .color(accent))
            }
            if spec.highGloss {
                let shine = CGRect(x: shellRect.minX + 2, y: shellRect.minY + 2.5, width: shellRect.width - 4, height: 2.0)
                context.fill(Path(roundedRect: shine, cornerRadius: 1), with: .color(Color.white.opacity(0.55)))
            }
            context.stroke(shellPath, with: .color(spec.borderColor), lineWidth: 0.75)
        }
        .shadow(color: .black.opacity(0.16), radius: 2, y: 1)
        .accessibilityHidden(true)
    }
}

/// 线材下拉按钮与弹窗条目内使用的放大材质采样块。
struct RealisticCableSwatch: View {
    let kind: CableMaterialKind
    var showConnectorCap: Bool = false

    var body: some View {
        let spec = cableMaterialSpec(kind)
        Canvas { context, size in
            if showConnectorCap {
                let shellRect = CGRect(x: 1, y: size.height * 0.14, width: size.width * 0.34, height: size.height * 0.72)
                let cordH = size.height * 0.54
                let cordRect = CGRect(x: shellRect.maxX - 1.5, y: (size.height - cordH) * 0.5, width: size.width - shellRect.maxX + 0.5, height: cordH)
                drawCableCord(in: &context, rect: cordRect, spec: spec, pitchScale: 1.0, roundLeft: false, roundRight: true)

                let shellPath = Path(roundedRect: shellRect, cornerRadius: 3.5)
                context.fill(
                    shellPath,
                    with: .linearGradient(
                        Gradient(colors: spec.shellColors),
                        startPoint: CGPoint(x: shellRect.midX, y: shellRect.minY),
                        endPoint: CGPoint(x: shellRect.midX, y: shellRect.maxY)
                    )
                )
                if let accent = spec.shellAccent {
                    context.fill(
                        Path(CGRect(x: shellRect.minX + 2.5, y: shellRect.minY + 1, width: 1.6, height: shellRect.height - 2)),
                        with: .color(accent)
                    )
                }
                context.stroke(shellPath, with: .color(spec.borderColor), lineWidth: 0.75)
            } else {
                let cordRect = CGRect(x: 0.5, y: 0.5, width: size.width - 1, height: size.height - 1)
                drawCableCord(in: &context, rect: cordRect, spec: spec, pitchScale: 0.92, roundLeft: true, roundRight: true)
            }
        }
        .shadow(color: .black.opacity(0.12), radius: 1, y: 0.5)
        .accessibilityHidden(true)
    }
}

/// 在主页 3D/实机视图与端口读数卡片之间按配置材质绘制带真实编织纹或硅胶高光的物理连接线。
func drawRealisticCurvedCable(
    in context: inout GraphicsContext,
    from start: CGPoint,
    to end: CGPoint,
    control1: CGPoint,
    control2: CGPoint,
    kind: CableMaterialKind,
    accentColor: Color,
    emphasized: Bool,
    active: Bool,
    availability: Double
) {
    let spec = cableMaterialSpec(kind)
    let alpha = (emphasized ? 1.0 : (active ? 0.92 : 0.62)) * availability
    let cableWidth: CGFloat = emphasized ? 7.0 : 5.4

    var curve = Path()
    curve.move(to: start)
    curve.addCurve(to: end, control1: control1, control2: control2)

    // 1. 柔和投影
    var shadowCurve = curve
    shadowCurve = shadowCurve.applying(CGAffineTransform(translationX: 0, y: 1.8))
    context.stroke(
        shadowCurve,
        with: .color(Color.black.opacity(0.20 * alpha)),
        style: StrokeStyle(lineWidth: cableWidth + 1.2, lineCap: .round, lineJoin: .round)
    )

    // 2. 带载或高亮状态下的柔和端口晕染
    if active || emphasized {
        context.stroke(
            curve,
            with: .color(accentColor.opacity((emphasized ? 0.34 : 0.18) * alpha)),
            style: StrokeStyle(lineWidth: cableWidth + 3.6, lineCap: .round, lineJoin: .round)
        )
    }

    // 3. 深色外轮廓包边 + 线身渐变底色
    context.stroke(
        curve,
        with: .color(spec.borderColor.opacity(alpha)),
        style: StrokeStyle(lineWidth: cableWidth + 1.3, lineCap: .round, lineJoin: .round)
    )
    context.stroke(
        curve,
        with: .linearGradient(
            Gradient(colors: spec.bodyColors.map { $0.opacity(alpha) }),
            startPoint: start,
            endPoint: end
        ),
        style: StrokeStyle(lineWidth: cableWidth, lineCap: .round, lineJoin: .round)
    )

    func bezierPoint(_ t: CGFloat) -> CGPoint {
        let u = 1 - t
        let tt = t * t
        let uu = u * u
        let uuu = uu * u
        let ttt = tt * t
        let x = uuu * start.x + 3 * uu * t * control1.x + 3 * u * tt * control2.x + ttt * end.x
        let y = uuu * start.y + 3 * uu * t * control1.y + 3 * u * tt * control2.y + ttt * end.y
        return CGPoint(x: x, y: y)
    }

    func bezierTangent(_ t: CGFloat) -> CGPoint {
        let u = 1 - t
        let dx = 3 * u * u * (control1.x - start.x) + 6 * u * t * (control2.x - control1.x) + 3 * t * t * (end.x - control2.x)
        let dy = 3 * u * u * (control1.y - start.y) + 6 * u * t * (control2.y - control1.y) + 3 * t * t * (end.y - control2.y)
        let len = max(0.001, hypot(dx, dy))
        return CGPoint(x: dx / len, y: dy / len)
    }

    let steps = 48
    if let weaveA = spec.weavePrimary, let weaveB = spec.weaveSecondary {
        // 4a. 沿曲线切线法线绘制交叉编织纹理
        let halfW = cableWidth * 0.44
        let cosA: CGFloat = 0.72
        let sinA: CGFloat = 0.69
        for i in 2..<(steps - 1) {
            let t = CGFloat(i) / CGFloat(steps)
            let p = bezierPoint(t)
            let tan = bezierTangent(t)
            let n = CGPoint(x: -tan.y, y: tan.x)
            let diag1 = CGPoint(x: tan.x * cosA + n.x * sinA, y: tan.y * cosA + n.y * sinA)
            let diag2 = CGPoint(x: tan.x * cosA - n.x * sinA, y: tan.y * cosA - n.y * sinA)
            let dir = (i % 2 == 0) ? diag1 : diag2
            let strokeColor = (i % 2 == 0) ? weaveA.opacity(alpha) : weaveB.opacity(alpha)
            var tick = Path()
            tick.move(to: CGPoint(x: p.x - dir.x * halfW, y: p.y - dir.y * halfW))
            tick.addLine(to: CGPoint(x: p.x + dir.x * halfW, y: p.y + dir.y * halfW))
            context.stroke(tick, with: .color(strokeColor), lineWidth: emphasized ? 1.35 : 1.05)
        }
    } else {
        // 4b. 沿曲线上侧生成镜面/柔雾高光与下侧暗边
        var highlightPath = Path()
        var shadePath = Path()
        for i in 0...steps {
            let t = CGFloat(i) / CGFloat(steps)
            let p = bezierPoint(t)
            let tan = bezierTangent(t)
            let n = CGPoint(x: -tan.y, y: tan.x)
            let hi = CGPoint(x: p.x - n.x * cableWidth * 0.22, y: p.y - n.y * cableWidth * 0.22)
            let lo = CGPoint(x: p.x + n.x * cableWidth * 0.26, y: p.y + n.y * cableWidth * 0.26)
            if i == 0 {
                highlightPath.move(to: hi)
                shadePath.move(to: lo)
            } else {
                highlightPath.addLine(to: hi)
                shadePath.addLine(to: lo)
            }
        }
        let glossOpacity = spec.highGloss ? 0.82 : 0.28
        context.stroke(
            highlightPath,
            with: .color(Color.white.opacity(glossOpacity * alpha)),
            style: StrokeStyle(lineWidth: spec.highGloss ? 1.35 : 1.6, lineCap: .round, lineJoin: .round)
        )
        context.stroke(
            shadePath,
            with: .color(Color.black.opacity(0.18 * alpha)),
            style: StrokeStyle(lineWidth: 1.2, lineCap: .round, lineJoin: .round)
        )
    }

    // 5. 起始端微型模压插头网尾护套
    let initTan = bezierTangent(0.02)
    let collarEnd = CGPoint(x: start.x + initTan.x * 11, y: start.y + initTan.y * 11)
    var collar = Path()
    collar.move(to: start)
    collar.addLine(to: collarEnd)
    context.stroke(
        collar,
        with: .color((spec.shellColors.dropFirst().first ?? spec.shellColors[0]).opacity(alpha)),
        style: StrokeStyle(lineWidth: cableWidth + 2.4, lineCap: .butt)
    )
    if let shellAccent = spec.shellAccent {
        let bandStart = CGPoint(x: start.x + initTan.x * 3.5, y: start.y + initTan.y * 3.5)
        let bandEnd = CGPoint(x: start.x + initTan.x * 5.6, y: start.y + initTan.y * 5.6)
        var band = Path()
        band.move(to: bandStart)
        band.addLine(to: bandEnd)
        context.stroke(
            band,
            with: .color(shellAccent.opacity(alpha)),
            style: StrokeStyle(lineWidth: cableWidth + 2.4, lineCap: .butt)
        )
    }
}
#endif
