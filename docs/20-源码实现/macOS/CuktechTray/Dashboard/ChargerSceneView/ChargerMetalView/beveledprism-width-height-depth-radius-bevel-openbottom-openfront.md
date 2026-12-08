<a id="sym-chargersceneview-chargermetalview-beveledprism-width-height-depth-radius-bevel-openbottom-openfront-method-sig1"></a>
# `ChargerMetalView.beveledPrism(width:height:depth:radius:bevel:openBottom:openFront:)`

**签名：** `private func beveledPrism(width: Float, height: Float, depth: Float, radius: Float, bevel: Float, openBottom: Bool = false, openFront: Bool = false) throws -> MeshResource`<br>
**源码：** [ChargerSceneView.swift:627–678](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L627-L678)

**职责：** 按圆角轮廓与独立边缘倒角生成闭合或指定开口的棱柱网格。
**结果：** MeshResource；generate(from:) 错误向上传播。
**状态 / 副作用：** 只分配本地 positions/normals/indices 数组。
**边界：** 开口条件仅跳过指定 ring/point 或 front 端面；调用者提供有效尺寸组合。

```mermaid
flowchart TD
    N0["生成圆角环截面位置/法线"]
    N1["按相邻环写三角面"]
    N2["按开口条件跳过面"]
    N3["添加端面扇形"]
    N4["组 MeshDescriptor 并生成资源"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 相关实现
- 调用者：[ChargerMetalView.buildDevice()](builddevice.md#sym-chargersceneview-chargermetalview-builddevice-method-sig1)
