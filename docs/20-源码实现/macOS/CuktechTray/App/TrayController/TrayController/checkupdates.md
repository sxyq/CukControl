<a id="sym-traycontroller-traycontroller-checkupdates-method-sig1"></a>
# `TrayController.checkUpdates()`

**签名：** `@objc private func checkUpdates()`<br>
**源码：** [TrayController.swift:479–481](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L479-L481)

**职责：** 手动更新菜单入口。

**流程：** performUpdateCheck(automatically: false)。
**状态 / 副作用：** 可能发起 GitHub 请求并弹结果对话框。
**边界：** 已有查询时内部忽略。
**并发：** 异步查。

## 相关实现
- 被调者：[TrayController.performUpdateCheck(automatically:)](performupdatecheck-automatically.md#sym-traycontroller-traycontroller-performupdatecheck-automatically-method-sig1)
