<p align="center"><b>简体中文</b> · <a href="README.en.md">English</a></p>

<h1 align="center"><img src="src/macos/Resources/AppIcon.png" alt="" width="52"> CukControl</h1>

<p align="center"><b>让每一瓦功率，都清晰可见。</b><br>
为酷态科 10 号 Ultra 屏幕版（AD1204U）打造的原生 macOS 工具。</p>

<p align="center">
  <a href="https://github.com/sxyq/CukControl/releases/tag/macos-v0.3.1">历史版本 macOS v0.3.1</a> ·
  <a href="docs/README.md">工程文档</a> ·
  <a href="LICENSE">MIT 许可证</a>
</p>

历史发行下载： [DMG](https://github.com/sxyq/CukControl/releases/download/macos-v0.3.1/CukControl-0.3.1-mac.dmg) · [ZIP](https://github.com/sxyq/CukControl/releases/download/macos-v0.3.1/CukControl-0.3.1-mac.zip) · [macOS v0.3.1](https://github.com/sxyq/CukControl/releases/tag/macos-v0.3.1)

## 功能

- 查看四个 USB 端口的实时功率、电压、电流及连接状态。
- 使用 3D 充电器模型查看端口位置，拖动旋转，双击复位，操作真实插脚与屏幕触摸键。
- 通过 BLE 管理端口供电、充电模式和设备设置；支持实时曲线、输出统计及历史采集。
- 原生 macOS 窗口和标题栏，监测视图、充电模式及展开预览共用模型并连续过渡。
- 曲线支持功率、电压、电流、Wh、mAh 和三个独立纵轴的综合模式；C3+A 共用计量只计算一次。

## 实机界面

以下为仓库保留的 macOS 实际运行截图，拍摄于历史 Release 0.3.1。当前安装应用对应源码提交 `3253972cb23539cf00e11a1f830435d78254e18f`；本轮未制作新截图。

<p align="center"><img src="docs/assets/screenshots/macos/CukControl-2026-12-19-v0.3.1-monitor.png" alt="CukControl 实际监测窗口" width="620"></p>

<p align="center"><img src="docs/assets/screenshots/macos/CukControl-2026-12-19-v0.3.1-mode.png" alt="CukControl 实际充电模式页" width="620"></p>

<p align="center"><img src="docs/assets/screenshots/macos/CukControl-2026-12-19-v0.3.1-preview.png" alt="CukControl 实际三维预览页" width="620"></p>

## 当前状态与限制

当前应用版本保持 0.3.1；`macos-v0.3.1` 是历史发布标签，不代表当前 `main` 工作树或当前安装源码。当前 `main` 保留生产源码提交 `3253972cb23539cf00e11a1f830435d78254e18f` 及后续文档和索引记录；安装二进制对应该生产提交。0.3.1 DMG、ZIP 与签名信息见[历史发行说明](docs/90-历史归档/发行说明/macOS/release-0.3.1.md)。本机当前实际安装版本、源码提交、签名、BLE 与进程见[构建运行记录](docs/20-源码实现/macOS/工程与测试.md)。

插脚槽及铰链的部分尺寸是模型估算；当前运行版的画面、视觉比例、快速反向交互及设备实物吻合度待用户验收。原厂某些屏幕页的精确图样资料未取得。BLE 功能受设备固件及已确认协议字段限制；温控状态仅按协议实际读数显示。历史运行样本的 CPU、RSS 与 Physical Footprint 条件不同，不用于宣称跨版本性能提升。

2026-12-22 本机 macOS 27.3、Apple Silicon 10 核／16 GiB 上，对 `3253972` 安装版作 60 秒被动取样：6 个有效 CPU 区间均值 1.78%、P95／峰值 2.1%；线程观察值 5–7。随后 RSS 单点 33,619,968 字节，Physical Footprint 单点 31,425,520 字节、采样峰值 37,159,872 字节；启动日志记录 BLE 认证成功、固件 `2.1.2_0079`。采样期间窗口显示、模型活动、GPU、能耗和温度未知。详情见[性能记录](docs/30-性能/README.md)。

## 本地构建

需要 macOS 26 或更新版本、Swift 6.4 工具链及 Apple Silicon 或 Intel Mac。在仓库根目录执行：

```sh
bash scripts/macos/build_and_run.sh --verify --universal
```

脚本构建 Universal Release、签名校验、安装至 `/Applications/CukControl.app` 并启动。详细工程说明见[开发维护文档](docs/40-开发维护/README.md)。

## 文档

- [完整文档目录](docs/README.md)
- [系统架构](docs/00-总览/工程架构.md)
- [产品需求索引](docs/10-需求/产品需求索引.md)
- [需求与源码映射](docs/20-源码实现/需求与源码映射.md)
- [源码及函数导航](docs/20-源码实现/macOS/README.md)
- [当前插脚、3D 过渡与性能任务](docs/20-源码实现/macOS/当前任务.md)
- [性能记录](docs/30-性能/README.md)
- [协议与控制资料](docs/20-源码实现/协议/)

## 来源与致谢

项目代码源自 [Blank2007/cuktech-ultra-tray](https://github.com/Blank2007/cuktech-ultra-tray)，完整来源与许可见 [NOTICE](NOTICE)。本项目与酷态科、小米及其关联品牌无隶属关系。
