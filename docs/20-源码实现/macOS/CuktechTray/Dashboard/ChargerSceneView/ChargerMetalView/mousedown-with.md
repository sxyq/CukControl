<a id="sym-chargersceneview-chargermetalview-mousedown-with-method-sig1"></a>
# `ChargerMetalView.mouseDown(with:)`

**签名：** `override func mouseDown(with event: NSEvent)`<br>
**源码：** [ChargerSceneView.swift:419–421](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L419-L421)

**职责：** 记录拖动起点并把键盘/鼠标焦点设到模型视图。
**状态 / 副作用：** 更新 dragDistance、dragPoint 与 responder。
**并发：** 主线程鼠标事件。

```mermaid
flowchart TD
    N0["清零 dragDistance"]
    N1["保存窗口坐标"]
    N2["makeFirstResponder(self)"]
    N0 --> N1
    N1 --> N2
```
