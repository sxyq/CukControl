<a id="sym-wizardwindow-wizardmodel-beginlogin-method-sig1"></a>
# `WizardModel.beginLogin()`

**签名：** `func beginLogin()`<br>
**源码：** [WizardWindow.swift:50–99](../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L50-L99)

**职责：** 请求、下载并显示二维码；轮询扫码登录、读取账号设备并进入选择步骤。
**状态 / 副作用：** 源码可见写入/调用：busy = true；error = nil；qrImage = nil
**边界：** guard !busy else { return }；guard let image = NSImage(data: png) else {；guard !Task.isCancelled else { return }
**并发：** 含异步 Task/await/队列操作；调度点见实现流程，运行时序未实测。

```mermaid
flowchart TD
    N0["防止重复忙碌"]
    N1["取消旧登录并设 login"]
    N2["建立 XiaomiClient"]
    N3["MainActor Task 请求票据/二维码、解码 NSImage、设置过期时间"]
    N4["await 扫码与设备列表"]
    N5["成功进入 pick 并启动扫描"]
    N6["catch 清二维码并显示错误"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
```

## 闭包
[简单闭包锚点](beginlogin/closures.md)
- [logintask-task](beginlogin/closures/logintask-task.md#sym-wizardwindow-wizardmodel-beginlogin-closure-logintask-task-closure-sig1)

## 相关实现
- 被调者：[WizardModel.beginLogin().closure@let-c-xiaomiclient-logger](beginlogin/closures.md#sym-wizardwindow-wizardmodel-beginlogin-closure-let-c-xiaomiclient-logger-closure-sig1)
- 被调者：[WizardModel.beginLogin().closure@logintask-task](beginlogin/closures/logintask-task.md#sym-wizardwindow-wizardmodel-beginlogin-closure-logintask-task-closure-sig1)
- 被调者：[WizardModel.cancelLogin()](cancellogin.md#sym-wizardwindow-wizardmodel-cancellogin-method-sig1)
- 被调者：[WizardModel.startScan()](startscan.md#sym-wizardwindow-wizardmodel-startscan-method-sig1)

```mermaid
flowchart LR
    N0["WizardModel.cancelLogin()"]
    THIS --> N0
    N1["WizardModel.startScan()"]
    THIS --> N1
    THIS["WizardModel.beginLogin()"]
```

**需求：** [R-02](../../../../../../10-需求/产品需求索引.md)
