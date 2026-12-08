<a id="sym-traycontroller-traycontroller-offerupdate-method-sig1"></a>
# `TrayController.offerUpdate(_:)`

**签名：** `private func offerUpdate(_ release: UpdateChecker.Release)`<br>
**源码：** [TrayController.swift:525–545](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L525-L545)

**职责：** 询问用户是否安装新版。
**状态 / 副作用：** 弹窗、下载/安装、日志；成功退出旧 App。
**边界：** 取消按钮不启动更新。

```mermaid
flowchart TD
    N0["显示双按钮 alert"]
    N1["确认后状态行写下载中"]
    N2["MainActor Task await downloadAndInstall"]
    N3["成功记交接，失败记日志、恢复状态并提示"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
- [task](offerupdate/closures/task.md#sym-traycontroller-traycontroller-offerupdate-closure-task-closure-sig1)

## 相关实现
- 调用者：[TrayController.afterUpdateCheck(_:automatically:)](afterupdatecheck-automatically.md#sym-traycontroller-traycontroller-afterupdatecheck-automatically-method-sig1)
- 被调者：[CukControlUpdater.downloadAndInstall(_:)](../../CukControlUpdater/CukControlUpdater/downloadandinstall.md#sym-cukcontrolupdater-cukcontrolupdater-downloadandinstall-method-sig1)
- 被调者：[TrayController.offerUpdate(_:).closure@task](offerupdate/closures/task.md#sym-traycontroller-traycontroller-offerupdate-closure-task-closure-sig1)
- 被调者：[TrayController.presentAlert(title:text:)](presentalert-title-text.md#sym-traycontroller-traycontroller-presentalert-title-text-method-sig1)
- 被调者：[TrayController.refreshMenuStatus()](refreshmenustatus.md#sym-traycontroller-traycontroller-refreshmenustatus-method-sig1)

```mermaid
flowchart LR
    N0["TrayController.afterUpdateCheck(_:automatically:)"]
    N0 --> THIS
    N1["CukControlUpdater.downloadAndInstall(_:)"]
    THIS --> N1
    N2["TrayController.presentAlert(title:text:)"]
    THIS --> N2
    N3["TrayController.refreshMenuStatus()"]
    THIS --> N3
    THIS["TrayController.offerUpdate(_:)"]
```

**需求：** [R-14](../../../../../../10-需求/产品需求索引.md)
