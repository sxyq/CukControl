import AppKit
import SwiftUI
import MetalKit
import RealityKit
import CuktechCore
import os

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

private enum ChargerHitTarget: Equatable {
    case port(Int)
    case capacitiveButton
    case foldingProngs
    case body
    case none
}

enum ChargerScreenPage: Int, CaseIterable, Equatable {
    case portDetails
    case totalPower
    case thermal
    case bluetooth
    case off
}

enum ChargerScreenOrientation: Int, Equatable {
    case portrait = 0
    case landscapeRight = 90
    case inverted = 180
    case landscapeLeft = 270

    mutating func rotate() {
        self = Self(rawValue: (rawValue + 90) % 360) ?? .portrait
    }
}

private struct ChargerScalarMotion {
    let from: Float
    let to: Float
    let started: TimeInterval
    let duration: TimeInterval

    func sample(at now: TimeInterval) -> (value: Float, finished: Bool) {
        let t = Float(min(1, max(0, (now - started) / duration)))
        let eased = t * t * (3 - 2 * t)
        return (from + (to - from) * eased, t >= 1)
    }
}

private struct ChargerScreenRenderKey: Equatable {
    let page: ChargerScreenPage
    let orientation: ChargerScreenOrientation
    let values: [String]
}

private struct ChargerScreenMotion {
    let key: ChargerScreenRenderKey
    let from: CGImage
    let started: TimeInterval
    let duration: TimeInterval

    func progress(at now: TimeInterval) -> Float {
        Float(min(1, max(0, (now - started) / duration)))
    }
}

private struct ChargerScreenImageCounts {
    var nsImages = 0
    var cgImages = 0
}

private struct ChargerScreenMotionMetrics {
    let generation: Int
    let startedAt: TimeInterval
    var targetNSImages = 0
    var targetCGImages = 0
    var targetReuses = 0
    var blendCGImages = 0
    var textureUploads = 0
    var blendMilliseconds = 0.0
    var uploadMilliseconds = 0.0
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
        var counts = ChargerScreenImageCounts()
        return image(for: snapshot, transparent: transparent, counts: &counts)
    }

    private static func image(for snapshot: DeviceSnapshot, transparent: Bool,
                              counts: inout ChargerScreenImageCounts) -> CGImage? {
        let values = values(for: snapshot)
        counts.nsImages += 1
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
        let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil)
        if cgImage != nil { counts.cgImages += 1 }
        return cgImage
    }

    static func values(for snapshot: DeviceSnapshot, page: ChargerScreenPage) -> [String] {
        switch page {
        case .portDetails:
            return values(for: snapshot)
        case .totalPower:
            let total = snapshot.ports.reduce(0.0) { total, port in
                guard port.enabled, port.hasData, !snapshot.isMergedPassenger(port) else { return total }
                return total + port.watts
            }
            let hasData = snapshot.connected && snapshot.ports.contains { $0.enabled && $0.hasData && !snapshot.isMergedPassenger($0) }
            return [hasData ? String(format: "%.1f", total) : "—", !snapshot.connected ? "0" : hasData ? "1" : "waiting"]
        case .thermal:
            return ["temperature-unavailable"]
        case .bluetooth:
            return [snapshot.connected ? "connected" : "disconnected", snapshot.firmware ?? "firmware-unavailable"]
        case .off:
            return []
        }
    }

    static func image(for snapshot: DeviceSnapshot, page: ChargerScreenPage,
                      orientation: ChargerScreenOrientation, transparent: Bool = false) -> CGImage? {
        var counts = ChargerScreenImageCounts()
        return image(for: snapshot, page: page, orientation: orientation,
                     transparent: transparent, counts: &counts)
    }

    private static func image(for snapshot: DeviceSnapshot, page: ChargerScreenPage,
                              orientation: ChargerScreenOrientation, transparent: Bool,
                              counts: inout ChargerScreenImageCounts) -> CGImage? {
        switch page {
        case .portDetails:
            if orientation == .portrait {
                return image(for: snapshot, transparent: transparent, counts: &counts)
            }
            let source: CGImage?
            switch orientation {
            case .inverted:
                source = image(for: snapshot, transparent: transparent, counts: &counts)
            case .landscapeRight, .landscapeLeft:
                source = landscapePortDetails(for: snapshot, transparent: transparent, counts: &counts)
            case .portrait:
                source = image(for: snapshot, transparent: transparent, counts: &counts)
            }
            return oriented(source, orientation: orientation,
                            sourceSize: orientation == .inverted ? NSSize(width: 480, height: 720) : NSSize(width: 720, height: 480),
                            counts: &counts)
        case .off:
            return blankImage(transparent: transparent, counts: &counts)
        case .totalPower:
            let total = snapshot.ports.reduce(0.0) { total, port in
                guard port.enabled, port.hasData, !snapshot.isMergedPassenger(port) else { return total }
                return total + port.watts
            }
            let hasData = snapshot.connected && snapshot.ports.contains { $0.enabled && $0.hasData && !snapshot.isMergedPassenger($0) }
            return statusImage(title: "总功率", primary: hasData ? String(format: "%.1f W", total) : "—",
                               detail: !snapshot.connected ? "蓝牙未连接" : hasData ? "实时总输出" : "等待读数", orientation: orientation,
                               transparent: transparent, counts: &counts)
        case .thermal:
            return statusImage(title: "温控", primary: "—", detail: "当前协议未提供温控数据",
                               orientation: orientation, transparent: transparent, counts: &counts)
        case .bluetooth:
            let state = snapshot.connected ? "已连接" : "未连接"
            let detail = snapshot.firmware.map { "固件 \($0)" } ?? "固件信息不可用"
            return statusImage(title: "蓝牙", primary: state, detail: detail,
                               orientation: orientation, transparent: transparent, counts: &counts)
        }
    }

    private static func statusImage(title: String, primary: String, detail: String,
                                    orientation: ChargerScreenOrientation, transparent: Bool,
                                    counts: inout ChargerScreenImageCounts) -> CGImage? {
        let size = orientation == .landscapeRight || orientation == .landscapeLeft
            ? NSSize(width: 720, height: 480) : NSSize(width: 480, height: 720)
        counts.nsImages += 1
        let image = NSImage(size: size, flipped: false) { rect in
            if transparent { NSGraphicsContext.current?.cgContext.clear(rect) }
            else { NSColor(white: 0.008, alpha: 1).setFill(); rect.fill() }
            let ink = NSColor(red: 0.69, green: 0.88, blue: 0.96, alpha: 1)
            let dim = NSColor(red: 0.35, green: 0.51, blue: 0.58, alpha: 1)
            let titleFont = NSFont(name: "DINCondensed-Bold", size: 52) ?? NSFont.systemFont(ofSize: 52, weight: .bold)
            let primaryFont = NSFont(name: "DINCondensed-Bold", size: 102) ?? NSFont.systemFont(ofSize: 102, weight: .bold)
            let landscape = size.width > size.height
            (title as NSString).draw(at: NSPoint(x: 26, y: landscape ? 386 : 626), withAttributes: [.font: titleFont, .foregroundColor: dim])
            (primary as NSString).draw(at: NSPoint(x: 26, y: landscape ? 210 : 330), withAttributes: [.font: primaryFont, .foregroundColor: ink])
            (detail as NSString).draw(at: NSPoint(x: 26, y: landscape ? 130 : 250), withAttributes: [.font: NSFont.systemFont(ofSize: 25, weight: .medium), .foregroundColor: dim])
            ("CUKTECH 10 ULTRA" as NSString).draw(at: NSPoint(x: 26, y: 36), withAttributes: [.font: NSFont.systemFont(ofSize: 22, weight: .medium), .foregroundColor: dim])
            return true
        }
        let source = image.cgImage(forProposedRect: nil, context: nil, hints: nil)
        if source != nil { counts.cgImages += 1 }
        return orientation == .portrait ? source : oriented(source, orientation: orientation,
                                                              sourceSize: size, counts: &counts)
    }

    private static func landscapePortDetails(for snapshot: DeviceSnapshot, transparent: Bool,
                                             counts: inout ChargerScreenImageCounts) -> CGImage? {
        let values = values(for: snapshot)
        counts.nsImages += 1
        let image = NSImage(size: NSSize(width: 720, height: 480), flipped: false) { rect in
            if transparent { NSGraphicsContext.current?.cgContext.clear(rect) }
            else { NSColor(white: 0.008, alpha: 1).setFill(); rect.fill() }
            let ink = NSColor(red: 0.69, green: 0.88, blue: 0.96, alpha: 1)
            let dim = NSColor(red: 0.35, green: 0.51, blue: 0.58, alpha: 1)
            func draw(_ text: String, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat, _ color: NSColor,
                      numeric: Bool = true) {
                (text as NSString).draw(at: NSPoint(x: x, y: y), withAttributes: [
                    .font: numeric ? (NSFont(name: "DINCondensed-Bold", size: size)
                        ?? NSFont.systemFont(ofSize: size, weight: .bold))
                        : NSFont.systemFont(ofSize: size, weight: .medium), .foregroundColor: color])
            }
            draw(values[0], 16, 402, 54, ink)
            draw("W", 112, 410, 22, dim)
            draw(values[1], 16, 374, 16, dim, numeric: false)
            let colors: [NSColor] = [
                .init(red: 0.88, green: 0.32, blue: 0.22, alpha: 1),
                .init(red: 0.21, green: 0.63, blue: 0.83, alpha: 1),
                .init(red: 0.21, green: 0.63, blue: 0.83, alpha: 1),
                .init(red: 0.77, green: 0.69, blue: 0.25, alpha: 1)
            ]
            for index in 0..<4 {
                let offset = 2 + index * 5
                let x = CGFloat(12 + index * 174)
                let y: CGFloat = 84
                let color = colors[index]
                (color.blended(withFraction: 0.89, of: .black) ?? .black).setFill()
                NSBezierPath(roundedRect: NSRect(x: x, y: y, width: 162, height: 250), xRadius: 12, yRadius: 12).fill()
                color.setFill()
                NSBezierPath(roundedRect: NSRect(x: x, y: y + 208, width: 162, height: 42), xRadius: 10, yRadius: 10).fill()
                draw(values[offset], x + 10, y + 216, 25, .black)
                draw(values[offset + 1], x + 10, y + 105, 55, ink)
                draw("W", x + 132, y + 115, 20, dim)
                draw(values[offset + 2], x + 10, y + 66, 20, ink)
                draw(values[offset + 3], x + 86, y + 66, 20, ink)
                draw(values[offset + 4], x + 10, y + 22, 16, dim, numeric: false)
            }
            return true
        }
        let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil)
        if cgImage != nil { counts.cgImages += 1 }
        return cgImage
    }

    private static func oriented(_ image: CGImage?, orientation: ChargerScreenOrientation,
                                 sourceSize: NSSize, counts: inout ChargerScreenImageCounts) -> CGImage? {
        guard let image, orientation != .portrait else { return image }
        counts.nsImages += 1
        let source = NSImage(cgImage: image, size: sourceSize)
        counts.nsImages += 1
        let result = NSImage(size: NSSize(width: 480, height: 720), flipped: false) { rect in
            guard let context = NSGraphicsContext.current?.cgContext else { return false }
            context.saveGState()
            context.translateBy(x: rect.midX, y: rect.midY)
            context.rotate(by: CGFloat(orientation.rawValue) * .pi / 180)
            source.draw(in: CGRect(x: -sourceSize.width / 2, y: -sourceSize.height / 2,
                                   width: sourceSize.width, height: sourceSize.height))
            context.restoreGState()
            return true
        }
        let cgImage = result.cgImage(forProposedRect: nil, context: nil, hints: nil)
        if cgImage != nil { counts.cgImages += 1 }
        return cgImage
    }

    static func blend(_ from: CGImage, _ to: CGImage, progress: CGFloat, into context: CGContext) -> CGImage? {
        let amount = min(1, max(0, progress))
        let rect = CGRect(x: 0, y: 0, width: context.width, height: context.height)
        context.saveGState()
        context.clear(rect)
        context.setBlendMode(.normal)
        context.setAlpha(1 - amount)
        context.draw(from, in: rect)
        context.setAlpha(amount)
        context.draw(to, in: rect)
        context.restoreGState()
        return context.makeImage()
    }

    private static func blankImage(transparent: Bool, counts: inout ChargerScreenImageCounts) -> CGImage? {
        counts.nsImages += 1
        let image = NSImage(size: NSSize(width: 480, height: 720), flipped: false) { rect in
            if transparent {
                NSGraphicsContext.current?.cgContext.clear(rect)
            } else {
                NSColor(white: 0.008, alpha: 1).setFill()
                rect.fill()
            }
            return true
        }
        let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil)
        if cgImage != nil { counts.cgImages += 1 }
        return cgImage
    }

    static func panelImage(for snapshot: DeviceSnapshot) -> CGImage? {
        panelImage(for: snapshot, page: .portDetails, orientation: .portrait)
    }

    static func panelImage(for snapshot: DeviceSnapshot, page: ChargerScreenPage,
                           orientation: ChargerScreenOrientation) -> CGImage? {
        var counts = ChargerScreenImageCounts()
        return panelImage(for: snapshot, page: page, orientation: orientation, counts: &counts)
    }

    fileprivate static func panelImage(for snapshot: DeviceSnapshot, page: ChargerScreenPage,
                                       orientation: ChargerScreenOrientation,
                                       counts: inout ChargerScreenImageCounts) -> CGImage? {
        guard let screenImage = image(for: snapshot, page: page, orientation: orientation,
                                      transparent: true, counts: &counts) else { return nil }
        let panelWidth = CGFloat(ChargerGeometrySpec.glassWidth)
        let panelHeight = CGFloat(ChargerGeometrySpec.glassHeight)
        let pixelsPerMeter = CGFloat(480) / panelWidth
        let screenWidth = CGFloat(ChargerGeometrySpec.displayWidth)
        let screenHeight = CGFloat(ChargerGeometrySpec.displayHeight)
        let renderedScreenHeight = screenHeight
        counts.nsImages += 1
        let screen = NSImage(cgImage: screenImage, size: NSSize(width: 480, height: 720))
        counts.nsImages += 1
        let image = NSImage(size: NSSize(width: 480, height: panelHeight * pixelsPerMeter), flipped: false) { rect in
            NSColor(white: 0.008, alpha: 1).setFill(); rect.fill()
            screen.draw(in: CGRect(x: (panelWidth - screenWidth) / 2 * pixelsPerMeter,
                                   y: (panelHeight / 2 + CGFloat(ChargerGeometrySpec.displayCenterY)
                                       - renderedScreenHeight / 2) * pixelsPerMeter,
                                   width: screenWidth * pixelsPerMeter,
                                   height: renderedScreenHeight * pixelsPerMeter))
            return true
        }
        let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil)
        if cgImage != nil { counts.cgImages += 1 }
        return cgImage
    }
}

