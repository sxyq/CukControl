# `SettingsWindow.swift`

源码：`src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift`

本页覆盖 89 个当前索引实现体。
## 文件职责与数据流
SettingsModel 将 SettingsAction 交给 SettingsController。控制器以 bindingID 关联当前设备；设备写入后回读固件状态。窗口关闭时取消未完成的设置读取、清除内容视图与 HostingView，解除设备会话并重置短期 UI 状态；已提交的设备命令继续由会话完成。

## 类型
- [SettingsAction](SettingsAction/README.md)
- [SettingsModel](SettingsModel/README.md)
- [PickIntTarget](PickIntTarget/README.md)
- [SettingsController](SettingsController/README.md)
- [SettingsView](SettingsView/README.md)
