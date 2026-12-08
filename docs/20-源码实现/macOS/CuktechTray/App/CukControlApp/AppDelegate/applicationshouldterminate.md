<a id="sym-cukcontrolapp-appdelegate-applicationshouldterminate-method-sig1"></a>
# `AppDelegate.applicationShouldTerminate(_:)`

**签名：** `func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply`<br>
**源码：** [CukControlApp.swift:66–73](../../../../../../../src/macos/Sources/CuktechTray/App/CukControlApp.swift#L66-L73)

**职责：** 退出前完成 Tray 异步清理。
**结果：** 无 controller 返回 terminateNow；有 controller 返回 terminateLater。

**流程：** MainActor Task await TrayController.shutdown；再向 NSApp.reply(toApplicationShouldTerminate: true)。
**状态 / 副作用：** 关闭观察者、蓝牙会话、定时器并刷新本机写入。
**边界：** controller 未建立则立即允许退出。
**并发：** 退出期间 MainActor 异步任务；AppKit 暂缓终止。

## 闭包
- [task](applicationshouldterminate/closures/task.md#sym-cukcontrolapp-appdelegate-applicationshouldterminate-closure-task-closure-sig1)

## 相关实现
- 被调者：[AppDelegate.applicationShouldTerminate(_:).closure@task](applicationshouldterminate/closures/task.md#sym-cukcontrolapp-appdelegate-applicationshouldterminate-closure-task-closure-sig1)
