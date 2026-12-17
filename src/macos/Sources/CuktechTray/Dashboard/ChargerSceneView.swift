import AppKit
import SwiftUI
import MetalKit
import RealityKit
import CuktechCore

enum ChargerViewpoint: String, CaseIterable, Identifiable, Equatable {
    case front = "正面", ports = "接口面", back = "背面", free = "自由旋转"
    var id: String { rawValue }
    var angles: SIMD2<Float> {
        switch self {
        case .front, .free: [0.43, -0.32]
        case .ports: [0, -.pi / 2]
        case .back: [.pi - 0.35, 0.28]
        }
    }
}

struct ChargerPortAnchor: Equatable {
    let center: CGPoint
    let outlet: CGPoint
}

enum ChargerScreen {
    static func values(for snapshot: DeviceSnapshot) -> [String] {
        let metered = snapshot.ports.filter { $0.enabled && !snapshot.isMergedPassenger($0) }
        let complete = snapshot.connected && !metered.isEmpty && metered.allSatisfy(\.hasData)
        var values = [complete ? WattStyle.format(metered.reduce(0) { $0 + $1.watts }) : "—",
                      !snapshot.connected ? "蓝牙未连接" : complete ? "实时输出" : "等待读数"]
        for port in snapshot.ports {
            let passenger = snapshot.isMergedPassenger(port)
            let available = snapshot.connected && port.enabled && port.hasData && !passenger
            let state = !snapshot.connected ? "未连接" : !port.enabled ? "已关闭" : passenger ? "共用计量"
                : !port.hasData ? "等待应答" : port.idle ? "空载" : "输出中"
            values += [snapshot.rowName(port), available ? String(format: "%.1f", port.watts) : "—",
                       available ? String(format: "%.1f V", port.voltage) : "— V",
                       available ? String(format: "%.2f A", port.current) : "— A", state]
        }
        return values
    }

    static func image(for snapshot: DeviceSnapshot, transparent: Bool = false) -> CGImage? {
        let values = values(for: snapshot)
        let image = NSImage(size: NSSize(width: 480, height: 720), flipped: false) { rect in
            if transparent {
                NSGraphicsContext.current?.cgContext.clear(rect)
            } else {
                NSColor(white: 0.008, alpha: 1).setFill(); rect.fill()
            }
            let ink = NSColor(red: 0.69, green: 0.88, blue: 0.96, alpha: 1)
            let dim = NSColor(red: 0.35, green: 0.51, blue: 0.58, alpha: 1)
            func draw(_ text: String, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat, _ color: NSColor,
                      numeric: Bool = true) {
                (text as NSString).draw(at: NSPoint(x: x, y: y), withAttributes: [
                    .font: numeric ? (NSFont(name: "DINCondensed-Bold", size: size)
                        ?? NSFont.systemFont(ofSize: size, weight: .bold))
                        : NSFont.systemFont(ofSize: size, weight: .medium), .foregroundColor: color])
            }
            draw(values[0], 8, 550, 132, ink)
            draw("W", 248, 563, 38, dim)
            draw("CUKTECH", 298, 660, 25, ink, numeric: false)
            draw("10", 348, 593, 63, ink)
            draw("ULTRA", 334, 582, 20, dim)
            let colors: [NSColor] = [
                .init(red: 0.88, green: 0.32, blue: 0.22, alpha: 1),
                .init(red: 0.21, green: 0.63, blue: 0.83, alpha: 1),
                .init(red: 0.21, green: 0.63, blue: 0.83, alpha: 1),
                .init(red: 0.77, green: 0.69, blue: 0.25, alpha: 1)
            ]
            for index in 0..<4 {
                let offset = 2 + index * 5
                let x: CGFloat = index % 2 == 0 ? 8 : 248
                let y: CGFloat = index < 2 ? 302 : 62
                let color = colors[index]
                (color.blended(withFraction: 0.89, of: .black) ?? .black).setFill()
                NSBezierPath(roundedRect: NSRect(x: x, y: y, width: 224, height: 222), xRadius: 13, yRadius: 13).fill()
                color.setFill()
                NSBezierPath(roundedRect: NSRect(x: x, y: y + 178, width: 224, height: 44), xRadius: 10, yRadius: 10).fill()
                let title = values[offset]
                let titleFont = NSFont(name: "DINCondensed-Bold", size: 35) ?? NSFont.systemFont(ofSize: 35, weight: .bold)
                let titleSize = (title as NSString).size(withAttributes: [.font: titleFont])
                draw(title, x + (224 - titleSize.width) / 2, y + 179, 35, .black)
                draw(values[offset + 1], x + 12, y + 78, 80, ink)
                draw("W", x + 193, y + 91, 28, dim)
                draw(values[offset + 2], x + 12, y + 44, 29, ink)
                draw(values[offset + 3], x + 113, y + 44, 29, ink)
                draw(values[offset + 4], x + 12, y + 12, 20, dim, numeric: false)
            }
            draw(values[1], 8, 13, 21, dim, numeric: false)
            if !transparent,
               let gradient = NSGradient(starting: NSColor(white: 0.4, alpha: 0.035), ending: .clear) {
                gradient.draw(in: rect, angle: -25)
            }
            return true
        }
        return image.cgImage(forProposedRect: nil, context: nil, hints: nil)
    }

