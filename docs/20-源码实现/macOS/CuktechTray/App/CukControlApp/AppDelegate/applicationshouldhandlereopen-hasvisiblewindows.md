<a id="sym-cukcontrolapp-appdelegate-applicationshouldhandlereopen-hasvisiblewindows-method-sig1"></a>
# `AppDelegate.applicationShouldHandleReopen(_:hasVisibleWindows:)`

**签名：** `func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool`<br>
**源码：** [CukControlApp.swift:74–77](../../../../../../../src/macos/Sources/CuktechTray/App/CukControlApp.swift#L74-L77)

**职责：** 用户从 Dock 重开时请求显示监测窗口。
**结果：** 恒 true；无错误。

**流程：** 调用可选 onShowDashboard。
**状态 / 副作用：** 可能展示 monitor window。
**边界：** 无 controller 或 callback 时无动作。
