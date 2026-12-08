<a id="sym-traydevices-traycontroller-activedevice-getter-sig1"></a>
# `TrayController.activeDevice`

**签名：** `var activeDevice: TrayDevice? { get }`<br>
**源码：** [TrayDevices.swift:31–31](../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L31-L31)

**职责：** 用 selectedDevice 从 devices 中查找当前活动设备。
**结果：** TrayDevice?；不抛错。

**流程：** 源码 L31–L31 顺序：<code>var activeDevice: TrayDevice? { settings.selectedDevice.flatMap { devices[$0] } }</code>。
**状态 / 副作用：** 无直接写入；读取或视图构造。
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

## 闭包
[简单闭包锚点](activedevice/closures.md)

## 相关实现
- 被调者：[TrayController.activeDevice.closure@var-activedevice-traydevice-settings-selecteddevice-flatmap](activedevice/closures.md#sym-traydevices-traycontroller-activedevice-closure-var-activedevice-traydevice-settings-selecteddevice-flatmap-closure-sig1)
