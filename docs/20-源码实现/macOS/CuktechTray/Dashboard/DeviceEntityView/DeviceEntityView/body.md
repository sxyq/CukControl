<a id="sym-deviceentityview-deviceentityview-body-getter-sig1"></a>
# `DeviceEntityView.body`

**签名：** `var body: some View { get }`<br>
**源码：** [DeviceEntityView.swift:22–135](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#L22-L135)

**职责：** 布局实体视图、端口卡片、锚点连线和视角回调。
**状态 / 副作用：** 端口选择写 Binding；其他交互更新 ViewState；设备/端口变化重建视图。
**边界：** modeEmphasis/previewMode 隐藏侧卡片；sceneUnavailable 切换平面图；端口合并组共享颜色与选择。
**并发：** SwiftUI 主线程状态更新；ChargerSceneView 原生资源由 dismantleNSView 清理。

```mermaid
flowchart TD
    N0["计算实体容器"]
    N1["按 showingClassic 选择 ClassicDeviceView/ChargerSceneView"]
    N2["三维闭包回写 viewpoint、selectedPort、hoveredPort、portAnchors/deviceBounds 或 sceneUnavailable"]
    N3["非模式预览时列出端口卡"]
    N4["AnchorPreference 汇总实体与卡片边界"]
    N5["Canvas 绘制端口连线"]
    N6["视图模式变化时复位相机，经典模式变化时清理悬停/锚点"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
```

## 闭包
- [vstack-spacing-5](body/closures/vstack-spacing-5.md#sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-sig1)
- [onchange-of-modeemphasis-1-previewmode-2-0](body/closures/onchange-of-modeemphasis-1-previewmode-2-0.md#sym-deviceentityview-deviceentityview-body-closure-onchange-of-modeemphasis-1-previewmode-2-0-closure-sig1)
- [onchange-of-showingclassic](body/closures/onchange-of-showingclassic.md#sym-deviceentityview-deviceentityview-body-closure-onchange-of-showingclassic-closure-sig1)

## 相关实现
- 被调者：[ClassicDeviceView.anchors(in:)](../ClassicDeviceView/anchors-in.md#sym-deviceentityview-classicdeviceview-anchors-in-method-sig1)
- 被调者：[ClassicDeviceView.imageFrame(in:)](../ClassicDeviceView/imageframe-in.md#sym-deviceentityview-classicdeviceview-imageframe-in-method-sig1)
- 被调者：[DeviceEntityView.body.closure@onchange-of-modeemphasis-1-previewmode-2-0](body/closures/onchange-of-modeemphasis-1-previewmode-2-0.md#sym-deviceentityview-deviceentityview-body-closure-onchange-of-modeemphasis-1-previewmode-2-0-closure-sig1)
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
