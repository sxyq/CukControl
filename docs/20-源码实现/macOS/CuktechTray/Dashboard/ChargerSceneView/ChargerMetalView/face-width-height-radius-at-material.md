<a id="sym-chargersceneview-chargermetalview-face-width-height-radius-at-material-method-sig1"></a>
# `ChargerMetalView.face(width:height:radius:at:material:)`

**签名：** `@discardableResult private func face(width: Float, height: Float, radius: Float, at position: SIMD3<Float>, material: any RealityKit.Material) -> ModelEntity`<br>
**源码：** [ChargerSceneView.swift:616–619](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L616-L619)

**职责：** 生成圆角平面、放置并附着到 charger。
**结果：** ModelEntity。
**状态 / 副作用：** 新增实体。
**边界：** 尺寸由调用点传入。

```mermaid
flowchart TD
    N0["generatePlane"]
    N1["构造实体"]
    N2["赋位置"]
    N3["加子项"]
    N4["返回"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 相关实现
- 调用者：[ChargerMetalView.buildDevice()](builddevice.md#sym-chargersceneview-chargermetalview-builddevice-method-sig1)
