<a id="sym-settingswindow-settingsview-timersection-getter-sig1"></a>
# `SettingsView.timerSection`

**签名：** `private var timerSection: some View { get }`<br>
**源码：** [SettingsWindow.swift:287–303](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L287-L303)

**职责：** 显示四个端口当前分钟倒计时并提供设备端写入菜单。
**状态 / 副作用：** 无直接写入；读取或视图构造。
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

## 闭包
- [section-subtitle-cukcontrol](timersection/closures/section-subtitle-cukcontrol.md#sym-settingswindow-settingsview-timersection-closure-section-subtitle-cukcontrol-closure-sig1)

## 相关实现
- 被调者：[PortData.portName(_:)](../../../../CuktechCore/Protocol/MIoT/MiotCodec/PortData/portname.md#sym-miotcodec-portdata-portname-method-sig1)
- 被调者：[SettingsView.countdownButton(port:current:)](countdownbutton-port-current.md#sym-settingswindow-settingsview-countdownbutton-port-current-method-sig1)
- 被调者：[SettingsView.section](section.md#sym-settingswindow-settingsview-section-method-sig1)
- 被调者：[SettingsView.timerSection.closure@section-subtitle-cukcontrol](timersection/closures/section-subtitle-cukcontrol.md#sym-settingswindow-settingsview-timersection-closure-section-subtitle-cukcontrol-closure-sig1)

```mermaid
flowchart LR
    N0["PortData.portName(_:)"]
    THIS --> N0
    N1["SettingsView.countdownButton(port:current:)"]
    THIS --> N1
    N2["SettingsView.section"]
    THIS --> N2
    THIS["SettingsView.timerSection"]
```
