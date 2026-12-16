<p align="center"><b>简体中文</b> · <a href="README.en.md">English</a></p>

<h1 align="center"><img src="src/macos/Resources/AppIcon.png" alt="" width="52"> CukControl</h1>

<p align="center"><b>让每一瓦功率，都清晰可见。</b><br>
为酷态科 10 号 Ultra 屏幕版（AD1204U）打造的原生 macOS 控制台。</p>

<p align="center">
  <a href="https://github.com/sxyq/CukControl/releases/latest"><img src="https://img.shields.io/github/v/release/sxyq/CukControl?style=flat-square" alt="Latest release"></a>
  <img src="https://img.shields.io/badge/macOS-26%2B-43536b?style=flat-square" alt="macOS 26+">
  <img src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-43536b?style=flat-square" alt="Universal: Apple Silicon and Intel">
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-43536b?style=flat-square" alt="MIT license"></a>
</p>

<p align="center">
  <a href="https://github.com/sxyq/CukControl/releases/download/v0.3.0/CukControl-0.3.0-mac.dmg"><img src="https://img.shields.io/badge/Download%20for%20Mac-DMG-2169d4?style=for-the-badge&logo=apple&logoColor=white" alt="下载 macOS 版（DMG）"></a>
</p>

<p align="center"><a href="https://github.com/sxyq/CukControl/releases/download/v0.3.0/CukControl-0.3.0-mac.zip">ZIP 应用包</a> · <a href="https://github.com/sxyq/CukControl/releases/latest">最新版本</a> · <a href="docs/README.md">开发文档</a> · <a href="https://github.com/sxyq/CukControl/issues">问题反馈</a></p>

<p align="center"><sub>当前展示版本：v0.3.0 · 免费开源 · 独立第三方应用</sub></p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/assets/brand/hero-dark.svg">
    <img src="docs/assets/brand/hero-light.svg" alt="CukControl — Power, at your fingertips." width="920">
  </picture>
</p>

---

## 功能一览

| 实时监测 | 充电控制 | 采集与分析 |
| --- | --- | --- |
| 四口功率、电压、电流与设备状态；3D 实体与端口对应展示。 | 通过蓝牙控制端口供电、充电模式、屏幕与快充协议，支持本机定时关闭。 | 查看实时曲线、历史采集报告与逐秒读数，按需导出 CSV。 |

### 实时监测 · 每个端口一目了然

<p align="center"><img src="docs/assets/screenshots/macos/CukControl-v0.3.0-monitor-3d.png" alt="v0.3.0 实时监测：充电器 3D 模型与四口实时读数" width="620"></p>
<p align="center"><sub>真实 v0.3.0 界面截图 · C1、C2、C3、A 与设备读数</sub></p>

### 实时曲线 · 看见输出的每一次变化

<p align="center"><img src="docs/assets/screenshots/macos/CukControl-v0.3.0-live-chart.png" alt="v0.3.0 实时功率曲线" width="620"></p>
<p align="center"><sub>功率、电压、电流、Wh 与 mAh · 缺测区间不补造读数</sub></p>

### 充电模式 · 在 Mac 上管理输出策略

<p align="center"><img src="docs/assets/screenshots/macos/CukControl-v0.3.0-mode.png" alt="v0.3.0 充电模式界面局部截图" width="620"></p>
<p align="center"><sub>真实 v0.3.0 局部截图 · 可见 AI、数码生态、单口选项；不代表完整模式列表</sub></p>

另有经典平面呈现、多设备管理、菜单栏快捷操作、本机定时任务、历史采集与导出等功能。具体行为与限制见 [macOS 使用与功能说明](src/macos/README.md)。

> C3 与 A 共用功率计时显示为 C3+A，总功率只计算一次。

## 下载与安装

| 项目 | 要求 |
| --- | --- |
| 系统 | macOS 26 或更新版本 |
| 处理器 | Apple Silicon 或 Intel（Universal） |
| 充电器 | 酷态科 10 号 Ultra 屏幕版 AD1204U |
| 连接 | Bluetooth Low Energy |

