<a id="sym-settingswindow-settingsview-popupcountdown-port-current-method-sig1"></a>
# `SettingsView.popUpCountdown(port:current:)`

**签名：** `private func popUpCountdown(port: Int, current: Int?)`<br>
**源码：** [SettingsWindow.swift:397–413](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L397-L413)

**职责：** 创建关闭自动启用的 NSMenu，为每个 CountdownOption 设置 target、分钟值及当前选中态，再显示于鼠标位置。
**状态 / 副作用：** 源码可见写入/调用：let menu = NSMenu()；menu.autoenablesItems = false；let target = PickIntTarget { [model] v in model.setCountdown(port: port, minutes: v) }
**边界：** for v in CountdownOption.all {
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L397–L413 顺序：<code>private func popUpCountdown(port: Int, current: Int?) {"]
    N1["let menu = NSMenu()"]
    N2["menu.autoenablesItems = false"]
    N3["…"]
    N4["let p = NSEvent.mouseLocation"]
    N5["menu.popUp(positioning: nil, at: NSPoint(x: p.x - 6, y: p.y - 6), in: nil)</code>"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 闭包
[简单闭包锚点](popupcountdown-port-current/closures.md)
- [mi-state-current-map](popupcountdown-port-current/closures/mi-state-current-map.md#sym-settingswindow-settingsview-popupcountdown-port-current-closure-mi-state-current-map-closure-sig1)

## 相关实现
- 调用者：[SettingsView.countdownButton(port:current:)](countdownbutton-port-current.md#sym-settingswindow-settingsview-countdownbutton-port-current-method-sig1)
- 被调者：[CountdownOption.label(_:)](../../../../CuktechCore/Device/DeviceSettings/CountdownOption/label.md#sym-devicesettings-countdownoption-label-method-sig1)
- 被调者：[PickIntTarget.pick(_:)](../PickIntTarget/pick.md#sym-settingswindow-pickinttarget-pick-method-sig1)
- 被调者：[SettingsView.popUpCountdown(port:current:).closure@let-target-pickinttarget](popupcountdown-port-current/closures.md#sym-settingswindow-settingsview-popupcountdown-port-current-closure-let-target-pickinttarget-closure-sig1)
- 被调者：[SettingsView.popUpCountdown(port:current:).closure@mi-state-current-map](popupcountdown-port-current/closures/mi-state-current-map.md#sym-settingswindow-settingsview-popupcountdown-port-current-closure-mi-state-current-map-closure-sig1)

```mermaid
flowchart LR
    N0["SettingsView.countdownButton(port:current:)"]
    N0 --> THIS
    N1["CountdownOption.label(_:)"]
    THIS --> N1
    N2["PickIntTarget.pick(_:)"]
    THIS --> N2
    THIS["SettingsView.popUpCountdown(port:current:)"]
```
