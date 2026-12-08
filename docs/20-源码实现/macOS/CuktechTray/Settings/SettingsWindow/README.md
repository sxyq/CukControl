# `SettingsWindow.swift`

源码：`src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift`

本页覆盖 89 个当前索引实现体。
## 文件职责与数据流
SettingsModel 先本地乐观更新，再把 SettingsAction 交给 SettingsController。控制器弱引用当前 DeviceSession，用 bindingID 避免旧会话结果覆盖新设备；写入完成后回读实际设置。SettingsView 组织本机显示、定时关闭与设备设置。

## 类型
- [SettingsAction](SettingsAction/README.md)
- [SettingsModel](SettingsModel/README.md)
- [PickIntTarget](PickIntTarget/README.md)
- [SettingsController](SettingsController/README.md)
- [SettingsView](SettingsView/README.md)
