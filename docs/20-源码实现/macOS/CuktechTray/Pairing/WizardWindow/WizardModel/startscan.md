<a id="sym-wizardwindow-wizardmodel-startscan-method-sig1"></a>
# `WizardModel.startScan()`

**签名：** `func startScan()`<br>
**源码：** [WizardWindow.swift:102–128](../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L102-L128)

**职责：** 以 BleScanner 扫描附近广播，仅在 scanner 身份匹配时发布结果。
**状态 / 副作用：** 源码可见写入/调用：nearby = []；scanning = true；scanError = nil
**边界：** guard !scanning else { return }；if self.scanner === scanner { self.nearby = list }；guard self.scanner === scanner else { return }
**并发：** 含异步 Task/await/队列操作；调度点见实现流程，运行时序未实测。

```mermaid
flowchart TD
    N0["避免重复扫描"]
    N1["清 nearby 并创建 scanner"]
    N2["MainActor Task 以 6 秒超时扫描"]
    N3["广播回调再次投递 MainActor 并核对 scanner 身份"]
    N4["完成/失败时发布列表或错误并清理 scanner/task/scanning"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 闭包
- [scantask-task](startscan/closures/scantask-task.md#sym-wizardwindow-wizardmodel-startscan-closure-scantask-task-closure-sig1)

## 相关实现
- 调用者：[WizardModel.beginLogin()](beginlogin.md#sym-wizardwindow-wizardmodel-beginlogin-method-sig1)
- 调用者：[WizardModel.rescan()](rescan.md#sym-wizardwindow-wizardmodel-rescan-method-sig1)
- 被调者：[WizardModel.startScan().closure@scantask-task](startscan/closures/scantask-task.md#sym-wizardwindow-wizardmodel-startscan-closure-scantask-task-closure-sig1)

```mermaid
flowchart LR
    N0["WizardModel.beginLogin()"]
    N0 --> THIS
    N1["WizardModel.rescan()"]
    N1 --> THIS
    THIS["WizardModel.startScan()"]
```
