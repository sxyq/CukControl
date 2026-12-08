<a id="sym-traycontroller-traycontroller-afterupdatecheck-automatically-method-sig1"></a>
# `TrayController.afterUpdateCheck(_:automatically:)`

**签名：** `private func afterUpdateCheck(_ outcome: UpdateChecker.Outcome, automatically: Bool)`<br>
**源码：** [TrayController.swift:495–523](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L495-L523)

**职责：** 将更新结果映射到菜单提示、日志与手动对话框。
**状态 / 副作用：** 更新 newVersion、菜单标题、状态栏标题与日志。
**边界：** 自动模式不弹新版本对话框。
**并发：** MainActor 上的 Task 调用。

```mermaid
flowchart TD
    N0["先恢复菜单状态"]
    N1["failed 写日志/可选 alert"]
    N2["found 比版本"]
    N3["无新版时清旧标记并可提示"]
    N4["有新版时写版本、刷新菜单/标题，手动模式调用 offerUpdate"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 相关实现
- 调用者：[TrayController.performUpdateCheck(automatically:)](performupdatecheck-automatically.md#sym-traycontroller-traycontroller-performupdatecheck-automatically-method-sig1)
- 被调者：[UpdateChecker.isNewer(_:than:)](../../../About/AboutWindow/UpdateChecker/isnewer-than.md#sym-aboutwindow-updatechecker-isnewer-than-method-sig1)
- 被调者：[TrayController.offerUpdate(_:)](offerupdate.md#sym-traycontroller-traycontroller-offerupdate-method-sig1)
- 被调者：[TrayController.presentAlert(title:text:)](presentalert-title-text.md#sym-traycontroller-traycontroller-presentalert-title-text-method-sig1)
- 被调者：[TrayController.refreshMenuStatus()](refreshmenustatus.md#sym-traycontroller-traycontroller-refreshmenustatus-method-sig1)
- 被调者：[TrayController.refreshUpdateItem()](refreshupdateitem.md#sym-traycontroller-traycontroller-refreshupdateitem-method-sig1)
- 被调者：[TrayController.updateTitle(force:)](updatetitle-force.md#sym-traycontroller-traycontroller-updatetitle-force-method-sig1)

```mermaid
flowchart LR
    N0["TrayController.performUpdateCheck(automatically:)"]
    N0 --> THIS
    N1["UpdateChecker.isNewer(_:than:)"]
    THIS --> N1
    N2["TrayController.offerUpdate(_:)"]
    THIS --> N2
    N3["TrayController.presentAlert(title:text:)"]
    THIS --> N3
    N4["TrayController.refreshMenuStatus()"]
    THIS --> N4
    N5["TrayController.refreshUpdateItem()"]
    THIS --> N5
    N6["TrayController.updateTitle(force:)"]
    THIS --> N6
    THIS["TrayController.afterUpdateCheck(_:automatically:)"]
```
