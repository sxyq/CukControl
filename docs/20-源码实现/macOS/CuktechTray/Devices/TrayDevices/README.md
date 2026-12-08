# `TrayDevices.swift`

源码：`src/macos/Sources/CuktechTray/Devices/TrayDevices.swift`

本页覆盖 52 个当前索引实现体。
## 文件职责与设备状态流
TrayDevice 持有每台设备的 session、连接/退役 Task、快照、PowerHistory 和采集状态。TrayController 扩展负责资料持久化、启动/停止、快照分发、命令控制和采集生命周期。DeviceSession 回调通过弱引用、主队列切换及 session 身份校验后更新控制器；采集结果补入设备资料后交给 PanelModel 保存。

## 类型
- [TrayDevice](TrayDevice/README.md)
- [DeviceChoice](DeviceChoice/README.md)
