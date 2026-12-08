<a id="sym-chargersceneview-chargersceneview-updatensview-context-method-sig1"></a>
# `ChargerSceneView.updateNSView(_:context:)`

**签名：** `func updateNSView(_ view: ChargerMetalView, context: Context)`<br>
**源码：** [ChargerSceneView.swift:137–145](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L137-L145)

**职责：** 把 SwiftUI 最新值和闭包同步到原生场景。

**流程：** 替换五个回调；调用 view.update 传入快照、端口选择、视角、姿态请求、强调及减动偏好。
**状态 / 副作用：** 更新原生视图闭包及渲染状态。
**边界：** 所有数据来自当前 View 值。
