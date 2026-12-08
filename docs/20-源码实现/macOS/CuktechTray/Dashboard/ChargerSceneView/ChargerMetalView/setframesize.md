<a id="sym-chargersceneview-chargermetalview-setframesize-method-sig1"></a>
# `ChargerMetalView.setFrameSize(_:)`

**签名：** `override func setFrameSize(_ newSize: NSSize)`<br>
**源码：** [ChargerSceneView.swift:264–267](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L264-L267)

**职责：** 尺寸变化后安排 drawable 布局更新。

**流程：** 先调用 super.setFrameSize，再设 needsLayout。
**状态 / 副作用：** 请求视图布局。
**边界：** 不直接改 drawableSize。
