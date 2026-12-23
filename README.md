<p align="center"><b>简体中文</b> · <a href="README.en.md">English</a></p>

<h1 align="center"><img src="src/macos/Resources/AppIcon.png" alt="" width="52"> CukControl</h1>

CukControl 是为酷态科 10 号 Ultra 屏幕版（AD1204U）开发的个人用原生 macOS 工具。

## 功能

- 查看四个 USB 端口的实时功率、电压、电流及连接状态。
- 使用 3D 充电器模型查看端口位置，拖动旋转，双击复位，操作真实插脚与屏幕触摸键。
- 通过 BLE 管理端口供电、充电模式和设备设置；支持实时曲线、输出统计及历史采集。
- 原生 macOS 窗口和标题栏，监测视图、充电模式及展开预览共用模型并连续过渡。
- 曲线支持功率、电压、电流、Wh、mAh 和三个独立纵轴的综合模式；C3+A 共用计量只计算一次。

## 实机界面

监测、充电模式与三维预览，摄于 macOS 0.3.1 历史发行版。

<p align="center"><img src="docs/assets/screenshots/macos/CukControl-2026-12-19-v0.3.1-monitor.png" alt="CukControl 实际监测窗口" width="620"></p>

<p align="center"><img src="docs/assets/screenshots/macos/CukControl-2026-12-19-v0.3.1-mode.png" alt="CukControl 实际充电模式页" width="620"></p>

<p align="center"><img src="docs/assets/screenshots/macos/CukControl-2026-12-19-v0.3.1-preview.png" alt="CukControl 实际三维预览页" width="620"></p>

## 本地构建和安装

需要 macOS 26 或更新版本、Swift 6.4 工具链及 Apple Silicon 或 Intel Mac。在仓库根目录执行：

```sh
bash scripts/macos/build_and_run.sh --verify --universal
```

脚本构建 Universal Release、签名校验、安装至 `/Applications/CukControl.app` 并启动。详细工程说明见[开发维护文档](docs/40-开发维护/README.md)。

## 文档

[完整文档目录](docs/README.md)：需求、源码、待办、性能与维护记录。

历史发行下载： [DMG](https://github.com/sxyq/CukControl/releases/download/macos-v0.3.1/CukControl-0.3.1-mac.dmg) · [ZIP](https://github.com/sxyq/CukControl/releases/download/macos-v0.3.1/CukControl-0.3.1-mac.zip) · [macOS v0.3.1](https://github.com/sxyq/CukControl/releases/tag/macos-v0.3.1)

## 已知限制

插脚槽及铰链的部分尺寸是模型估算；当前运行版的画面、视觉比例、快速反向交互及设备实物吻合度待用户验收。原厂某些屏幕页的精确图样资料未取得。BLE 功能受设备固件及已确认协议字段限制；温控状态仅按协议实际读数显示。

## 来源与致谢

[MIT 许可证](LICENSE)。项目代码源自 [Blank2007/cuktech-ultra-tray](https://github.com/Blank2007/cuktech-ultra-tray)，完整来源与许可见 [NOTICE](NOTICE)。本项目与酷态科、小米及其关联品牌无隶属关系。
