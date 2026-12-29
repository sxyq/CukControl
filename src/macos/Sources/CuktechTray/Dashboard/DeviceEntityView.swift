import AppKit
import CoreImage
import SwiftUI
import CuktechCore

struct DeviceEntityView: View {
    @ObservedObject var model: PanelModel
    let snapshot: DeviceSnapshot
    @Binding var selectedPort: Int
    var modeEmphasis = false
    var previewMode = false
    var presentationState: DevicePresentationState
    var sceneMetrics: DashboardSceneMetrics
    var classicDeviceView = false
    @ViewState private var sceneLoaded = false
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
        let monitor = presentationState.monitorProgress
        let canvas = sceneMetrics.canvasSize
        let entitySize = sceneMetrics.entitySize(for: presentationState)
        let columnWidth = sceneMetrics.portColumnWidth
        let spacing = DashboardLayoutMetrics.modelPortSpacing
        let canvasOffset = (columnWidth + spacing) / 2
        let modelWidth = entitySize.width - (columnWidth + spacing) * monitor
        let entityMinX = (canvas.width - entitySize.width) / 2
        let leftBias = sceneMetrics.compact ? 0 : min(26, max(0, (modelWidth - 220) * 0.28)) * monitor
        let modelCenter = CGPoint(x: entityMinX + modelWidth / 2 - leftBias, y: canvas.height / 2)
        return ZStack(alignment: .topLeading) {
            if !showingClassic || sceneLoaded {
                ChargerSceneView(model: model, snapshot: snapshot, selectedPort: selectedPort, hoveredPort: hoveredPort, viewpoint: viewpoint,
                                 poseRequest: poseRequest, modeEmphasis: modeEmphasis,
                                 sceneVisible: !showingClassic,
                                 presentationScale: presentationState.scale,
                                 presentationCenter: CGPoint(x: (modelCenter.x + canvasOffset) / canvas.width,
                                                             y: modelCenter.y / canvas.height),
                                 cameraReferenceSize: sceneMetrics.cameraReferenceSize,
                                 presentationAnimating: presentationState.isAnimating,
                                 onRotate: { [weak model] in model?.deviceViewpoint = .free }, onSelect: { selectedPort = $0 },
                                 onHover: { hoveredPort = $0 }, onProject: { points, bounds in
                                     portAnchors = points; deviceBounds = bounds
                                 }, onUnavailable: { sceneUnavailable = true })
                    .frame(width: canvas.width, height: canvas.height)
                    .anchorPreference(key: PortCardBounds.self, value: .bounds) { [0: $0] }
                    .offset(x: -canvasOffset)
                    .opacity(showingClassic ? 0 : 1)
                    .allowsHitTesting(!showingClassic)
                    .accessibilityHidden(showingClassic)
                    .accessibilityLabel("AD1204U 三维实体，拖动旋转，双击复位，点击接口选择端口，点击插脚展开收纳，点击触摸键翻页，长按触摸键旋转屏幕")
                    .onAppear { sceneLoaded = true }
            }
            if showingClassic {
                ClassicDeviceView(snapshot: snapshot, selectedPort: $selectedPort, hoveredPort: $hoveredPort)
                    .frame(width: modelWidth, height: entitySize.height)
                    .anchorPreference(key: PortCardBounds.self, value: .bounds) { [0: $0] }
                    .position(modelCenter)
            }
            VStack(spacing: 6) {
                ForEach(snapshot.ports, id: \.index) { port in
                    let channel = snapshot.pairMerged && port.index >= 3 ? snapshot.mergedOwner : port.index
                    let name = model.displayPortName(port.index)
                    let rowName = snapshot.rowName(port)
                    let color = Theme.portColors[channel - 1]
                    let selected = selectedPort == port.index || (snapshot.pairMerged && selectedPort >= 3 && port.index >= 3)
                    let hovered = hoveredPort == port.index || (snapshot.pairMerged && (hoveredPort ?? 0) >= 3 && port.index >= 3)
                    let neg: Negotiation? = (snapshot.connected && port.enabled && port.hasData && !port.idle && !snapshot.isMergedPassenger(port))
                        ? snapshot.negotiations[channel - 1].flatMap({ $0.isKnown ? $0 : nil })
                        : nil
                    Button {
                        withAnimation(AppleMotion.control(reduceMotion)) {
                            selectedPort = port.index
                        }
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 6) {
                                Circle().fill(color).frame(width: 5, height: 5)
                                Text(rowName == port.name ? name : rowName).font(Theme.small.weight(.semibold))
                                Spacer(minLength: 4)
                                if let neg {
                                    Text(neg.protocolName)
                                        .font(.system(size: 9.5, weight: .semibold))
                                        .foregroundStyle(color)
                                        .padding(.horizontal, 5)
                                        .padding(.vertical, 1)
                                        .background(color.opacity(0.12), in: Capsule())
                                        .lineLimit(1)
                                }
                            }
                            Text(readout(port)).font(Theme.medium.weight(.medium))
                                .monospacedDigit().contentTransition(.numericText())
                        }
                        .lineLimit(1)
                        .minimumScaleFactor(0.9)
                        .foregroundStyle(selected ? color : .primary)
                        .padding(.horizontal, 8).padding(.vertical, 5)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            selected
                                ? color.opacity(hovered ? 0.12 : 0.08)
                                : (hovered ? Theme.cardOn : Theme.card),
                            in: RoundedRectangle(cornerRadius: 10)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(
                                    selected
                                        ? color.opacity(0.48)
                                        : (hovered ? color.opacity(0.26) : Theme.border),
                                    lineWidth: 1
                                )
                        )
                    }
                    .buttonStyle(TactilePressButtonStyle(scale: 0.97))
                    .onHover { inside in
                        withAnimation(AppleMotion.hover(reduceMotion)) {
                            hoveredPort = inside ? port.index : nil
                        }
                    }
                    .anchorPreference(key: PortCardBounds.self, value: .bounds) { [port.index: $0] }
                    .help(port.isStale && snapshot.connected && port.enabled ? "\(name) · 数据过期" : name)
                    .accessibilityLabel("选择实体端口 \(name)，\(readout(port))")
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
            .frame(width: sceneMetrics.portCardWidth)
            .frame(width: columnWidth * monitor, alignment: .leading)
            .opacity(monitor).clipped()
            .position(x: entityMinX + modelWidth + spacing * monitor + columnWidth * monitor / 2,
                      y: canvas.height / 2)
            .allowsHitTesting(!modeEmphasis && !previewMode)
            .accessibilityHidden(modeEmphasis || previewMode)
            .animation(AppleMotion.control(reduceMotion), value: selectedPort)
        }
        .frame(width: canvas.width, height: canvas.height)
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
                        let active = snapshot.connected && port.enabled && reading.hasData && !reading.idle && reading.watts > 0.05
                        let handle = (end.x - center.x) * 0.45
                        let control1 = CGPoint(x: center.x + handle, y: center.y)
                        let control2 = CGPoint(x: end.x - handle, y: end.y)
                        if let cableStyle = CablePresets.option(
                            matching: model.device?.profile.charging?.cableLabels?[port.index],
                            port: port.index
                        ) {
                            drawRealisticCurvedCable(
                                in: &context,
                                from: center,
                                to: end,
                                control1: control1,
                                control2: control2,
                                kind: cableStyle.materialKind,
                                accentColor: color,
                                emphasized: emphasized,
                                active: active,
                                availability: availability
                            )
                        } else {
                            var line = Path()
                            line.move(to: center)
                            line.addCurve(to: end, control1: control1, control2: control2)
                            context.stroke(line, with: .color(color.opacity((emphasized ? 0.9 : 0.28) * availability)),
                                           style: StrokeStyle(lineWidth: emphasized ? 1.3 : 0.75, lineCap: .round, lineJoin: .round))
                        }
                        let ring = Path(ellipseIn: CGRect(x: center.x - 3.5, y: center.y - 3.5, width: 7, height: 7))
                        context.fill(ring, with: .color(color.opacity((emphasized ? 0.16 : 0.08) * availability)))
                        context.stroke(ring, with: .color(color.opacity((emphasized ? 0.95 : 0.55) * availability)),
                                       lineWidth: emphasized ? 1.3 : 0.8)
                    }
                }
                .opacity(monitor)
            }
            .allowsHitTesting(false)
        }
        .onChange(of: showingClassic) { _, _ in
            hoveredPort = nil
            portAnchors = []
            deviceBounds = .zero
        }
    }

    private func readout(_ port: PortSlot) -> String {
        guard snapshot.connected else { return "已断开" }
        guard port.enabled else { return "已关闭" }
        if snapshot.isMergedPassenger(port) { return "共用 C3+A" }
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
                    if let screen = assets.screenImage(for: snapshot) {
                        let scale = image.width / 542
                        Image(decorative: screen.image, scale: 1)
                            .resizable().interpolation(.high)
                            .frame(width: screen.rect.width * scale, height: screen.rect.height * scale)
                            .position(x: image.minX + screen.rect.midX * scale,
                                      y: image.maxY - screen.rect.midY * scale)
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

}

private final class ClassicDeviceAssets: ObservableObject {
    let deviceImage: NSImage? = {
        guard let url = Bundle.main.url(forResource: "UltraTree-device", withExtension: "png") else { return nil }
        return NSImage(contentsOf: url)
    }()
    private let context = CIContext(options: [.useSoftwareRenderer: true, .cacheIntermediates: false])
    private var screen: (values: [String], rect: CGRect, image: CGImage)?

    func screenImage(for snapshot: DeviceSnapshot) -> (rect: CGRect, image: CGImage)? {
        let values = ChargerScreen.values(for: snapshot)
        if let screen, screen.values == values { return (screen.rect, screen.image) }
        guard let image = ChargerScreen.image(values: values, transparent: true),
              let filter = CIFilter(name: "CIPerspectiveTransform") else { return nil }
        filter.setValue(CIImage(cgImage: image), forKey: kCIInputImageKey)
        filter.setValue(CIVector(x: 374, y: 717), forKey: "inputTopLeft")
        filter.setValue(CIVector(x: 521, y: 677), forKey: "inputTopRight")
        filter.setValue(CIVector(x: 528, y: 403), forKey: "inputBottomRight")
        filter.setValue(CIVector(x: 372, y: 447), forKey: "inputBottomLeft")
        guard let output = filter.outputImage else { return nil }
        let rect = output.extent.integral
        guard let result = context.createCGImage(output, from: rect) else { return nil }
        screen = (values, rect, result)
        return (rect, result)
    }
}

private struct PortCardBounds: PreferenceKey {
    static var defaultValue: [Int: Anchor<CGRect>] { [:] }
    static func reduce(value: inout [Int: Anchor<CGRect>], nextValue: () -> [Int: Anchor<CGRect>]) {
        value.merge(nextValue(), uniquingKeysWith: { $1 })
    }
}