    static func panelImage(for snapshot: DeviceSnapshot) -> CGImage? {
        guard let screenImage = image(for: snapshot, transparent: true) else { return nil }
        let pixelsPerMeter = CGFloat(480) / 0.0316
        let panelHeight: CGFloat = 0.0728
        let screen = NSImage(cgImage: screenImage, size: NSSize(width: 480, height: 720))
        let image = NSImage(size: NSSize(width: 480, height: panelHeight * pixelsPerMeter), flipped: false) { rect in
            NSColor(white: 0.008, alpha: 1).setFill(); rect.fill()
            screen.draw(in: CGRect(x: (0.0316 - 0.024) / 2 * pixelsPerMeter,
                                  y: (panelHeight / 2 + 0.012 - 0.036 / 2) * pixelsPerMeter,
                                  width: 0.024 * pixelsPerMeter,
                                  height: 0.036 * pixelsPerMeter))
            return true
        }
        return image.cgImage(forProposedRect: nil, context: nil, hints: nil)
    }
}

struct ChargerSceneView: NSViewRepresentable {
    let model: PanelModel
    let snapshot: DeviceSnapshot
    let selectedPort: Int
    let hoveredPort: Int?
    let viewpoint: ChargerViewpoint
    let poseRequest: Int
    let modeEmphasis: Bool
    let reduceMotion: Bool
    let onRotate: () -> Void
    let onSelect: (Int) -> Void
    let onHover: (Int?) -> Void
    let onProject: ([ChargerPortAnchor?], CGRect) -> Void
    let onUnavailable: () -> Void

    func makeNSView(context: Context) -> ChargerMetalView {
        let view = ChargerMetalView()
        view.ownerModel = model
        model.chargerMetalView = view
        view.onUnavailable = onUnavailable
        if !view.isReady { DispatchQueue.main.async { onUnavailable() } }
        return view
    }
    static func dismantleNSView(_ view: ChargerMetalView, coordinator: ()) { view.tearDown() }
    func updateNSView(_ view: ChargerMetalView, context: Context) {
        view.onSelect = onSelect
        view.onRotate = onRotate
        view.onHover = onHover
        view.onProject = onProject
        view.onUnavailable = onUnavailable
        view.update(snapshot: snapshot, selectedPort: selectedPort, hoveredPort: hoveredPort, viewpoint: viewpoint,
                    poseRequest: poseRequest, modeEmphasis: modeEmphasis, reduceMotion: reduceMotion)
    }
}

private enum ChargerGeometrySpec {
    static let shellWidth: Float = 0.067
    static let shellHeight: Float = 0.076
    static let shellDepth: Float = 0.033
    static let endcapWidth: Float = 0.0333
    static let endcapDepth: Float = 0.007
    static let endcapZ: Float = -0.0301
    static let bezelWidth: Float = 0.0324
    static let bezelHeight: Float = 0.0738
    static let bezelDepth: Float = 0.0011
    static let bezelZ: Float = 0.03355
    static let displayWidth: Float = 0.0316
    static let displayHeight: Float = 0.0728
    static let displayZ: Float = 0.03402
}

/// 米制几何：X=33mm，Y=76mm，Z=67mm；显示屏 +Z，四接口 -Y，折叠插脚 +Y。
/// 按产品尺寸及实拍比例制作；照片不作为机身表面。场景随原生视图保留。
final class ChargerMetalView: MTKView, MTKViewDelegate {
    private var renderer: RealityRenderer?
    private let charger = Entity()
    private let camera = PerspectiveCamera()
    private let portCenters: [Float] = [0.0202, 0.006, -0.0082, -0.0224]
    private var portRims: [ModelEntity] = []
    private let rimMaterial = SimpleMaterial(color: NSColor(white: 0.24, alpha: 1), roughness: 0.3, isMetallic: true)
    private let accentMaterials = Theme.portColors.map { UnlitMaterial(color: NSColor($0)) }
    private var screenTexture: TextureResource?
    private var snapshot = DeviceSnapshot()
    private var selectedPort = 1
    private var hoveredPort: Int?
    private var portTracking: NSTrackingArea?
    private var projectedPorts: [ChargerPortAnchor?] = []
    private var projectedBounds = CGRect.zero
    private var modeEmphasis = false
    private var requestedViewpoint = ChargerViewpoint.front
    private var renderedText: [String] = []
    private var renderedSelection = 0
    private var frameRequested = false
    private var drawableRetryRequested = false
    private var poseRequest = -1
    private var angles = ChargerViewpoint.front.angles
    private var dragDistance: CGFloat = 0
    private var dragPoint = CGPoint.zero
    private var motion: (from: SIMD2<Float>, to: SIMD2<Float>, started: TimeInterval, lightFrom: Float)?
    private var unavailableReported = false
    private var renderedFrameCount = 0
    private var tornDown = false
    weak var ownerModel: PanelModel?
    var onSelect: (Int) -> Void = { _ in }
    var onRotate: () -> Void = {}
    var onHover: (Int?) -> Void = { _ in }
    var onProject: ([ChargerPortAnchor?], CGRect) -> Void = { _, _ in }
    var onUnavailable: () -> Void = {}
    var isReady: Bool { renderer != nil }

