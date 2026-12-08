<a id="sym-traycontroller-traycontroller-reconnect-method-sig1"></a>
# `TrayController.reconnect()`

**签名：** `@objc private func reconnect()`<br>
**源码：** [TrayController.swift:365–368](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L365-L368)

**职责：** 请求活动会话立即重连。

**流程：** 取 activeDevice.session；Task await reconnectNow。
**状态 / 副作用：** 蓝牙连接尝试。
**边界：** 会话不存在不动作。
**并发：** 异步 Task 不保存在属性。

## 闭包
- [task](reconnect/closures/task.md#sym-traycontroller-traycontroller-reconnect-closure-task-closure-sig1)

## 相关实现
- 调用者：[TrayController.wirePanel()](wirepanel.md#sym-traycontroller-traycontroller-wirepanel-method-sig1)
- 被调者：[TrayController.reconnect().closure@task](reconnect/closures/task.md#sym-traycontroller-traycontroller-reconnect-closure-task-closure-sig1)
