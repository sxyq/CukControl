<a id="sym-wizardwindow-wizardcontroller-windowwillclose-method-sig1"></a>
# `WizardController.windowWillClose(_:)`

**签名：** `func windowWillClose(_ notification: Notification)`<br>
**源码：** [WizardWindow.swift:463–463](../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L463-L463)

**职责：** 窗口关闭时通知模型取消登录/扫描，并清除控制器窗口引用。

**流程：** 源码 L463–L463 顺序：<code>func windowWillClose(_ notification: Notification) { model.close() }</code>。
**状态 / 副作用：** 无直接写入；读取或视图构造。
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。
