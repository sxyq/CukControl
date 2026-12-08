<a id="sym-chargersceneview-chargermetalview-mouseexited-with-method-sig1"></a>
# `ChargerMetalView.mouseExited(with:)`

**签名：** `override func mouseExited(with event: NSEvent)`<br>
**源码：** [ChargerSceneView.swift:446–446](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L446-L446)

**职责：** 清除悬停端口状态。

**流程：** 调用 onHover(nil)。
**状态 / 副作用：** 上层 hoveredPort 变为 nil。
**边界：** 离开视图一律清除。
**并发：** 主线程鼠标事件。
