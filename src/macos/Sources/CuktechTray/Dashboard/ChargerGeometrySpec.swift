import Foundation
import simd

struct ChargerPortGeometry {
    let index: Int
    let centerZ: Float
    let width: Float
    let depth: Float
    let isUSB_A: Bool
}

enum ChargerGeometrySpec {
    // X 为厚度、Y 为宽度、Z 为机身长度；屏幕朝 +Z，USB 面朝 -Y，插脚朝 +Y。
    // 充电头网实测外形：高 66.89、宽 75.59、厚 33.13 mm，映射到 Z/Y/X。
    // https://www.chongdiantou.com/archives/1751592295521.html
    static let length: Float = 0.06689
    static let height: Float = 0.07559
    static let thickness: Float = 0.03313

    // 圆角、后盖接缝和接口尺寸按公开实物照片估算。
    static let cornerRadius: Float = 0.0055
    static let frontEdgeRadius: Float = 0.0025
    static let rearEdgeRadius: Float = 0.0007
    static let rearSeamZ: Float = -0.02635
    static let rearSeamWidth: Float = 0.00038
    static let rearRibCenters = (0..<12).map { -0.0325 + Float($0) * 0.00046 }
    static let rearRibWidth: Float = 0.00015
    static let rearRibHeight: Float = 0.061

    static let portCenterX: Float = 0.002
    static let ports = [
        ChargerPortGeometry(index: 1, centerZ: 0.0202, width: 0.0086, depth: 0.0028, isUSB_A: false),
        ChargerPortGeometry(index: 2, centerZ: 0.0060, width: 0.0086, depth: 0.0028, isUSB_A: false),
        ChargerPortGeometry(index: 3, centerZ: -0.0082, width: 0.0086, depth: 0.0028, isUSB_A: false),
        ChargerPortGeometry(index: 4, centerZ: -0.0224, width: 0.0120, depth: 0.0048, isUSB_A: true)
    ]
    static let portRimOutset: Float = 0.00055
    static let portCavityDepth: Float = 0.0024
    static let portRibPitch: Float = 0.00075
    static let portRibWidth: Float = 0.00012
    static let portSmoothBandStartZ: Float = 0.025
    static let portRibCenters: [Float] = {
        var centers: [Float] = []
        var z = rearSeamZ + portRibPitch / 2
        while z < portSmoothBandStartZ - portRibWidth / 2 {
            centers.append(z)
            z += portRibPitch
        }
        return centers
    }()
    static let portPickPadding: Float = 0.0015
    static let usbARadius: Float = 0.00035
    static let tongueThickness: Float = 0.0003
    static let tongueWidthFactor: Float = 0.8
    static let usbCTongueDepth: Float = 0.00055
    static let usbATongueDepth: Float = 0.0014
    static let tongueInsetY: Float = 0.0014
    static let usbATongueOffsetZ: Float = 0.18
    static let portLabelInsetY: Float = 0.00045
    static let portLabelSize: CGFloat = 0.0018
    static let portLabelUSBASize: CGFloat = 0.0012
    static let portLabelUSBAX: Float = -0.001
    static let portLabelUSBCX: Float = 0.0008
    static let portLabelUSBADeltaZ: Float = -0.00361
    static let portLabelUSBCDeltaZ: Float = 0.004

    // 面板外框按实物比例估算；可视屏对角线 1.57 in、分辨率 200×320。
    static let glassWidth = thickness - 2 * frontEdgeRadius
    static let glassHeight = height - 2 * frontEdgeRadius
    static let glassRadius = cornerRadius - frontEdgeRadius
    static let displayWidth: Float = 0.02113
    static let displayHeight: Float = 0.03381
    static let displayCenterY: Float = 0.012
    static let frontFaceZ = length / 2
    static let touchCenterY: Float = -0.023
    static let touchRimWidth: Float = 0.0076
    static let touchRimHeight: Float = 0.0162
    static let touchGlassWidth: Float = 0.0067
    static let touchGlassHeight: Float = 0.0153
    static let touchRimOffsetZ: Float = 0.00004
    static let touchSurfaceOffsetZ: Float = 0.00002
    static let touchIndicatorOffsetZ: Float = 0.00003

