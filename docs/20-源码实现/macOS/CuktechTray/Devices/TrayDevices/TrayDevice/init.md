<a id="sym-traydevices-traydevice-init-initializer-sig1"></a>
# `TrayDevice.init(_:)`

**签名：** `init(_ profile: DeviceProfile)`<br>
**源码：** [TrayDevices.swift:27–27](../../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L27-L27)

**职责：** 以 profile 初始化单台设备的运行时容器。
**结果：** 初始化所属类型；不抛错。

**流程：** 源码 L27–L27 顺序：<code>init(_ profile: DeviceProfile) { self.profile = profile }</code>。
**状态 / 副作用：** 源码可见写入/调用：init(_ profile: DeviceProfile) { self.profile = profile }
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。
