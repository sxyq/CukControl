<a id="sym-chargersceneview-chargermetalview-updatetrackingareas-method-sig1"></a>
# `ChargerMetalView.updateTrackingAreas()`

**签名：** `override func updateTrackingAreas()`<br>
**源码：** [ChargerSceneView.swift:439–444](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L439-L444)

**职责：** 替换追踪区域以接收窗口内悬停事件。
**状态 / 副作用：** 替换 portTracking。
**边界：** rect 为 zero，使用 inVisibleRect。

```mermaid
flowchart TD
    N0["先调用 super"]
    N1["移除旧 area"]
    N2["创建覆盖可视区域且在 key window 激活的 tracking area"]
    N3["添加并保存"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```
