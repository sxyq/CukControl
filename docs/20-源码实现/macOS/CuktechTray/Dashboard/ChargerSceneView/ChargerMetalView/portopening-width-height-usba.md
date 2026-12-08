<a id="sym-chargersceneview-chargermetalview-portopening-width-height-usba-method-sig1"></a>
# `ChargerMetalView.portOpening(width:height:usbA:)`

**签名：** `private func portOpening(width: Float, height: Float, usbA: Bool) throws -> MeshResource`<br>
**源码：** [ChargerSceneView.swift:681–712](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L681-L712)

**职责：** 构造带空心口沿和内壁的接口边框。
**结果：** MeshResource；generate(from:) 错误传播。
**状态 / 副作用：** 分配本地网格数组。
**边界：** usbA 改变圆角；层数、轮廓采样固定。

```mermaid
flowchart TD
    N0["选圆角"]
    N1["生成三层轮廓顶点和法线"]
    N2["连接层间三角形并逐面指定材质"]
    N3["生成网格"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[ChargerMetalView.buildDevice()](builddevice.md#sym-chargersceneview-chargermetalview-builddevice-method-sig1)
