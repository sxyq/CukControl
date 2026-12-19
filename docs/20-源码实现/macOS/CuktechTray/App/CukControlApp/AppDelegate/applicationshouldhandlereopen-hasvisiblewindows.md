<a id="sym-cukcontrolapp-appdelegate-applicationshouldhandlereopen-hasvisiblewindows-method-sig1"></a>
# `AppDelegate.applicationShouldHandleReopen(_:hasVisibleWindows:)`

**签名：** `func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool`<br>
**源码：** [CukControlApp.swift:121–125](../../../../../../../src/macos/Sources/CuktechTray/App/CukControlApp.swift#L121-L125)

**职责：** 用户从 Dock 重开时请求显示监测窗口。
**结果：** 恒 true；无错误。

**流程：** 调用 `showDashboardWindow()`。
**状态 / 副作用：** 可能展示 monitor window。
**边界：** 无 controller 或 callback 时无动作。
