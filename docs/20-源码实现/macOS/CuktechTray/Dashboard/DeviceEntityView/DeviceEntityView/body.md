<a id="sym-deviceentityview-deviceentityview-body-getter-sig1"></a>
# `DeviceEntityView.body`

**签名：** `var body: some View { get }`<br>
**源码：** [DeviceEntityView.swift:28](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#L28)

**职责：** 布局实体视图、端口卡片、锚点连线和视角回调。
**状态 / 副作用：** 端口选择写 Binding，其他交互更新 ViewState；showingClassic 变化时清理悬停、端口锚点与实体边界。
**边界：** modeEmphasis/previewMode 使侧卡片退出点击与辅助功能范围；sceneUnavailable 切换平面图；端口合并组共享颜色与选择。
**并发：** SwiftUI 主线程状态更新；ChargerSceneView 原生资源由 dismantleNSView 清理。

**流程：** 实体宽度从监测宽度插值至容器全宽；端口卡片宽度、卡片透明度与连线透明度按 `1 - expansion` 收缩，间距从 10 缩至 0。视角栏始终存在，高度为 `54 * previewProgress`，透明度随该进度变化，仅预览时可交互。场景切换保留三维视图及用户视角。

## 闭包
- [vstack-spacing-5](body/closures/vstack-spacing-5.md#sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-sig1)
- [onchange-of-showingclassic](body/closures/onchange-of-showingclassic.md#sym-deviceentityview-deviceentityview-body-closure-onchange-of-showingclassic-closure-sig1)

## 相关实现
- 被调者：[ClassicDeviceView.anchors(in:)](../ClassicDeviceView/anchors-in.md#sym-deviceentityview-classicdeviceview-anchors-in-method-sig1)
- 被调者：[ClassicDeviceView.imageFrame(in:)](../ClassicDeviceView/imageframe-in.md#sym-deviceentityview-classicdeviceview-imageframe-in-method-sig1)
- 被调者：[DeviceEntityView.body.closure@onchange-of-showingclassic](body/closures/onchange-of-showingclassic.md#sym-deviceentityview-deviceentityview-body-closure-onchange-of-showingclassic-closure-sig1)
- 被调者：[DeviceEntityView.body.closure@vstack-spacing-5](body/closures/vstack-spacing-5.md#sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-sig1)
- 被调者：[DeviceEntityView.readout(_:)](readout.md#sym-deviceentityview-deviceentityview-readout-method-sig1)

```mermaid
flowchart LR
    N0["ClassicDeviceView.anchors(in:)"]
    THIS --> N0
    N1["ClassicDeviceView.imageFrame(in:)"]
    THIS --> N1
    N2["DeviceEntityView.readout(_:)"]
    THIS --> N2
    THIS["DeviceEntityView.body"]
```
