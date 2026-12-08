<a id="sym-traycontroller-traycontroller-togglecheckupdatesonstart-method-sig1"></a>
# `TrayController.toggleCheckUpdatesOnStart()`

**签名：** `@objc private func toggleCheckUpdatesOnStart()`<br>
**源码：** [TrayController.swift:556–563](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L556-L563)

**职责：** 切换启动后延迟查询。

**流程：** 持久化翻转 setting；成功更新菜单 state。
**状态 / 副作用：** 写 config.json。
**边界：** 保存失败保留旧勾选状态。
**并发：** 主线程。

## 闭包
- [try-savesettings](togglecheckupdatesonstart/closures/try-savesettings.md#sym-traycontroller-traycontroller-togglecheckupdatesonstart-closure-try-savesettings-closure-sig1)

## 相关实现
- 被调者：[TrayController.presentAlert(title:text:)](presentalert-title-text.md#sym-traycontroller-traycontroller-presentalert-title-text-method-sig1)
- 被调者：[TrayController.toggleCheckUpdatesOnStart().closure@try-savesettings](togglecheckupdatesonstart/closures/try-savesettings.md#sym-traycontroller-traycontroller-togglecheckupdatesonstart-closure-try-savesettings-closure-sig1)
