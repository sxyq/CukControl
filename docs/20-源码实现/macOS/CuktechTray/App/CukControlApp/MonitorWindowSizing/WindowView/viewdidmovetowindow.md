<a id="sym-cukcontrolapp-monitorwindowsizing-windowview-viewdidmovetowindow-method-sig1"></a>
# `MonitorWindowSizing.WindowView.viewDidMoveToWindow()`

**签名：** `override func viewDidMoveToWindow()`<br>
**源码：** [CukControlApp.swift:153–156](../../../../../../../../src/macos/Sources/CuktechTray/App/CukControlApp.swift#L153-L156)

**职责：** 为 monitor NSWindow 设最小内容尺寸。

**流程：** 调用 super；将 window.contentMinSize 设为 620×0。
**状态 / 副作用：** 写系统窗口尺寸约束。
**边界：** window 为 nil 时不写入。