    override var isOpaque: Bool { false }
    override var acceptsFirstResponder: Bool { true }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    init() {
        super.init(frame: .zero, device: MTLCreateSystemDefaultDevice())
        colorPixelFormat = .bgra8Unorm_srgb
        framebufferOnly = false
        autoResizeDrawable = false
        isPaused = true
        enableSetNeedsDisplay = true
        layer?.isOpaque = false
        delegate = self
        (layer as? CAMetalLayer)?.maximumDrawableCount = 2
        do {
            let renderer = try RealityRenderer()
            self.renderer = renderer
            renderer.cameraSettings.colorBackground = .color(NSColor.clear.cgColor)
            renderer.cameraSettings.antialiasing = .multisample4X
            camera.camera.fieldOfViewInDegrees = 30
            camera.camera.near = 0.001
            camera.position = [0, 0, 0.20]
            renderer.entities.append(charger)
            renderer.entities.append(camera)
            renderer.activeCamera = camera
            try buildDevice()
            renderer.lighting.resource = try EnvironmentResource(equirectangular: studioLight())
            renderer.lighting.intensityExponent = 0.45
            let key = DirectionalLight()
            key.light.intensity = 350
            key.look(at: .zero, from: [-0.12, 0.16, 0.2], relativeTo: nil)
            renderer.entities.append(key)
            let fill = DirectionalLight()
            fill.light.intensity = 150
            fill.look(at: .zero, from: [0.18, 0.04, 0.12], relativeTo: nil)
            renderer.entities.append(fill)
            let softbox = PointLight()
            softbox.light.intensity = 12
            softbox.light.attenuationRadius = 0.5
            softbox.position = [-0.09, 0.08, 0.12]
            renderer.entities.append(softbox)
        } catch {
            NSLog("%@ 三维初始化失败：%@", BuildInfo.appName, error.localizedDescription)
            self.renderer = nil
        }
        applyPose()
        NotificationCenter.default.addObserver(self, selector: #selector(redisplay),
            name: NSApplication.didBecomeActiveNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(redisplay),
            name: NSApplication.didResignActiveNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(redisplay),
            name: NSWindow.didChangeOcclusionStateNotification, object: nil)
    }

    required init(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    deinit { NotificationCenter.default.removeObserver(self) }

    func tearDown() {
        guard !tornDown else { return }
        tornDown = true
        NSLog("%@ MetalView 释放，已提交帧数=%ld", BuildInfo.appName, renderedFrameCount)
        if ownerModel?.chargerMetalView === self { ownerModel?.chargerMetalView = nil }
        ownerModel = nil
        isPaused = true
        enableSetNeedsDisplay = false
        delegate = nil
        frameRequested = false
        drawableRetryRequested = false
        motion = nil
        NotificationCenter.default.removeObserver(self)
        if let portTracking { removeTrackingArea(portTracking) }
        portTracking = nil
        onSelect = { _ in }; onRotate = {}; onHover = { _ in }; onProject = { _, _ in }; onUnavailable = {}
        renderer = nil
        charger.children.removeAll()
        portRims.removeAll()
        screenTexture = nil
        releaseDrawables()
        device = nil
    }

    private func reportUnavailable() {
        guard !unavailableReported else { return }
        unavailableReported = true
        DispatchQueue.main.async { [weak self] in self?.onUnavailable() }
    }

    override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        needsLayout = true
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if window == nil { isPaused = true; motion = nil; releaseDrawables() }
        needsLayout = true
        requestFrame()
    }

    override func layout() {
        super.layout()
        guard bounds.width > 0, bounds.height > 0 else { return }
        let scale = window?.backingScaleFactor ?? 1
        let size = CGSize(width: bounds.width * scale, height: bounds.height * scale)
        if drawableSize != size { drawableSize = size }
        requestFrame()
    }

    override func viewDidChangeBackingProperties() {
        super.viewDidChangeBackingProperties()
        needsLayout = true
        requestFrame()
    }

    private func requestFrame() {
        guard !tornDown else { return }
        frameRequested = true
        guard canRender, bounds.width > 0, bounds.height > 0 else { return }
        guard let window else { return }
        let size = CGSize(width: bounds.width * window.backingScaleFactor, height: bounds.height * window.backingScaleFactor)
        guard drawableSize == size else { needsLayout = true; return }
        isPaused = false
        needsDisplay = true
    }

    func update(snapshot: DeviceSnapshot, selectedPort: Int, hoveredPort: Int?, viewpoint: ChargerViewpoint,
                poseRequest: Int, modeEmphasis: Bool, reduceMotion: Bool) {
        guard !tornDown else { return }
        let oldMode = self.snapshot.sceneMode
        let selectionChanged = self.selectedPort != selectedPort || self.hoveredPort != hoveredPort
        self.snapshot = snapshot
        self.selectedPort = selectedPort
        self.hoveredPort = hoveredPort
        self.modeEmphasis = modeEmphasis
        let viewpointChanged = requestedViewpoint != viewpoint
        requestedViewpoint = viewpoint
        if reduceMotion, let motion {
            self.motion = nil
            isPaused = true
            angles = motion.to
            renderer?.lighting.intensityExponent = 0.45
            applyPose()
        }
        if selectionChanged { frameRequested = true }
        if self.poseRequest != poseRequest || (viewpointChanged && viewpoint != .free) {
            let initial = self.poseRequest < 0
            self.poseRequest = poseRequest
            move(to: viewpoint.angles, animated: !initial && !reduceMotion)
        } else if modeEmphasis, NSApp.isActive, oldMode != snapshot.sceneMode, oldMode > 0, (1...4).contains(snapshot.sceneMode) {
            // 只在真实模式回读后强调镜头，不改变任何端口供电状态。
            let emphasis: [SIMD2<Float>] = [[0.80, -0.36], [0.84, -0.37], [0.82, -0.35], [0.88, -0.38]]
            move(to: emphasis[snapshot.sceneMode - 1], animated: !reduceMotion)
        }
        if (NSApp.isActive && canRender && (screenText != renderedText || selectionKey != renderedSelection)) || frameRequested { requestFrame() }
    }

    private var selectionKey: Int {
        let unavailable = snapshot.ports.reduce(0) { value, port in
            let channel = snapshot.pairMerged && port.index >= 3 ? snapshot.mergedOwner : port.index
            let missing = !snapshot.connected || !port.enabled || !snapshot.ports[channel - 1].hasData
            return value | (missing ? 1 << (port.index - 1) : 0)
        }
        return selectedPort + (snapshot.pairMerged ? snapshot.mergedOwner * 10 : 0) + (modeEmphasis ? 100 : 0) + (hoveredPort ?? 0) * 1000 + unavailable * 10000
    }
    private var screenText: [String] {
        ChargerScreen.values(for: snapshot)
    }

