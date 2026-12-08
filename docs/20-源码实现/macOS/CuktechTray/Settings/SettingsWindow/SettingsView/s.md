<a id="sym-settingswindow-settingsview-s-getter-sig1"></a>
# `SettingsView.s`

**签名：** `private var s: DeviceSettings { get }`<br>
**源码：** [SettingsWindow.swift:105–105](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L105-L105)

**职责：** 只读访问 model.settings，供设置分区复用。
**结果：** DeviceSettings；不抛错。

**流程：** 源码 L105–L105 顺序：<code>private var s: DeviceSettings { model.settings }</code>。
**状态 / 副作用：** 无直接写入；读取或视图构造。
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。
