# 开发与维护

版本 0.3.1；本地源码提交、安装应用源码提交与历史发行标签分别记录。更新于 2026-12-22；当日安装及运行记录见[工程运行账](../20-源码实现/macOS/工程与测试.md)。

## 本地构建和安装

仓库根目录运行 `bash scripts/macos/build_and_run.sh --verify --universal` 执行 Universal Release 构建、应用组装、签名校验、安装及启动；安装目标为 `/Applications/CukControl.app`。`scripts/macos/build-universal.sh src/macos` 单独生成双架构 SwiftPM 可执行文件；`scripts/macos/package.sh` 用于显式生成发行 ZIP／DMG，本轮不制作发行包。

脚本默认 SwiftPM 单作业和编译器单线程，签名身份从当前本机环境读取，实际版本、源码修订和签名结果以安装后 Info.plist 与 `codesign` 输出为准。

2026-12-22 完成 0.3.1 Universal Release 安装及启动。`/Applications/CukControl.app` 的 `CukControlSourceRevision` 为生产源码提交 `3253972cb23539cf00e11a1f830435d78254e18f`；其后维护提交涉及文档和源码索引。运行进程、签名和短时样本见[工程运行账](../20-源码实现/macOS/工程与测试.md)。

## 模块

- `src/macos/Sources/CuktechCore/`：设备模型、协议、加密、历史与统计。
- `src/macos/Sources/CuktechBle/`：CoreBluetooth 扫描、连接、设备会话。
- `src/macos/Sources/CuktechTray/`：AppKit 窗口、SwiftUI 页面、Metal/RealityKit 渲染、曲线及设置。
- `src/macos/Resources/`：应用图标、Info.plist 与设备纹理。
- `docs/20-源码实现/macOS/README.md`：Swift 文件导航和函数锚点。

应用配置与 BLE 会话位于用户 `~/Library/Application Support/CuktechTray/`；不得纳入 Git。

## 已知构建条件

当前本机 Command Line Tools 的 XCTest 导入曾缺失，历史 `swift test` 记录失败；该记录不替代 Release 构建。签名身份 `FrsetDev` 不提供 Apple Developer ID 公证。实际安装和签名记录见[工程与运行记录](../20-源码实现/macOS/工程与测试.md)。