private final class ChargerScreenBlendBuffer {
    private let storage: NSMutableData
    private let context: CGContext

    init(width: Int, height: Int) throws {
        let bytesPerRow = width * 4
        let storage = NSMutableData()
        storage.length = height * bytesPerRow
        guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(data: storage.mutableBytes, width: width, height: height,
                                      bitsPerComponent: 8, bytesPerRow: bytesPerRow, space: colorSpace,
                                      bitmapInfo: CGBitmapInfo.byteOrder32Little.rawValue
                                        | CGImageAlphaInfo.premultipliedFirst.rawValue) else {
            throw CocoaError(.fileReadUnknown)
        }
        self.storage = storage
        self.context = context
    }

    func blend(_ from: CGImage, _ to: CGImage, progress: CGFloat) -> CGImage? {
        ChargerScreen.blend(from, to, progress: progress, into: context)
    }
}

private final class ChargerFrameStatistics: @unchecked Sendable {
    struct Snapshot {
        var requests: Int
        var submitted: Int
        var completed: Int
        var inFlight: Int
        var maximumInFlight: Int
        var drawableAcquisitions: Int
        var maximumDrawableID: Int
        var drawableFailures: Int
        var merged: Int
        var delayed: Int
    }

    private let lock = NSLock()
    private var counts = Snapshot(requests: 0, submitted: 0, completed: 0, inFlight: 0,
                                  maximumInFlight: 0, drawableAcquisitions: 0,
                                  maximumDrawableID: -1,
                                  drawableFailures: 0, merged: 0, delayed: 0)
    private var firstFramePresented = false
    private var sceneTornDown = false

    func requested() { lock.lock(); counts.requests += 1; lock.unlock() }
    func merged() { lock.lock(); counts.merged += 1; lock.unlock() }
    func delayed() { lock.lock(); counts.delayed += 1; lock.unlock() }
    func drawableFailed() { lock.lock(); counts.drawableFailures += 1; lock.unlock() }

    func drawableAcquired(id: Int) -> Bool {
        lock.lock()
        counts.drawableAcquisitions += 1
        counts.maximumDrawableID = max(counts.maximumDrawableID, id)
        let first = counts.drawableAcquisitions == 1
        lock.unlock()
        return first
    }

    func needsFirstPresentation() -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return !firstFramePresented
    }

    func markFirstPresentation() -> Bool {
        lock.lock()
        defer { lock.unlock() }
        guard !firstFramePresented else { return false }
        firstFramePresented = true
        return true
    }

    func submitted() {
        lock.lock()
        counts.submitted += 1
        counts.inFlight += 1
        counts.maximumInFlight = max(counts.maximumInFlight, counts.inFlight)
        lock.unlock()
    }

    func submissionFailed() {
        lock.lock()
        counts.submitted -= 1
        counts.inFlight -= 1
        lock.unlock()
    }

    func markSceneTornDown() {
        lock.lock()
        sceneTornDown = true
        lock.unlock()
    }

    func completed() -> (first: Bool, afterTeardown: Bool, inFlight: Int) {
        lock.lock()
        counts.completed += 1
        counts.inFlight -= 1
        let first = counts.completed == 1
        let afterTeardown = sceneTornDown
        let inFlight = counts.inFlight
        lock.unlock()
        return (first, afterTeardown, inFlight)
    }

    func snapshot() -> Snapshot {
        lock.lock()
        defer { lock.unlock() }
        return counts
    }
}

private enum ChargerEnvironmentState: Equatable {
    case loading
    case ready
    case failed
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
    let presentationScale: Float
    let presentationCenter: CGPoint
    let cameraReferenceSize: CGSize
    let presentationAnimating: Bool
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
        if !view.isReady { view.reportUnavailable() }
        return view
    }
    static func dismantleNSView(_ view: ChargerMetalView, coordinator: ()) { view.tearDown() }
    func updateNSView(_ view: ChargerMetalView, context: Context) {
        view.onSelect = onSelect
        view.onRotate = onRotate
        view.onHover = onHover
        view.onProject = onProject
        view.onUnavailable = onUnavailable
        view.configurePresentation(scale: presentationScale, center: presentationCenter,
                                   referenceSize: cameraReferenceSize, animating: presentationAnimating)
        view.update(snapshot: snapshot, selectedPort: selectedPort, hoveredPort: hoveredPort, viewpoint: viewpoint,
                    poseRequest: poseRequest, modeEmphasis: modeEmphasis, reduceMotion: reduceMotion,
                    sceneVisible: sceneVisible)
    }
}

