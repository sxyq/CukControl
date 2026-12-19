import RealityKit
import simd

enum ChargerMeshBuilder {
    private static let portArcSteps = 8
    private enum MaterialIndex: UInt32 { case silver, graphite, cyan, sideRib, portPVD, portRib, display }
    private enum Surface: Equatable { case top, left, bottom, right, corner }
    private final class WeakMesh {
        weak var value: MeshResource?
    }

    private static let bodyCache = WeakMesh()
    private static let prongRecessCache = WeakMesh()
    private static let prongMetalCache = WeakMesh()
    private static let prongInsulatorCache = WeakMesh()
    private static let portOpeningCache = ChargerGeometrySpec.ports.map { _ in WeakMesh() }

    private struct ProfilePoint {
        let position: SIMD2<Float>
        let normal: SIMD2<Float>
        let surface: Surface
        var cornerCenter: SIMD2<Float>? = nil
    }

    private struct Ring {
        let z: Float
        let inset: Float
        let radial: Float
        let normalZ: Float
    }

    static func body() throws -> MeshResource {
        if let mesh = bodyCache.value { return mesh }
        let mesh = try makeBody()
        bodyCache.value = mesh
        return mesh
    }

    static func portOpening(for port: ChargerPortGeometry) throws -> MeshResource {
        let cache = portOpeningCache[port.index - 1]
        if let mesh = cache.value { return mesh }
        let mesh = try makePortOpening(for: port)
        cache.value = mesh
        return mesh
    }

    static func prongRecess() throws -> MeshResource {
        if let mesh = prongRecessCache.value { return mesh }
        let mesh = try makeProngRecess()
        prongRecessCache.value = mesh
        return mesh
    }

    // 网格均以包围盒中心为原点，尖端朝 -Z；沿用 prongMetalZ / prongInsulatorZ 放置。
    static func prongMetal() throws -> MeshResource {
        if let mesh = prongMetalCache.value { return mesh }
        let size = ChargerGeometrySpec.prongMetalSize
        let halfWidth = size.x / 2
        let halfLength = size.z / 2
        let rootX = halfWidth - ChargerGeometrySpec.prongMetalEmbeddedInset
        let shoulderZ = halfLength - ChargerGeometrySpec.prongMetalOverlapLength
            - ChargerGeometrySpec.prongMetalShoulderLength
        let bevel = ChargerGeometrySpec.prongMetalBevelRadius
        let tip = ChargerGeometrySpec.prongMetalTipRadius
        // 埋入端收窄，使金属侧面位于护套内部，避免等宽侧面重合。
        let mesh = try makeProng(
            name: "AD1204U-prong-metal",
            corners: [[rootX, halfLength], [-rootX, halfLength], [-halfWidth, shoulderZ],
                      [-halfWidth, -halfLength], [halfWidth, -halfLength], [halfWidth, shoulderZ]],
            radii: [2 * bevel, 2 * bevel, 2 * bevel, tip, tip, 2 * bevel],
            thickness: size.y, bevel: bevel
        )
        prongMetalCache.value = mesh
        return mesh
    }

    static func prongInsulator() throws -> MeshResource {
        if let mesh = prongInsulatorCache.value { return mesh }
        let size = ChargerGeometrySpec.prongInsulatorSize
        let halfWidth = size.x / 2
        let halfLength = size.z / 2
        let bevel = ChargerGeometrySpec.prongInsulatorBevelRadius
        let mesh = try makeProng(
            name: "AD1204U-prong-insulator",
            corners: [[halfWidth, halfLength], [-halfWidth, halfLength],
                      [-halfWidth, -halfLength], [halfWidth, -halfLength]],
            radii: Array(repeating: 1.5 * bevel, count: 4), thickness: size.y, bevel: bevel
        )
        prongInsulatorCache.value = mesh
        return mesh
    }

