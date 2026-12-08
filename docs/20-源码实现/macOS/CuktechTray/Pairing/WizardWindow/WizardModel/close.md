<a id="sym-wizardwindow-wizardmodel-close-method-sig1"></a>
# `WizardModel.close()`

**签名：** `func close()`<br>
**源码：** [WizardWindow.swift:156–164](../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L156-L164)

**职责：** 取消扫码与扫描任务、清理敏感手动输入，并调用 onClose。
**状态 / 副作用：** 源码可见写入/调用：client = nil；devices = []；manualToken = &quot;&quot
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["先 cancelLogin、stopScan"]
    N1["清 client/devices/manualToken/onDone"]
    N2["最后调用 onClose"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 被调者：[WizardModel.cancelLogin()](cancellogin.md#sym-wizardwindow-wizardmodel-cancellogin-method-sig1)
- 被调者：[WizardModel.stopScan()](stopscan.md#sym-wizardwindow-wizardmodel-stopscan-method-sig1)

```mermaid
flowchart LR
    N0["WizardModel.cancelLogin()"]
    THIS --> N0
    N1["WizardModel.stopScan()"]
    THIS --> N1
    THIS["WizardModel.close()"]
```
