<a id="sym-chargersceneview-chargermetalview-text-size-color-method-sig1"></a>
# `ChargerMetalView.text(_:size:color:)`

**签名：** `private func text(_ string: String, size: CGFloat, color: NSColor) -> ModelEntity`<br>
**源码：** [ChargerSceneView.swift:620–624](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L620-L624)

**职责：** 将模型标注文字转成 UnlitMaterial 的挤出网格并添加。
**结果：** ModelEntity；该实现不显式抛错。
**状态 / 副作用：** 新增文本实体。
**边界：** 字体和文字几何使用硬编码参数。

```mermaid
flowchart TD
    N0["generateText"]
    N1["创建实体"]
    N2["加到 charger"]
    N3["返回"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[ChargerMetalView.buildDevice()](builddevice.md#sym-chargersceneview-chargermetalview-builddevice-method-sig1)
