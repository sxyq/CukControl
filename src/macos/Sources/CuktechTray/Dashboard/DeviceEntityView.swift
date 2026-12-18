import AppKit
import CoreImage
import SwiftUI
import CuktechCore

struct DeviceEntityView: View, Animatable {
    @ObservedObject var model: PanelModel
    let snapshot: DeviceSnapshot
    @Binding var selectedPort: Int
    var modeEmphasis = false
    var previewMode = false
    var expansion: CGFloat = 0
    var previewProgress: CGFloat = 0
    var classicDeviceView = false
    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(expansion, previewProgress) }
        set { expansion = newValue.first; previewProgress = newValue.second }
    }
    @ViewState private var sceneUnavailable = false
    @ViewState private var hoveredPort: Int?
    @ViewState private var portAnchors: [ChargerPortAnchor?] = []
    @ViewState private var deviceBounds = CGRect.zero
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private var viewpoint: ChargerViewpoint { model.deviceViewpoint }
    private var poseRequest: Int { model.devicePoseRequest }
    private var classic: Bool { classicDeviceView && !previewMode && !modeEmphasis }
    private var showingClassic: Bool { classic || sceneUnavailable }

    var body: some View {
        let p = min(1, max(0, expansion))
        let preview = min(1, max(0, previewProgress))
        return VStack(spacing: 5 * preview) {
            GeometryReader { [model] container in
                let spacing = DashboardLayoutMetrics.modelPortSpacing
                let usableWidth = max(0, container.size.width - spacing)
                let cardWidth = min(usableWidth,
                                    min(DashboardLayoutMetrics.portMaximumWidth,
                                        max(DashboardLayoutMetrics.portMinimumWidth,
                                            usableWidth * DashboardLayoutMetrics.portWidthFraction)))
                let monitorWidth = max(0, usableWidth - cardWidth)
                let modelWidth = monitorWidth * (1 - p) + container.size.width * p
                let animatedCardWidth = cardWidth * (1 - p)
                HStack(spacing: spacing * (1 - p)) {
                ZStack {
                    GeometryReader { proxy in
                        ZStack {
                            ChargerSceneView(model: model, snapshot: snapshot, selectedPort: selectedPort, hoveredPort: hoveredPort, viewpoint: viewpoint,
                                             poseRequest: poseRequest, modeEmphasis: modeEmphasis, reduceMotion: reduceMotion,
                                             sceneVisible: !showingClassic,
                                             onRotate: { [weak model] in model?.deviceViewpoint = .free }, onSelect: { selectedPort = $0 },
                                             onHover: { hoveredPort = $0 }, onProject: { points, bounds in
                                                 portAnchors = points; deviceBounds = bounds
                                             }, onUnavailable: { sceneUnavailable = true })
                                .opacity(showingClassic ? 0 : 1)
                                .allowsHitTesting(!showingClassic)
                                .accessibilityHidden(showingClassic)
                                .accessibilityLabel("AD1204U 三维实体，拖动旋转，点击接口选择端口")
                            if showingClassic {
                                ClassicDeviceView(snapshot: snapshot, selectedPort: $selectedPort, hoveredPort: $hoveredPort)
                            }
                        }
                        .frame(width: proxy.size.width, height: proxy.size.height)
                        .anchorPreference(key: PortCardBounds.self, value: .bounds) { [0: $0] }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
                .frame(width: modelWidth,
                       height: container.size.height)
                    VStack(spacing: 6) {
                        ForEach(snapshot.ports, id: \.index) { port in
                            let channel = snapshot.pairMerged && port.index >= 3 ? snapshot.mergedOwner : port.index
                            let color = Theme.portColors[channel - 1]
                            let selected = selectedPort == port.index || (snapshot.pairMerged && selectedPort >= 3 && port.index >= 3)
                            Button { selectedPort = port.index } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Circle().fill(color).frame(width: 5, height: 5)
                                        Text(snapshot.rowName(port)).font(Theme.small.weight(.semibold))
                                    }
                                    Text(readout(port)).font(Theme.medium.weight(.medium))
                                        .lineLimit(1).fixedSize(horizontal: true, vertical: false)
                                        .monospacedDigit().contentTransition(.numericText())
                                }
                                .foregroundStyle(selected ? color : .primary)
                                .padding(.horizontal, 11).padding(.vertical, 5)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(selected ? color.opacity(0.07) : Theme.card, in: RoundedRectangle(cornerRadius: 10))
                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(selected ? color.opacity(0.4) : Theme.border, lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                            .onHover { hoveredPort = $0 ? port.index : nil }
                            .anchorPreference(key: PortCardBounds.self, value: .bounds) { [port.index: $0] }
                            .accessibilityLabel("选择实体端口 \(port.name)，\(readout(port))")
                            .accessibilityAddTraits(selected ? .isSelected : [])
                        }
                    }
                    .frame(width: animatedCardWidth)
                    .opacity(1 - p).clipped()
                    .allowsHitTesting(!modeEmphasis && !previewMode)
                    .accessibilityHidden(modeEmphasis || previewMode)
                    .animation(reduceMotion ? nil : .easeOut(duration: 0.16), value: selectedPort)
            }
            .overlayPreferenceValue(PortCardBounds.self) { cards in
                GeometryReader { geometry in
                    Canvas { context, _ in
                        guard let sceneAnchor = cards[0] else { return }
                        let sceneFrame = geometry[sceneAnchor]
                        guard sceneFrame.width > 1, sceneFrame.height > 1 else { return }
                        let image = ClassicDeviceView.imageFrame(in: sceneFrame.size)
                        let bodyBounds = showingClassic
                            ? CGRect(x: image.minX / sceneFrame.width, y: image.minY / sceneFrame.height,
                                     width: image.width / sceneFrame.width, height: image.height / sceneFrame.height)
                            : deviceBounds
                        let points = showingClassic ? ClassicDeviceView.anchors(in: sceneFrame.size) : portAnchors
                        guard bodyBounds.width > 0, bodyBounds.height > 0 else { return }
                        for port in snapshot.ports {
                            let index = port.index - 1
                            let channel = snapshot.pairMerged && port.index >= 3 ? snapshot.mergedOwner : port.index
                            let reading = snapshot.ports[channel - 1]
                            guard points.indices.contains(index), let projection = points[index],
                                  let anchor = cards[port.index] else { continue }
                            let center = CGPoint(x: sceneFrame.minX + projection.center.x * sceneFrame.width,
                                                 y: sceneFrame.minY + projection.center.y * sceneFrame.height)
                            let card = geometry[anchor]
                            let end = CGPoint(x: card.minX - 5, y: card.midY)
                            let emphasized = selectedPort == port.index || hoveredPort == port.index ||
                                (snapshot.pairMerged && (selectedPort >= 3 || (hoveredPort ?? 0) >= 3) && port.index >= 3)
                            let color = Theme.portColors[channel - 1]
                            let availability = snapshot.connected && port.enabled && reading.hasData ? 1.0 : 0.45
                            let handle = (end.x - center.x) * 0.45
                            var line = Path()
                            line.move(to: center)
                            line.addCurve(to: end,
                                          control1: CGPoint(x: center.x + handle, y: center.y),
                                          control2: CGPoint(x: end.x - handle, y: end.y))
                            context.stroke(line, with: .color(color.opacity((emphasized ? 0.9 : 0.28) * availability)),
                                           style: StrokeStyle(lineWidth: emphasized ? 1.3 : 0.75, lineCap: .round, lineJoin: .round))
                            let ring = Path(ellipseIn: CGRect(x: center.x - 3.5, y: center.y - 3.5, width: 7, height: 7))
                            context.fill(ring, with: .color(color.opacity((emphasized ? 0.16 : 0.08) * availability)))
                            context.stroke(ring, with: .color(color.opacity((emphasized ? 0.95 : 0.55) * availability)),
                                           lineWidth: emphasized ? 1.3 : 0.8)
                        }
                    }
                    .opacity(1 - p)
                }
                .allowsHitTesting(false)
            }
            }
            previewAngles
                .frame(height: 54 * preview)
                .opacity(preview).clipped()
                .allowsHitTesting(previewMode).accessibilityHidden(!previewMode)
        }
        .onAppear { model.setDeviceViewpoint(.front, animated: false) }
        .onChange(of: modeEmphasis ? 1 : previewMode ? 2 : 0) { _, state in
            if state == 0 { model.setDeviceViewpoint(.front, animated: !reduceMotion) }
        }
        .onChange(of: showingClassic) { _, _ in
            hoveredPort = nil
            portAnchors = []
            deviceBounds = .zero
        }
    }

    private var previewAngles: some View {
        HStack(spacing: 8) {
            ForEach([ChargerViewpoint.front, .ports, .back]) { angle in
                let selected = viewpoint == angle
                Button {
                    model.setDeviceViewpoint(angle, animated: !reduceMotion)
                } label: {
                    VStack(spacing: 5) {
                        Image(systemName: angle == .front ? "rectangle.portrait" : angle == .ports ? "rectangle.inset.filled" : "rectangle.portrait.fill")
                            .font(Theme.medium.weight(.medium))
                        Text(angle.rawValue).font(Theme.small.weight(.medium)).lineLimit(1)
                    }
                    .foregroundStyle(selected ? Color.accentColor : Theme.dim)
                    .frame(maxWidth: .infinity).frame(height: 54)
                    .background(selected ? Color.accentColor.opacity(0.09) : Theme.card,
                                in: RoundedRectangle(cornerRadius: 11))
                    .overlay(RoundedRectangle(cornerRadius: 11)
                        .stroke(selected ? Color.accentColor.opacity(0.42) : Theme.border, lineWidth: 1))
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
            Button { model.setDeviceViewpoint(.front, animated: !reduceMotion) } label: {
                VStack(spacing: 5) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(Theme.medium.weight(.medium))
                    Text("复位").font(Theme.small.weight(.medium)).lineLimit(1)
                }
                .foregroundStyle(Theme.dim)
                .frame(maxWidth: .infinity).frame(height: 54)
                .background(Theme.card, in: RoundedRectangle(cornerRadius: 11))
                .overlay(RoundedRectangle(cornerRadius: 11).stroke(Theme.border, lineWidth: 1))
            }
            .buttonStyle(.plain)
        }
        .animation(reduceMotion ? nil : DashboardPresentation.animation, value: viewpoint)
    }

    private func readout(_ port: PortSlot) -> String {
        guard snapshot.connected else { return "已断开" }
        if snapshot.isMergedPassenger(port) { return "共用 C3+A" }
        guard port.enabled else { return "已关闭" }
        guard port.hasData else { return "等待读数" }
        return snapshot.rowWattsText(port)
    }
}

private struct ClassicDeviceView: View {
    let snapshot: DeviceSnapshot
    @Binding var selectedPort: Int
    @Binding var hoveredPort: Int?
    @StateObject private var assets = ClassicDeviceAssets()
    // 正式透明机身图为 542×753；接口坐标同时用于点击区域与引线。
    private static let centers: [CGPoint] = [
        CGPoint(x: 359.0 / 542, y: 626.0 / 753), CGPoint(x: 314.0 / 542, y: 647.0 / 753),
        CGPoint(x: 262.0 / 542, y: 666.0 / 753), CGPoint(x: 199.0 / 542, y: 690.0 / 753)
    ]

    static func imageFrame(in size: CGSize) -> CGRect {
        let scale = min(size.width / 542, size.height / 753)
        let width = 542 * scale, height = 753 * scale
        return CGRect(x: (size.width - width) / 2, y: (size.height - height) / 2, width: width, height: height)
    }

    static func anchors(in size: CGSize) -> [ChargerPortAnchor?] {
        let image = imageFrame(in: size)
        return centers.map { point in
            let center = CGPoint(x: (image.minX + point.x * image.width) / size.width,
                                 y: (image.minY + point.y * image.height) / size.height)
            return ChargerPortAnchor(center: center,
                                     outlet: CGPoint(x: center.x, y: center.y + 0.025 * image.height / size.height))
        }
    }

    var body: some View {
        GeometryReader { geometry in
            let image = Self.imageFrame(in: geometry.size)
            ZStack(alignment: .topLeading) {
                if let deviceImage = assets.deviceImage {
                    Image(nsImage: deviceImage)
                        .resizable().interpolation(.high)
                        .frame(width: image.width, height: image.height)
                        .position(x: image.midX, y: image.midY)
                        .accessibilityLabel("AD1204U 真实机身外观")
                    if let screenImage = Self.screenImage(for: snapshot, context: assets.screenContext) {
                        Image(decorative: screenImage, scale: 1)
                            .resizable().interpolation(.high)
                            .frame(width: image.width, height: image.height)
                            .position(x: image.midX, y: image.midY)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                } else {
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color(nsColor: .controlBackgroundColor))
                        .frame(width: image.width, height: image.height)
                        .position(x: image.midX, y: image.midY)
                        .overlay {
                            Text("设备图片不可用")
                                .font(Theme.medium)
                                .foregroundStyle(.secondary)
                        }
                }
                ForEach(snapshot.ports, id: \.index) { port in
                    let point = Self.centers[port.index - 1]
                    let channel = snapshot.pairMerged && port.index >= 3 ? snapshot.mergedOwner : port.index
                    let color = Theme.portColors[channel - 1]
                    let selected = selectedPort == port.index ||
                        (snapshot.pairMerged && selectedPort >= 3 && port.index >= 3)
                    Button { selectedPort = port.index } label: {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(color.opacity(selected || hoveredPort == port.index ? 0.14 : 0.001))
                            .overlay(RoundedRectangle(cornerRadius: 3)
                                .stroke(color.opacity(selected || hoveredPort == port.index ? 0.9 : 0), lineWidth: 1))
                            .frame(width: max(18, image.width * 0.10), height: max(12, image.height * 0.022))
                            .rotationEffect(.degrees(24))
                    }
                    .buttonStyle(.plain)
                    .position(x: image.minX + point.x * image.width, y: image.minY + point.y * image.height)
                    .onHover { hoveredPort = $0 ? port.index : nil }
                    .accessibilityLabel("选择实体端口 \(port.name)")
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
        }
    }

    private static func screenImage(for snapshot: DeviceSnapshot, context: CIContext) -> CGImage? {
        guard let image = ChargerScreen.image(for: snapshot, transparent: true),
              let filter = CIFilter(name: "CIPerspectiveTransform") else { return nil }
        filter.setValue(CIImage(cgImage: image), forKey: kCIInputImageKey)
        filter.setValue(CIVector(x: 374, y: 717), forKey: "inputTopLeft")
        filter.setValue(CIVector(x: 521, y: 677), forKey: "inputTopRight")
        filter.setValue(CIVector(x: 528, y: 403), forKey: "inputBottomRight")
        filter.setValue(CIVector(x: 372, y: 447), forKey: "inputBottomLeft")
        let bounds = CGRect(x: 0, y: 0, width: 542, height: 753)
        guard let output = filter.outputImage?.cropped(to: bounds) else { return nil }
        return context.createCGImage(output, from: bounds)
    }
}

private final class ClassicDeviceAssets: ObservableObject {
    let deviceImage: NSImage? = {
        guard let url = Bundle.main.url(forResource: "UltraTree-device", withExtension: "png") else { return nil }
        return NSImage(contentsOf: url)
    }()
    let screenContext = CIContext()
}

private struct PortCardBounds: PreferenceKey {
    static var defaultValue: [Int: Anchor<CGRect>] { [:] }
    static func reduce(value: inout [Int: Anchor<CGRect>], nextValue: () -> [Int: Anchor<CGRect>]) {
        value.merge(nextValue(), uniquingKeysWith: { $1 })
    }
}

