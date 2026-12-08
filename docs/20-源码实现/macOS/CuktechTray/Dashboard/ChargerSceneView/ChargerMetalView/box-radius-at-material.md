<a id="sym-chargersceneview-chargermetalview-box-radius-at-material-method-sig1"></a>
# `ChargerMetalView.box(_:radius:at:material:)`

**签名：** `@discardableResult private func box(_ size: SIMD3<Float>, radius: Float, at position: SIMD3<Float>, material: any RealityKit.Material) -> ModelEntity`<br>
**源码：** [ChargerSceneView.swift:612–615](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L612-L615)

**职责：** 生成圆角盒子并立即添加到 charger。
**结果：** ModelEntity；mesh 工厂不抛错。
**状态 / 副作用：** 新增实体到 charger.children。
**边界：** 尺寸和圆角取决于调用点常量。

```mermaid
flowchart TD
    N0["generateBox"]
    N1["创建 ModelEntity"]
    N2["设位置"]
    N3["加为 charger 子项"]
    N4["返回"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 相关实现
- 调用者：[ChargerMetalView.buildDevice()](builddevice.md#sym-chargersceneview-chargermetalview-builddevice-method-sig1)
