<p align="center"><b>简体中文</b> · <a href="README.en.md">English</a></p>

<h1 align="center"><img src="src/macos/Resources/AppIcon.png" alt="" width="52"> CukControl</h1>

CukControl 是为酷态科 10 号 Ultra 屏幕版（AD1204U）开发的个人用原生 macOS 工具。

## 功能

- 菜单栏快看整机功率，设备控制台显示各口电压、电流、输出功率、采样时间和可用的协商协议。
- 侧栏默认收起。悬停在窗口左上角的侧栏按钮上可临时查看历史与设置，点击固定，再点收起。
- 「输出趋势」标题行汇总所选时段的四口峰值、带载平均功率和输出能量。曲线支持功率、电压、电流、综合、Wh 和 mAh，C3+A 共用读数只计一次。
- 手动采集四口，或开启自动充电摘要。历史记录支持按设备和端口筛选、跨次对比及 CSV 导出。
- 通过蓝牙控制端口供电、充电模式及设备设置。可在 Mac 上为每台设备设置端口别名和条件通知。
- 经典平面按需加载三维模型。拖动可旋转模型，双击复位，点击插脚收放，轻点触摸键翻页，长按旋转屏幕。这些操作只改变预览。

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

插脚槽及铰链的部分尺寸为估算值，部分原厂屏幕页缺少精确图样。蓝牙读数取决于固件。当前协议未提供温度，预览中已隐藏温控页。

## 来源与致谢

[MIT 许可证](LICENSE)。项目代码源自 [Blank2007/cuktech-ultra-tray](https://github.com/Blank2007/cuktech-ultra-tray)，完整来源与许可见 [NOTICE](NOTICE)。本项目与酷态科、小米及其关联品牌无隶属关系。
