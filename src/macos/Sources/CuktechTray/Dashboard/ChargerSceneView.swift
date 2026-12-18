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
        let panelWidth = CGFloat(ChargerGeometrySpec.glassWidth)
        let panelHeight = CGFloat(ChargerGeometrySpec.glassHeight)
        let pixelsPerMeter = CGFloat(480) / panelWidth
        let screenWidth = CGFloat(ChargerGeometrySpec.displayWidth)
        let screenHeight = CGFloat(ChargerGeometrySpec.displayHeight)
        let renderedScreenHeight = screenHeight
        let screen = NSImage(cgImage: screenImage, size: NSSize(width: 480, height: 720))
        let image = NSImage(size: NSSize(width: 480, height: panelHeight * pixelsPerMeter), flipped: false) { rect in
            NSColor(white: 0.008, alpha: 1).setFill(); rect.fill()
            screen.draw(in: CGRect(x: (panelWidth - screenWidth) / 2 * pixelsPerMeter,
                                   y: (panelHeight / 2 + CGFloat(ChargerGeometrySpec.displayCenterY)
                                       - renderedScreenHeight / 2) * pixelsPerMeter,
                                   width: screenWidth * pixelsPerMeter,
                                   height: renderedScreenHeight * pixelsPerMeter))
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
    let sceneVisible: Bool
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
                    poseRequest: poseRequest, modeEmphasis: modeEmphasis, reduceMotion: reduceMotion,
                    sceneVisible: sceneVisible)
    }
}