final class ChargerMetalView: MTKView, MTKViewDelegate {
    private let sceneGenerationID = UUID().uuidString
    private var renderer: RealityRenderer?
    private var environmentState = ChargerEnvironmentState.loading
    private var environmentGeneration = 0
    private var environmentTask: Task<Void, Never>?
    private let sceneStartedAt = CACurrentMediaTime()
    private let presentationRoot = Entity()
    private let charger = Entity()
    private let camera = Entity()
    private var cameraLens = PerspectiveCameraComponent()
    private var presentationScale: Float = 1
    private var presentationOffset = SIMD3<Float>.zero
    private var presentationCenter = CGPoint(x: 0.5, y: 0.5)
    private var cameraReferenceSize = CGSize.zero
    private var presentationAnimating = false
    private var portRims: [ModelEntity] = []
    private let rimMaterial = SimpleMaterial(color: NSColor(white: 0.24, alpha: 1), roughness: 0.3, isMetallic: true)
    private let accentMaterials = Theme.portColors.map { UnlitMaterial(color: NSColor($0)) }
    private var screenTexture: TextureResource?
    private var screenBlendBuffer: ChargerScreenBlendBuffer?
    private var screenMotionGeneration = 0
    private var screenMotionMetrics: ChargerScreenMotionMetrics?
    private var lastScreenTextureUpdate: TimeInterval = 0
    private var renderedScreenImage: CGImage?
    private var screenTarget: (key: ChargerScreenRenderKey, image: CGImage)?
    private var snapshot = DeviceSnapshot()
    private var selectedPort = 1
    private var hoveredPort: Int?
    private var portTracking: NSTrackingArea?
    private var projectedPorts: [ChargerPortAnchor?] = []
    private var projectedBounds = CGRect.zero
    private var projectionNeedsUpdate = true
    private var projectionWorkItem: DispatchWorkItem?
    private var projectionGeneration = 0
    private var lastProjectionPublishTime: TimeInterval = 0
    private var pendingFinalProjection = false
    private var cameraViewportSize = CGSize.zero
    private var modeEmphasis = false
    private var sceneVisible = true
    private var requestedViewpoint = ChargerViewpoint.front
    private var renderedScreenKey: ChargerScreenRenderKey?
    private var renderedSelection = 0
    private var frameRequested = false
    private var drawableRetryRequested = false
    private var firstFrameRequestedLogged = false
    private var firstDrawAttemptLogged = false
    private var firstDrawableUnavailableLogged = false
    private var lastLoggedBoundsSize = CGSize.zero
    private var lastLoggedBackingScale: CGFloat = 0
    private var poseRequest = -1
    private var angles = ChargerViewpoint.front.angles
    private var dragDistance: CGFloat = 0
    private var isDragging = false
    private var dragPoint = CGPoint.zero
    private var motion: (from: SIMD2<Float>, to: SIMD2<Float>, started: TimeInterval, lightFrom: Float)?
    private var prongPivots: [Entity] = []
    private var prongAngle: Float = 0
    private var prongTargetAngle: Float = 0
    private var prongMotion: ChargerScalarMotion?
    private var touchIndicators: [ModelEntity] = []
    private var screenPage: ChargerScreenPage = .portDetails
    private var screenOrientation: ChargerScreenOrientation = .portrait
    private var screenMotion: ChargerScreenMotion?
    private var pressedTarget: ChargerHitTarget = .none
    private var hoveredTarget: ChargerHitTarget = .none
    private var pressStarted: TimeInterval = 0
    private var reduceMotionEnabled = false
    private var unavailableReported = false
    private let frameStatistics = ChargerFrameStatistics()
    private var firstSubmissionLogged = false
    private var projectionCalculationCount = 0
    private var projectionPublishCount = 0
    private var lastProjectionDiagnosticKey = ""
    private static let diagnosticLog = LogFile(url: AppSettings.logURL)
    private var tornDown = false
    weak var ownerModel: PanelModel?
    var onSelect: (Int) -> Void = { _ in }
    var onRotate: () -> Void = {}
    var onHover: (Int?) -> Void = { _ in }
    var onProject: ([ChargerPortAnchor?], CGRect) -> Void = { _, _ in }
    var onUnavailable: () -> Void = {}
    var isReady: Bool { renderer != nil && environmentState != .failed }
    private var hasActiveAnimation: Bool {
        motion != nil || prongMotion != nil || screenMotion != nil || presentationAnimating
    }

    private func logSceneState(_ event: String) {
        Self.diagnosticLog.write("[scene-state] generation=\(sceneGenerationID) event=\(event) window=\(window != nil) windowNumber=\(window?.windowNumber ?? -1) windowVisible=\(window?.isVisible ?? false) appActive=\(NSApp.isActive) occlusionVisible=\(window?.occlusionState.contains(.visible) ?? false) bounds=\(Int(bounds.width))x\(Int(bounds.height)) backingScaleFactor=\(window?.backingScaleFactor ?? 0) drawableSize=\(Int(drawableSize.width))x\(Int(drawableSize.height)) renderer=\(renderer != nil) environment=\(environmentState) screenTexture=\(screenTexture != nil) blendBuffer=\(screenBlendBuffer != nil) tornDown=\(tornDown)")
    }

    private func logGraphicsPhase(_ phase: String, detail: String = "") {
        let currentWindow = window
        Self.diagnosticLog.write("[graphics-init] generation=\(sceneGenerationID) phase=\(phase) elapsedMs=\((CACurrentMediaTime() - sceneStartedAt) * 1000) windowNumber=\(currentWindow?.windowNumber ?? -1) windowVisible=\(currentWindow?.isVisible ?? false) appActive=\(NSApp.isActive) occlusionVisible=\(currentWindow?.occlusionState.contains(.visible) ?? false) sceneVisible=\(sceneVisible) visibleRectEmpty=\(visibleRect.isEmpty) bounds=\(Int(bounds.width))x\(Int(bounds.height)) backingScaleFactor=\(currentWindow?.backingScaleFactor ?? 0) drawableSize=\(Int(drawableSize.width))x\(Int(drawableSize.height)) environment=\(environmentState) isPaused=\(isPaused) enableSetNeedsDisplay=\(enableSetNeedsDisplay) frameRequested=\(frameRequested) firstSubmissionLogged=\(firstSubmissionLogged) \(detail)")
    }

    private func recordScreenTarget(_ counts: ChargerScreenImageCounts, elapsedMilliseconds: Double) {
        if var metrics = screenMotionMetrics {
            metrics.targetNSImages += counts.nsImages
            metrics.targetCGImages += counts.cgImages
            screenMotionMetrics = metrics
        }
        Self.diagnosticLog.write("[screen-image] sceneGeneration=\(sceneGenerationID) motionGeneration=\(screenMotionMetrics?.generation ?? 0) drawableSize=\(Int(drawableSize.width))x\(Int(drawableSize.height)) nsImages=\(counts.nsImages) cgImages=\(counts.cgImages) renderMs=\(elapsedMilliseconds)")
    }

    private func recordScreenBlend(startedAt: TimeInterval) {
        let elapsedMilliseconds = (CACurrentMediaTime() - startedAt) * 1000
        if var metrics = screenMotionMetrics {
            metrics.blendCGImages += 1
            metrics.blendMilliseconds += elapsedMilliseconds
            screenMotionMetrics = metrics
        }
    }

    private func recordScreenTargetReuse() {
        if var metrics = screenMotionMetrics {
            metrics.targetReuses += 1
            screenMotionMetrics = metrics
        }
    }

    private func recordScreenTextureUpload(_ kind: String, startedAt: TimeInterval) {
        let elapsedMilliseconds = (CACurrentMediaTime() - startedAt) * 1000
        if var metrics = screenMotionMetrics {
            metrics.textureUploads += 1
            metrics.uploadMilliseconds += elapsedMilliseconds
            screenMotionMetrics = metrics
        }
        Self.diagnosticLog.write("[screen-upload] sceneGeneration=\(sceneGenerationID) motionGeneration=\(screenMotionMetrics?.generation ?? 0) drawableSize=\(Int(drawableSize.width))x\(Int(drawableSize.height)) kind=\(kind) elapsedMs=\(elapsedMilliseconds)")
    }

    private func finishScreenMotion(reason: String) {
        guard let metrics = screenMotionMetrics else { screenMotion = nil; return }
        Self.diagnosticLog.write("[screen-motion] sceneGeneration=\(sceneGenerationID) motionGeneration=\(metrics.generation) drawableSize=\(Int(drawableSize.width))x\(Int(drawableSize.height)) reason=\(reason) durationMs=\((CACurrentMediaTime() - metrics.startedAt) * 1000) targetNSImages=\(metrics.targetNSImages) targetCGImages=\(metrics.targetCGImages) targetReuses=\(metrics.targetReuses) blendCGImages=\(metrics.blendCGImages) textureUploads=\(metrics.textureUploads) blendMs=\(metrics.blendMilliseconds) uploadMs=\(metrics.uploadMilliseconds)")
        screenMotionMetrics = nil
        screenMotion = nil
    }

    override var isOpaque: Bool { false }
    override var acceptsFirstResponder: Bool { true }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    init() {
        super.init(frame: .zero, device: MTLCreateSystemDefaultDevice())
        logGraphicsPhase("nsViewCreated")
        logGraphicsPhase("metalDeviceReady", detail: "available=\(device != nil)")
        colorPixelFormat = .bgra8Unorm_srgb
        framebufferOnly = true
        autoResizeDrawable = false
        isPaused = true
        enableSetNeedsDisplay = true
        preferredFramesPerSecond = 60
        layer?.isOpaque = false
        delegate = self
        (layer as? CAMetalLayer)?.maximumDrawableCount = 2
        let rendererStartedAt = CACurrentMediaTime()
        do {
            let renderer = try RealityRenderer()
            self.renderer = renderer
            let rendererMilliseconds = (CACurrentMediaTime() - rendererStartedAt) * 1000
            logGraphicsPhase("rendererReady", detail: "rendererMs=\(rendererMilliseconds)")
            renderer.cameraSettings.colorBackground = .color(NSColor.clear.cgColor)
            renderer.cameraSettings.antialiasing = .multisample4X
            cameraLens.fieldOfViewInDegrees = 30
            cameraLens.near = 0.001
            camera.position = [0, 0, 0.20]
            presentationRoot.addChild(charger)
            renderer.entities.append(presentationRoot)
            renderer.entities.append(camera)
            renderer.activeCamera = camera
            logGraphicsPhase("chargerRootReady")
            let meshStartedAt = CACurrentMediaTime()
            try buildDevice()
            let meshMilliseconds = (CACurrentMediaTime() - meshStartedAt) * 1000
            logGraphicsPhase("staticMeshReady", detail: "meshMs=\(meshMilliseconds) antialiasing=multisample4X framebufferOnly=true")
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
            environmentState = .failed
            logGraphicsPhase("rendererFailed", detail: "rendererMs=\((CACurrentMediaTime() - rendererStartedAt) * 1000) error=\(error.localizedDescription)")
        }
        applyPose()
        logSceneState("view-created")
        NotificationCenter.default.addObserver(self, selector: #selector(redisplay),
            name: NSApplication.didBecomeActiveNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(redisplay),
            name: NSApplication.didResignActiveNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(redisplay),
            name: NSWindow.didChangeOcclusionStateNotification, object: nil)
        if renderer != nil { startEnvironmentInitialization() }
    }

