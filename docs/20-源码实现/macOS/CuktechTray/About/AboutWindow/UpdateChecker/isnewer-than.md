<a id="sym-aboutwindow-updatechecker-isnewer-than-method-sig1"></a>
# `UpdateChecker.isNewer(_:than:)`

**签名：** `static func isNewer(_ remote: String, than local: String) -> Bool`<br>
**源码：** [AboutWindow.swift:111–119](../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L111-L119)

**职责：** 按点分整数段判断 remote 是否新于 local。
**结果：** 首个不同段决定布尔值；相同返回 false；不抛错。
**边界：** 本调用路径的版本由 macVersion 限定为三段数字；函数本身对任意文本将非数字段转为 0。

```mermaid
flowchart TD
    N0["两侧调用 parts"]
    N1["缺失段按 0"]
    N2["逐项比较后返回"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[AboutModel.check()](../AboutModel/check.md#sym-aboutwindow-aboutmodel-check-method-sig1)
- 调用者：[AboutModel.check().closure@task](../AboutModel/check/closures/task.md#sym-aboutwindow-aboutmodel-check-closure-task-closure-sig1)
- 调用者：[AboutModel.check().closure@task.closure@await-mainactor-run](../AboutModel/check/closures/task-await-mainactor-run.md#sym-aboutwindow-aboutmodel-check-closure-task-closure-await-mainactor-run-closure-sig1)
- 调用者：[UpdateChecker.fetchLatestMacRelease()](fetchlatestmacrelease.md#sym-aboutwindow-updatechecker-fetchlatestmacrelease-method-sig1)
- 调用者：[TrayController.afterUpdateCheck(_:automatically:)](../../../App/TrayController/TrayController/afterupdatecheck-automatically.md#sym-traycontroller-traycontroller-afterupdatecheck-automatically-method-sig1)
- 被调者：[UpdateChecker.parts(_:)](parts.md#sym-aboutwindow-updatechecker-parts-method-sig1)

```mermaid
flowchart LR
    N0["AboutModel.check()"]
    N0 --> THIS
    N1["UpdateChecker.fetchLatestMacRelease()"]
    N1 --> THIS
    N2["TrayController.afterUpdateCheck(_:automatically:)"]
    N2 --> THIS
    N3["UpdateChecker.parts(_:)"]
    THIS --> N3
    THIS["UpdateChecker.isNewer(_:than:)"]
```
