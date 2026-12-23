<a id="sym-deviceentityview-deviceentityview-body-getter-sig1"></a>
# `DeviceEntityView.body`

**签名：** `var body: some View { get }`<br>
**源码：** [DeviceEntityView.swift:25–150](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#L25-L150)

**职责：** 布局实体视图、端口卡片、锚点连线和视角回调。
**状态 / 副作用：** 端口选择写 Binding，其他交互更新 ViewState；showingClassic 变化时清理悬停、端口锚点与实体边界。
**边界：** modeEmphasis/previewMode 使侧卡片退出点击与辅助功能范围；sceneUnavailable 切换平面图；端口合并组共享颜色与选择。
**并发：** SwiftUI 主线程状态更新；ChargerSceneView 原生资源由 dismantleNSView 清理。

**流程：** `sceneMetrics` 分开计算画布、相机参考区、端口列与卡片宽度。`presentationState.monitorProgress` 控制列宽、间距和透明度，三维场景保留同一实例。平面图使用照片锚点，三维图使用模型回传的端口中心和出口。

## 闭包
- [onchange-of-showingclassic](body/closures/onchange-of-showingclassic.md#sym-deviceentityview-deviceentityview-body-closure-onchange-of-showingclassic-closure-sig1)

## 相关实现
- 被调者：[ClassicDeviceView.anchors(in:)](../ClassicDeviceView/anchors-in.md#sym-deviceentityview-classicdeviceview-anchors-in-method-sig1)
- 被调者：[ClassicDeviceView.imageFrame(in:)](../ClassicDeviceView/imageframe-in.md#sym-deviceentityview-classicdeviceview-imageframe-in-method-sig1)
- 被调者：[DeviceEntityView.body.closure@onchange-of-showingclassic](body/closures/onchange-of-showingclassic.md#sym-deviceentityview-deviceentityview-body-closure-onchange-of-showingclassic-closure-sig1)
- 被调者：[DeviceEntityView.readout(_:)](readout.md#sym-deviceentityview-deviceentityview-readout-method-sig1)
