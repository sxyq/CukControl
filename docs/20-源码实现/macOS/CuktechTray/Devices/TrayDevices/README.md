# `TrayDevices.swift`

源码：`src/macos/Sources/CuktechTray/Devices/TrayDevices.swift`

本页覆盖 52 个当前索引实现体。
## 文件职责与设备状态流
TrayDevice 持有每台设备的 session、连接/退役 Task、快照、独立 PowerHistory 和采集状态。DeviceSession 的端口事件不依赖界面刷新，先写入对应设备历史；快照另行更新菜单栏和可见面板。回调经 session 身份核对后才更新设备，采集结果由 CaptureArchiveStore 持久化。

## 类型
- [TrayDevice](TrayDevice/README.md)
- [DeviceChoice](DeviceChoice/README.md)
