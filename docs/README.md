# 文档索引

## 产品与版本

- `../README.md`：Windows 功能、使用方式、目录入口与数据说明。
- `../mac/README.md`：macOS 0.2.1 的功能、构建和运行方式。
- `../CHANGELOG.md`、`../CHANGELOG.en.md`：项目版本变更总览。
- `releases/windows/`：Windows 版本发布说明，中英文按同一版本号并列。
- 当前没有独立的需求目录；Windows 功能范围记录在 README 与版本说明中，协议行为见 `protocol/`。

## 代码对应文档

| 主题 | 说明 | 主要实现 |
| --- | --- | --- |
| BLE 协议与认证 | `protocol/protocol-research.md`、`protocol/control-protocol.md` | `src/windows/libraries/CuktechMible/`、`src/windows/libraries/TrayCore/DeviceClient.cs`、`mac/Sources/CuktechCore/` |
| Windows 外壳和窗口 | `windows/engineering/` | `src/windows/apps/NativeAot/` |
| macOS 设计记录 | `macos/planning/mac-plan.md` 是已实现方案的历史记录 | 当前实现见 `mac/Sources/` 与 `mac/Package.swift` |
| 架构选型 | `architecture/design-proposal.md`、`research/stack-research.md` | Windows 与 macOS 实际目录分别见 `src/windows/`、`mac/` |
| Rust 可行性记录 | `research/rust-spike.md` | `src/windows/experiments/probes/Rust/` |

## 既有验证入口

- Windows BLE 真机自测：`src/windows/libraries/TrayCore/SelfTest.cs`，由发布程序的 `--selftest` 启动，需要真实设备。
- Windows UI 截图与命中区域：`tools/check-ui.ps1`，既有资源在 `tools/baseline/`；Windows 工作流调用此脚本。
- 旧独立安装器：`setup/test-setup.ps1`。
- macOS Swift 测试：`mac/Tests/CuktechCoreTests/`、`mac/Tests/CuktechBleTests/`，目标定义在 `mac/Package.swift`。

## 图片与其他材料

- `media/windows/`、`media/macos/`：README、版本说明和技术文档引用的界面图。
- `marketing/`：酷安发布文案及可编辑稿。
- `dist/` 是本地发布产物位置；不属于文档源文件。
