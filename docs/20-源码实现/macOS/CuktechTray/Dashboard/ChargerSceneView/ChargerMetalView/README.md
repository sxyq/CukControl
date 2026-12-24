# `ChargerMetalView`

当前 Release 0.3.1；源码对应提交 `8043984540da3eca444f5733251109aeb6d2dde4`；安装与运行记录见[工程运行记录](../../../../../../40-开发维护/工程运行记录.md)。

源码：[ChargerSceneView.swift](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift)

坐标：X 为厚度，Y 为宽度，Z 为长度；显示屏 +Z，四接口 -Y，折叠插脚 +Y。外形值引用公开报告；壳体细部、插脚槽与轴为估算，插脚标称尺寸依据 GB 1002—2024 图 1。`init()` 创建 RealityRenderer、模型与方向光，并以 loading／ready／failed 区分环境资源状态；窗口移除和销毁时取消带代次的异步任务。屏幕实体、材质与 TextureResource 保持同一实例，复用 sRGB 混合缓冲，动画上传最多 30 Hz，190 ms 终帧写入同一纹理。帧请求合并，静止时暂停 MTKView；窗口关闭由 `tearDown()` 停止新提交并释放场景资源，已提交帧完成回调只捕获 drawable 和统计对象。

## 属性
- `renderer`
- `charger`
- `camera`
- `portRims`
- `rimMaterial`
- `accentMaterials`
- `screenTexture`
- `screenBlendBuffer`
- `environmentState`
- `environmentGeneration`
- `environmentTask`
- `snapshot`
- `selectedPort`
- `hoveredPort`
- `portTracking`
- `projectedPorts`
- `projectedBounds`
- `cameraViewportSize`
- `modeEmphasis`
- `requestedViewpoint`
- `renderedSelection`
- `frameRequested`
- `drawableRetryRequested`
- `frameStatistics`
- `poseRequest`
- `angles`
- `dragDistance`
- `dragPoint`
- `motion`
- `unavailableReported`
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
- [update(snapshot:selectedPort:hoveredPort:viewpoint:poseRequest:modeEmphasis:reduceMotion:sceneVisible:)](update-snapshot-selectedport-hoveredport-viewpoint-poserequest-modeemphasis-reducemotion-scenevisible.md#sym-chargersceneview-chargermetalview-update-snapshot-selectedport-hoveredport-viewpoint-poserequest-modeemphasis-reducemotion-scenevisible-method-sig1)
- [selectionKey](selectionkey.md#sym-chargersceneview-chargermetalview-selectionkey-getter-sig1)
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
- [publishPortProjection(force:)](publishportprojection-force.md#sym-chargersceneview-chargermetalview-publishportprojection-force-method-sig1)
- [project(_:)](project.md#sym-chargersceneview-chargermetalview-project-method-sig1)
- `updateCameraFit(for:)` 用固定正面参考姿态和参考包围盒计算相机距离，仅在参考视口或 drawable 尺寸变化时调用；自由旋转及展示根缩放不改变相机距离。[源码](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L1547-L1569)
- [applyPose()](applypose.md#sym-chargersceneview-chargermetalview-applypose-method-sig1)
- [move(to:animated:)](move-to-animated.md#sym-chargersceneview-chargermetalview-move-to-animated-method-sig1)
- [buildDevice()](builddevice.md#sym-chargersceneview-chargermetalview-builddevice-method-sig1)
- [box(_:radius:at:material:)](box-radius-at-material.md#sym-chargersceneview-chargermetalview-box-radius-at-material-method-sig1)
- [face(width:height:radius:at:material:)](face-width-height-radius-at-material.md#sym-chargersceneview-chargermetalview-face-width-height-radius-at-material-method-sig1)
- [text(_:size:color:)](text-size-color.md#sym-chargersceneview-chargermetalview-text-size-color-method-sig1)
- [studioLight()](studiolight.md#sym-chargersceneview-chargermetalview-studiolight-method-sig1)

环境资源由 `startEnvironmentInitialization()` 异步生成；`cancelEnvironmentInitialization()` 使当前代次失效并取消任务。`layout()` 按 backing scale 应用完整像素尺寸；`draw(in:)` 更新屏幕纹理和提交 RealityRenderer 帧。

外壳与端口网格由 [ChargerMeshBuilder.swift](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerMeshBuilder.swift) 生成并按活跃视图弱缓存；没有活动实体引用时释放。
