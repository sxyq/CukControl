<a id="sym-cukcontrolapp-cukcontrolapp-body-getter-sig1"></a>
# `CukControlApp.body`

**签名：** `var body: some Scene { get }`<br>
**源码：** [CukControlApp.swift:159–183](../../../../../../../src/macos/Sources/CuktechTray/App/CukControlApp.swift#L159-L183)

**职责：** 声明仅供菜单命令使用的 SwiftUI `Settings` 场景。
**结果：** `Settings { EmptyView() }`；无错误。
**状态 / 副作用：** 注册应用菜单命令；点击显示窗口时调用 `AppDelegate.showDashboardWindow()`。

## 闭包
- [commands](body/closures/commands.md#sym-cukcontrolapp-cukcontrolapp-body-closure-commands-closure-sig1)