final class ChargerMetalView: MTKView, MTKViewDelegate {
    private var renderer: RealityRenderer?
    private let charger = Entity()
    private let camera = PerspectiveCamera()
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
    private var cameraViewportSize = CGSize.zero
    private var modeEmphasis = false
    private var sceneVisible = true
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
    private var lastProjectionDiagnosticKey = ""
    private static let diagnosticLog = LogFile(url: AppSettings.logURL)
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
                poseRequest: Int, modeEmphasis: Bool, reduceMotion: Bool, sceneVisible: Bool) {
        guard !tornDown else { return }
        if self.sceneVisible != sceneVisible {
            self.sceneVisible = sceneVisible
            if sceneVisible {
                frameRequested = true
            } else {
                isPaused = true
                releaseDrawables()
            }
        }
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
        return sceneVisible && NSApp.isActive && window.isVisible && !window.isMiniaturized &&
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
            updateCameraFit(for: cameraViewportSize)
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
        cameraViewportSize = size
        updateCameraFit(for: size)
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
        let portFaceY = ChargerGeometrySpec.portFaceY
        guard origin.y < portFaceY, ray.y > 0 else { return nil }
        let hit = origin + ray * ((portFaceY - origin.y) / ray.y)
        for port in ChargerGeometrySpec.ports {
            if abs(hit.x - ChargerGeometrySpec.portCenterX) <= port.width / 2 + ChargerGeometrySpec.portPickPadding,
               abs(hit.z - port.centerZ) <= port.depth / 2 + ChargerGeometrySpec.portPickPadding {
                return port.index
            }
        }
        return nil
    }

    private func publishPortProjection() {
        let portFaceY = ChargerGeometrySpec.portFaceY
        let frontFacing = charger.orientation.inverse.act(camera.position).y < portFaceY
        let points = ChargerGeometrySpec.ports.map { port -> ChargerPortAnchor? in
            guard frontFacing,
                  let point = project([ChargerGeometrySpec.portCenterX, portFaceY - 0.00002, port.centerZ]),
                  bounds.contains(point),
                  let outlet = project([ChargerGeometrySpec.portCenterX, portFaceY - 0.0043, port.centerZ]) else { return nil }
            return ChargerPortAnchor(center: CGPoint(x: point.x / bounds.width, y: point.y / bounds.height),
                                     outlet: CGPoint(x: outlet.x / bounds.width, y: outlet.y / bounds.height))
        }
        var deviceBounds = CGRect.null
        for corner in ChargerGeometrySpec.cameraBounds {
            if let point = project(corner) {
                deviceBounds = deviceBounds.union(CGRect(origin: point, size: .zero))
            }
        }
        deviceBounds = CGRect(x: deviceBounds.minX / bounds.width, y: deviceBounds.minY / bounds.height,
                              width: deviceBounds.width / bounds.width, height: deviceBounds.height / bounds.height)
        guard points != projectedPorts || deviceBounds != projectedBounds else { return }
        projectedPorts = points
        projectedBounds = deviceBounds
        if motion == nil {
            let projectedWidth = deviceBounds.width * bounds.width
            let projectedHeight = deviceBounds.height * bounds.height
            let centerX = deviceBounds.midX * bounds.width
            let centerY = deviceBounds.midY * bounds.height
            let scale = window?.backingScaleFactor ?? 1
            let occupancy = max(deviceBounds.width, deviceBounds.height)
            let key = String(format: "%.1f|%.1f|%.4f|%.4f|%.4f|%.4f|%.2f|%.2f|%.2f",
                             bounds.width, bounds.height, projectedWidth, projectedHeight,
                             centerX, centerY, camera.position.z,
                             camera.camera.fieldOfViewInDegrees, occupancy)
            if key != lastProjectionDiagnosticKey {
                lastProjectionDiagnosticKey = key
                Self.diagnosticLog.write("[layout] contentWidthPt=\(bounds.width) contentHeightPt=\(bounds.height) modelViewportWidthPt=\(bounds.width) modelViewportHeightPt=\(bounds.height) projectedModelWidthPt=\(projectedWidth) projectedModelHeightPt=\(projectedHeight) projectedModelCenterXPt=\(centerX) projectedModelCenterYPt=\(centerY) cameraDistance=\(camera.position.z) fieldOfView=\(camera.camera.fieldOfViewInDegrees) backingScaleFactor=\(scale) projectionOccupancy=\(occupancy)")
            }
        }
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

    private func updateCameraFit(for size: CGSize) {
        guard size.width > 0, size.height > 0 else { return }
        let tangent = tan(camera.camera.fieldOfViewInDegrees * .pi / 360)
        let aspect = Float(size.width / size.height)
        let margin = ChargerGeometrySpec.cameraViewportMargin
        var distance: Float = 0
        for corner in ChargerGeometrySpec.cameraBounds {
            let point = charger.orientation.act(corner)
            distance = max(distance, point.z + abs(point.x) / (tangent * aspect * margin))
            distance = max(distance, point.z + abs(point.y) / (tangent * margin))
        }
        distance += ChargerGeometrySpec.cameraClearance
        guard abs(distance - camera.position.z) > 0.0001 else { return }
        camera.position = [0, 0, distance]
    }

    private func applyPose() {
        charger.orientation = simd_quatf(angle: angles.y, axis: [1, 0, 0]) * simd_quatf(angle: angles.x, axis: [0, 1, 0])
        updateCameraFit(for: cameraViewportSize)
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
        let pvd = SimpleMaterial(color: NSColor(white: 0.88, alpha: 1), roughness: 0.28, isMetallic: false)
        let graphite = SimpleMaterial(color: NSColor(white: 0.075, alpha: 1), roughness: 0.46, isMetallic: false)
        let glass = SimpleMaterial(color: NSColor(white: 0.009, alpha: 1), roughness: 0.10, isMetallic: false)
        let touchRim = SimpleMaterial(color: NSColor(white: 0.032, alpha: 1), roughness: 0.23, isMetallic: false)
        let touchBlue = UnlitMaterial(color: NSColor(red: 0.13, green: 0.47, blue: 0.88, alpha: 1))
        let cyan = UnlitMaterial(color: NSColor(red: 0.42, green: 0.85, blue: 0.87, alpha: 1))
        let rib = SimpleMaterial(color: NSColor(white: 0.16, alpha: 1), roughness: 0.84, isMetallic: false)
        let portRib = SimpleMaterial(color: NSColor(white: 0.105, alpha: 1), roughness: 0.86, isMetallic: false)
        let black = UnlitMaterial(color: .black)
        guard let image = ChargerScreen.panelImage(for: snapshot) else { throw CocoaError(.fileReadUnknown) }
        let texture = try TextureResource(image: image, withName: "AD1204U display", options: .init(semantic: .color))
        screenTexture = texture
        var display = SimpleMaterial(color: NSColor(white: 0.009, alpha: 1), roughness: 0.10, isMetallic: false)
        display.color = .init(texture: .init(texture))
        charger.addChild(ModelEntity(mesh: try ChargerMeshBuilder.body(),
                                     materials: [silver, graphite, cyan, rib, pvd, portRib, display]))

        charger.addChild(ModelEntity(mesh: try ChargerMeshBuilder.prongRecess(),
                                     materials: [portRib, graphite]))
        for x: Float in [-ChargerGeometrySpec.prongOffsetX, ChargerGeometrySpec.prongOffsetX] {
            box(ChargerGeometrySpec.prongMetalSize, radius: 0.0002,
                at: [x, ChargerGeometrySpec.prongMetalY, ChargerGeometrySpec.prongMetalZ], material: silver)
            box(ChargerGeometrySpec.prongInsulatorSize, radius: 0.0002,
                at: [x, ChargerGeometrySpec.prongInsulatorY, ChargerGeometrySpec.prongInsulatorZ], material: graphite)
            let axle = ModelEntity(mesh: .generateCylinder(height: ChargerGeometrySpec.prongInsulatorSize.x,
                                                           radius: ChargerGeometrySpec.prongAxleRadius),
                                   materials: [silverEdge])
            axle.orientation = simd_quatf(angle: .pi / 2, axis: [0, 0, 1])
            axle.position = [x, ChargerGeometrySpec.prongAxleY, ChargerGeometrySpec.prongAxleZ]
            charger.addChild(axle)
        }
        let identifier = text("CUKTECH  AD1204U", size: 0.0018, color: NSColor(white: 0.42, alpha: 1))
        identifier.orientation = simd_quatf(angle: -.pi / 2, axis: [1, 0, 0])
        identifier.position = ChargerGeometrySpec.identifierPosition
        let brand = text("CUKTECH", size: 0.0036, color: NSColor(red: 0.12, green: 0.57, blue: 0.62, alpha: 1))
        brand.orientation = simd_quatf(angle: -.pi / 2, axis: [0, 1, 0])
        brand.position = ChargerGeometrySpec.brandPosition
        brand.orientation = simd_quatf(angle: .pi / 2, axis: [1, 0, 0]) * brand.orientation
        let ten = text("10", size: 0.0074, color: NSColor(white: 0.24, alpha: 1))
        ten.orientation = simd_quatf(angle: -.pi / 2, axis: [0, 1, 0])
        ten.position = ChargerGeometrySpec.modelNumberPosition
        let ultra = text("ULTRA", size: 0.0022, color: NSColor(white: 0.24, alpha: 1))
        ultra.orientation = ten.orientation
        ultra.position = ChargerGeometrySpec.ultraPosition

        face(width: ChargerGeometrySpec.touchRimWidth, height: ChargerGeometrySpec.touchRimHeight,
             radius: ChargerGeometrySpec.touchRimWidth / 2,
             at: [0, ChargerGeometrySpec.touchCenterY,
                  ChargerGeometrySpec.frontFaceZ + ChargerGeometrySpec.touchRimOffsetZ], material: touchRim)
        face(width: ChargerGeometrySpec.touchGlassWidth, height: ChargerGeometrySpec.touchGlassHeight,
             radius: ChargerGeometrySpec.touchGlassWidth / 2,
             at: [0, ChargerGeometrySpec.touchCenterY,
                  ChargerGeometrySpec.frontFaceZ + ChargerGeometrySpec.touchSurfaceOffsetZ], material: glass)
        for x: Float in [-0.00085, 0.00085] {
            face(width: 0.00040, height: 0.0092, radius: 0.00020,
                 at: [x, ChargerGeometrySpec.touchCenterY,
                      ChargerGeometrySpec.frontFaceZ + ChargerGeometrySpec.touchIndicatorOffsetZ], material: touchBlue)
        }

        let portLogo = text("CUKTECH", size: 0.0025, color: NSColor(white: 0.24, alpha: 1))
        portLogo.orientation = simd_quatf(angle: .pi / 2, axis: [1, 0, 0])
        portLogo.position = ChargerGeometrySpec.portLogoPosition
        for port in ChargerGeometrySpec.ports {
            let group = Entity()
            group.name = "port-\(port.index)"
            group.position = [ChargerGeometrySpec.portCenterX,
                              ChargerGeometrySpec.portFaceY - 0.00002, port.centerZ]
            charger.addChild(group)
            let rim = ModelEntity(mesh: try ChargerMeshBuilder.portOpening(for: port),
                                  materials: [silverEdge, rimMaterial])
            group.addChild(rim); portRims.append(rim)
            let cavity = ModelEntity(mesh: .generatePlane(width: port.width, height: port.depth,
                                                          cornerRadius: port.isUSB_A ? ChargerGeometrySpec.usbARadius : port.depth / 2),
                                     materials: [black])
            cavity.orientation = simd_quatf(angle: .pi / 2, axis: [1, 0, 0])
            cavity.position.y = ChargerGeometrySpec.portCavityDepth; group.addChild(cavity)
            let tongue = ModelEntity(mesh: .generateBox(size: [port.width * ChargerGeometrySpec.tongueWidthFactor,
                                                                ChargerGeometrySpec.tongueThickness,
                                                                port.isUSB_A ? ChargerGeometrySpec.usbATongueDepth
                                                                    : ChargerGeometrySpec.usbCTongueDepth],
                                                        cornerRadius: 0.0001),
                                     materials: [port.index <= 2 ? cyan : graphite])
            tongue.position.y = ChargerGeometrySpec.tongueInsetY
            tongue.position.z = port.isUSB_A ? port.depth * ChargerGeometrySpec.usbATongueOffsetZ : 0
            group.addChild(tongue)
            let label = text(port.isUSB_A ? "USB-A" : PortData.portName(port.index),
                             size: port.isUSB_A ? ChargerGeometrySpec.portLabelUSBASize
                                 : ChargerGeometrySpec.portLabelSize,
                             color: NSColor(white: 0.46, alpha: 1))
            label.orientation = cavity.orientation
            label.position = [port.isUSB_A ? ChargerGeometrySpec.portLabelUSBAX : ChargerGeometrySpec.portLabelUSBCX,
                              ChargerGeometrySpec.portFaceY - ChargerGeometrySpec.portLabelInsetY,
                              port.centerZ + (port.isUSB_A ? ChargerGeometrySpec.portLabelUSBADeltaZ
                                  : ChargerGeometrySpec.portLabelUSBCDeltaZ)]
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

    private func text(_ string: String, size: CGFloat, color: NSColor) -> ModelEntity {
        let entity = ModelEntity(mesh: .generateText(string, extrusionDepth: 0.00001, font: .systemFont(ofSize: size, weight: .medium)),
                                 materials: [UnlitMaterial(color: color)])
        charger.addChild(entity); return entity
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
