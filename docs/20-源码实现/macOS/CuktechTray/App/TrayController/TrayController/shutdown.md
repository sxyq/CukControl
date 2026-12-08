<a id="sym-traycontroller-traycontroller-shutdown-method-sig1"></a>
# `TrayController.shutdown()`

**签名：** `@MainActor func shutdown() async`<br>
**源码：** [TrayController.swift:100–112](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L100-L112)

**职责：** 退出前停止外部事件与设备任务。
**状态 / 副作用：** 取消重连、停止 BLE、等待设备退休任务、刷新采集与日志 I/O。
**边界：** 观察者移除即使无活动设备仍执行。
**并发：** MainActor；退出回调等待此 async 方法。

```mermaid
flowchart TD
    N0["移除两类通知观察"]
    N1["关闭 wizard"]
    N2["取消唤醒 task"]
    N3["suspend schedule"]
    N4["stop 所有设备"]
    N5["await retiring"]
    N6["flush capture writes"]
    N7["写并 flush 退出日志"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
    N6 --> N7
```

## 相关实现
- 被调者：[WizardController.closeAll()](../../../Pairing/WizardWindow/WizardController/closeall.md#sym-wizardwindow-wizardcontroller-closeall-method-sig1)
