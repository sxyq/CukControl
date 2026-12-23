<a id="sym-chargersceneview-chargermetalview-project-method-sig1"></a>
# `ChargerMetalView.project(_:)`

**签名：** `private func project(_ local: SIMD3<Float>) -> CGPoint?`<br>
**源码：** [ChargerSceneView.swift:1265–1271](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L1265-L1271)

**职责：** 将机身局部三维坐标映射到视图二维点。
**结果：** CGPoint?；位于近裁剪面后方返回 nil。
**边界：** p.z 必须小于负 near。

```mermaid
flowchart TD
    N0["旋转点并减相机位置"]
    N1["检查 z 与 near"]
    N2["按透视视场角和 aspect 求归一化坐标"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[ChargerMetalView.publishPortProjection(force:)](publishportprojection-force.md#sym-chargersceneview-chargermetalview-publishportprojection-force-method-sig1)
