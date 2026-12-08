# `AppSettings.swift`

源码：`src/macos/Sources/CuktechTray/Settings/AppSettings.swift`

## 文件职责与数据路径
`DeviceProfile` 将 MAC 与 token 文本解析为蓝牙字节；`AppSettings.init(from:)` 为旧配置字段补默认值，并在缺少 devices 数组时尝试迁移旧版顶层 MAC/token。`load()` 读取 `~/Library/Application Support/CuktechTray/config.json`，`save()` 以原子写入保存 JSON，将目录和文件权限分别设为 0700、0600。配置解码和磁盘 I/O 错误通过 `throws` 传播。

## 类型
- [AppSettings](AppSettings/README.md)
- [DeviceProfile](DeviceProfile/README.md)