    // 按 GB 1002—2024 图 1 的护套高度范围取 7 mm，单位为米。
    // 两脚沿 X 分开并绕 X 折叠；X 为插脚宽度、Y 为厚度、局部 -Z 指向尖端。
    static let prongOffsetX: Float = 0.00635
    static let prongSurfaceY = height / 2
    // 16 mm 外露长度沿用模型参数；现有公开测量文章未给插脚长度，缺少独立实测。
    static let prongProjection: Float = 0.016
    static let prongPivotDepth: Float = 0.0034
    static let prongAxleY = prongSurfaceY - prongPivotDepth
    static let prongAxleZ: Float = -0.010
    static let prongAxleRadius: Float = 0.00065
    static let prongReach = prongProjection + prongPivotDepth
    static let prongMetalWidth: Float = 0.0064
    static let prongMetalThickness: Float = 0.00155
    static let prongInsulatorWidth: Float = 0.0064
    static let prongInsulatorThickness: Float = 0.00165
    // 7 mm 护套段沿用 GB 1002—2024 图 1 范围的既有选值；9 mm 金属外露段由 16−7 mm 推得。
    static let prongInsulationExposedHeight: Float = 0.007
    static let prongInsulatorLength = prongPivotDepth + prongInsulationExposedHeight
    static let prongMetalExposedLength = prongProjection - prongInsulationExposedHeight
    // 内部搭接 2 mm、金属埋入段单侧收窄 0.5 mm 及肩部长 0.4 mm 均为模型估算。
    static let prongMetalOverlapLength: Float = 0.002
    static let prongMetalLength = prongMetalExposedLength + prongMetalOverlapLength
    static let prongMetalEmbeddedInset: Float = 0.0005
    static let prongMetalShoulderLength: Float = 0.0004
    // 缺少图 1 尖端半径资料；尖端圆弧、金属倒角和护套圆角均为估算。
    static let prongMetalTipRadius: Float = 0.001
    static let prongMetalBevelRadius: Float = 0.00015
    static let prongInsulatorBevelRadius: Float = 0.00005
    static let prongMetalSize: SIMD3<Float> = [prongMetalWidth, prongMetalThickness, prongMetalLength]
    static let prongInsulatorSize: SIMD3<Float> = [prongInsulatorWidth, prongInsulatorThickness,
                                                 prongInsulatorLength]
    static let prongMetalY = prongAxleY
    static let prongInsulatorY = prongAxleY
    static let prongMetalZ = prongAxleZ - prongReach + prongMetalSize.z / 2
    static let prongInsulatorZ = prongAxleZ - prongInsulatorSize.z / 2
    // 槽与轴为产品估算；槽宽沿用原单侧 0.35 mm 余量，深度和长度沿用现有结构。
    // 绕 X 旋转不改变宽度；YZ 扫掠半径至多 sqrt(19.4² + 0.825²) = 19.418 mm。
    static let prongRecessSize: SIMD3<Float> = [prongInsulatorWidth + 0.0007, 0.007, 0.024]
    static let prongRecessZ = prongAxleZ - 0.0083
    static let prongRecessBottomY = prongSurfaceY - prongRecessSize.y
    static let prongOpenAngle: Float = .pi / 2
    static let prongAnimationDuration: TimeInterval = 0.42
    static let interactionDragThreshold: CGFloat = 4
    static let touchLongPressDuration: TimeInterval = 2

    static func prongHingeCenter(x: Float) -> SIMD3<Float> {
        [x, prongAxleY, prongAxleZ]
    }

    static let identifierPosition: SIMD3<Float> = [-0.012, height / 2 + 0.00002, 0.008]
    static let brandPosition: SIMD3<Float> = [sideTextX, 0.025, 0.019]
    static let modelNumberPosition: SIMD3<Float> = [sideTextX, -0.026, -0.017]
    static let ultraPosition: SIMD3<Float> = [sideTextX, -0.030, -0.017]
    static let sideTextX = -(thickness / 2 + 0.00002)
    static let portFaceY = -height / 2
    static let portLogoPosition: SIMD3<Float> = [0, portFaceY - 0.00002,
                                                 (-length / 2 + rearSeamZ) / 2]
    static let cameraBounds: [SIMD3<Float>] = {
        let x = thickness / 2
        let y0 = -height / 2 - 0.00002
        let y1: Float = 0.0384
        let z = length / 2 + 0.00002
        return [-x, x].flatMap { x in
            [y0, y1].flatMap { y in [-z, z].map { SIMD3<Float>(x, y, $0) } }
        }
    }()
    static let cameraViewportMargin: Float = 0.90
    static let cameraClearance: Float = 0.002
}
