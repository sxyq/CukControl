# BuildInfo.swift

source_revision: `5ce95d67116dd8ab943c62da124c6caaa9387a89`  
源码路径：`src/macos/Sources/CuktechCore/App/BuildInfo.swift`

## 类型与属性

| 类型 | 属性 | 声明值 | 用途 |
| --- | --- | --- | --- |
| `BuildInfo` | `appName` | `String = "CukControl"` | 应用名 |
| | `appSubtitle` | `String = "酷态科充电控制台"` | 副标题 |
| | `version` | `String = "0.3.0"` | 版本字符串 |
| | `channel` | `String = "mac"` | 发布渠道 |

四项均为 `public static let` 存储常量。当前源码调用点见 CukControlApp、TrayController、BleScanner、CBMibleLink、AboutWindow、DashboardView、ChargerSceneView、Pairing/WizardWindow、PanelView、SettingsWindow 与 CaptureResult；源码外调用者未确认。

## 实现体

当前 Swift 索引未为该文件列出函数、初始化器、访问器、嵌套函数或闭包实现体；本文件只声明四项静态常量。

**需求及验证证据：** 未找到当前 CSV 对属性的需求映射。当前测试源码 `src/macos/Tests/CuktechCoreTests/SmokeTests.swift` 的 `SmokeTests.testBuildInfo` 断言 version 非空、channel 为 mac；本轮未运行 XCTest，执行状态未验证。
