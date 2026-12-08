<a id="sym-wizardwindow-wizardmodel-stopscan-method-sig1"></a>
# `WizardModel.stopScan()`

**签名：** `private func stopScan()`<br>
**源码：** [WizardWindow.swift:177–183](../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L177-L183)

**职责：** 取消扫描任务并停止 scanner，清理扫描状态。
**状态 / 副作用：** 源码可见写入/调用：scanTask?.cancel()；scanTask = nil；scanner = nil
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L177–L183 顺序：<code>private func stopScan() {"]
    N1["scanTask?.cancel()"]
    N2["scanTask = nil"]
    N3["…"]
    N4["scanner = nil"]
    N5["scanning = false</code>"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 相关实现
- 调用者：[WizardModel.close()](close.md#sym-wizardwindow-wizardmodel-close-method-sig1)
- 调用者：[WizardModel.finish(_:)](finish.md#sym-wizardwindow-wizardmodel-finish-method-sig1)

```mermaid
flowchart LR
    N0["WizardModel.close()"]
    N0 --> THIS
    N1["WizardModel.finish(_:)"]
    N1 --> THIS
    THIS["WizardModel.stopScan()"]
```
