<a id="sym-traydevices-devicechoice-id-getter-sig1"></a>
# `DeviceChoice.id`

**签名：** `var id: String { get }`<br>
**源码：** [TrayDevices.swift:8–8](../../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L8-L8)

**职责：** 以 DeviceProfile.id 作为菜单项身份。
**结果：** String；不抛错。

**流程：** 源码 L8–L8 顺序：<code>var id: String { profile.id }</code>。
**状态 / 副作用：** 无直接写入；读取或视图构造。
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。
