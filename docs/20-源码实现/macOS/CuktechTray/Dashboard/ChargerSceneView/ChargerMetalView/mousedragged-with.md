<a id="sym-chargersceneview-chargermetalview-mousedragged-with-method-sig1"></a>
# `ChargerMetalView.mouseDragged(with:)`

**签名：** `override func mouseDragged(with event: NSEvent)`<br>
**源码：** [ChargerSceneView.swift:422–434](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L422-L434)

**职责：** 按拖动位移旋转实体，并在首次越过阈值时报告自由旋转。
**状态 / 副作用：** 改 dragDistance、dragPoint、angles、motion 和视图绘制状态。
**边界：** 俯仰限制在 ±π/2；4 点阈值用于区分点击和拖动。
**并发：** 主线程鼠标事件。

```mermaid
flowchart TD
    N0["取消 motion 并暂停"]
    N1["计算 dx/dy"]
    N2["累计曼哈顿拖动距离"]
    N3["首次达到 4 调 onRotate"]
    N4["更新角度并夹紧俯仰"]
    N5["applyPose"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 相关实现
- 被调者：[ChargerMetalView.applyPose()](applypose.md#sym-chargersceneview-chargermetalview-applypose-method-sig1)
