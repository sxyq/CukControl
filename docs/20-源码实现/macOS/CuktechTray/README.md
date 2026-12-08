# CuktechTray 源码实现索引

源码版本 / CSV `source_revision`：`5ce95d67116dd8ab943c62da124c6caaa9387a89`。本页列出的应用、关于、设备、配对、设置与共享子模块共 10 个 Swift 文件、446 个实现体；Dashboard 与 Capture 另见下表。

## 逐文件文档

| 源码 | 实现文档 |
|---|---|
| `About/AboutWindow.swift` | [AboutWindow.md](About/AboutWindow.md) |
| `App/CukControlApp.swift` | [CukControlApp.md](App/CukControlApp.md) |
| `App/CukControlUpdater.swift` | [CukControlUpdater.md](App/CukControlUpdater.md) |
| `App/TrayController.swift` | [TrayController.md](App/TrayController.md) |
| `Devices/TrayDevices.swift` | [TrayDevices.md](Devices/TrayDevices.md) |
| `Pairing/WizardWindow.swift` | [WizardWindow.md](Pairing/WizardWindow.md) |
| `Settings/AppSettings.swift` | [AppSettings.md](Settings/AppSettings.md) |
| `Settings/ClockSchedule.swift` | [ClockSchedule.md](Settings/ClockSchedule.md) |
| `Settings/SettingsWindow.swift` | [SettingsWindow.md](Settings/SettingsWindow.md) |
| `Shared/WindowBackdrop.swift` | [WindowBackdrop.md](Shared/WindowBackdrop.md) |

## 其他子模块

| 子模块 | 文件数 | 实现体数 | 文档 |
|---|---:|---:|---|
| Dashboard | 7 | 455 | [Dashboard 源码文档](Dashboard/README.md) |
| Capture | 3 | 177 | [Capture 源码文档](Capture/README.md) |

三组共覆盖 CuktechTray 的 20 个 Swift 文件和 1,078 个实现体。

## 身份与锚点

`Symbol_ID` 与 `doc_anchor` 逐行复制当前 [函数技术说明索引](../../../00-总览/数据表/函数技术说明索引.csv)。每个锚点使用 CSV 当前值，行号只用于定位。

每项的可引用锚点为 `<a id="example-stable-id"></a>`。稳定 ID 使用小写 ASCII，格式为 `源文件名-限定名-类型-签名序号`；组件以短横线分隔，签名变体按该限定名下源码先后编号。身份不依赖行号。闭包 ID 在父符号基础上纳入调用点语义、完整闭包签名和同调用点序号。

每个实现体条目按固定次序书写：锚点、紧随锚点的 `Symbol_ID` 行、完整签名、起止行与访问级别，再列「功能与设计目的、输入参数、返回值与错误、实现流程、调用关系、状态与副作用、并发及生命周期、边界条件、算法及性能、需求及验证证据」。调用关系给直接调用者和被调者的稳定 `Symbol_ID`；系统框架触发的回调另列框架来源。闭包条目再列父实现体、语法位置、触发条件、捕获值、输入输出和状态变化。短 getter 或闭包可紧凑书写，实际行为和字段不省略。

这 10 个源文件在当前 CSV 中共 446 条实现体：204 个方法、初始化器与访问器，6 个 `defer` 清理体，236 个闭包。每条均单列并保留 CSV 的原始 `Symbol_ID` 和 `doc_anchor`；闭包条目说明父实现体、调用点与实际动作。

## 调用与需求依据

跨文件调用依据当前源码的符号引用；菜单、AppKit 委托、SwiftUI 生命周期和系统服务的入口按真实框架回调标注。需求编号沿用当前 [需求与源码映射](../../需求与源码映射.md) 中的 `R-01` 至 `R-17`；未直接映射的展示辅助项标 `—`。

数据位置只记源码能确定的值：`AppSettings.directory` 是当前用户目录下的 `Library/Application Support/CuktechTray`，`config.json` 保存序列化配置，`tray.log` 是日志 URL，`PanelModel` 使用该目录下的 `Captures`。`DeviceProfile.tokenHex` 随配置 JSON 写入，目录和文件权限由 `AppSettings.save()` 设为 `0700` 和 `0600`。此路径没有调用 Keychain API。

登录会话方面，`WizardModel.beginLogin()` 创建新的 `XiaomiClient`，完成扫码后取设备列表；指定 Tray 源码没有调用 `XiaomiClient.saveSession(to:)` 或 `loadSession(from:)`。这两个 Core API 需要调用方传入 URL；仓库源码检索只找到定义，未找到调用。`CukControlApp.acceptPrivacy` 的提示文字称登录会话保存在应用数据目录，但当前源码调用链无法确认实际会话文件，故该运行时落盘状态记为未知。

登录启动只可确认 `TrayController` 使用 `SMAppService.mainApp.status`、`register()`、`unregister()` 与 `openSystemSettingsLoginItems()`；菜单项仅在当前 bundle URL 等于 `/Applications/CukControl.app` 时启用。系统审批结果与何时启动由 macOS 管理，源码没有给出其存储路径或更细的启动时序。

## 测试证据与验证状态

当前 `src/macos/Tests/` 未发现针对这 10 个 Tray 文件的直接测试。底层相关证据包括 `XiaomiClientTests.testLoginThenListDevices`、`testSessionRoundTrip`、`testExpiredQrThrows`，`DeviceSettingsTests` 的取值与位掩码用例，以及 `SmokeTests.testBuildInfo`；它们验证各自 Core 模型或客户端，不覆盖本文件中的窗口、菜单、保存编排和系统回调。

本次未执行测试或构建；相应状态写为「未验证：本轮未执行测试/构建」。底层测试证据只列实际测试源，不写成 Tray 界面实测。

## 未知项

- 当前进程的登录会话文件位置、写入时机和重启复用路径：未知；本仓库没有 `saveSession` / `loadSession` 调用点。
- `SMAppService` 的系统审批、实际启动时机与系统保存位置：由系统控制，源码未暴露这些细节。
- macOS 运行期窗口尺寸、登录项状态、网络结果及蓝牙行为：本轮未启动应用，均未实测。
- 这 10 个 Tray 文件没有对应的直接测试执行结果；现有 Core/BLE 测试本轮未运行。