    private static func makeProng(name: String, corners: [SIMD2<Float>], radii: [Float],
                                  thickness: Float, bevel: Float) throws -> MeshResource {
        var profile: [(position: SIMD2<Float>, normal: SIMD2<Float>)] = []
        for index in corners.indices {
            let previous = corners[(index + corners.count - 1) % corners.count]
            let current = corners[index]
            let next = corners[(index + 1) % corners.count]
            let incoming = simd_normalize(current - previous)
            let outgoing = simd_normalize(next - current)
            let firstNormal = SIMD2<Float>(incoming.y, -incoming.x)
            let lastNormal = SIMD2<Float>(outgoing.y, -outgoing.x)
            let bisector = simd_normalize(firstNormal + lastNormal)
            let radius = radii[index]
            let center = current - bisector * (radius / simd_dot(bisector, firstNormal))
            let start = atan2(firstNormal.y, firstNormal.x)
            let turn = atan2(incoming.x * outgoing.y - incoming.y * outgoing.x,
                             simd_dot(incoming, outgoing))
            for step in 0...8 {
                let angle = start + turn * Float(step) / 8
                let normal = SIMD2<Float>(cos(angle), sin(angle))
                profile.append((center + normal * radius, normal))
            }
        }

        var positions: [SIMD3<Float>] = []
        var normals: [SIMD3<Float>] = []
        var indices: [UInt32] = []
        // 两侧四分之一圆倒角与宽面共用切线法线；中间两圈连接厚度侧壁。
        let rings = (0...4).map { (Float(-1), 4 - $0) } + (0...4).map { (Float(1), $0) }
        for (side, step) in rings {
            let angle = Float(step) * .pi / 8
            let radial = cos(angle)
            let normalY = side * sin(angle)
            let y = side * (thickness / 2 - bevel) + bevel * normalY
            let inset = bevel * (1 - radial)
            for point in profile {
                let xz = point.position - point.normal * inset
                positions.append([xz.x, y, xz.y])
                normals.append([point.normal.x * radial, normalY, point.normal.y * radial])
            }
        }
        let pointCount = profile.count
        for ring in 0..<(rings.count - 1) {
            for point in profile.indices {
                let next = (point + 1) % pointCount
                let a = UInt32(ring * pointCount + point)
                let b = UInt32(ring * pointCount + next)
                let c = UInt32((ring + 1) * pointCount + next)
                let d = UInt32((ring + 1) * pointCount + point)
                indices += [a, d, c, a, c, b]
            }
        }
        for (side, ring) in [(Float(-1), 0), (Float(1), rings.count - 1)] {
            let center = UInt32(positions.count)
            positions.append([0, side * thickness / 2, 0])
            normals.append([0, side, 0])
            for point in profile.indices {
                let a = UInt32(ring * pointCount + point)
                let b = UInt32(ring * pointCount + (point + 1) % pointCount)
                indices += side < 0 ? [center, a, b] : [center, b, a]
            }
        }
        var descriptor = MeshDescriptor(name: name)
        descriptor.positions = .init(positions)
        descriptor.normals = .init(normals)
        descriptor.primitives = .triangles(indices)
        return try MeshResource.generate(from: [descriptor])
    }

    private static func openingRadius(for port: ChargerPortGeometry) -> Float {
        port.isUSB_A ? ChargerGeometrySpec.usbARadius : port.depth / 2
    }