    private var canRender: Bool {
        guard let window else { return false }
        return NSApp.isActive && window.isVisible && !window.isMiniaturized &&
            window.occlusionState.contains(.visible) &&
            !isHiddenOrHasHiddenAncestor && !visibleRect.isEmpty
    }

    func draw(in view: MTKView) {
        // 生命周期事件与显式交互可补一帧；非活动窗口的遥测更新仍不触发绘制。
        guard !tornDown, canRender, let renderer,
              bounds.width > 0, bounds.height > 0, drawableSize.width > 0, drawableSize.height > 0
        else { isPaused = true; releaseDrawables(); return }
        ownerModel?.chargerMetalView = self
        guard let drawable = currentDrawable else {
            isPaused = true
            releaseDrawables()
            if !drawableRetryRequested {
                drawableRetryRequested = true
                DispatchQueue.main.async { [weak self] in
                    guard let self, !self.tornDown, self.window != nil else { return }
                    self.requestFrame()
                }
            }
            return
        }
        drawableRetryRequested = false
        let frameText = screenText
        let frameSelection = selectionKey
        if let motion {
            isPaused = false
            let progress = Float(min(1, (CACurrentMediaTime() - motion.started) / DashboardPresentation.transitionDuration))
            let eased = progress * progress * (3 - 2 * progress)
            angles = motion.from + (motion.to - motion.from) * eased
            charger.orientation = simd_quatf(angle: angles.y, axis: [1, 0, 0]) * simd_quatf(angle: angles.x, axis: [0, 1, 0])
            renderer.lighting.intensityExponent = motion.lightFrom + (0.45 - motion.lightFrom) * eased
            if progress == 1 { self.motion = nil; isPaused = true }
        }
        do {
            if frameText != renderedText {
                guard let screenTexture, let image = ChargerScreen.panelImage(for: snapshot) else {
                    reportUnavailable()
                    return
                }
                try screenTexture.replace(withImage: image, options: .init(semantic: .color))
            }
            if frameSelection != renderedSelection {
                for (index, rim) in portRims.enumerated() {
                    let channel = snapshot.pairMerged && index >= 2 ? snapshot.mergedOwner - 1 : index
                    let emphasized = selectedPort == index + 1 || hoveredPort == index + 1 ||
                        (snapshot.pairMerged && (selectedPort >= 3 || (hoveredPort ?? 0) >= 3) && index >= 2)
                    let port = snapshot.ports[index]
                    let selected = snapshot.connected && port.enabled && snapshot.ports[channel].hasData && emphasized
                    rim.model?.materials = [selected
                        ? accentMaterials[channel] : rimMaterial, rimMaterial]
                }
            }
            let output = try RealityRenderer.CameraOutput(.singleProjection(colorTexture: drawable.texture))
            try renderer.updateAndRender(deltaTime: 1.0 / 60.0, cameraOutput: output, onComplete: { [weak self] _ in
                drawable.present()
                DispatchQueue.main.async { [weak self] in
                    guard let self, self.motion != nil else { return }
                    self.requestFrame()
                }
            })
            renderedText = frameText
            renderedSelection = frameSelection
            renderedFrameCount += 1
            frameRequested = false
            if motion == nil { isPaused = true }
            publishPortProjection()
        } catch {
            frameRequested = true
            isPaused = true
            NSLog("%@ 三维绘制失败：%@", BuildInfo.appName, error.localizedDescription)
            reportUnavailable()
        }
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {
        guard size.width > 0, size.height > 0 else { return }
        camera.position = [0, 0, max(0.20, 0.182 / Float(size.width / max(1, size.height)))]
        requestFrame()
    }

    @objc private func redisplay(_ notification: Notification) {
        if notification.name == NSWindow.didChangeOcclusionStateNotification {
            guard let window, let changedWindow = notification.object as? NSWindow,
                  changedWindow === window else { return }
        }
        if !canRender {
            if let motion {
                angles = motion.to
                self.motion = nil
                applyPose()
                renderer?.lighting.intensityExponent = 0.45
            }
            isPaused = true
            releaseDrawables()
        }
        if canRender { requestFrame() }
    }

    override func mouseDown(with event: NSEvent) {
        dragDistance = 0; dragPoint = event.locationInWindow; window?.makeFirstResponder(self)
    }
    override func mouseDragged(with event: NSEvent) {
        ownerModel?.chargerMetalView = self
        if motion != nil { renderer?.lighting.intensityExponent = 0.45 }
        motion = nil
        isPaused = true
        let point = event.locationInWindow
        let dx = point.x - dragPoint.x, dy = dragPoint.y - point.y
        dragPoint = point
        let wasDragging = dragDistance >= 4
        dragDistance += abs(dx) + abs(dy)
        if !wasDragging && dragDistance >= 4 { onRotate() }
        angles.x += Float(dx) * 0.012
        angles.y = min(.pi / 2, max(-.pi / 2, angles.y + Float(dy) * 0.012))
        applyPose()
    }
    override func mouseUp(with event: NSEvent) {
        guard dragDistance < 4 else { return }
        if let port = port(at: convert(event.locationInWindow, from: nil)) { onSelect(port) }
    }
    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let portTracking { removeTrackingArea(portTracking) }
        let area = NSTrackingArea(rect: .zero, options: [.mouseMoved, .mouseEnteredAndExited, .activeInKeyWindow, .inVisibleRect], owner: self)
        addTrackingArea(area); portTracking = area
    }
    override func mouseMoved(with event: NSEvent) { onHover(port(at: convert(event.locationInWindow, from: nil))) }
    override func mouseExited(with event: NSEvent) { onHover(nil) }

