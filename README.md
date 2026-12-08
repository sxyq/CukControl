<p align="center"><b>简体中文</b> · <a href="README.en.md">English</a></p>

# CukControl

CukControl 是面向酷态科 10 号 Ultra 屏幕版 AD1204U 的原生 macOS 应用。监测主页把充电器三维模型与 C1、C2、C3、A 的实时读数对应显示；需要看数据走势时，可切换到功率、电压、电流和累计电量曲线。

<p align="center">
  <img src="https://img.shields.io/badge/macOS-26%2B-000000.svg" alt="macOS 26+">
  <img src="https://img.shields.io/badge/Swift-5.9-orange.svg" alt="Swift 5.9">
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="MIT License"></a>
  <a href="https://github.com/sxyq/CukControl/releases/latest"><img src="https://img.shields.io/github/v/release/sxyq/CukControl" alt="Latest release"></a>
</p>

<p align="center">
  <img src="docs/assets/screenshots/macos/CukControl-v0.3.0-monitor-3d.png" alt="CukControl macOS 实时监测主页" width="520">
</p>

## 实时曲线

<p align="center">
  <img src="docs/assets/screenshots/macos/CukControl-v0.3.0-live-chart.png" alt="CukControl 实时功率曲线" width="620">
</p>

## 资源开销与本机存储

- 实时历史最多保留 1,800 次设备快照；按每秒一次采样计算，约为 30 分钟。曲线数据只放在内存中，不逐次写盘。
- 一次本机运行快照：macOS 27.2.1、arm64，CukControl 0.3.0 已运行约 48 分钟；进程常驻内存约 27.1 MiB，采样瞬间 CPU 为 0.1%，已安装 `.app` 占用 7.2 MB。
- 采集结束后才将记录保存为本机 JSON；用户导出时才生成 CSV。

## 其他功能

通过 BLE 配对和管理多台充电器，查看四口电压、电流和功率，控制端口供电及充电模式；设置屏幕、快充协议和定时关闭，并查看采集报告与逐秒读数。

C3 与 A 共用功率计时显示为 C3+A，总功率只计算一次。

## 系统与设备

| 项目 | 要求 |
| --- | --- |
| 系统 | macOS 26 或更新版本 |
| 处理器 | Apple Silicon 或 Intel |
| 充电器 | 酷态科 10 号 Ultra 屏幕版 AD1204U |
| 连接 | Bluetooth Low Energy |

## 下载与安装

v0.3.0 提供支持 Apple Silicon 与 Intel 的 Universal 应用包：

- [DMG 安装包](https://github.com/sxyq/CukControl/releases/download/v0.3.0/CukControl-0.3.0-mac.dmg)
- [ZIP 应用包](https://github.com/sxyq/CukControl/releases/download/v0.3.0/CukControl-0.3.0-mac.zip)

打开 DMG，将 `CukControl.app` 拖入「应用程序」。发行包采用社区 ad-hoc 签名，未经过 Apple Developer ID 公证。

## 首次配对

1. 给充电器通电，并在手机米家 App 中绑定。
2. 打开 CukControl 的「发现与配对」，允许 macOS 使用蓝牙。
3. 选择「使用米家扫码配对」，在手机上登录并确认，再从列表中选择充电器。
4. 蓝牙认证完成后，监测窗口开始显示读数。

已有设备凭据时，可选择「手动输入凭据」，填写蓝牙地址和 24 位十六进制 TokenHex。首次扫码需要访问小米云；配对后的设备读数与控制通过本机蓝牙传输。

## 本机数据与隐私

应用数据保存在 `~/Library/Application Support/CuktechTray/`。设备配置、米家登录会话、日志及已结束的采集记录存放于本机；采集记录以 JSON 保存，CSV 由用户选择位置导出。实时曲线数据只保留在运行期间的内存中。

账号密码由米家 App 处理。CukControl 不上传设备读数、设置或采集记录。首次扫码、检查更新及用户发起的下载会访问对应服务。

## 项目结构

仓库只保留 CukControl 的 macOS 源码、应用资源、构建脚本和项目文档。

| 目录 | 内容 |
| --- | --- |
| `src/macos/Sources/CuktechCore/` | 米家账户、MIoT 协议、加密、设备模型和采集数据 |
| `src/macos/Sources/CuktechBle/` | CoreBluetooth 扫描、连接与设备会话 |
| `src/macos/Sources/CuktechTray/` | 菜单栏应用、配对向导、监测窗口、设置和采集报告 |
| `src/macos/Resources/` | 应用图标、设备模型资源和应用配置 |
| `src/macos/Tests/` | SwiftPM 单元测试 |
| `scripts/macos/` | 本机运行、Universal 构建、应用组装与打包脚本 |
| `docs/` | 架构、需求、源码映射、设备协议与发行说明 |

代码由三部分组成：`CuktechCore` 处理账户、协议和采集逻辑；`CuktechBle` 将 CoreBluetooth 连接接入设备会话；`CuktechTray` 提供 macOS 窗口、菜单栏与界面。应用使用 SwiftUI、AppKit、Swift Charts 和 CoreBluetooth。

## 上游与参考项目

CukControl 的代码起点是 [Blank2007/cuktech-ultra-tray](https://github.com/Blank2007/cuktech-ultra-tray)，其 MIT 授权及来源记录见 [NOTICE](NOTICE)。该项目是充电器 BLE 控制工具的上游；本仓库沿用其项目来源并发展为原生 macOS 应用。当前仓库只包含 CukControl 的 macOS 工程，不包含上游的 Windows 源码或 Windows 构建产物。

下列项目用于协议研究或界面交互参考，代码不作为本仓库源码分发；具体归属见 [NOTICE](NOTICE)：

- [kairui1108/cuktech-ble-ha](https://github.com/kairui1108/cuktech-ble-ha)：将酷态科充电器接入 Home Assistant 的 BLE 集成，作为设备协议与控制行为的参考。
- [kairui1108/cuktech-ble-esp32](https://github.com/kairui1108/cuktech-ble-esp32)：通过 ESP32 桥接充电器与 Home Assistant，作为 BLE 桥接方案的参考。
- [a1287448852/CuktechMac10Ultra](https://github.com/a1287448852/CuktechMac10Ultra)：原生 macOS 菜单栏应用，界面组织与应用生命周期设计参考。
- [rytilahti/python-miio](https://github.com/rytilahti/python-miio)：小米智能设备 Python 库与命令行工具，协议调研时参考其 MIoT 资料。
- [iStat Menus](https://bjango.com/mac/istatmenus/) 与 [Stats](https://github.com/exelban/stats)：菜单栏信息密度和交互方式的界面参考，不是 CukControl 的代码上游。

## 从源码构建

在仓库根目录运行：

```sh
./scripts/macos/build_and_run.sh
```

运行 SwiftPM 测试：

```sh
swift test --package-path src/macos
```

更多项目说明见 [macOS 源码介绍](src/macos/README.md)、[系统架构](docs/00-总览/工程架构.md)、[产品需求](docs/10-需求/产品需求索引.md)、[需求与源码映射](docs/20-源码实现/需求与源码映射.md) 和 [文档索引](docs/README.md)。

## 许可证

CukControl 采用 [MIT 许可证](LICENSE)。本项目是独立的第三方应用，与酷态科、小米及相关品牌方无隶属关系。