1. 从 [Releases](https://github.com/sxyq/CukControl/releases/latest) 下载 DMG 或 ZIP。
2. 打开 DMG，将 `CukControl.app` 拖入「应用程序」；ZIP 解压后移动应用即可。
3. 打开 CukControl，按系统提示允许蓝牙权限。

> [!NOTE]
> 发行包采用社区 ad-hoc 签名，未经过 Apple Developer ID 公证；首次打开可能出现 macOS 安全提示。请确认下载来自本仓库的正式发行页面，并按系统提示处理。

## 首次配对

1. 给充电器通电，并在手机米家 App 中绑定。
2. 在 CukControl 打开「发现与配对」，选择「使用米家扫码配对」。
3. 在手机上登录并确认，再从列表中选择充电器。
4. 蓝牙认证完成后，监测窗口显示实时读数。

已有设备凭据时，可选择「手动输入凭据」，填写蓝牙地址和 24 位十六进制 TokenHex。首次扫码需要访问小米云；配对后的设备读数与控制通过本机蓝牙传输。

## 本机运行与隐私

实时历史按设备和端口分别记录轮询、推送及真实缺测事件；每端口最多保留 1,800 秒或 7,200 条事件，较早达到的上限先淘汰，曲线标出各端口当前实际跨度。实测零值保持连续，未更新端口不造缺测点。实时曲线只放在内存，不逐次写盘；采集结束后保存本机记录，用户导出时才生成 CSV。

实时曲线默认显示全部端口，点击 C1、C2、C3 或 A 后只显示对应曲线，点击「全部」恢复。监测、充电模式和设备预览在同一设备视图中连续变换布局，遵从 macOS「减少动态效果」设置。

应用数据保存在 `~/Library/Application Support/CuktechTray/`，包含设备配置、米家登录会话、日志和采集记录。账号密码由米家 App 处理；CukControl 不上传设备读数、设置或采集记录。首次扫码、更新检查及用户发起的下载会访问对应服务。

<details>
<summary>v0.3.0 历史本机运行快照（非性能承诺）</summary>

原 README 记录：macOS 27.2.1、arm64，应用已运行约 48 分钟；进程常驻内存约 27.1 MiB，采样瞬间 CPU 为 0.1%，已安装应用占用 7.2 MB。该数据是单次历史快照，不是本次改版重新测量的结果，也不代表不同设备、功能和场景的资源上限。

</details>

## 开发与文档

CukControl 使用 SwiftUI、AppKit、Swift Charts 和 CoreBluetooth。仓库仅维护 macOS 工程，业务、蓝牙和界面模块分离。

| 文档入口 | 内容 |
| --- | --- |
| [macOS 源码与使用说明](src/macos/README.md) | 开发、运行与详细功能 |
| [系统架构](docs/00-总览/工程架构.md) | 工程分层、模块关系与目录 |
| [产品需求](docs/10-需求/产品需求索引.md) | 需求与验收条件 |
| [需求与源码映射](docs/20-源码实现/需求与源码映射.md) | 功能至实现的追溯关系 |
| [源码与函数导航](docs/20-源码实现/macOS/README.md) | 逐文件、逐类型和实现体技术说明 |
| [文档索引](docs/README.md) | 完整工程资料 |

<details>
<summary>从源码构建与测试</summary>

在仓库根目录运行（脚本会构建、安装并运行应用）：

```sh
./scripts/macos/build_and_run.sh
```

运行 SwiftPM 测试：

```sh
swift test --package-path src/macos
```

工程模块：`src/macos/Sources/CuktechCore/`（账户、协议与采集）、`CuktechBle/`（蓝牙会话）、`CuktechTray/`（应用与界面）；资源在 `src/macos/Resources/`，构建脚本在 `scripts/macos/`，测试在 `src/macos/Tests/`。

</details>

## 上游与致谢

CukControl 的代码起点是 [Blank2007/cuktech-ultra-tray](https://github.com/Blank2007/cuktech-ultra-tray)，其 MIT 授权及来源记录见 [NOTICE](NOTICE)。该项目是充电器 BLE 控制工具的上游；本仓库沿用其项目来源并发展为原生 macOS 应用。当前仓库只包含 CukControl 的 macOS 工程，不包含上游的 Windows 源码或 Windows 构建产物。

下列项目用于协议研究或界面交互参考，代码不作为本仓库源码分发；具体归属见 [NOTICE](NOTICE)：

- [kairui1108/cuktech-ble-ha](https://github.com/kairui1108/cuktech-ble-ha)：将酷态科充电器接入 Home Assistant 的 BLE 集成，作为设备协议与控制行为的参考。
- [kairui1108/cuktech-ble-esp32](https://github.com/kairui1108/cuktech-ble-esp32)：通过 ESP32 桥接充电器与 Home Assistant，作为 BLE 桥接方案的参考。
- [a1287448852/CuktechMac10Ultra](https://github.com/a1287448852/CuktechMac10Ultra)：原生 macOS 菜单栏应用，界面组织与应用生命周期设计参考。
- [rytilahti/python-miio](https://github.com/rytilahti/python-miio)：小米智能设备 Python 库与命令行工具，协议调研时参考其 MIoT 资料。
- [iStat Menus](https://bjango.com/mac/istatmenus/) 与 [Stats](https://github.com/exelban/stats)：菜单栏信息密度和交互方式的界面参考，不是 CukControl 的代码上游。


## 许可证

采用 [MIT 许可证](LICENSE)。本项目是独立第三方应用，与酷态科、小米及相关品牌方无隶属关系。完整来源和授权记录见 [NOTICE](NOTICE)。