    private static func makeBody() throws -> MeshResource {
        let profile = crossSection()
        let rings = longitudinalRings()
        let pointCount = profile.count
        var positions: [SIMD3<Float>] = []
        var normals: [SIMD3<Float>] = []
        var textureCoordinates: [SIMD2<Float>] = []
        var indices: [UInt32] = []
        var materials: [UInt32] = []

        for ring in rings {
            for point in profile {
                let xy = position(point, inset: ring.inset)
                positions.append([xy.x, xy.y, ring.z])
                normals.append([point.normal.x * ring.radial, point.normal.y * ring.radial, ring.normalZ])
                textureCoordinates.append(.zero)
            }
        }

        for ringIndex in 0..<(rings.count - 1) {
            let lower = rings[ringIndex]
            let upper = rings[ringIndex + 1]
            let zMiddle = (lower.z + upper.z) / 2
            for pointIndex in profile.indices {
                let nextPoint = (pointIndex + 1) % pointCount
                if isPortOpening(profile[pointIndex], profile[nextPoint], lower.z, upper.z)
                    || isProngRecessOpening(profile[pointIndex], profile[nextPoint], lower.z, upper.z) { continue }
                let lowerStart = UInt32(ringIndex * pointCount)
                let upperStart = UInt32((ringIndex + 1) * pointCount)
                let a = lowerStart + UInt32(pointIndex)
                let b = lowerStart + UInt32(nextPoint)
                let c = upperStart + UInt32(nextPoint)
                let d = upperStart + UInt32(pointIndex)
                indices += [a, b, c, a, c, d]
                let material = surfaceMaterial(profile[pointIndex], z: zMiddle)
                materials += [material, material]
            }
        }

        appendEndFace(rings[0], profile, normalZ: -1, material: MaterialIndex.graphite.rawValue,
                      textured: false, positions: &positions, normals: &normals,
                      textureCoordinates: &textureCoordinates, indices: &indices, materials: &materials)
        appendEndFace(rings[rings.count - 1], profile, normalZ: 1, material: MaterialIndex.display.rawValue,
                      textured: true, positions: &positions, normals: &normals,
                      textureCoordinates: &textureCoordinates, indices: &indices, materials: &materials)

        var descriptor = MeshDescriptor(name: "AD1204U-continuous-shell")
        descriptor.positions = .init(positions)
        descriptor.normals = .init(normals)
        descriptor.textureCoordinates = .init(textureCoordinates)
        descriptor.primitives = .triangles(indices)
        descriptor.materials = .perFace(materials)
        return try MeshResource.generate(from: [descriptor])
    }

    private static func makeProngRecess() throws -> MeshResource {
        var positions: [SIMD3<Float>] = []
        var normals: [SIMD3<Float>] = []
        var indices: [UInt32] = []
        var materialIndices: [UInt32] = []

        func quad(_ p0: SIMD3<Float>, _ p1: SIMD3<Float>, _ p2: SIMD3<Float>, _ p3: SIMD3<Float>,
                  normal: SIMD3<Float>, material: UInt32) {
            let base = UInt32(positions.count)
            positions += [p0, p1, p2, p3]
            normals += [normal, normal, normal, normal]
            indices += [base, base + 1, base + 2, base, base + 2, base + 3]
            materialIndices += [material, material]
        }

        let halfWidth = ChargerGeometrySpec.prongRecessSize.x / 2
        let halfLength = ChargerGeometrySpec.prongRecessSize.z / 2
        let bottomY = ChargerGeometrySpec.prongRecessBottomY
        let surfaceY = ChargerGeometrySpec.prongSurfaceY
        for centerX in [-ChargerGeometrySpec.prongOffsetX, ChargerGeometrySpec.prongOffsetX] {
            let x0 = centerX - halfWidth, x1 = centerX + halfWidth
            let z0 = ChargerGeometrySpec.prongRecessZ - halfLength
            let z1 = ChargerGeometrySpec.prongRecessZ + halfLength

            quad([x0, bottomY, z0], [x0, bottomY, z1], [x1, bottomY, z1], [x1, bottomY, z0],
                 normal: [0, 1, 0], material: 1)
            quad([x0, bottomY, z0], [x0, bottomY, z1], [x0, surfaceY, z1], [x0, surfaceY, z0],
                 normal: [-1, 0, 0], material: 0)
            quad([x1, bottomY, z1], [x1, bottomY, z0], [x1, surfaceY, z0], [x1, surfaceY, z1],
                 normal: [1, 0, 0], material: 0)
            quad([x1, bottomY, z0], [x0, bottomY, z0], [x0, surfaceY, z0], [x1, surfaceY, z0],
                 normal: [0, 0, -1], material: 0)
            quad([x0, bottomY, z1], [x1, bottomY, z1], [x1, surfaceY, z1], [x0, surfaceY, z1],
                 normal: [0, 0, 1], material: 0)
        }

        var descriptor = MeshDescriptor(name: "AD1204U-prong-recess")
        descriptor.positions = .init(positions)
        descriptor.normals = .init(normals)
        descriptor.primitives = .triangles(indices)
        descriptor.materials = .perFace(materialIndices)
        return try MeshResource.generate(from: [descriptor])
    }

