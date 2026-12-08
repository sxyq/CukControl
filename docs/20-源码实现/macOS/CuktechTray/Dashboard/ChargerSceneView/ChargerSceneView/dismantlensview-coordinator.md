<a id="sym-chargersceneview-chargersceneview-dismantlensview-coordinator-method-sig1"></a>
# `ChargerSceneView.dismantleNSView(_:coordinator:)`

**签名：** `static func dismantleNSView(_ view: ChargerMetalView, coordinator: ())`<br>
**源码：** [ChargerSceneView.swift:136–136](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L136-L136)

**职责：** 释放 representable 持有的原生视图资源。

**流程：** 调用 view.tearDown。
**状态 / 副作用：** 清理渲染器、纹理、绘制代理、跟踪区及 Metal device。
**边界：** 清理行为由 tearDown 负责。
