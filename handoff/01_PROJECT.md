# 项目背景与长期目标

CukControl 是酷态科充电器的原生桌面控制应用。米家扫码登录用于取得设备凭据，日常读数、认证与控制走 BLE。当前 macOS 采用 SwiftPM、SwiftUI/AppKit、CoreBluetooth；Windows 当前正式外壳为 NativeAOT，旧 WinForms 只作为历史对照。

## 模块边界
- src/macos/Sources/CuktechCore：登录、协议、密码学、设备数据和采集统计。
- src/macos/Sources/CuktechBle：扫描、连接、GATT、设备会话。
- src/macos/Sources/CuktechTray：应用、菜单栏、设备选择、设置、曲线、采集、3D/平面界面及更新。
- src/macos/Tests、scripts/macos、scripts/macos/build_and_run.sh、.github/workflows/macos.yml：测试、构建与交付。
- src/windows/apps/NativeAot、src/windows/libraries、src/windows/platform：正式 Windows 代码；安装器另见 src/windows/installers/Setup。

## 产品需求（以源码分支正式需求文档为准）
R-01 应用与托盘；R-02 扫码凭据；R-03 BLE 认证重连；R-04 多设备；R-05 四口实时读数；R-06 端口控制回读；R-07 模式回读；R-08 设备设置；R-09 本机定时和设备倒计时；R-10 实时与采集曲线；R-11 采集持久化、重启恢复、删除及 CSV 导出；R-12 安装；R-13 登录启动；R-14 更新；R-15 本机数据；R-16 三维及经典平面实体；R-17 图标。

正式需求状态“已实现”与实际验收“通过”必须分别登记。C3+A 共用计量与物理供电控制须按实测协议区分。保护已确认的视觉、功能和用户数据；当前任务聚焦 macOS 正确性和交付可靠性，不擅自变更 Windows。

权威定义：AGENTS.md、docs/requirements/product-requirements.md、docs/architecture/system-overview.md、docs/implementation/requirements-to-code.md、docs/protocol/（详见 04_SOURCES.md）。
