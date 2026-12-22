# `ChargerMetalView`

当前 Release 0.3.1；相关源码文档更新时间 2026-12-22；本页对应 `main` 中 `27edd39` 起的窗口／静态绘制变更，当前安装提交另见[运行记录](../../../../工程与测试.md)。

源码：[ChargerSceneView.swift](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift)

坐标：X 为厚度，Y 为宽度，Z 为长度；显示屏 +Z，四接口 -Y，折叠插脚 +Y。外形值引用公开报告，正文尚未独立核对；壳体细部、插脚槽与轴为估算，插脚标称尺寸依据 GB 1002—2024 图 1。动态面板纹理映射在连续外壳端面 UV 上；静态内容按需绘制，动画期间由 MTKView 更新。同一待绘制周期内的重复帧请求合并，动画结束恢复静止暂停。普通设备快照变化只在当前屏幕渲染键或端口选择变化时提交场景帧；屏幕目标图像按渲染键缓存。窗口关闭和 SwiftUI dismantle 时 `tearDown()` 释放 renderer、纹理、drawable、实体、回调与跟踪区；GPU 用量和帧率尚无实测。

## 属性
- `renderer`
- `charger`
- `camera`
- `portRims`
- `rimMaterial`
- `accentMaterials`
- `screenTexture`
- `snapshot`
- `selectedPort`
- `hoveredPort`
- `portTracking`
- `projectedPorts`
- `projectedBounds`
- `cameraViewportSize`
- `modeEmphasis`
- `requestedViewpoint`
- `renderedText`
- `renderedSelection`
- `frameRequested`
- `drawableRetryRequested`
- `poseRequest`
- `angles`
- `dragDistance`
- `dragPoint`
- `motion`
- `unavailableReported`
- `renderedFrameCount`
- `tornDown`
- `ownerModel`
- `onSelect`
- `onRotate`
- `onHover`
- `onProject`
- `onUnavailable`
- `isReady`
- `isOpaque`
- `acceptsFirstResponder`
- `selectionKey`
- `screenText`
- `canRender`

## 实现入口
- [isReady](isready.md#sym-chargersceneview-chargermetalview-isready-getter-sig1)
- [isOpaque](isopaque.md#sym-chargersceneview-chargermetalview-isopaque-getter-sig1)
- [acceptsFirstResponder](acceptsfirstresponder.md#sym-chargersceneview-chargermetalview-acceptsfirstresponder-getter-sig1)
- [acceptsFirstMouse(for:)](acceptsfirstmouse-for.md#sym-chargersceneview-chargermetalview-acceptsfirstmouse-for-method-sig1)
- [init()](init.md#sym-chargersceneview-chargermetalview-init-initializer-sig1)
- [init(coder:)](init-coder.md#sym-chargersceneview-chargermetalview-init-coder-initializer-sig1)
- [deinit](deinit.md#sym-chargersceneview-chargermetalview-deinit-deinitializer-sig1)
- [tearDown()](teardown.md#sym-chargersceneview-chargermetalview-teardown-method-sig1)
- [reportUnavailable()](reportunavailable.md#sym-chargersceneview-chargermetalview-reportunavailable-method-sig1)
- [setFrameSize(_:)](setframesize.md#sym-chargersceneview-chargermetalview-setframesize-method-sig1)
- [viewDidMoveToWindow()](viewdidmovetowindow.md#sym-chargersceneview-chargermetalview-viewdidmovetowindow-method-sig1)
- [layout()](layout.md#sym-chargersceneview-chargermetalview-layout-method-sig1)
- [viewDidChangeBackingProperties()](viewdidchangebackingproperties.md#sym-chargersceneview-chargermetalview-viewdidchangebackingproperties-method-sig1)
- [requestFrame()](requestframe.md#sym-chargersceneview-chargermetalview-requestframe-method-sig1)
- [update(snapshot:selectedPort:hoveredPort:viewpoint:poseRequest:modeEmphasis:reduceMotion:)](update-snapshot-selectedport-hoveredport-viewpoint-poserequest-modeemphasis-reducemotion.md#sym-chargersceneview-chargermetalview-update-snapshot-selectedport-hoveredport-viewpoint-poserequest-modeemphasis-reducemotion-method-sig1)
- [selectionKey](selectionkey.md#sym-chargersceneview-chargermetalview-selectionkey-getter-sig1)
- [screenText](screentext.md#sym-chargersceneview-chargermetalview-screentext-getter-sig1)
- [draw(in:)](draw-in.md#sym-chargersceneview-chargermetalview-draw-in-method-sig1)
- [mtkView(_:drawableSizeWillChange:)](mtkview-drawablesizewillchange.md#sym-chargersceneview-chargermetalview-mtkview-drawablesizewillchange-method-sig1)
- [redisplay(_:)](redisplay.md#sym-chargersceneview-chargermetalview-redisplay-method-sig1)
- [mouseDown(with:)](mousedown-with.md#sym-chargersceneview-chargermetalview-mousedown-with-method-sig1)
- [mouseDragged(with:)](mousedragged-with.md#sym-chargersceneview-chargermetalview-mousedragged-with-method-sig1)
- [mouseUp(with:)](mouseup-with.md#sym-chargersceneview-chargermetalview-mouseup-with-method-sig1)
- [updateTrackingAreas()](updatetrackingareas.md#sym-chargersceneview-chargermetalview-updatetrackingareas-method-sig1)
- [mouseMoved(with:)](mousemoved-with.md#sym-chargersceneview-chargermetalview-mousemoved-with-method-sig1)
- [mouseExited(with:)](mouseexited-with.md#sym-chargersceneview-chargermetalview-mouseexited-with-method-sig1)
- [port(at:)](port-at.md#sym-chargersceneview-chargermetalview-port-at-method-sig1)
- [publishPortProjection()](publishportprojection.md#sym-chargersceneview-chargermetalview-publishportprojection-method-sig1)
- [project(_:)](project.md#sym-chargersceneview-chargermetalview-project-method-sig1)
- `updateCameraFit(for:)` 用固定正面参考姿态和参考包围盒计算相机距离，仅在参考视口或 drawable 尺寸变化时调用；自由旋转及展示根缩放不改变相机距离。[源码](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L1273-L1290)
- [applyPose()](applypose.md#sym-chargersceneview-chargermetalview-applypose-method-sig1)
- [move(to:animated:)](move-to-animated.md#sym-chargersceneview-chargermetalview-move-to-animated-method-sig1)
- [buildDevice()](builddevice.md#sym-chargersceneview-chargermetalview-builddevice-method-sig1)
- [box(_:radius:at:material:)](box-radius-at-material.md#sym-chargersceneview-chargermetalview-box-radius-at-material-method-sig1)
- [face(width:height:radius:at:material:)](face-width-height-radius-at-material.md#sym-chargersceneview-chargermetalview-face-width-height-radius-at-material-method-sig1)
- [text(_:size:color:)](text-size-color.md#sym-chargersceneview-chargermetalview-text-size-color-method-sig1)
- [studioLight()](studiolight.md#sym-chargersceneview-chargermetalview-studiolight-method-sig1)

外壳与端口网格由 [ChargerMeshBuilder.swift](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerMeshBuilder.swift) 生成并按活跃视图弱缓存；没有活动实体引用时释放。
