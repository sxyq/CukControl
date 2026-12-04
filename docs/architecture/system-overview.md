# 系统架构

本文描述当前 Windows NativeAOT 与 macOS CukControl 的实际结构；需求编号和源码入口见[产品需求](../requirements/product-requirements.md)及[需求—函数映射](../implementation/requirements-to-code.md)。Windows WinForms 0.3.3 保留作旧版，后续以 NativeAOT 外壳为当前实现。

## 总体数据流

```mermaid
flowchart LR
  U[用户] --> UI[平台原生界面]
  UI --> LOGIN[米家扫码与设备凭据]
  LOGIN --> BLE[BLE 发现与连接]
  BLE --> AUTH[加密认证会话]
  AUTH --> MIOT[MIoT 命令与属性解析]
  MIOT --> DEVICE[设备读数与控制]
  DEVICE --> VIEW[功率面板、曲线与采集]
  VIEW --> STORE[本机设置与采集记录]
```

两端共用设备协议与交互语义，各自使用原生语言、蓝牙接口和界面实现；当前不是共享运行时或 UI 代码的单一程序。

## macOS

`mac/Package.swift` 声明三个 SwiftPM 目标，源码按模块及职责分目录：

| 目标 | 职责 | 主要目录 |
|---|---|---|
| `CuktechCore` | 米家登录、协议编码、认证加密、设备模型、功率历史与采集数据 | `mac/Sources/CuktechCore/Account/`、`Protocol/`、`Device/`、`History/` |
| `CuktechBle` | CoreBluetooth 扫描、GATT 链路和设备会话 | `mac/Sources/CuktechBle/Scanning/`、`Connection/`、`Session/` |
| `CuktechTray` | CukControl 应用入口、设备面板、配对、设置、图表和更新 | `mac/Sources/CuktechTray/App/`、`Dashboard/`、`Pairing/`、`Settings/`、`Capture/` |

`CukControlApp` 启动 `TrayController`；配对界面向 `XiaomiClient` 取得凭据，再由 BLE 扫描与设备会话建立认证连接。设备读数和控制经 `MibleSession`、`MiotCodec` 处理，随后送至面板、曲线和采集组件。已完成采集由 `PanelModel` 保存到 `~/Library/Application Support/CuktechTray/Captures/`；配置和设备选择由 `AppSettings` 保存。

`script/build_and_run.sh` 调用 SwiftPM 构建，`mac/scripts/make-app.sh` 组装应用、由 `mac/Resources/AppIcon.png` 和 `mac/scripts/make-icon.swift` 生成带圆角裁切的多尺寸图标并签名；`CukControlUpdater` 处理应用内更新。

## Windows

`src/windows/apps/NativeAot/` 是当前原生外壳，`Program.Main` 创建 `TrayApp`；`TrayApp` 连接窗口、系统托盘和多设备菜单。`src/windows/libraries/` 按米家登录、BLE 协议和设备控制拆分：

| 目录 | 职责 |
|---|---|
| `src/windows/libraries/CuktechLogin/` | 米家扫码登录、设备列表和凭据 |
| `src/windows/libraries/CuktechMible/` | BLE 认证会话与 MIoT 帧协议 |
| `src/windows/libraries/TrayCore/` | 设备读数、控制、设备配置、计时和采集数据模型 |
| `src/windows/platform/` | WinRT BLE 适配 |
| `src/windows/apps/NativeAot/UI/` | NativeAOT 面板、设置、采集、安装和更新界面 |

`src/windows/apps/WinForms033/` 是旧版 WinForms 外壳；`setup/` 是独立安装器。两者与 NativeAOT 的实际入口分别列在源码映射中。

## 本机数据

macOS 设置、登录会话、运行日志和采集文件位于 `~/Library/Application Support/CuktechTray/`。Windows 设置和运行数据由 `TrayCore.Settings`、`LogSink` 与应用数据目录处理。设备遥测经蓝牙读取；两端小米云请求仅用于配对凭据和登录。
