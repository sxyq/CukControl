<a id="sym-traycontroller-traycontroller-start-method-sig1"></a>
# `TrayController.start()`

**签名：** `func start()`<br>
**源码：** [TrayController.swift:65–98](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L65-L98)

**职责：** 启动采集归档、设备、Mac 定时和系统观察。
**状态 / 副作用：** 注册 NotificationCenter 观察者；启动 BLE 与 timer；创建延迟更新闭包。
**边界：** 自动更新受 checkUpdatesOnStart 控制。

```mermaid
flowchart TD
    N0["loadCaptureSummaries、写启动日志、loadDevices"]
    N1["连接 schedule.save 与 connectedSession"]
    N2["resume"]
    N3["注册唤醒/睡眠/时区/呈现通知"]
    N4["设置开启时 8 秒后自动查更新"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 闭包
- [schedule-save](start/closures/schedule-save.md#sym-traycontroller-traycontroller-start-closure-schedule-save-closure-sig1)
- [schedule-connectedsession](start/closures/schedule-connectedsession.md#sym-traycontroller-traycontroller-start-closure-schedule-connectedsession-closure-sig1)
- [dispatchqueue-main-asyncafter-deadline-now-8](start/closures/dispatchqueue-main-asyncafter-deadline-now-8.md#sym-traycontroller-traycontroller-start-closure-dispatchqueue-main-asyncafter-deadline-now-8-closure-sig1)

## 相关实现
- 被调者：[TrayController.performUpdateCheck(automatically:)](performupdatecheck-automatically.md#sym-traycontroller-traycontroller-performupdatecheck-automatically-method-sig1)
- 被调者：[TrayController.start().closure@dispatchqueue-main-asyncafter-deadline-now-8](start/closures/dispatchqueue-main-asyncafter-deadline-now-8.md#sym-traycontroller-traycontroller-start-closure-dispatchqueue-main-asyncafter-deadline-now-8-closure-sig1)
- 被调者：[TrayController.start().closure@schedule-connectedsession](start/closures/schedule-connectedsession.md#sym-traycontroller-traycontroller-start-closure-schedule-connectedsession-closure-sig1)
- 被调者：[TrayController.start().closure@schedule-save](start/closures/schedule-save.md#sym-traycontroller-traycontroller-start-closure-schedule-save-closure-sig1)

**需求：** [R-01](../../../../../../10-需求/产品需求索引.md)
