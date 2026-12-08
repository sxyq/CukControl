<a id="sym-settingswindow-settingscontroller-fitwindow-method-sig1"></a>
# `SettingsController.fitWindow()`

**签名：** `private func fitWindow()`<br>
**源码：** [SettingsWindow.swift:546–556](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L546-L556)

**职责：** 将窗口宽度保持 480，并将高度和原点限制在屏幕可见区域。
**状态 / 副作用：** 源码可见写入/调用：guard let win = window, let screen = win.screen ?? NSScreen.main else { return }；let visible = screen.visibleFrame.insetBy(dx: 8, dy: 8)；var frame = win.frame
**边界：** guard let win = window, let screen = win.screen ?? NSScreen.main else { return }
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["取屏幕 visibleFrame 内缩 8"]
    N1["宽设 480，高限制到可见高度"]
    N2["钳制 x/y，更新 maxSize 并应用 frame"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[SettingsController.show(panelModel:device:schedule:)](show-panelmodel-device-schedule.md#sym-settingswindow-settingscontroller-show-panelmodel-device-schedule-method-sig1)
