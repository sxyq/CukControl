<a id="sym-aboutwindow-firstmousehostingview-acceptsfirstmouse-for-method-sig1"></a>
# `FirstMouseHostingView.acceptsFirstMouse(for:)`

**签名：** `override func acceptsFirstMouse(for event: NSEvent?) -> Bool`<br>
**源码：** [AboutWindow.swift:309–309](../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L309-L309)

**职责：** 允许菜单栏 App 的浮动窗口响应首次点击。
**结果：** 恒 true；不抛错。

**流程：** 直接返回 true。
**边界：** 所有 event 相同处理。