    private static func makePortOpening(for port: ChargerPortGeometry) throws -> MeshResource {
        var positions: [SIMD3<Float>] = [], normals: [SIMD3<Float>] = [], indices: [UInt32] = []
        var materialIndices: [UInt32] = []
        let corners: [SIMD2<Float>] = [[1, 1], [-1, 1], [-1, -1], [1, -1]]
        let radius = openingRadius(for: port)
        for layer in 0..<3 {
            let outset = layer == 0 ? ChargerGeometrySpec.portRimOutset : 0
            for corner in 0..<4 {
                for step in 0...8 {
                    let angle = Float(corner) * .pi / 2 + Float(step) * .pi / 16
                    let center = corners[corner] * SIMD2(port.width / 2 - radius, port.depth / 2 - radius)
                    let n = SIMD2<Float>(cos(angle), sin(angle))
                    let p = center + n * (radius + outset)
                    positions.append([p.x, layer == 2 ? ChargerGeometrySpec.portCavityDepth : 0, p.y])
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

    private static func crossSection() -> [ProfilePoint] {
        let halfX = ChargerGeometrySpec.thickness / 2
        let halfY = ChargerGeometrySpec.height / 2
        let radius = ChargerGeometrySpec.cornerRadius
        let left = -halfX + radius, right = halfX - radius
        let bottom = -halfY + radius, top = halfY - radius
        var points: [ProfilePoint] = []

        func edge(_ start: SIMD2<Float>, _ end: SIMD2<Float>, _ normal: SIMD2<Float>,
                  _ surface: Surface, steps: Int) {
            for step in 0..<steps {
                let t = Float(step) / Float(steps)
                points.append(ProfilePoint(position: start + (end - start) * t,
                                           normal: normal, surface: surface))
            }
        }

        func arc(_ center: SIMD2<Float>, _ start: Float, _ end: Float, steps: Int) {
            for step in 0..<steps {
                let angle = start + (end - start) * Float(step) / Float(steps)
                let normal = SIMD2<Float>(cos(angle), sin(angle))
                points.append(ProfilePoint(position: center + normal * radius, normal: normal,
                                           surface: .corner, cornerCenter: center))
            }
        }

        var topX = (0...16).map { right + (left - right) * Float($0) / 16 }
        let halfProngWidth = ChargerGeometrySpec.prongRecessSize.x / 2
        for centerX in [-ChargerGeometrySpec.prongOffsetX, ChargerGeometrySpec.prongOffsetX] {
            topX += [centerX - halfProngWidth, centerX + halfProngWidth]
        }
        topX.sort(by: >)
        var uniqueTopX: [Float] = []
        for x in topX where uniqueTopX.last.map({ abs($0 - x) > 0.000001 }) ?? true {
            uniqueTopX.append(x)
        }
        for x in uniqueTopX.dropLast() {
            points.append(ProfilePoint(position: [x, halfY], normal: [0, 1], surface: .top))
        }
        arc([left, top], .pi / 2, .pi, steps: 16)
        edge([-halfX, top], [-halfX, bottom], [-1, 0], .left, steps: 16)
        arc([left, bottom], .pi, .pi * 1.5, steps: 16)

        var bottomX = (0...16).map { left + (right - left) * Float($0) / 16 }
        for port in ChargerGeometrySpec.ports {
            let radius = openingRadius(for: port)
            for side: Float in [-1, 1] {
                for step in 0...portArcSteps {
                    let angle = Float(step) * .pi / (2 * Float(portArcSteps))
                    bottomX.append(ChargerGeometrySpec.portCenterX + side *
                                   (port.width / 2 - radius + radius * cos(angle)))
                }
            }
        }
        bottomX.sort()
        var uniqueX: [Float] = []
        for x in bottomX where uniqueX.last.map({ abs($0 - x) > 0.000001 }) ?? true {
            uniqueX.append(x)
        }
        for index in 0..<(uniqueX.count - 1) {
            points.append(ProfilePoint(position: [uniqueX[index], -halfY], normal: [0, -1], surface: .bottom))
        }

        arc([right, bottom], .pi * 1.5, .pi * 2, steps: 16)
        edge([halfX, bottom], [halfX, top], [1, 0], .right, steps: 16)
        arc([right, top], 0, .pi / 2, steps: 16)
        return points
    }

    private static func longitudinalRings() -> [Ring] {
        let halfLength = ChargerGeometrySpec.length / 2
        let rearRadius = ChargerGeometrySpec.rearEdgeRadius
        let frontRadius = ChargerGeometrySpec.frontEdgeRadius
        let steps = 16
        var rings: [Ring] = []
        for step in 0..<steps {
            let angle = (1 - Float(step) / Float(steps)) * .pi / 2
            rings.append(Ring(z: -halfLength + rearRadius * (1 - sin(angle)),
                              inset: rearRadius * (1 - cos(angle)),
                              radial: cos(angle), normalZ: -sin(angle)))
        }

        let minimum = -halfLength + rearRadius
        let maximum = halfLength - frontRadius
        var centerZ = [minimum, maximum]
        for step in 1..<8 {
            centerZ.append(minimum + (maximum - minimum) * Float(step) / 8)
        }
        let halfProngLength = ChargerGeometrySpec.prongRecessSize.z / 2
        centerZ += [ChargerGeometrySpec.prongRecessZ - halfProngLength,
                    ChargerGeometrySpec.prongRecessZ + halfProngLength]
        for port in ChargerGeometrySpec.ports {
            let radius = openingRadius(for: port)
            centerZ.append(port.centerZ)
            for side: Float in [-1, 1] {
                for step in 0...portArcSteps {
                    let angle = Float(step) * .pi / (2 * Float(portArcSteps))
                    centerZ.append(port.centerZ + side *
                                   (port.depth / 2 - radius + radius * sin(angle)))
                }
            }
        }
        centerZ.append(ChargerGeometrySpec.rearSeamZ)
        centerZ += [ChargerGeometrySpec.rearSeamZ - ChargerGeometrySpec.rearSeamWidth / 2,
                    ChargerGeometrySpec.rearSeamZ + ChargerGeometrySpec.rearSeamWidth / 2]
        for z in ChargerGeometrySpec.rearRibCenters {
            centerZ += [z - ChargerGeometrySpec.rearRibWidth / 2,
                        z + ChargerGeometrySpec.rearRibWidth / 2]
        }
        for z in ChargerGeometrySpec.portRibCenters {
            centerZ += [z - ChargerGeometrySpec.portRibWidth / 2,
                        z + ChargerGeometrySpec.portRibWidth / 2]
        }
        centerZ.sort()
        var uniqueZ: [Float] = []
        for z in centerZ where uniqueZ.last.map({ abs($0 - z) > 0.000001 }) ?? true {
            uniqueZ.append(z)
        }
        rings += uniqueZ.map { Ring(z: $0, inset: 0, radial: 1, normalZ: 0) }

        for step in 1...steps {
            let t = Float(step) / Float(steps)
            let angle = t * .pi / 2
            rings.append(Ring(z: maximum + frontRadius * sin(angle),
                              inset: frontRadius * (1 - cos(angle)),
                              radial: cos(angle), normalZ: sin(angle)))
        }
        return rings
    }

    private static func position(_ point: ProfilePoint, inset: Float) -> SIMD2<Float> {
        if let center = point.cornerCenter {
            return center + point.normal * (ChargerGeometrySpec.cornerRadius - inset)
        }
        switch point.surface {
        case .top: return [point.position.x, ChargerGeometrySpec.height / 2 - inset]
        case .left: return [-ChargerGeometrySpec.thickness / 2 + inset, point.position.y]
        case .bottom: return [point.position.x, -ChargerGeometrySpec.height / 2 + inset]
        case .right: return [ChargerGeometrySpec.thickness / 2 - inset, point.position.y]
        case .corner: return point.position
        }
    }

    private static func isPortOpening(_ first: ProfilePoint, _ second: ProfilePoint,
                                      _ z0: Float, _ z1: Float) -> Bool {
        guard first.surface == .bottom else { return false }
        let x0 = min(first.position.x, second.position.x), x1 = max(first.position.x, second.position.x)
        let lowZ = min(z0, z1), highZ = max(z0, z1)
        let samples: [SIMD2<Float>] = [[x0, lowZ], [x0, highZ], [x1, lowZ], [x1, highZ],
                                       [(x0 + x1) / 2, (lowZ + highZ) / 2]]
        return ChargerGeometrySpec.ports.contains { port in
            samples.contains { insidePortOpening(x: $0.x, z: $0.y, port: port) }
        }
    }

    private static func isProngRecessOpening(_ first: ProfilePoint, _ second: ProfilePoint,
                                             _ z0: Float, _ z1: Float) -> Bool {
        guard first.surface == .top else { return false }
        let x0 = min(first.position.x, second.position.x), x1 = max(first.position.x, second.position.x)
        let lowZ = min(z0, z1), highZ = max(z0, z1)
        let halfWidth = ChargerGeometrySpec.prongRecessSize.x / 2
        let halfLength = ChargerGeometrySpec.prongRecessSize.z / 2
        return [-ChargerGeometrySpec.prongOffsetX, ChargerGeometrySpec.prongOffsetX].contains { centerX in
            let slotX0 = centerX - halfWidth, slotX1 = centerX + halfWidth
            let slotZ0 = ChargerGeometrySpec.prongRecessZ - halfLength
            let slotZ1 = ChargerGeometrySpec.prongRecessZ + halfLength
            return x1 > slotX0 && x0 < slotX1 && highZ > slotZ0 && lowZ < slotZ1
        }
    }

    private static func insidePortOpening(x: Float, z: Float, port: ChargerPortGeometry) -> Bool {
        let radius = openingRadius(for: port)
        let cornerX = max(abs(x - ChargerGeometrySpec.portCenterX) - (port.width / 2 - radius), 0)
        let cornerZ = max(abs(z - port.centerZ) - (port.depth / 2 - radius), 0)
        return cornerX * cornerX + cornerZ * cornerZ <= radius * radius
    }

    private static func surfaceMaterial(_ point: ProfilePoint, z: Float) -> UInt32 {
        let side = point.surface == .left || point.surface == .right
        let y = point.position.y
        if abs(z - ChargerGeometrySpec.rearSeamZ) <= ChargerGeometrySpec.rearSeamWidth / 2 {
            return MaterialIndex.cyan.rawValue
        }
        if point.surface == .bottom {
            if z < ChargerGeometrySpec.rearSeamZ { return MaterialIndex.portPVD.rawValue }
            if z < ChargerGeometrySpec.portSmoothBandStartZ,
               ChargerGeometrySpec.portRibCenters.contains(where: {
                abs(z - $0) <= ChargerGeometrySpec.portRibWidth / 2
            }) { return MaterialIndex.portRib.rawValue }
            return MaterialIndex.graphite.rawValue
        }
        if side, abs(y) <= ChargerGeometrySpec.rearRibHeight / 2 {
            if ChargerGeometrySpec.rearRibCenters.contains(where: {
                abs(z - $0) <= ChargerGeometrySpec.rearRibWidth / 2
            }) { return MaterialIndex.sideRib.rawValue }
        }
        return z < ChargerGeometrySpec.rearSeamZ ? MaterialIndex.graphite.rawValue : MaterialIndex.silver.rawValue
    }

    private static func appendEndFace(_ ring: Ring, _ profile: [ProfilePoint], normalZ: Float,
                                      material: UInt32, textured: Bool, positions: inout [SIMD3<Float>],
                                      normals: inout [SIMD3<Float>],
                                      textureCoordinates: inout [SIMD2<Float>], indices: inout [UInt32],
                                      materials: inout [UInt32]) {
        let center = UInt32(positions.count)
        positions.append([0, 0, ring.z])
        normals.append([0, 0, normalZ])
        textureCoordinates.append([0.5, 0.5])
        let contour = UInt32(positions.count)
        for point in profile {
            let xy = position(point, inset: ring.inset)
            positions.append([xy.x, xy.y, ring.z])
            normals.append([0, 0, normalZ])
            if textured {
                let inset = ChargerGeometrySpec.frontEdgeRadius
                textureCoordinates.append([(xy.x + ChargerGeometrySpec.thickness / 2 - inset) / ChargerGeometrySpec.glassWidth,
                                           (xy.y + ChargerGeometrySpec.height / 2 - inset) / ChargerGeometrySpec.glassHeight])
            } else {
                textureCoordinates.append(.zero)
            }
        }
        for index in profile.indices {
            let first = contour + UInt32(index)
            let next = contour + UInt32((index + 1) % profile.count)
            indices += normalZ < 0 ? [center, next, first] : [center, first, next]
            materials.append(material)
        }
    }
}
