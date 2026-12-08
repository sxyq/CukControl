<a id="sym-chargersceneview-chargermetalview-portplate-centers-method-sig1"></a>
# `ChargerMetalView.portPlate(centers:)`

**签名：** `private func portPlate(centers: [Float]) throws -> MeshResource`<br>
**源码：** [ChargerSceneView.swift:715–758](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L715-L758)

**职责：** 生成四个开口区域的接口底板，避免口沿间露出透明画布。
**结果：** MeshResource；generate(from:) 错误传播。
**状态 / 副作用：** 分配本地网格数组。
**边界：** 当前输入四个固定中心；USB-A 使用较大开口。

```mermaid
flowchart TD
    N0["定义局部 quad"]
    N1["按中心逆序生成口间矩形、左右矩形和圆角补片"]
    N2["补齐末端"]
    N3["设统一法线并生成网格"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[ChargerMetalView.buildDevice()](builddevice.md#sym-chargersceneview-chargermetalview-builddevice-method-sig1)
