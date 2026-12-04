# CukControl 项目说明

CukControl 是本仓库的 macOS 应用名；Windows 当前外壳为 NativeAOT。Windows 0.3.3 WinForms 源码仅用于旧版对照。

## 正式源码

- `mac/Sources/CuktechCore/`：米家登录、协议、加密、设备与采集模型。
- `mac/Sources/CuktechBle/`：CoreBluetooth 扫描、连接和设备会话。
- `mac/Sources/CuktechTray/`：应用入口、面板、多设备、配对、设置、曲线和采集界面。
- `src/windows/apps/NativeAot/`：Windows 当前托盘、面板、设置、采集、安装和更新界面。
- `src/windows/libraries/`：Windows 登录、BLE 协议及设备核心。
- `src/windows/platform/`：WinRT BLE 适配。
- `src/windows/installers/Setup/`：独立 Windows 安装器；构建入口为根目录 `build-setup.ps1`。
- `src/windows/apps/WinForms033/`、`src/windows/experiments/probes/`：旧外壳与技术验证，不参与当前正式应用。

完整目录、职责与数据流见 `docs/architecture/system-overview.md`；用户行为见 `docs/requirements/product-requirements.md`；需求与具体函数见 `docs/implementation/requirements-to-code.md`。

## 常用入口

- macOS 构建、安装并启动：`./script/build_and_run.sh`。
- Windows NativeAOT：`build.ps1 -Aot`。
- Windows 独立安装器：`build-setup.ps1`。
- macOS 图标：源图 `mac/Resources/AppIcon.png`，生成器 `mac/scripts/make-icon.swift`。

## 数据与仓库

- macOS 配置、会话、日志和采集保存在 `~/Library/Application Support/CuktechTray/`。
- Windows 设置由 `TrayCore.Settings.FilePath` 选择，日志位于程序目录 `logs/`。
- `dist/` 与 `outputs/` 是本地构建或发布产物，不进入源码提交；设置、会话、日志、凭据和真实采集数据不得提交。
- `origin` 指向用户仓库 `sxyq/CukControl`；`upstream` 是原开源项目 `Blank2007/cuktech-ultra-tray`，只保留来源和许可证记录。
