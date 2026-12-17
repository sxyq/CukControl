<a id="sym-cukcontrolapp-appdelegate-applicationshouldterminateafterlastwindowclosed-method-sig1"></a>
# `AppDelegate.applicationShouldTerminateAfterLastWindowClosed(_:)`

**签名：** `func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool`<br>
**源码：** [CukControlApp.swift:75](../../../../../../../src/macos/Sources/CuktechTray/App/CukControlApp.swift#L75)

**职责：** 主监测窗口关闭后让同一进程继续运行 BLE、菜单栏与定时服务。
**结果：** 返回 `false`；重新打开入口由应用级控制器提供。
