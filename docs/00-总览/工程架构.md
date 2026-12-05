# 系统架构与源码目录

本页定义当前产品的模块边界、数据流和源码目录。需求编号见[产品需求](../requirements/product-requirements.md)，每项需求对应的文件与函数见[需求—源码—函数映射](../implementation/requirements-to-code.md)。

## 运行结构

```mermaid
flowchart LR
  User[用户] --> UI[macOS SwiftUI / Windows NativeAOT]
  UI --> Login[米家扫码与设备凭据]
  Login --> BLE[平台 BLE 扫描与连接]
  BLE --> Auth[加密认证会话]
  Auth --> MIoT[MIoT 命令与读数解析]
  MIoT --> Device[设备状态与端口控制]
  Device --> View[面板、曲线、定时与采集]
  View --> Local[本机设置与采集文件]
```

两端共享设备协议语义，但运行时、界面和蓝牙接口分别实现。米家云用于配对登录；连接完成后的读数与控制通过 BLE 传输。

## 正式源码目录

```text
mac/
├── Package.swift
├── Sources/
│   ├── CuktechCore/
│   │   ├── Account/                 米家登录与 HTTP
│   │   ├── App/                     产品版本信息
│   │   ├── Device/                  设备设置模型
│   │   ├── History/                 功率历史与采集统计
│   │   └── Protocol/{Crypto,MIoT}/  加密会话、帧编解码
│   ├── CuktechBle/{Scanning,Connection,Session}/
│   └── CuktechTray/
│       ├── App/                     应用入口、生命周期、菜单、更新
│       ├── Dashboard/               设备面板、经典平面图、实时曲线
│       ├── Devices/                 多设备状态与选择
│       ├── Pairing/                 配对向导
│       ├── Settings/                设置与电脑定时
│       ├── Capture/                 采集详情、曲线与导出
│       ├── About/
│       └── Shared/
├── Resources/                       应用图标与设备图片
├── Tests/                           SwiftPM 现有测试源码
└── scripts/                         应用组装、图标生成与打包

src/windows/
├── apps/
│   ├── NativeAot/{App,Platform,Rendering,Services,UI}/
│   └── WinForms033/                 Windows 0.3.3 旧外壳
├── libraries/
│   ├── CuktechLogin/                米家登录
│   ├── CuktechMible/                BLE 会话与 MIoT
│   └── TrayCore/                    设备、设置、定时、采集模型
├── platform/                        WinRT BLE 适配
├── installers/Setup/                独立 Windows 安装器源码
└── experiments/probes/              不进入正式应用的历史验证程序

docs/
├── architecture/                   系统模块与数据流
├── requirements/                   用户行为与当前平台状态
├── implementation/                 需求到源码与函数
├── protocol/                       BLE、登录与设备协议依据
├── windows/                         Windows 工程记录与历史调研
├── macos/history/                  Mac 方案历史
├── releases/windows/               Windows 历史发行说明
└── media/{windows,macos}/           文档配图

tools/                               开发辅助工具，不参与正式运行
```

## 模块边界

| 模块 | 职责 | 主要入口 |
|---|---|---|
| macOS `CuktechCore` | 账号、设备模型、协议、加密、历史和采集算法 | `mac/Sources/CuktechCore/` |
| macOS `CuktechBle` | CoreBluetooth 扫描、GATT 连接、设备会话 | `BleScanner.scan`、`CBMibleLink.connect`、`DeviceSession` |
| macOS `CuktechTray` | 应用入口、菜单、多设备、面板、设置、图表和更新 | `CukControlApp`、`TrayController` |
| Windows NativeAOT | 托盘、面板、任务栏组件、安装、更新和设置界面 | `src/windows/apps/NativeAot/` |
| Windows `TrayCore` | 设备客户端、配置、多设备资料、计时与采集模型 | `src/windows/libraries/TrayCore/` |
| Windows 登录与协议 | 米家 QR 登录、BLE 认证和 MIoT 编解码 | `CuktechLogin`、`CuktechMible` |

`src/windows/apps/WinForms033/` 保留 0.3.3 旧外壳用于历史对照；当前 Windows 外壳是 `NativeAot/`。独立安装器位于 `src/windows/installers/Setup/`，由根目录 `build-setup.ps1` 构建。

## 数据流与本机存储

| 数据 | macOS | Windows NativeAOT |
|---|---|---|
| 设置与登录会话 | `~/Library/Application Support/CuktechTray/`，由 `AppSettings.load/save` 管理 | `Settings.FilePath`；exe 目录不可写时使用 `%LOCALAPPDATA%\CuktechTray\settings.json` |
| 日志 | `tray.log`，由 `LogFile` 写入 | exe 目录下 `logs/app.log`，由 `LogSink` 写入 |
| 实时功率历史 | `PowerHistory` 运行期保留 | `PowerHistory` 运行期保留 |
| 已结束采集 | 自动写入 `Captures/*.json`，启动后由 `PanelModel.loadCaptures` 恢复 | `DeviceClient.LastCapture` 仅保留在进程内；`CaptureWindow.ExportCsv` 将用户导出的 CSV 写入 exe 旁 `captures/`，目录不可写时写入“文档/CuktechTray” |

Windows 采集记录尚未形成可重启后浏览的本机档案；该差异在需求 `R-11` 中单列。

## 构建入口

- macOS：仓库根目录 `./script/build_and_run.sh`；应用装配与图标生成见 `mac/scripts/make-app.sh`、`mac/scripts/make-icon.swift`。
- Windows NativeAOT：仓库根目录 `build.ps1 -Aot`；独立安装器使用 `build-setup.ps1`。

根目录 `README.md` 与 `README.en.md` 面向使用者；本页、产品需求和函数映射是架构与实现的唯一对应链。
