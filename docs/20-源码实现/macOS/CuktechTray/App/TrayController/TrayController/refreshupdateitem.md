<a id="sym-traycontroller-traycontroller-refreshupdateitem-method-sig1"></a>
# `TrayController.refreshUpdateItem()`

**签名：** `private func refreshUpdateItem()`<br>
**源码：** [TrayController.swift:468–477](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L468-L477)

**职责：** 依 newVersion 改菜单更新项标题与图标。

**流程：** 空版本清标题/图；有版本设下载标题与红点。
**状态 / 副作用：** 写 checkUpdateItem。
**边界：** item nil 时不动作。
**并发：** 主线程菜单刷新。

## 相关实现
- 调用者：[TrayController.afterUpdateCheck(_:automatically:)](afterupdatecheck-automatically.md#sym-traycontroller-traycontroller-afterupdatecheck-automatically-method-sig1)