    private func startEnvironmentInitialization() {
        guard !tornDown, renderer != nil, environmentState == .loading, environmentTask == nil else { return }
        environmentGeneration += 1
        let generation = environmentGeneration
        let startedAt = CACurrentMediaTime()
        do {
            let image = try studioLight()
            environmentTask = Task { @MainActor [weak self] in
                do {
                    let environment: EnvironmentResource
                    if #available(macOS 27.0, *) {
                        environment = try await EnvironmentResource(
                            equirectangular: image, options: .init(skyboxMode: .discard))
                    } else {
                        environment = try await EnvironmentResource(
                            equirectangular: image, withName: "CukControl studio light")
                    }
                    guard !Task.isCancelled, let self, self.environmentGeneration == generation,
                          !self.tornDown else { return }
                    self.renderer?.lighting.resource = environment
                    self.environmentState = .ready
                    self.environmentTask = nil
                    let skybox: String
                    if #available(macOS 27.0, *) { skybox = "discard" } else { skybox = "preserve" }
                    self.logGraphicsPhase("environmentReady", detail: "environmentGeneration=\(generation) environmentMs=\((CACurrentMediaTime() - startedAt) * 1000) skybox=\(skybox)")
                    self.logSceneState("environment-ready")
                    self.requestFrame()
                } catch {
                    guard !Task.isCancelled, let self, self.environmentGeneration == generation,
                          !self.tornDown else { return }
                    self.environmentState = .failed
                    self.environmentTask = nil
                    self.renderer = nil
                    self.logGraphicsPhase("environmentFailed", detail: "environmentGeneration=\(generation) environmentFailedMs=\((CACurrentMediaTime() - startedAt) * 1000) error=\(error.localizedDescription)")
                    self.logSceneState("environment-failed")
                    self.reportUnavailable()
                }
            }
        } catch {
            environmentState = .failed
            logGraphicsPhase("environmentFailed", detail: "environmentGeneration=\(generation) environmentFailedMs=\((CACurrentMediaTime() - startedAt) * 1000) error=\(error.localizedDescription)")
            logSceneState("environment-failed")
            reportUnavailable()
        }
    }

    private func cancelEnvironmentInitialization() {
        environmentGeneration += 1
        environmentTask?.cancel()
        environmentTask = nil
    }

    required init(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    deinit {
        environmentTask?.cancel()
        NotificationCenter.default.removeObserver(self)
        Self.diagnosticLog.write("[scene-state] generation=\(sceneGenerationID) event=deinit")
        os_log("CukControl MetalView deinit")
    }

    func tearDown() {
        guard !tornDown else { return }
        finishScreenMotion(reason: "teardown")
        tornDown = true
        frameStatistics.markSceneTornDown()
        cancelEnvironmentInitialization()
        let frames = frameStatistics.snapshot()
        Self.diagnosticLog.write("[metal-frame] generation=\(sceneGenerationID) requests=\(frames.requests) submitted=\(frames.submitted) completed=\(frames.completed) inFlight=\(frames.inFlight) maxInFlight=\(frames.maximumInFlight) drawableAcquisitions=\(frames.drawableAcquisitions) drawableAllocations=\(frames.maximumDrawableID + 1) drawableFailures=\(frames.drawableFailures) merged=\(frames.merged) delayed=\(frames.delayed) projections=\(projectionCalculationCount) published=\(projectionPublishCount)")
        if ownerModel?.chargerMetalView === self { ownerModel?.chargerMetalView = nil }
        ownerModel = nil
        isPaused = true
        enableSetNeedsDisplay = false
        delegate = nil
        frameRequested = false
        drawableRetryRequested = false
        motion = nil
        prongMotion = nil
        screenMotion = nil
        invalidateProjectionWork()
        projectedPorts.removeAll()
        projectedBounds = .zero
        projectionNeedsUpdate = true
        isDragging = false
        renderedScreenImage = nil
        screenTarget = nil
        screenBlendBuffer = nil
        prongPivots.removeAll()
        touchIndicators.removeAll()
        pressedTarget = .none
        hoveredTarget = .none
        NotificationCenter.default.removeObserver(self)
        if let portTracking { removeTrackingArea(portTracking) }
        portTracking = nil
        onSelect = { _ in }; onRotate = {}; onHover = { _ in }; onProject = { _, _ in }; onUnavailable = {}
        renderer = nil
        charger.children.removeAll()
        presentationRoot.children.removeAll()
        portRims.removeAll()
        screenTexture = nil
        releaseDrawables()
        device = nil
        logSceneState("teardown-complete")
    }

    fileprivate func reportUnavailable() {
        guard !unavailableReported else { return }
        unavailableReported = true
        DispatchQueue.main.async { [weak self] in self?.onUnavailable() }
    }

    override func setFrameSize(_ newSize: NSSize) {
        let changed = frame.size != newSize
        super.setFrameSize(newSize)
        if changed { needsLayout = true }
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        logGraphicsPhase(window == nil ? "windowDetached" : "windowAttached")
        if window == nil {
            cancelEnvironmentInitialization()
            finishAnimationsForHiddenScene()
            isPaused = true
            releaseDrawables()
        } else {
            startEnvironmentInitialization()
        }
        needsLayout = true
        requestFrame()
        logSceneState(window == nil ? "window-detached" : "window-attached")
    }

    private func pixelSize(scale: CGFloat) -> CGSize {
        CGSize(width: max(1, (bounds.width * scale).rounded()),
               height: max(1, (bounds.height * scale).rounded()))
    }

    override func layout() {
        super.layout()
        guard !tornDown, let window, bounds.width > 0, bounds.height > 0 else { return }
        if lastLoggedBoundsSize != bounds.size {
            logGraphicsPhase(lastLoggedBoundsSize == .zero ? "layoutReady" : "layoutBoundsChanged")
            lastLoggedBoundsSize = bounds.size
        }
        if lastLoggedBackingScale != window.backingScaleFactor {
            logGraphicsPhase(lastLoggedBackingScale == 0 ? "backingScaleReady" : "backingScaleChanged")
            lastLoggedBackingScale = window.backingScaleFactor
        }
        let size = pixelSize(scale: window.backingScaleFactor)
        if drawableSize != size {
            logGraphicsPhase("drawableSizeRequested", detail: "requested=\(Int(size.width))x\(Int(size.height))")
            drawableSize = size
            logGraphicsPhase("drawableSizeApplied")
            requestFrame()
        } else if frameRequested {
            requestFrame()
        }
    }

    override func viewDidChangeBackingProperties() {
        super.viewDidChangeBackingProperties()
        logGraphicsPhase("backingPropertiesChanged")
        needsLayout = true
    }

    private func requestFrame() {
        guard !tornDown else { return }
        if !firstFrameRequestedLogged {
            firstFrameRequestedLogged = true
            logGraphicsPhase("firstFrameRequested", detail: "canRender=\(canRender)")
        }
        frameStatistics.requested()
        guard canRender, bounds.width > 0, bounds.height > 0 else {
            if !frameRequested { frameStatistics.delayed() }
            frameRequested = true
            return
        }
        guard environmentState == .ready else {
            if !frameRequested { frameStatistics.delayed() }
            frameRequested = true
            return
        }
        guard let window else {
            if !frameRequested { frameStatistics.delayed() }
            frameRequested = true
            return
        }
        let size = pixelSize(scale: window.backingScaleFactor)
        guard drawableSize == size else {
            if !frameRequested { frameStatistics.delayed() }
            frameRequested = true
            needsLayout = true
            return
        }
        enableSetNeedsDisplay = !hasActiveAnimation
        isPaused = !hasActiveAnimation
        guard !(frameRequested && needsDisplay) else { frameStatistics.merged(); return }
        frameRequested = true
        needsDisplay = true
    }

    func configurePresentation(scale: Float, center: CGPoint, referenceSize: CGSize, animating: Bool) {
        guard !tornDown else { return }
        let animationChanged = presentationAnimating != animating
        presentationCenter = center
        presentationAnimating = animating
        if referenceSize.width.isFinite, referenceSize.height.isFinite,
           referenceSize.width > 0, referenceSize.height > 0,
           cameraReferenceSize != referenceSize {
            cameraReferenceSize = referenceSize
            projectionNeedsUpdate = true
            updateCameraFit(for: referenceSize)
            updateCameraProjection()
        }
        updatePresentation(scale: scale, offset: presentationPosition())
        if animationChanged { requestFrame() }
    }

    func updatePresentation(scale: Float, offset: SIMD3<Float>) {
        guard presentationScale != scale || presentationOffset != offset else { return }
        presentationScale = scale
        presentationOffset = offset
        projectionNeedsUpdate = true
        presentationRoot.scale = SIMD3<Float>(repeating: scale)
        presentationRoot.position = offset
        requestFrame()
    }

    private func presentationPosition() -> SIMD3<Float> {
        guard bounds.width.isFinite, bounds.height.isFinite,
              cameraReferenceSize.height.isFinite, cameraReferenceSize.height > 0,
              camera.position.z.isFinite, cameraLens.fieldOfViewInDegrees.isFinite,
              cameraLens.fieldOfViewInDegrees > 0, cameraLens.fieldOfViewInDegrees < 180 else { return .zero }
        let unitsPerPoint = 2 * camera.position.z * tan(cameraLens.fieldOfViewInDegrees * .pi / 360)
            / Float(cameraReferenceSize.height)
        return [Float((presentationCenter.x - 0.5) * bounds.width) * unitsPerPoint,
                Float((0.5 - presentationCenter.y) * bounds.height) * unitsPerPoint, 0]
    }

    private func updateCameraProjection() {
        guard bounds.width.isFinite, bounds.height.isFinite, bounds.width > 0, bounds.height > 0,
              cameraReferenceSize.height.isFinite, cameraReferenceSize.height > 0,
              cameraLens.fieldOfViewInDegrees.isFinite, cameraLens.fieldOfViewInDegrees > 0,
              cameraLens.fieldOfViewInDegrees < 180 else { return }
        // Keep the monitor's pixel focal length on the larger, fixed canvas.
        let focal = Float(cameraReferenceSize.height) / tan(cameraLens.fieldOfViewInDegrees * .pi / 360)
        guard focal.isFinite else { return }
        let near = cameraLens.near
        let far = cameraLens.far
        // RealityKit uses reverse depth: the near plane maps to 1 and the far plane to 0.
        let depth = far.isFinite ? near / (far - near) : 0
        let projection = simd_float4x4(columns: (
            SIMD4<Float>(focal / Float(bounds.width), 0, 0, 0),
            SIMD4<Float>(0, focal / Float(bounds.height), 0, 0),
            SIMD4<Float>(0, 0, depth, -1),
            SIMD4<Float>(0, 0, far.isFinite ? far * depth : near, 0)))
        camera.components.set(ProjectiveTransformCameraComponent(projectionMatrix: projection))
        projectionNeedsUpdate = true
        updatePresentation(scale: presentationScale, offset: presentationPosition())
    }

    func update(snapshot: DeviceSnapshot, selectedPort: Int, hoveredPort: Int?, viewpoint: ChargerViewpoint,
                poseRequest: Int, modeEmphasis: Bool, reduceMotion: Bool, sceneVisible: Bool) {
        guard !tornDown else { return }
        reduceMotionEnabled = reduceMotion
        if self.sceneVisible != sceneVisible {
            self.sceneVisible = sceneVisible
            if sceneVisible {
                frameRequested = true
            } else {
                finishAnimationsForHiddenScene()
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
            angles = motion.to
            renderer?.lighting.intensityExponent = 0.45
            applyPose()
        }
        if reduceMotion, let prongMotion {
            self.prongMotion = nil
            prongAngle = prongMotion.to
            prongTargetAngle = prongMotion.to
            applyProngAngle()
        }
        if reduceMotion, screenMotion != nil {
            finishScreenMotion(reason: "reduceMotion")
            renderedScreenKey = nil
            renderedScreenImage = nil
            frameRequested = true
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
        if (NSApp.isActive && canRender && (screenRenderKey != renderedScreenKey || selectionKey != renderedSelection)) || frameRequested { requestFrame() }
    }

    private var selectionKey: Int {
        let unavailable = snapshot.ports.reduce(0) { value, port in
            let channel = snapshot.pairMerged && port.index >= 3 ? snapshot.mergedOwner : port.index
            let missing = !snapshot.connected || !port.enabled || !snapshot.ports[channel - 1].hasData
            return value | (missing ? 1 << (port.index - 1) : 0)
        }
        return selectedPort + (snapshot.pairMerged ? snapshot.mergedOwner * 10 : 0) + (modeEmphasis ? 100 : 0) + (hoveredPort ?? 0) * 1000 + unavailable * 10000
    }
    private var screenRenderKey: ChargerScreenRenderKey {
        let values: [String]
        switch screenPage {
        case .portDetails:
            values = ChargerScreen.values(for: snapshot)
        case .off, .totalPower, .thermal, .bluetooth:
            values = ChargerScreen.values(for: snapshot, page: screenPage)
        }
        return ChargerScreenRenderKey(page: screenPage, orientation: screenOrientation, values: values)
    }

    private var canRender: Bool {
        guard let window else { return false }
        // Submit the initial frame when the window is visible even if another app takes focus.
        return sceneVisible && (NSApp.isActive || !firstSubmissionLogged) &&
            window.isVisible && !window.isMiniaturized &&
            window.occlusionState.contains(.visible) &&
            !isHiddenOrHasHiddenAncestor && !visibleRect.isEmpty
    }

    func draw(in view: MTKView) {
        if !firstDrawAttemptLogged {
            firstDrawAttemptLogged = true
            logGraphicsPhase("firstDrawAttempted", detail: "canRender=\(canRender)")
        }
        // 生命周期事件与显式交互可补一帧；非活动窗口的遥测更新仍不触发绘制。
        guard !tornDown, environmentState == .ready, canRender, let renderer,
              bounds.width > 0, bounds.height > 0, drawableSize.width > 0, drawableSize.height > 0
        else { isPaused = true; releaseDrawables(); return }
        ownerModel?.chargerMetalView = self
        let drawableRequestedAt = CACurrentMediaTime()
        guard let drawable = currentDrawable else {
            frameStatistics.drawableFailed()
            if !firstDrawableUnavailableLogged {
                firstDrawableUnavailableLogged = true
                logGraphicsPhase("drawableUnavailable")
            }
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
        if frameStatistics.drawableAcquired(id: Int(drawable.drawableID)) {
            logGraphicsPhase("drawableAcquired", detail: "acquireMs=\((CACurrentMediaTime() - drawableRequestedAt) * 1000) drawableID=\(drawable.drawableID) drawableSize=\(drawable.texture.width)x\(drawable.texture.height)")
        }
        let frameScreenKey = screenRenderKey
        let frameSelection = selectionKey
        if let motion {
            isPaused = false
            let progress = Float(min(1, (CACurrentMediaTime() - motion.started) / DashboardPresentation.transitionDuration))
            let eased = progress * progress * (3 - 2 * progress)
            angles = motion.from + (motion.to - motion.from) * eased
            charger.orientation = simd_quatf(angle: angles.y, axis: [1, 0, 0]) * simd_quatf(angle: angles.x, axis: [0, 1, 0])
            projectionNeedsUpdate = true
            renderer.lighting.intensityExponent = motion.lightFrom + (0.45 - motion.lightFrom) * eased
            if progress == 1 { self.motion = nil }
        }
        if let active = prongMotion {
            isPaused = false
            let sample = active.sample(at: CACurrentMediaTime())
            if sample.finished {
                prongAngle = active.to
                prongTargetAngle = active.to
                prongMotion = nil
            } else {
                prongAngle = sample.value
            }
            applyProngAngle()
        }
        var pendingSubmission = false
        do {
            if frameScreenKey != renderedScreenKey || screenMotion != nil {
                guard let screenTexture else { reportUnavailable(); return }
                if let activeMotion = screenMotion, activeMotion.key != frameScreenKey {
                    finishScreenMotion(reason: "retargeted")
                    beginScreenMotion()
                }
                let target: CGImage
                if let cached = screenTarget, cached.key == frameScreenKey {
                    recordScreenTargetReuse()
                    target = cached.image
                } else {
                    var imageCounts = ChargerScreenImageCounts()
                    let imageStartedAt = CACurrentMediaTime()
                    guard let next = ChargerScreen.panelImage(for: snapshot, page: frameScreenKey.page,
                                                            orientation: frameScreenKey.orientation,
                                                            counts: &imageCounts) else {
                        reportUnavailable()
                        return
                    }
                    recordScreenTarget(imageCounts,
                                       elapsedMilliseconds: (CACurrentMediaTime() - imageStartedAt) * 1000)
                    screenTarget = (frameScreenKey, next)
                    target = next
                }
                if let activeMotion = screenMotion, activeMotion.key == frameScreenKey {
                    let now = CACurrentMediaTime()
                    let progress = activeMotion.progress(at: now)
                    if progress < 1 && now - lastScreenTextureUpdate < 1.0 / 30.0 {
                        frameStatistics.delayed()
                    } else if progress < 1 {
                        let blendStartedAt = CACurrentMediaTime()
                        guard let blended = screenBlendBuffer?.blend(activeMotion.from, target,
                                                                      progress: CGFloat(progress)) else {
                            reportUnavailable()
                            return
                        }
                        recordScreenBlend(startedAt: blendStartedAt)
                        let uploadStartedAt = CACurrentMediaTime()
                        try screenTexture.replace(withImage: blended, options: .init(semantic: .color))
                        recordScreenTextureUpload("blend", startedAt: uploadStartedAt)
                        renderedScreenImage = blended
                        lastScreenTextureUpdate = now
                    } else {
                        let uploadStartedAt = CACurrentMediaTime()
                        try screenTexture.replace(withImage: target, options: .init(semantic: .color))
                        recordScreenTextureUpload("final", startedAt: uploadStartedAt)
                        renderedScreenKey = frameScreenKey
                        renderedScreenImage = target
                        lastScreenTextureUpdate = now
                        finishScreenMotion(reason: "completed")
                    }
                } else {
                    let uploadStartedAt = CACurrentMediaTime()
                    try screenTexture.replace(withImage: target, options: .init(semantic: .color))
                    recordScreenTextureUpload("target", startedAt: uploadStartedAt)
                    self.screenMotion = nil
                    renderedScreenKey = frameScreenKey
                    renderedScreenImage = target
                    lastScreenTextureUpdate = CACurrentMediaTime()
                }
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
            // MTKView drives active animations. Completion only presents this frame.
            let frameStatistics = self.frameStatistics
            let diagnosticLog = Self.diagnosticLog
            let sceneStartedAt = self.sceneStartedAt
            let sceneGenerationID = self.sceneGenerationID
            let windowNumber = window?.windowNumber ?? -1
            let drawableSize = "\(Int(self.drawableSize.width))x\(Int(self.drawableSize.height))"
            let backingScaleFactor = window?.backingScaleFactor ?? 0
            let submissionStartedAt = CACurrentMediaTime()
            frameStatistics.submitted()
            pendingSubmission = true
            try renderer.updateAndRender(deltaTime: 1.0 / 60.0, cameraOutput: output,
                                         onComplete: { [drawable, frameStatistics, diagnosticLog, sceneStartedAt,
                                                        sceneGenerationID, windowNumber, drawableSize,
                                                        backingScaleFactor, submissionStartedAt] _ in
                let completion = frameStatistics.completed()
                if completion.first {
                    diagnosticLog.write("[graphics-init] generation=\(sceneGenerationID) phase=firstFrameCompleted elapsedMs=\((CACurrentMediaTime() - sceneStartedAt) * 1000) callToCompletionMs=\((CACurrentMediaTime() - submissionStartedAt) * 1000) windowNumber=\(windowNumber) backingScaleFactor=\(backingScaleFactor) drawableSize=\(drawableSize)")
                }
                if completion.afterTeardown {
                    diagnosticLog.write("[metal-frame] generation=\(sceneGenerationID) event=postTeardownCompletion inFlight=\(completion.inFlight)")
                }
                if frameStatistics.needsFirstPresentation() {
                    drawable.addPresentedHandler { [frameStatistics, diagnosticLog, sceneStartedAt, sceneGenerationID,
                                                    windowNumber, drawableSize, backingScaleFactor] presentedDrawable in
                        guard frameStatistics.markFirstPresentation() else { return }
                        let presentedTime = presentedDrawable.presentedTime
                        let presentedTimeMilliseconds = presentedTime > 0
                            ? String((presentedTime - sceneStartedAt) * 1000) : "unknown"
                        diagnosticLog.write("[graphics-init] generation=\(sceneGenerationID) phase=firstFramePresented callbackMs=\((CACurrentMediaTime() - sceneStartedAt) * 1000) presentedTimeMs=\(presentedTimeMilliseconds) drawableID=\(presentedDrawable.drawableID) windowNumber=\(windowNumber) backingScaleFactor=\(backingScaleFactor) drawableSize=\(drawableSize)")
                    }
                }
                drawable.present()
            })
            pendingSubmission = false
            if !firstSubmissionLogged {
                firstSubmissionLogged = true
                logGraphicsPhase("firstFrameSubmitted", detail: "submitCallMs=\((CACurrentMediaTime() - submissionStartedAt) * 1000)")
            }
            renderedScreenKey = frameScreenKey
            renderedSelection = frameSelection
            frameRequested = false
            if !hasActiveAnimation { isPaused = true; enableSetNeedsDisplay = true }
            if projectionNeedsUpdate {
                publishPortProjection(force: !hasActiveAnimation && !presentationAnimating && !isDragging)
            }
        } catch {
            if pendingSubmission { frameStatistics.submissionFailed() }
            frameRequested = true
            isPaused = true
            NSLog("%@ 三维绘制失败：%@", BuildInfo.appName, error.localizedDescription)
            reportUnavailable()
        }
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {
        guard size.width > 0, size.height > 0, size != cameraViewportSize else { return }
        logGraphicsPhase("drawableSizeCallback", detail: "callbackSize=\(Int(size.width))x\(Int(size.height))")
        cameraViewportSize = size
        projectionNeedsUpdate = true
        updateCameraFit(for: cameraReferenceSize)
        updateCameraProjection()
        requestFrame()
    }

    @objc private func redisplay(_ notification: Notification) {
        if notification.name == NSWindow.didChangeOcclusionStateNotification {
            guard let window, let changedWindow = notification.object as? NSWindow,
                  changedWindow === window else { return }
        }
        logGraphicsPhase("redisplay", detail: "notification=\(notification.name.rawValue) canRender=\(canRender)")
        if !canRender {
            finishAnimationsForHiddenScene()
            isPaused = true
            releaseDrawables()
        }
        if canRender { requestFrame() }
    }

    override func mouseDown(with event: NSEvent) {
        dragDistance = 0
        isDragging = false
        dragPoint = event.locationInWindow
        pressedTarget = hitTarget(at: convert(event.locationInWindow, from: nil))
        pressStarted = CACurrentMediaTime()
        window?.makeFirstResponder(self)
    }
    override func mouseDragged(with event: NSEvent) {
        ownerModel?.chargerMetalView = self
        let point = event.locationInWindow
        let dx = point.x - dragPoint.x, dy = dragPoint.y - point.y
        dragPoint = point
        let wasDragging = dragDistance >= ChargerGeometrySpec.interactionDragThreshold
        dragDistance += abs(dx) + abs(dy)
        guard dragDistance >= ChargerGeometrySpec.interactionDragThreshold else { return }
        isDragging = true
        if !wasDragging {
            if motion != nil { renderer?.lighting.intensityExponent = 0.45 }
            motion = nil
            pressedTarget = .none
            onRotate()
        }
        if !hasActiveAnimation { isPaused = true; enableSetNeedsDisplay = true }
        angles.x += Float(dx) * 0.012
        angles.y = min(.pi / 2, max(-.pi / 2, angles.y + Float(dy) * 0.012))
        applyPose()
    }
    override func mouseUp(with event: NSEvent) {
        defer {
            pressedTarget = .none
            isDragging = false
            publishPortProjection(force: true)
        }
        guard dragDistance < ChargerGeometrySpec.interactionDragThreshold else { return }
        let releasedTarget = hitTarget(at: convert(event.locationInWindow, from: nil))
        guard pressedTarget == releasedTarget else { return }
        switch pressedTarget {
        case .port(let index):
            onSelect(index)
        case .foldingProngs:
            toggleProngs()
        case .capacitiveButton:
            if CACurrentMediaTime() - pressStarted >= ChargerGeometrySpec.touchLongPressDuration {
                handleScreenLongPress()
            } else {
                advanceScreenPage()
            }
        case .body:
            if event.clickCount == 2 { resetDevicePose() }
        case .none:
            break
        }
    }
    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let portTracking { removeTrackingArea(portTracking) }
        let area = NSTrackingArea(rect: .zero, options: [.mouseMoved, .mouseEnteredAndExited, .activeInKeyWindow, .inVisibleRect], owner: self)
        addTrackingArea(area); portTracking = area
    }
    override func mouseMoved(with event: NSEvent) {
        let target = hitTarget(at: convert(event.locationInWindow, from: nil))
        guard target != hoveredTarget else { return }
        hoveredTarget = target
        if case .port(let index) = target {
            onHover(index)
        } else {
            onHover(nil)
        }
        if target == .capacitiveButton || target == .foldingProngs {
            NSCursor.pointingHand.set()
        } else {
            NSCursor.arrow.set()
        }
    }
    override func mouseExited(with event: NSEvent) {
        hoveredTarget = .none
        onHover(nil)
        NSCursor.arrow.set()
    }

    private func localRay(at point: CGPoint) -> (origin: SIMD3<Float>, direction: SIMD3<Float>)? {
        guard bounds.width > 0, bounds.height > 0, cameraReferenceSize.height > 0 else { return nil }
        let tangent = tan(cameraLens.fieldOfViewInDegrees * .pi / 360)
        let direction = simd_normalize(SIMD3<Float>(
            Float((2 * point.x - bounds.width) / cameraReferenceSize.height) * tangent,
            Float((2 * point.y - bounds.height) / cameraReferenceSize.height) * tangent, -1))
        let origin = charger.convert(position: camera.position, from: nil)
        let next = charger.convert(position: camera.position + direction, from: nil)
        return (origin, next - origin)
    }

    private func rayBoxDistance(origin: SIMD3<Float>, direction: SIMD3<Float>,
                                minimum: SIMD3<Float>, maximum: SIMD3<Float>) -> Float? {
        var near: Float = 0
        var far = Float.greatestFiniteMagnitude
        for axis in 0..<3 {
            let component = direction[axis]
            if abs(component) < 0.000001 {
                guard origin[axis] >= minimum[axis], origin[axis] <= maximum[axis] else { return nil }
                continue
            }
            let t0 = (minimum[axis] - origin[axis]) / component
            let t1 = (maximum[axis] - origin[axis]) / component
            near = max(near, min(t0, t1))
            far = min(far, max(t0, t1))
            guard far >= near else { return nil }
        }
        return far >= 0 ? max(0, near) : nil
    }

    private func bodyDistance(origin: SIMD3<Float>, direction: SIMD3<Float>) -> Float? {
        let half = SIMD3<Float>(ChargerGeometrySpec.thickness / 2,
                                ChargerGeometrySpec.height / 2,
                                ChargerGeometrySpec.length / 2)
        return rayBoxDistance(origin: origin, direction: direction, minimum: -half, maximum: half)
    }

    private func prongSlotDistance(origin: SIMD3<Float>, direction: SIMD3<Float>, index: Int) -> Float? {
        guard abs(direction.y) > 0.000001, direction.y < 0,
              origin.y >= ChargerGeometrySpec.prongSurfaceY else { return nil }
        // Pick the opening plane so oblique clicks also reach a narrow, deep slot.
        let distance = (ChargerGeometrySpec.prongSurfaceY - origin.y) / direction.y
        guard distance >= 0 else { return nil }
        let hit = origin + direction * distance
        let centerX = index == 0 ? -ChargerGeometrySpec.prongOffsetX : ChargerGeometrySpec.prongOffsetX
        let halfWidth = ChargerGeometrySpec.prongRecessSize.x / 2
        let halfLength = ChargerGeometrySpec.prongRecessSize.z / 2
        guard abs(hit.x - centerX) <= halfWidth,
              abs(hit.z - ChargerGeometrySpec.prongRecessZ) <= halfLength else { return nil }
        return distance
    }

    private func isProngSlotOpening(_ point: SIMD3<Float>) -> Bool {
        let halfWidth = ChargerGeometrySpec.prongRecessSize.x / 2
        let halfLength = ChargerGeometrySpec.prongRecessSize.z / 2
        return [-ChargerGeometrySpec.prongOffsetX, ChargerGeometrySpec.prongOffsetX].contains { centerX in
            abs(point.x - centerX) <= halfWidth &&
                abs(point.z - ChargerGeometrySpec.prongRecessZ) <= halfLength
        }
    }

    private func touchDistance(origin: SIMD3<Float>, direction: SIMD3<Float>) -> Float? {
        let z = ChargerGeometrySpec.frontFaceZ
        guard origin.z > z, direction.z < 0 else { return nil }
        let distance = (z - origin.z) / direction.z
        guard distance >= 0 else { return nil }
        let hit = origin + direction * distance
        guard abs(hit.x) <= ChargerGeometrySpec.touchRimWidth / 2,
              abs(hit.y - ChargerGeometrySpec.touchCenterY) <= ChargerGeometrySpec.touchRimHeight / 2 else {
            return nil
        }
        return distance
    }

    private func prongDistance(origin: SIMD3<Float>, direction: SIMD3<Float>, index: Int) -> Float? {
        guard prongPivots.indices.contains(index) else { return nil }
        let pivot = prongPivots[index]
        let localOrigin = pivot.convert(position: origin, from: charger)
        let localDirection = pivot.convert(direction: direction, from: charger)
        let hinge = ChargerGeometrySpec.prongHingeCenter(x: pivot.position.x)
        let centers: [(SIMD3<Float>, SIMD3<Float>)] = [
            ([0, ChargerGeometrySpec.prongMetalY - hinge.y, ChargerGeometrySpec.prongMetalZ - hinge.z], ChargerGeometrySpec.prongMetalSize),
            ([0, ChargerGeometrySpec.prongInsulatorY - hinge.y, ChargerGeometrySpec.prongInsulatorZ - hinge.z], ChargerGeometrySpec.prongInsulatorSize)
        ]
        return centers.compactMap { center, size in
            rayBoxDistance(origin: localOrigin, direction: localDirection,
                           minimum: center - size / 2, maximum: center + size / 2)
        }.min()
    }

    private func hitTarget(at point: CGPoint) -> ChargerHitTarget {
        guard let ray = localRay(at: point) else { return .none }
        let bodyHit = bodyDistance(origin: ray.origin, direction: ray.direction)
        let occlusion: Float?
        if let bodyHit, ray.direction.y < 0, ray.origin.y >= ChargerGeometrySpec.prongSurfaceY,
           isProngSlotOpening(ray.origin + ray.direction * bodyHit) {
            occlusion = nil
        } else {
            occlusion = bodyHit
        }
        var specific: (target: ChargerHitTarget, distance: Float)?

        let portFaceY = ChargerGeometrySpec.portFaceY
        if ray.origin.y < portFaceY, ray.direction.y > 0 {
            let distance = (portFaceY - ray.origin.y) / ray.direction.y
            if distance >= 0 {
                let hit = ray.origin + ray.direction * distance
                for port in ChargerGeometrySpec.ports where
                    abs(hit.x - ChargerGeometrySpec.portCenterX) <= port.width / 2 + ChargerGeometrySpec.portPickPadding &&
                    abs(hit.z - port.centerZ) <= port.depth / 2 + ChargerGeometrySpec.portPickPadding {
                    specific = (.port(port.index), distance)
                    break
                }
            }
        }

        if let distance = touchDistance(origin: ray.origin, direction: ray.direction),
           specific == nil || distance < specific!.distance {
            specific = (.capacitiveButton, distance)
        }
        for index in prongPivots.indices {
            guard let distance = prongDistance(origin: ray.origin, direction: ray.direction, index: index) else { continue }
            if specific == nil || distance < specific!.distance {
                specific = (.foldingProngs, distance)
            }
        }
        for index in 0..<2 {
            guard let distance = prongSlotDistance(origin: ray.origin, direction: ray.direction, index: index) else { continue }
            if specific == nil || distance < specific!.distance {
                specific = (.foldingProngs, distance)
            }
        }
        if let specific, occlusion == nil || specific.distance <= (occlusion ?? .greatestFiniteMagnitude) + 0.0005 {
            return specific.target
        }
        return occlusion == nil ? .none : .body
    }

    private func port(at point: CGPoint) -> Int? {
        if case .port(let index) = hitTarget(at: point) { return index }
        return nil
    }

    private func applyProngAngle() {
        for pivot in prongPivots {
            pivot.orientation = simd_quatf(angle: prongAngle, axis: [1, 0, 0])
        }
    }

    private func updateTouchIndicators() {
        let enabled = screenPage != .off
        for indicator in touchIndicators { indicator.isEnabled = enabled }
    }

    private func toggleProngs() {
        let now = CACurrentMediaTime()
        if let current = prongMotion { prongAngle = current.sample(at: now).value }
        let target = prongTargetAngle == 0 ? ChargerGeometrySpec.prongOpenAngle : 0
        prongTargetAngle = target
        if reduceMotionEnabled || !canRender {
            prongMotion = nil
            prongAngle = target
            applyProngAngle()
            requestFrame()
            return
        }
        prongMotion = ChargerScalarMotion(from: prongAngle, to: target, started: now,
                                          duration: ChargerGeometrySpec.prongAnimationDuration)
        preferredFramesPerSecond = 60
        isPaused = false
        requestFrame()
    }

    private func advanceScreenPage() {
        let pages: [ChargerScreenPage] = [.portDetails, .totalPower, .thermal, .bluetooth, .off]
        let index = pages.firstIndex(of: screenPage) ?? 0
        screenPage = pages[(index + 1) % pages.count]
        updateTouchIndicators()
        beginScreenMotion()
        requestFrame()
    }

    private func handleScreenLongPress() {
        screenOrientation.rotate()
        beginScreenMotion()
        requestFrame()
    }

    private func beginScreenMotion() {
        if screenMotionMetrics != nil { finishScreenMotion(reason: "interrupted") }
        guard !reduceMotionEnabled, canRender, let renderedScreenImage else {
            screenMotion = nil
            return
        }
        screenMotionGeneration += 1
        let startedAt = CACurrentMediaTime()
        screenMotionMetrics = ChargerScreenMotionMetrics(generation: screenMotionGeneration, startedAt: startedAt)
        screenMotion = ChargerScreenMotion(key: screenRenderKey, from: renderedScreenImage,
                                           started: startedAt, duration: 0.19)
        preferredFramesPerSecond = 60
    }

    private func resetDevicePose() {
        requestedViewpoint = .front
        ownerModel?.setDeviceViewpoint(.front, animated: !reduceMotionEnabled)
        if ownerModel == nil { move(to: ChargerViewpoint.front.angles, animated: !reduceMotionEnabled) }
    }

    private func finishAnimationsForHiddenScene() {
        invalidateProjectionWork()
        projectedPorts.removeAll()
        projectedBounds = .zero
        projectionNeedsUpdate = true
        isDragging = false
        if let motion {
            angles = motion.to
            self.motion = nil
            renderer?.lighting.intensityExponent = 0.45
            applyPose()
        }
        if let prongMotion {
            prongAngle = prongMotion.to
            prongTargetAngle = prongMotion.to
            self.prongMotion = nil
            applyProngAngle()
        }
        if screenMotion != nil {
            renderedScreenKey = nil
            renderedScreenImage = nil
            finishScreenMotion(reason: "hidden")
        }
    }

    private func publishPortProjection(force: Bool = false) {
        guard !tornDown else { return }
        if force {
            projectionGeneration += 1
            projectionWorkItem?.cancel()
            projectionWorkItem = nil
            pendingFinalProjection = true
        }
        guard canRender else { projectionNeedsUpdate = true; return }
        pendingFinalProjection = pendingFinalProjection || force
        guard projectionWorkItem == nil else { return }
        projectionGeneration += 1
        let generation = projectionGeneration
        let delay = force ? 0 : max(0, 1.0 / 30 - (CACurrentMediaTime() - lastProjectionPublishTime))
        let work = DispatchWorkItem { [weak self] in
            guard let self, generation == self.projectionGeneration else { return }
            self.projectionWorkItem = nil
            guard !self.tornDown else { return }
            guard self.canRender else { self.projectionNeedsUpdate = true; return }
            let final = self.pendingFinalProjection
            self.pendingFinalProjection = false
            self.lastProjectionPublishTime = CACurrentMediaTime()
            self.updatePortProjection(force: final)
        }
        projectionWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: work)
    }

    private func invalidateProjectionWork() {
        projectionGeneration += 1
        projectionWorkItem?.cancel()
        projectionWorkItem = nil
        pendingFinalProjection = false
    }

    private func updatePortProjection(force: Bool) {
        projectionCalculationCount += 1
        guard bounds.width.isFinite, bounds.height.isFinite, bounds.width > 0, bounds.height > 0,
              cameraReferenceSize.height.isFinite, cameraReferenceSize.height > 0,
              cameraLens.fieldOfViewInDegrees.isFinite, cameraLens.fieldOfViewInDegrees > 0,
              cameraLens.fieldOfViewInDegrees < 180 else {
            hidePortProjection()
            return
        }
        let portFaceY = ChargerGeometrySpec.portFaceY
        let frontFacing = charger.convert(position: camera.position, from: nil).y < portFaceY
        let points = ChargerGeometrySpec.ports.map { port -> ChargerPortAnchor? in
            guard frontFacing,
                  let point = project([ChargerGeometrySpec.portCenterX, portFaceY - 0.00002, port.centerZ]),
                  bounds.contains(point),
                  let outlet = project([ChargerGeometrySpec.portCenterX, portFaceY - 0.0043, port.centerZ]) else { return nil }
            let center = CGPoint(x: point.x / bounds.width, y: point.y / bounds.height)
            let normalizedOutlet = CGPoint(x: outlet.x / bounds.width, y: outlet.y / bounds.height)
            guard center.x.isFinite, center.y.isFinite,
                  normalizedOutlet.x.isFinite, normalizedOutlet.y.isFinite else { return nil }
            return ChargerPortAnchor(center: center, outlet: normalizedOutlet)
        }
        var deviceBounds = CGRect.null
        for corner in ChargerGeometrySpec.cameraBounds {
            if let point = project(corner) {
                deviceBounds = deviceBounds.union(CGRect(origin: point, size: .zero))
            }
        }
        if deviceBounds.isNull {
            deviceBounds = .zero
        } else {
            guard deviceBounds.origin.x.isFinite, deviceBounds.origin.y.isFinite,
                  deviceBounds.width.isFinite, deviceBounds.height.isFinite else {
                hidePortProjection()
                return
            }
            deviceBounds = CGRect(x: deviceBounds.minX / bounds.width, y: deviceBounds.minY / bounds.height,
                                  width: deviceBounds.width / bounds.width, height: deviceBounds.height / bounds.height)
            guard deviceBounds.origin.x.isFinite, deviceBounds.origin.y.isFinite,
                  deviceBounds.width.isFinite, deviceBounds.height.isFinite else {
                hidePortProjection()
                return
            }
        }
        func moved(_ lhs: CGPoint, _ rhs: CGPoint) -> Bool {
            hypot((lhs.x - rhs.x) * bounds.width, (lhs.y - rhs.y) * bounds.height) >= 0.5
        }
        let changed = points.count != projectedPorts.count || zip(points, projectedPorts).contains { next, old in
            switch (next, old) {
            case (nil, nil): return false
            case (let next?, let old?): return moved(next.center, old.center) || moved(next.outlet, old.outlet)
            default: return true
            }
        } || moved(deviceBounds.origin, projectedBounds.origin)
            || moved(CGPoint(x: deviceBounds.maxX, y: deviceBounds.maxY),
                     CGPoint(x: projectedBounds.maxX, y: projectedBounds.maxY))
        projectionNeedsUpdate = false
        guard changed || (force && (points != projectedPorts || deviceBounds != projectedBounds)) else { return }
        projectedPorts = points
        projectedBounds = deviceBounds
        projectionPublishCount += 1
        if motion == nil && !presentationAnimating && !isDragging {
            let projectedWidth = deviceBounds.width * bounds.width
            let projectedHeight = deviceBounds.height * bounds.height
            let centerX = deviceBounds.midX * bounds.width
            let centerY = deviceBounds.midY * bounds.height
            let pixelScale = window?.backingScaleFactor ?? 1
            let occupancy = max(deviceBounds.width, deviceBounds.height)
            let key = String(format: "%.1f|%.1f|%.4f|%.4f|%.4f|%.4f|%.2f|%.2f|%.2f",
                             bounds.width, bounds.height, projectedWidth, projectedHeight,
                             centerX, centerY, camera.position.z,
                             cameraLens.fieldOfViewInDegrees, occupancy)
            if key != lastProjectionDiagnosticKey {
                lastProjectionDiagnosticKey = key
                Self.diagnosticLog.write("[layout] canvasWidthPt=\(bounds.width) canvasHeightPt=\(bounds.height) referenceWidthPt=\(cameraReferenceSize.width) referenceHeightPt=\(cameraReferenceSize.height) projectedModelWidthPt=\(projectedWidth) projectedModelHeightPt=\(projectedHeight) projectedModelCenterXPt=\(centerX) projectedModelCenterYPt=\(centerY) cameraDistance=\(camera.position.z) fieldOfView=\(cameraLens.fieldOfViewInDegrees) backingScaleFactor=\(pixelScale) presentationScale=\(presentationScale) presentationOffset=\(presentationOffset) chargerPosition=\(charger.position) chargerScale=\(charger.scale) projectionOccupancy=\(occupancy)")
            }
        }
        onProject(points, deviceBounds)
    }

    private func hidePortProjection() {
        projectionNeedsUpdate = true
        let hidden = [ChargerPortAnchor?](repeating: nil, count: ChargerGeometrySpec.ports.count)
        guard projectedPorts != hidden || projectedBounds != .zero else { return }
        projectedPorts = hidden
        projectedBounds = .zero
        onProject(hidden, .zero)
    }

    private func project(_ local: SIMD3<Float>) -> CGPoint? {
        let p = charger.convert(position: local, to: nil) - camera.position
        guard p.x.isFinite, p.y.isFinite, p.z.isFinite,
              bounds.width.isFinite, bounds.height.isFinite, bounds.width > 0, bounds.height > 0,
              cameraReferenceSize.height.isFinite, cameraReferenceSize.height > 0,
              cameraLens.near.isFinite, cameraLens.fieldOfViewInDegrees.isFinite,
              cameraLens.fieldOfViewInDegrees > 0, cameraLens.fieldOfViewInDegrees < 180,
              p.z < -cameraLens.near else { return nil }
        let tangent = tan(cameraLens.fieldOfViewInDegrees * .pi / 360)
        let focal = Float(cameraReferenceSize.height) / (2 * tangent)
        guard tangent.isFinite, tangent > 0, focal.isFinite else { return nil }
        let point = CGPoint(x: bounds.width / 2 + CGFloat(p.x / -p.z * focal),
                            y: bounds.height / 2 - CGFloat(p.y / -p.z * focal))
        return point.x.isFinite && point.y.isFinite ? point : nil
    }

    private func updateCameraFit(for size: CGSize) {
        guard size.width.isFinite, size.height.isFinite, size.width > 0, size.height > 0,
              cameraLens.fieldOfViewInDegrees.isFinite,
              cameraLens.fieldOfViewInDegrees > 0, cameraLens.fieldOfViewInDegrees < 180 else { return }
        let tangent = tan(cameraLens.fieldOfViewInDegrees * .pi / 360)
        let aspect = Float(size.width / size.height)
        let margin = ChargerGeometrySpec.cameraViewportMargin
        guard tangent.isFinite, tangent > 0, aspect.isFinite, aspect > 0,
              margin.isFinite, margin > 0 else { return }
        let referenceAngles = ChargerViewpoint.front.angles
        let referenceOrientation = simd_quatf(angle: referenceAngles.y, axis: [1, 0, 0])
            * simd_quatf(angle: referenceAngles.x, axis: [0, 1, 0])
        var distance: Float = 0
        for corner in ChargerGeometrySpec.cameraBounds {
            let point = referenceOrientation.act(corner)
            distance = max(distance, point.z + abs(point.x) / (tangent * aspect * margin))
            distance = max(distance, point.z + abs(point.y) / (tangent * margin))
        }
        distance += ChargerGeometrySpec.cameraClearance
        guard distance.isFinite, distance > 0 else { return }
        guard abs(distance - camera.position.z) > 0.0001 else { return }
        camera.position = [0, 0, distance]
    }

    private func applyPose() {
        charger.orientation = simd_quatf(angle: angles.y, axis: [1, 0, 0]) * simd_quatf(angle: angles.x, axis: [0, 1, 0])
        projectionNeedsUpdate = true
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
        var imageCounts = ChargerScreenImageCounts()
        let imageStartedAt = CACurrentMediaTime()
        guard let image = ChargerScreen.panelImage(for: snapshot, page: .portDetails,
                                                   orientation: .portrait, counts: &imageCounts) else {
            throw CocoaError(.fileReadUnknown)
        }
        logGraphicsPhase("screenImageReady", detail: "screenImageMs=\((CACurrentMediaTime() - imageStartedAt) * 1000) nsImages=\(imageCounts.nsImages) cgImages=\(imageCounts.cgImages)")
        let textureStartedAt = CACurrentMediaTime()
        let texture = try TextureResource(image: image, withName: "AD1204U display", options: .init(semantic: .color))
        logGraphicsPhase("screenTextureReady", detail: "screenTextureMs=\((CACurrentMediaTime() - textureStartedAt) * 1000)")
        screenTexture = texture
        let blendBufferStartedAt = CACurrentMediaTime()
        screenBlendBuffer = try ChargerScreenBlendBuffer(width: image.width, height: image.height)
        logGraphicsPhase("screenBlendBufferReady", detail: "bufferMs=\((CACurrentMediaTime() - blendBufferStartedAt) * 1000) textureSize=\(image.width)x\(image.height)")
        renderedScreenImage = image
        screenTarget = (screenRenderKey, image)
        renderedScreenKey = screenRenderKey
        var display = SimpleMaterial(color: NSColor(white: 0.009, alpha: 1), roughness: 0.10, isMetallic: false)
        display.color = .init(texture: .init(texture))
        charger.addChild(ModelEntity(mesh: try ChargerMeshBuilder.body(),
                                     materials: [silver, graphite, cyan, rib, pvd, portRib, display]))

        charger.addChild(ModelEntity(mesh: try ChargerMeshBuilder.prongRecess(),
                                     materials: [portRib, graphite]))
        for (index, x) in [-ChargerGeometrySpec.prongOffsetX, ChargerGeometrySpec.prongOffsetX].enumerated() {
            let hingeCenter = ChargerGeometrySpec.prongHingeCenter(x: x)
            let pivot = Entity()
            pivot.name = "folding-prong-\(index)"
            pivot.position = hingeCenter
            charger.addChild(pivot)
            prongPivots.append(pivot)

            let metal = ModelEntity(mesh: try ChargerMeshBuilder.prongMetal(), materials: [silver])
            metal.position = [0, ChargerGeometrySpec.prongMetalY - hingeCenter.y,
                              ChargerGeometrySpec.prongMetalZ - hingeCenter.z]
            pivot.addChild(metal)
            let insulator = ModelEntity(mesh: try ChargerMeshBuilder.prongInsulator(), materials: [graphite])
            insulator.position = [0, ChargerGeometrySpec.prongInsulatorY - hingeCenter.y,
                                  ChargerGeometrySpec.prongInsulatorZ - hingeCenter.z]
            pivot.addChild(insulator)

            let axle = ModelEntity(mesh: .generateCylinder(height: ChargerGeometrySpec.prongRecessSize.x,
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
            let indicator = face(width: 0.00040, height: 0.0092, radius: 0.00020,
                                 at: [x, ChargerGeometrySpec.touchCenterY,
                                      ChargerGeometrySpec.frontFaceZ + ChargerGeometrySpec.touchIndicatorOffsetZ], material: touchBlue)
            touchIndicators.append(indicator)
        }
        updateTouchIndicators()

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
        let entity = makeBox(size, radius: radius, material: material)
        entity.position = position; charger.addChild(entity); return entity
    }
    private func makeBox(_ size: SIMD3<Float>, radius: Float, material: any RealityKit.Material) -> ModelEntity {
        ModelEntity(mesh: .generateBox(size: size, cornerRadius: radius), materials: [material])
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