    private func port(at point: CGPoint) -> Int? {
        let tangent = tan(camera.camera.fieldOfViewInDegrees * .pi / 360)
        let direction = simd_normalize(SIMD3<Float>(
            Float(2 * point.x / bounds.width - 1) * Float(bounds.width / bounds.height) * tangent,
            Float(2 * point.y / bounds.height - 1) * tangent, -1))
        let inverse = charger.orientation.inverse
        let origin = inverse.act(camera.position), ray = inverse.act(direction)
        // 在旋转后的真实接口平面拾取；被外壳挡住的接口不接受点击。
        guard origin.y < -0.0382, ray.y > 0 else { return nil }
        let hit = origin + ray * ((-0.0382 - origin.y) / ray.y)
        for index in portCenters.indices {
            let width: Float = index == 3 ? 0.012 : 0.0086
            let height: Float = index == 3 ? 0.0048 : 0.0028
            if abs(hit.x - 0.002) <= width / 2 + 0.0015,
               abs(hit.z - portCenters[index]) <= height / 2 + 0.0015 {
                return index + 1
            }
        }
        return nil
    }

    private func publishPortProjection() {
        let frontFacing = charger.orientation.inverse.act(camera.position).y < -0.0382
        let points = portCenters.map { z -> ChargerPortAnchor? in
            guard frontFacing, let point = project([0.002, -0.0383, z]), bounds.contains(point),
                  let outlet = project([0.002, -0.0423, z]) else { return nil }
            return ChargerPortAnchor(center: CGPoint(x: point.x / bounds.width, y: point.y / bounds.height),
                                     outlet: CGPoint(x: outlet.x / bounds.width, y: outlet.y / bounds.height))
        }
        var deviceBounds = CGRect.null
        for x: Float in [-0.0168, 0.0168] {
            for y: Float in [-0.0385, 0.0385] {
                for z: Float in [-0.0342, 0.0342] {
                    if let p = project([x, y, z]) { deviceBounds = deviceBounds.union(CGRect(origin: p, size: .zero)) }
                }
            }
        }
        deviceBounds = CGRect(x: deviceBounds.minX / bounds.width, y: deviceBounds.minY / bounds.height,
                              width: deviceBounds.width / bounds.width, height: deviceBounds.height / bounds.height)
        guard points != projectedPorts || deviceBounds != projectedBounds else { return }
        projectedPorts = points
        projectedBounds = deviceBounds
        DispatchQueue.main.async { [weak self] in self?.onProject(points, deviceBounds) }
    }

    private func project(_ local: SIMD3<Float>) -> CGPoint? {
        let p = charger.orientation.act(local) - camera.position
        guard p.z < -camera.camera.near else { return nil }
        let tangent = tan(camera.camera.fieldOfViewInDegrees * .pi / 360)
        let aspect = Float(bounds.width / bounds.height)
        return CGPoint(x: CGFloat(1 + p.x / (-p.z * tangent * aspect)) * bounds.width / 2,
                       y: CGFloat(1 - p.y / (-p.z * tangent)) * bounds.height / 2)
    }

    private func applyPose() {
        charger.orientation = simd_quatf(angle: angles.y, axis: [1, 0, 0]) * simd_quatf(angle: angles.x, axis: [0, 1, 0])
        requestFrame()
    }

    func setViewpoint(_ viewpoint: ChargerViewpoint, request: Int, animated: Bool) {
        requestedViewpoint = viewpoint
        poseRequest = request
        move(to: viewpoint.angles, animated: animated)
    }

    private func move(to target: SIMD2<Float>, animated: Bool) {
        if animated && canRender {
            motion = (angles, target, CACurrentMediaTime(), renderer?.lighting.intensityExponent ?? 0.45)
            preferredFramesPerSecond = 60
            isPaused = false
            requestFrame()
        } else {
            motion = nil
            isPaused = true
            angles = target
            renderer?.lighting.intensityExponent = 0.45
            applyPose()
        }
    }

