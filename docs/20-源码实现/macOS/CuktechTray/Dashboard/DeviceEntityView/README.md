# `DeviceEntityView.swift`

源码：`src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift`

`DashboardTransition` 提供 `expansion` 与预览进度，驱动模型区域、端口卡片及引线退出。卡片以原有宽度排版，再按进度裁剪外部宽度。三维视图始终保留；classicDeviceView 仅覆盖静态画面，页面切换显示同一三维实例并保留自由旋转姿态，双击机身触发姿态复位。

## 类型
- [ClassicDeviceView](ClassicDeviceView/README.md)
- [PortCardBounds](PortCardBounds/README.md)
- [DeviceEntityView](DeviceEntityView/README.md)
