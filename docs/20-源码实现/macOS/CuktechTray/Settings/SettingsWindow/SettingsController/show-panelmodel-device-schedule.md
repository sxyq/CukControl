<a id="sym-settingswindow-settingscontroller-show-panelmodel-device-schedule-method-sig1"></a>
# `SettingsController.show(panelModel:device:schedule:)`

**签名：** `func show(panelModel: PanelModel, device: TrayDevice?, schedule: ClockSchedule)`<br>
**源码：** [SettingsWindow.swift:506–518](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L506-L518)

**职责：** 更新设备绑定，创建或复用窗口、显示并适配屏幕，记录窗口尺寸；已连接时发起读取。
**状态 / 副作用：** 源码可见写入/调用：let firstTime = window == nil；let win = window ?? makeWindow(panelModel: panelModel, schedule: schedule)；window = win
**边界：** if firstTime { win.center() }；if model.connected { model.reload() }
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L506–L518 顺序：<code>func show(panelModel: PanelModel, device: TrayDevice?, schedule: ClockSchedule) {"]
    N1["attach(device)"]
    N2["let firstTime = window == nil"]
    N3["…"]
    N4["+ &quot"]
    N5["内容 \(Int(hosting?.fittingSize.width ?? 0))x\(Int(hosting?.fittingSize.height ?? 0))&quot"]
    N6[")"]
    N7["if model.connected { model.reload() }</code>"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
    N6 --> N7
```

## 相关实现
- 被调者：[SettingsController.attach(_:)](attach.md#sym-settingswindow-settingscontroller-attach-method-sig1)
- 被调者：[SettingsController.fitWindow()](fitwindow.md#sym-settingswindow-settingscontroller-fitwindow-method-sig1)
- 被调者：[SettingsController.makeWindow(panelModel:schedule:)](makewindow-panelmodel-schedule.md#sym-settingswindow-settingscontroller-makewindow-panelmodel-schedule-method-sig1)

```mermaid
flowchart LR
    N0["SettingsController.attach(_:)"]
    THIS --> N0
    N1["SettingsController.fitWindow()"]
    THIS --> N1
    N2["SettingsController.makeWindow(panelModel:schedule:)"]
    THIS --> N2
    THIS["SettingsController.show(panelModel:device:schedule:)"]
```
