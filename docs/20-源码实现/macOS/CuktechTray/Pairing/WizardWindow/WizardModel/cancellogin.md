<a id="sym-wizardwindow-wizardmodel-cancellogin-method-sig1"></a>
# `WizardModel.cancelLogin()`

**签名：** `func cancelLogin()`<br>
**源码：** [WizardWindow.swift:166–175](../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L166-L175)

**职责：** 取消 login Task 并清二维码、busy/error；登录页返回 welcome。
**状态 / 副作用：** 源码可见写入/调用：loginTask?.cancel()；loginTask = nil；client = nil
**边界：** if step == .login { step = .welcome }
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L166–L175 顺序：<code>func cancelLogin() {"]
    N1["loginTask?.cancel()"]
    N2["loginTask = nil"]
    N3["…"]
    N4["error = nil"]
    N5["if step == .login { step = .welcome }</code>"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 相关实现
- 调用者：[WizardModel.beginLogin()](beginlogin.md#sym-wizardwindow-wizardmodel-beginlogin-method-sig1)
- 调用者：[WizardModel.close()](close.md#sym-wizardwindow-wizardmodel-close-method-sig1)
- 调用者：[WizardModel.finish(_:)](finish.md#sym-wizardwindow-wizardmodel-finish-method-sig1)

```mermaid
flowchart LR
    N0["WizardModel.beginLogin()"]
    N0 --> THIS
    N1["WizardModel.close()"]
    N1 --> THIS
    N2["WizardModel.finish(_:)"]
    N2 --> THIS
    THIS["WizardModel.cancelLogin()"]
```
