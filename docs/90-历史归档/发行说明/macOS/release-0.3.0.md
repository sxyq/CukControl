# CukControl v0.3.0

历史发行说明；后续安装与源码记录不修改本历史版本。

**macOS 原生充电控制台 · 首次公开发行**

CukControl 是面向酷态科 10 号 Ultra 的第三方桌面充电管理工具。本版本完善 macOS 原生界面、核心功能和工程交付，供日常充电监测与设备管理使用。

![CukControl v0.3.0 正式版界面](../../../assets/screenshots/macos/CukControl-v0.3.0-mode.png)

## 主要功能

### macOS 原生界面

- SwiftUI 与 AppKit 界面，支持系统浅色与深色外观。
- 菜单栏监测与独立设备管理窗口。
- 三维设备模型与经典平面展示。
- 四模式选择器及矢量图标。
- 监测窗口支持四列与窄窗 2×2 布局。

### 设备监测与控制

- 监测四个端口的电压、电流、功率与总输出。
- 分别配对和管理多台设备。
- 控制端口供电，切换 AI、数码生态、单口和均衡模式。
- 修改屏幕、快充协议及定时关闭设置。
- 通过加密 BLE 连接读取设备状态。

### 实时曲线与历史报告

- 实时查看多端口功率曲线。
- 查看功率、电压、电流及累计输出统计。
- 将采集记录保存在本机，查看四口历史报告与采样明细。
- 导出 CSV；改进缺测数据、时间区间及共用计量状态的处理。

### 性能与稳定性

- 优化历史采样缓冲区、曲线数据构造与缓存失效。
- 优化区间统计、历史报告排序及 BLE 通知队列。
- 改进日志写入与轮转。
- 修复协议解析、数据统计和应用生命周期问题。

## 系统要求

| 项目 | 要求 |
|---|---|
| 操作系统 | macOS 26 及以上 |
| 处理器 | Apple Silicon 或 Intel |
| 设备 | 酷态科 10 号 Ultra AD1204U |
| 连接方式 | Bluetooth Low Energy |

## 下载与安装

下载 [DMG 完整安装包](https://github.com/sxyq/CukControl/releases/download/v0.3.0/CukControl-0.3.0-mac.dmg) 或 [ZIP 应用包](https://github.com/sxyq/CukControl/releases/download/v0.3.0/CukControl-0.3.0-mac.zip)，将 `CukControl.app` 移至「应用程序」。首次使用时按应用指引授予蓝牙权限并完成米家扫码配对。

发行包采用社区 ad-hoc 签名，未使用 Apple Developer ID 公证。

## 构建与验证

- macOS XCTest：107 项通过。
- Linux 核心测试：103 项通过。
- Universal arm64 与 x86_64 构建通过。
- 应用组装、签名验证、自测和 ZIP 打包通过。
- 已完成模拟设备环境下的界面运行验证；模拟读数不代表真实 BLE 控制验收。

[查看 GitHub Actions 构建记录](https://github.com/sxyq/CukControl/actions/runs/47891935299)

## 已知限制

- 不同设备固件支持的功能可能存在差异。
- 部分真实设备控制与连接场景仍需验证。
- 模拟设备界面运行不覆盖全部真实 BLE 场景。

## 致谢与许可证

感谢原项目 [Blank2007/cuktech-ultra-tray](https://github.com/Blank2007/cuktech-ultra-tray) 的作者和社区贡献者。本项目采用 MIT 许可证。

[项目主页](https://github.com/sxyq/CukControl) · [使用说明](https://github.com/sxyq/CukControl/tree/main/src/macos) · [问题反馈](https://github.com/sxyq/CukControl/issues)
