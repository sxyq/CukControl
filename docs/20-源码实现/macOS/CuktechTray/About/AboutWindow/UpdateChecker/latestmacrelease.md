<a id="sym-aboutwindow-updatechecker-latestmacrelease-method-sig1"></a>
# `UpdateChecker.latestMacRelease()`

**签名：** `static func latestMacRelease() async -> Outcome`<br>
**源码：** [AboutWindow.swift:44–46](../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L44-L46)

**职责：** 公开 actor 合并后的发布查询。
**结果：** 返回 Outcome；错误以 failed(String) 编码。

**流程：** await request.latest() 并返回结果。
**状态 / 副作用：** 转发请求，无额外状态。
**边界：** 调用者只收到 found/failed。
**并发：** 异步等待 actor。

## 相关实现
- 调用者：[AboutModel.check()](../AboutModel/check.md#sym-aboutwindow-aboutmodel-check-method-sig1)
- 调用者：[AboutModel.check().closure@task](../AboutModel/check/closures/task.md#sym-aboutwindow-aboutmodel-check-closure-task-closure-sig1)
- 调用者：[TrayController.performUpdateCheck(automatically:)](../../../App/TrayController/TrayController/performupdatecheck-automatically.md#sym-traycontroller-traycontroller-performupdatecheck-automatically-method-sig1)
- 调用者：[TrayController.performUpdateCheck(automatically:).closure@task](../../../App/TrayController/TrayController/performupdatecheck-automatically/closures/task.md#sym-traycontroller-traycontroller-performupdatecheck-automatically-closure-task-closure-sig1)

```mermaid
flowchart LR
    N0["AboutModel.check()"]
    N0 --> THIS
    N1["TrayController.performUpdateCheck(automatically:)"]
    N1 --> THIS
    THIS["UpdateChecker.latestMacRelease()"]
```