    private func buildDevice() throws {
        let silver = SimpleMaterial(color: NSColor(white: 0.80, alpha: 1), roughness: 0.25, isMetallic: true)
        let silverEdge = SimpleMaterial(color: NSColor(white: 0.63, alpha: 1), roughness: 0.36, isMetallic: true)
        let graphite = SimpleMaterial(color: NSColor(white: 0.075, alpha: 1), roughness: 0.46, isMetallic: false)
        let glass = SimpleMaterial(color: NSColor(white: 0.009, alpha: 1), roughness: 0.10, isMetallic: false)
        let touchRim = SimpleMaterial(color: NSColor(white: 0.032, alpha: 1), roughness: 0.23, isMetallic: false)
        let touchBlue = UnlitMaterial(color: NSColor(red: 0.13, green: 0.47, blue: 0.88, alpha: 1))
        let cyan = UnlitMaterial(color: NSColor(red: 0.42, green: 0.85, blue: 0.87, alpha: 1))
        let rib = SimpleMaterial(color: NSColor(white: 0.16, alpha: 1), roughness: 0.84, isMetallic: false)
        let black = UnlitMaterial(color: .black)
        // 大银侧面的轮廓半径与边缘滚圆分别建模，避免薄片的统一圆角被厚度压平。
        let shell = ModelEntity(mesh: try beveledPrism(width: ChargerGeometrySpec.shellWidth,
                                                      height: ChargerGeometrySpec.shellHeight,
                                                      depth: ChargerGeometrySpec.shellDepth,
                                                      radius: 0.0075, bevel: 0.0038, openBottom: true),
                                materials: [silver])
        shell.orientation = simd_quatf(angle: .pi / 2, axis: [0, 1, 0])
        charger.addChild(shell)
        let endcap = ModelEntity(mesh: try beveledPrism(width: ChargerGeometrySpec.endcapWidth,
                                                        height: ChargerGeometrySpec.shellHeight,
                                                        depth: ChargerGeometrySpec.endcapDepth,
                                                        radius: 0.006, bevel: 0.0007), materials: [graphite])
        endcap.position.z = ChargerGeometrySpec.endcapZ; charger.addChild(endcap)
        let bezel = ModelEntity(mesh: try beveledPrism(width: ChargerGeometrySpec.bezelWidth,
                                                       height: ChargerGeometrySpec.bezelHeight,
                                                       depth: ChargerGeometrySpec.bezelDepth,
                                                       radius: 0.0048, bevel: 0.0003, openFront: true), materials: [touchRim])
        bezel.position.z = ChargerGeometrySpec.bezelZ; charger.addChild(bezel)
        // 屏幕绘制进玻璃面材质，不再另加一片浮在表面的显示屏。
        guard let image = ChargerScreen.panelImage(for: snapshot) else { throw CocoaError(.fileReadUnknown) }
        let texture = try TextureResource.generate(from: image, options: .init(semantic: .color))
        screenTexture = texture
        var display = SimpleMaterial(color: NSColor(white: 0.009, alpha: 1), roughness: 0.10, isMetallic: false)
        display.color = .init(texture: .init(texture))
        try texturedFace(width: ChargerGeometrySpec.displayWidth, height: ChargerGeometrySpec.displayHeight,
                        at: [0, 0, ChargerGeometrySpec.displayZ], material: display)

        // 侧边青蓝接缝与端盖细纹按实物层级呈现，不铺整面装饰色。
        for side: Float in [-1, 1] {
            box([0.00012, 0.061, 0.00038], radius: 0.00005, at: [side * 0.01668, 0, -0.02635], material: cyan)
            for index in 0..<12 {
                let z = -0.0325 + Float(index) * 0.00046
                box([0.00011, 0.061, 0.00015], radius: 0.00005, at: [side * 0.01672, 0, z], material: rib)
            }
        }

        // 顶部折叠插脚：实拍可见的收纳槽、绝缘段与金属边；未确认的背面保留素面。
        for x: Float in [-0.00635, 0.00635] {
            box([0.0030, 0.0005, 0.022], radius: 0.0002, at: [x, 0.0379, -0.014], material: black)
            box([0.0015, 0.0007, 0.011], radius: 0.0002, at: [x, 0.0380, -0.019], material: silver)
            box([0.0016, 0.0006, 0.009], radius: 0.0002, at: [x, 0.0380, -0.009], material: graphite)
        }
        let identifier = text("CUKTECH  AD1204U", size: 0.0018, color: NSColor(white: 0.42, alpha: 1))
        identifier.orientation = simd_quatf(angle: -.pi / 2, axis: [1, 0, 0])
        identifier.position = [-0.012, 0.038, 0.008]
        let brand = text("CUKTECH", size: 0.0036, color: NSColor(red: 0.12, green: 0.57, blue: 0.62, alpha: 1))
        brand.orientation = simd_quatf(angle: -.pi / 2, axis: [0, 1, 0])
        brand.position = [-0.01685, 0.025, 0.019]
        brand.orientation = simd_quatf(angle: .pi / 2, axis: [1, 0, 0]) * brand.orientation
        let ten = text("10", size: 0.0074, color: NSColor(white: 0.24, alpha: 1))
        ten.orientation = simd_quatf(angle: -.pi / 2, axis: [0, 1, 0])
        ten.position = [-0.01685, -0.026, -0.017]
        let ultra = text("ULTRA", size: 0.0022, color: NSColor(white: 0.24, alpha: 1))
        ultra.orientation = ten.orientation
        ultra.position = [-0.01685, -0.030, -0.017]

        let touch = ModelEntity(mesh: try beveledPrism(width: 0.0076, height: 0.0162, depth: 0.0006,
                                                      radius: 0.0038, bevel: 0.00025, openFront: true), materials: [touchRim])
        touch.position = [0, -0.023, 0.03403]; charger.addChild(touch)
        face(width: 0.0067, height: 0.0153, radius: 0.0033, at: [0, -0.023, 0.03405], material: glass)
        for x: Float in [-0.00085, 0.00085] {
            face(width: 0.00040, height: 0.0092, radius: 0.00020, at: [x, -0.023, 0.03407], material: touchBlue)
        }

        charger.addChild(ModelEntity(mesh: try portPlate(centers: portCenters), materials: [graphite]))
        for (index, z) in portCenters.enumerated() {
            let width: Float = index == 3 ? 0.012 : 0.0086
            let depth: Float = index == 3 ? 0.0048 : 0.0028
            let group = Entity(); group.name = "port-\(index + 1)"; group.position = [0.002, -0.0382, z]
            charger.addChild(group)
            let rim = ModelEntity(mesh: try portOpening(width: width, height: depth, usbA: index == 3),
                                  materials: [silverEdge, rimMaterial])
            group.addChild(rim); portRims.append(rim)
            let cavity = ModelEntity(mesh: .generatePlane(width: width, height: depth, cornerRadius: index == 3 ? 0.0003 : depth / 2),
                                     materials: [black])
            cavity.orientation = simd_quatf(angle: .pi / 2, axis: [1, 0, 0])
            cavity.position.y = 0.0024; group.addChild(cavity)
            let tongue = ModelEntity(mesh: .generateBox(size: [width * 0.8, 0.0003, index == 3 ? 0.0014 : 0.00055], cornerRadius: 0.0001),
                                     materials: [index < 2 ? cyan : graphite])
            tongue.position.y = 0.0014
            tongue.position.z = index == 3 ? depth * 0.18 : 0
            group.addChild(tongue)
            let label = text(index == 3 ? "USB-A" : PortData.portName(index + 1), size: 0.0018,
                             color: NSColor(white: 0.46, alpha: 1))
            label.orientation = cavity.orientation
            label.position = [index == 3 ? -0.001 : 0.0008, -0.03825, z + (index == 3 ? -0.0048 : 0.004)]
        }
    }

