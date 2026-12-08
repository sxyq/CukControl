<a id="sym-captureresultwindow-captureresultcontroller-windowwillclose-method-sig1"></a>
# `CaptureResultController.windowWillClose(_:)`

**签名：** `func windowWillClose(_ notification: Notification)`<br>
**源码：** [CaptureResultWindow.swift:384–387](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#L384-L387)

**职责：** 清理已关闭窗口引用

**流程：** 无抛出 / 无抛出
**状态 / 副作用：** 直接调用者/被调者=AppKit NSWindowDelegate 动态回调
**边界：** 副作用=更新 window 引用
