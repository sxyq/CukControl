<a id="sym-settingswindow-settingsview-countdownbutton-port-current-method-sig1"></a>
# `SettingsView.countdownButton(port:current:)`

**签名：** `private func countdownButton(port: Int, current: Int?) -> some View`<br>
**源码：** [SettingsWindow.swift:369–393](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L369-L393)

**职责：** 显示端口当前倒计时；点击后调用 popUpCountdown 展开菜单。
**状态 / 副作用：** 源码可见写入/调用：.help(&quot;设定后到点自动断开这一口（0 = 关闭）；未读到现值时仍可尝试写入&quot;)
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

## 闭包
[简单闭包锚点](countdownbutton-port-current/closures.md)
- [label](countdownbutton-port-current/closures/label.md#sym-settingswindow-settingsview-countdownbutton-port-current-closure-label-closure-sig1)

## 相关实现
- 调用者：[SettingsView.timerSection](timersection.md#sym-settingswindow-settingsview-timersection-getter-sig1)
- 被调者：[PortData.portName(_:)](../../../../CuktechCore/Protocol/MIoT/MiotCodec/PortData/portname.md#sym-miotcodec-portdata-portname-method-sig1)
- 被调者：[SettingsView.countdownButton(port:current:).closure@button](countdownbutton-port-current/closures.md#sym-settingswindow-settingsview-countdownbutton-port-current-closure-button-closure-sig1)
- 被调者：[SettingsView.countdownButton(port:current:).closure@label](countdownbutton-port-current/closures/label.md#sym-settingswindow-settingsview-countdownbutton-port-current-closure-label-closure-sig1)
- 被调者：[SettingsView.popUpCountdown(port:current:)](popupcountdown-port-current.md#sym-settingswindow-settingsview-popupcountdown-port-current-method-sig1)

```mermaid
flowchart LR
    N0["SettingsView.timerSection"]
    N0 --> THIS
    N1["PortData.portName(_:)"]
    THIS --> N1
    N2["SettingsView.popUpCountdown(port:current:)"]
    THIS --> N2
    THIS["SettingsView.countdownButton(port:current:)"]
```
