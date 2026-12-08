<a id="sym-wizardwindow-wizardcontroller-closeall-method-sig1"></a>
# `WizardController.closeAll()`

**签名：** `static func closeAll()`<br>
**源码：** [WizardWindow.swift:417–419](../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L417-L419)

**职责：** 关闭并释放当前配对向导窗口引用。

**流程：** 源码 L417–L419 顺序：<code>static func closeAll() {；shared.model.close()</code>。
**状态 / 副作用：** 无直接写入；读取或视图构造。
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

## 相关实现
- 调用者：[TrayController.shutdown()](../../../App/TrayController/TrayController/shutdown.md#sym-traycontroller-traycontroller-shutdown-method-sig1)