    @discardableResult private func box(_ size: SIMD3<Float>, radius: Float, at position: SIMD3<Float>, material: any RealityKit.Material) -> ModelEntity {
        let entity = ModelEntity(mesh: .generateBox(size: size, cornerRadius: radius), materials: [material])
        entity.position = position; charger.addChild(entity); return entity
    }
    @discardableResult private func face(width: Float, height: Float, radius: Float, at position: SIMD3<Float>, material: any RealityKit.Material) -> ModelEntity {
        let entity = ModelEntity(mesh: .generatePlane(width: width, height: height, cornerRadius: radius), materials: [material])
        entity.position = position; charger.addChild(entity); return entity
    }

    @discardableResult private func texturedFace(width: Float, height: Float, at position: SIMD3<Float>,
                                                 material: any RealityKit.Material) throws -> ModelEntity {
        let positions: [SIMD3<Float>] = [
            [-width / 2, -height / 2, 0], [width / 2, -height / 2, 0],
            [width / 2, height / 2, 0], [-width / 2, height / 2, 0]
        ]
        var descriptor = MeshDescriptor(name: "AD1204U-display-glass")
        descriptor.positions = .init(positions)
        descriptor.normals = .init(Array(repeating: [0, 0, 1], count: positions.count))
        descriptor.textureCoordinates = .init([
            [0, 1], [1, 1], [1, 0], [0, 0]
        ])
        descriptor.primitives = .triangles([0, 1, 2, 0, 2, 3])
        let entity = ModelEntity(mesh: try MeshResource.generate(from: [descriptor]), materials: [material])
        entity.position = position
        charger.addChild(entity)
        return entity
    }
    private func text(_ string: String, size: CGFloat, color: NSColor) -> ModelEntity {
        let entity = ModelEntity(mesh: .generateText(string, extrusionDepth: 0.00001, font: .systemFont(ofSize: size, weight: .medium)),
                                 materials: [UnlitMaterial(color: color)])
        charger.addChild(entity); return entity
    }

    /// 圆角轮廓与边缘倒角相互独立；主体只留接口面的开口，孔内不再有银色实心底。
    private func beveledPrism(width: Float, height: Float, depth: Float, radius: Float,
                              bevel: Float, openBottom: Bool = false, openFront: Bool = false) throws -> MeshResource {
        var positions: [SIMD3<Float>] = [], normals: [SIMD3<Float>] = [], indices: [UInt32] = []
        let corners: [SIMD2<Float>] = [[1, 1], [-1, 1], [-1, -1], [1, -1]]
        var rings: [(z: Float, inset: Float, radial: Float, normalZ: Float)] = []
        let cornerSteps = 16, bevelSteps = 8
        for side: Float in [-1, 1] {
            for step in (side < 0 ? Array(0...bevelSteps) : Array((0...bevelSteps).reversed())) {
                let angle = Float(step) * .pi / Float(2 * bevelSteps)
                rings.append((side * (depth / 2 - bevel * (1 - cos(angle))),
                              bevel * (1 - sin(angle)), sin(angle), side * cos(angle)))
            }
        }
        let count = 4 * (cornerSteps + 1)
        for ring in rings {
            for corner in 0..<4 {
                for step in 0...cornerSteps {
                    let angle = Float(corner) * .pi / 2 + Float(step) * .pi / Float(2 * cornerSteps)
                    let n = SIMD2<Float>(cos(angle), sin(angle))
                    let center = corners[corner] * SIMD2(width / 2 - radius, height / 2 - radius)
                    let p = center + n * (radius - ring.inset)
                    positions.append([p.x, p.y, ring.z])
                    normals.append([n.x * ring.radial, n.y * ring.radial, ring.normalZ])
                }
            }
        }
        for ring in 0..<(rings.count - 1) {
            for point in 0..<count {
                if openBottom && ring == bevelSteps && point == 3 * (cornerSteps + 1) - 1 { continue }
                let a = UInt32(ring * count + point), b = UInt32((ring + 1) * count + point)
                let c = UInt32(ring * count + (point + 1) % count), d = UInt32((ring + 1) * count + (point + 1) % count)
                indices += [a, c, d, a, d, b]
            }
        }
        for end in [0, rings.count - 1] {
            if openFront && end == rings.count - 1 { continue }
            let center = UInt32(positions.count)
            positions.append([0, 0, rings[end].z]); normals.append([0, 0, end == 0 ? -1 : 1])
            let start = UInt32(positions.count)
            for point in 0..<count {
                positions.append(positions[end * count + point]); normals.append([0, 0, end == 0 ? -1 : 1])
            }
            for point in 0..<count {
                let a = start + UInt32(point), b = start + UInt32((point + 1) % count)
                indices += end == 0 ? [center, b, a] : [center, a, b]
            }
        }
        var descriptor = MeshDescriptor(name: "AD1204U-beveled-shell")
        descriptor.positions = .init(positions); descriptor.normals = .init(normals)
        descriptor.primitives = .triangles(indices)
        return try MeshResource.generate(from: [descriptor])
    }

