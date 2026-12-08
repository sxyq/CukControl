<a id="sym-traycontroller-traycontroller-performupdatecheck-automatically-method-sig1"></a>
# `TrayController.performUpdateCheck(automatically:)`

**签名：** `private func performUpdateCheck(automatically: Bool)`<br>
**源码：** [TrayController.swift:483–493](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L483-L493)

**职责：** 发起合并更新查询并区分自动/手动反馈。
**状态 / 副作用：** 改 checkingUpdate/statusLineItem。
**边界：** 重复查询不再发起。
**并发：** 主 actor task；controller 弱捕获。

```mermaid
flowchart TD
    N0["checkingUpdate 时返回"]
    N1["置标记和状态行"]
    N2["MainActor Task await latestMacRelease"]
    N3["复位标记并处理结果"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
- [task](performupdatecheck-automatically/closures/task.md#sym-traycontroller-traycontroller-performupdatecheck-automatically-closure-task-closure-sig1)

## 相关实现
- 调用者：[TrayController.checkUpdates()](checkupdates.md#sym-traycontroller-traycontroller-checkupdates-method-sig1)
- 调用者：[TrayController.start()](start.md#sym-traycontroller-traycontroller-start-method-sig1)
- 被调者：[UpdateChecker.latestMacRelease()](../../../About/AboutWindow/UpdateChecker/latestmacrelease.md#sym-aboutwindow-updatechecker-latestmacrelease-method-sig1)
- 被调者：[TrayController.afterUpdateCheck(_:automatically:)](afterupdatecheck-automatically.md#sym-traycontroller-traycontroller-afterupdatecheck-automatically-method-sig1)
- 被调者：[TrayController.performUpdateCheck(automatically:).closure@task](performupdatecheck-automatically/closures/task.md#sym-traycontroller-traycontroller-performupdatecheck-automatically-closure-task-closure-sig1)

```mermaid
flowchart LR
    N0["TrayController.checkUpdates()"]
    N0 --> THIS
    N1["TrayController.start()"]
    N1 --> THIS
    N2["UpdateChecker.latestMacRelease()"]
    THIS --> N2
    N3["TrayController.afterUpdateCheck(_:automatically:)"]
    THIS --> N3
    THIS["TrayController.performUpdateCheck(automatically:)"]
```

**需求：** [R-14](../../../../../../10-需求/产品需求索引.md)
