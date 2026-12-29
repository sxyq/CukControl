# CuktechTray 源码实现索引

应用版本 0.3.1；本页导航至当前工作树源码，更新时间 2026-12-22。安装版和用户待验收项见[工程运行记录](../../../40-开发维护/工程运行记录.md)及[当前任务](../当前任务.md)。

本模块包含应用入口、设备管理、配对、设置、Dashboard 与采集界面。每个源文件目录提供类型导航和函数说明。当前 BLE 快照只在可见面板且发生变化时发布到 `PanelModel`；无监测窗口时设备接收与历史记录继续。

## 逐文件文档

| 源码 | 实现文档 |
|---|---|
| `About/AboutWindow.swift` | [AboutWindow.swift](About/AboutWindow/README.md) |
| `App/CukControlApp.swift` | [CukControlApp.swift](App/CukControlApp/README.md) |
| `App/CukControlUpdater.swift` | [CukControlUpdater.swift](App/CukControlUpdater/README.md) |
| `App/TrayController.swift` | [TrayController.swift](App/TrayController/README.md) |
| `Devices/TrayDevices.swift` | [TrayDevices.swift](Devices/TrayDevices/README.md) |
| `Onboarding/DashboardGuideOverlay.swift` | [DashboardGuideOverlay.swift](Onboarding/DashboardGuideOverlay/README.md) |
| `Pairing/WizardWindow.swift` | [WizardWindow.swift](Pairing/WizardWindow/README.md) |
| `Settings/AppSettings.swift` | [AppSettings.swift](Settings/AppSettings/README.md) |
| `Settings/ClockSchedule.swift` | [ClockSchedule.swift](Settings/ClockSchedule/README.md) |
| `Settings/SettingsWindow.swift` | [SettingsWindow.swift](Settings/SettingsWindow/README.md) |
| `Shared/AnimatedWindowTransition.swift` | [AnimatedWindowTransition.swift](Shared/AnimatedWindowTransition/README.md) |
| `Shared/AppleMotion.swift` | [AppleMotion.swift](Shared/AppleMotion/README.md) |
| `Shared/ChartMotion.swift` | [ChartMotion.swift](Shared/ChartMotion/README.md) |
| `Shared/ConnectionMotion.swift` | [ConnectionMotion.swift](Shared/ConnectionMotion/README.md) |
| `Shared/HardwareVisuals.swift` | [HardwareVisuals.swift](Shared/HardwareVisuals/README.md) |
| `Shared/OptionPopoverControls.swift` | [OptionPopoverControls.swift](Shared/OptionPopoverControls/README.md) |
| `Shared/SmoothCollapsible.swift` | [SmoothCollapsible.swift](Shared/SmoothCollapsible/README.md) |
| `Shared/WindowBackdrop.swift` | [WindowBackdrop.swift](Shared/WindowBackdrop/README.md) |

## 其他子模块

| 子模块 | 文件数 | 文档 |
|---|---:|---|
| Dashboard | 10 | [Dashboard 源码文档](Dashboard/README.md) |
| Capture | 7 | [Capture 源码文档](Capture/README.md) |

共覆盖 CuktechTray 的 35 个 Swift 文件（历史已退役的 `CaptureArchiveStore.swift` 文档保留在 [历史归档](../../../90-历史归档/源码实现/CaptureArchiveStore/README.md)）。

## 函数索引

完整函数身份、源码位置、需求映射、测试路径及 Markdown 目标见[函数技术说明索引](../../../00-总览/数据表/函数技术说明索引.csv)和[需求与实现映射](../../../00-总览/数据表/需求与实现映射.csv)。

## 调用与需求依据

跨文件调用依据当前源码的符号引用；菜单、AppKit 委托、SwiftUI 生命周期和系统服务的入口按真实框架回调标注。需求编号沿用当前 [需求与源码映射](../../需求与源码映射.md) 中的 `R-01` 至 `R-17`；未直接映射的展示辅助项标 `—`。

数据位置只记源码能确定的值：`AppSettings.directory` 是当前用户目录下的 `Library/Application Support/CuktechTray`，`config.json` 保存序列化配置，`tray.log` 是日志 URL，`PanelModel` 使用该目录下的 `Captures`。`DeviceProfile.tokenHex` 随配置 JSON 写入，目录和文件权限由 `AppSettings.save()` 设为 `0700` 和 `0600`。此路径没有调用 Keychain API。

登录会话方面，`WizardModel.beginLogin()` 创建新的 `XiaomiClient`，完成扫码后取设备列表；指定 Tray 源码没有调用 `XiaomiClient.saveSession(to:)` 或 `loadSession(from:)`。这两个 Core API 需要调用方传入 URL；仓库源码检索只找到定义，未找到调用。`CukControlApp.acceptPrivacy` 的提示文字称登录会话保存在应用数据目录，但当前源码调用链无法确认实际会话文件，故该运行时落盘状态记为未知。

登录启动只可确认 `TrayController` 使用 `SMAppService.mainApp.status`、`register()`、`unregister()` 与 `openSystemSettingsLoginItems()`；菜单项仅在当前 bundle URL 等于 `/Applications/CukControl.app` 时启用。系统审批结果与何时启动由 macOS 管理，源码没有给出其存储路径或更细的启动时序。

## 测试证据与验证状态

当前 `src/macos/Tests/` 未发现针对这 10 个 Tray 文件的直接测试。底层相关证据包括 `XiaomiClientTests.testLoginThenListDevices`、`testSessionRoundTrip`、`testExpiredQrThrows`，`DeviceSettingsTests` 的取值与位掩码用例，以及 `SmokeTests.testBuildInfo`；它们验证各自 Core 模型或客户端，不覆盖本文件中的窗口、菜单、保存编排和系统回调。

仓库当前没有覆盖窗口外观、监测窗材质和高频快照发布路径的直接 XCTest；本轮以 Release 构建与已安装运行证据记录这些源码改动。

## 未知项

- 当前进程的登录会话文件位置、写入时机和重启复用路径：未知；本仓库没有 `saveSession` / `loadSession` 调用点。
- `SMAppService` 的系统审批、实际启动时机与系统保存位置：由系统控制，源码未暴露这些细节。
- 关闭／重新打开监测窗口后的 BLE 及历史恢复：已有旧版实机记录，当前安装版仍待用户实际操作验收。
- 这 10 个 Tray 文件没有对应的直接测试执行结果；现有 Core/BLE 测试本轮未运行。