    /// 真实空心口沿和向内延伸的金属壁；中心由插舌与黑色孔底呈现。
    private func portOpening(width: Float, height: Float, usbA: Bool) throws -> MeshResource {
        var positions: [SIMD3<Float>] = [], normals: [SIMD3<Float>] = [], indices: [UInt32] = []
        var materialIndices: [UInt32] = []
        let corners: [SIMD2<Float>] = [[1, 1], [-1, 1], [-1, -1], [1, -1]]
        let radius: Float = usbA ? 0.00035 : height / 2
        for layer in 0..<3 {
            let outset: Float = layer == 0 ? 0.00055 : 0
            for corner in 0..<4 {
                for step in 0...8 {
                    let angle = Float(corner) * .pi / 2 + Float(step) * .pi / 16
                    let center = corners[corner] * SIMD2(width / 2 - radius, height / 2 - radius)
                    let n = SIMD2<Float>(cos(angle), sin(angle))
                    let p = center + n * (radius + outset)
                    positions.append([p.x, layer == 2 ? 0.0024 : 0, p.y])
                    normals.append(layer == 0 ? [0, -1, 0] : simd_normalize(SIMD3(-n.x, layer == 1 ? -1 : 0, -n.y)))
                }
            }
        }
        for layer in 0..<2 {
            for point in 0..<36 {
                let a = UInt32(layer * 36 + point), b = UInt32(layer * 36 + (point + 1) % 36)
                let c = a + 36, d = b + 36
                indices += [a, b, d, a, d, c]
                materialIndices += [UInt32(layer), UInt32(layer)]
            }
        }
        var descriptor = MeshDescriptor(name: "AD1204U-port-lip")
        descriptor.positions = .init(positions); descriptor.normals = .init(normals)
        descriptor.primitives = .triangles(indices)
        descriptor.materials = .perFace(materialIndices)
        return try MeshResource.generate(from: [descriptor])
    }

    /// 带四个开口的接口底板，开口内壁与插舌为独立几何。
    private func portPlate(centers: [Float]) throws -> MeshResource {
        var positions: [SIMD3<Float>] = [], indices: [UInt32] = []
        func quad(_ x0: Float, _ x1: Float, _ z0: Float, _ z1: Float) {
            let n = UInt32(positions.count)
            positions += [[x0, -0.0378, z0], [x1, -0.0378, z0], [x1, -0.0378, z1], [x0, -0.0378, z1]]
            indices += [n, n + 1, n + 2, n, n + 2, n + 3]
        }
        var previous: Float = -0.027
        for index in centers.indices.reversed() {
            let halfWidth: Float = index == 3 ? 0.0067 : 0.0052
            let halfDepth: Float = index == 3 ? 0.0032 : 0.0022
            let low = centers[index] - halfDepth, high = centers[index] + halfDepth
            quad(-0.0145, 0.0145, previous, low)
            quad(-0.0145, 0.002 - halfWidth, low, high)
            quad(0.002 + halfWidth, 0.0145, low, high)
            // 用底板补齐矩形裁口与圆角金属口沿之间的四角，避免露出透明画布。
            let width: Float = index == 3 ? 0.012 : 0.0086
            let depth: Float = index == 3 ? 0.0046 : 0.0028
            let radius: Float = index == 3 ? 0.00035 : depth / 2
            let corners: [SIMD2<Float>] = [[1, 1], [-1, 1], [-1, -1], [1, -1]]
            let start = UInt32(positions.count)
            for corner in 0..<4 {
                for step in 0...8 {
                    let angle = Float(corner) * .pi / 2 + Float(step) * .pi / 16
                    let inner = corners[corner] * SIMD2(width / 2 - radius, depth / 2 - radius)
                        + SIMD2<Float>(cos(angle), sin(angle)) * (radius + 0.00055)
                    let outer = corners[corner] * SIMD2(halfWidth, halfDepth)
                    positions += [[0.002 + outer.x, -0.0378, centers[index] + outer.y],
                                  [0.002 + inner.x, -0.0378, centers[index] + inner.y]]
                }
            }
            for point in 0..<36 {
                let a = start + UInt32(point * 2), b = start + UInt32((point + 1) % 36 * 2)
                indices += [a, b, b + 1, a, b + 1, a + 1]
            }
            previous = high
        }
        quad(-0.0145, 0.0145, previous, 0.027)
        var descriptor = MeshDescriptor(name: "AD1204U-open-port-face")
        descriptor.positions = .init(positions)
        descriptor.normals = .init(Array(repeating: [0, -1, 0], count: positions.count))
        descriptor.primitives = .triangles(indices)
        return try MeshResource.generate(from: [descriptor])
    }

    private func studioLight() throws -> CGImage {
        let image = NSImage(size: NSSize(width: 512, height: 256), flipped: false) { rect in
            guard let backdrop = NSGradient(colors: [
                NSColor(white: 0.10, alpha: 1), NSColor(white: 0.36, alpha: 1), NSColor(white: 0.18, alpha: 1)
            ]), let softbox = NSGradient(colors: [
                NSColor(white: 1, alpha: 1), NSColor(white: 0.9, alpha: 0.85), NSColor(white: 0.5, alpha: 0)
            ]) else { return false }
            backdrop.draw(in: rect, angle: 90)
            softbox.draw(in: NSRect(x: 30, y: 4, width: 155, height: 248), relativeCenterPosition: .zero)
            softbox.draw(in: NSRect(x: 330, y: 22, width: 75, height: 210), relativeCenterPosition: .zero)
            return true
        }
        guard let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
            throw CocoaError(.fileReadUnknown)
        }
        return cgImage
    }
}
