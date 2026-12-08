<a id="sym-chargersceneview-chargermetalview-acceptsfirstmouse-for-method-sig1"></a>
# `ChargerMetalView.acceptsFirstMouse(for:)`

**签名：** `override func acceptsFirstMouse(for event: NSEvent?) -> Bool`<br>
**源码：** [ChargerSceneView.swift:186–186](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L186-L186)

**职责：** 允许窗口首次点击直接落到三维视图。
**结果：** Bool，固定 true；无错误。

**流程：** 返回 true。
**边界：** 忽略 event 内容。
**并发：** 主线程鼠标事件期间调用。
