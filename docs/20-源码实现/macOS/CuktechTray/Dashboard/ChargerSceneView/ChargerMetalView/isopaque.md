<a id="sym-chargersceneview-chargermetalview-isopaque-getter-sig1"></a>
# `ChargerMetalView.isOpaque`

**签名：** `override var isOpaque: Bool { get }`<br>
**源码：** [ChargerSceneView.swift:184–184](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L184-L184)

**职责：** 使 MTKView 使用透明层合成。
**结果：** Bool，固定 false。

**流程：** 返回 false。
**边界：** 固定透明，不随背景模式变化。
