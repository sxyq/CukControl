# CukControl macOS 0.3.1

历史发布说明。历史发行源码标签为 `macos-v0.3.1`；后续本地 `main` 与安装版本记录见[当前工程运行记录](../../../20-源码实现/macOS/工程与测试.md)。

当前版本 0.3.1，更新于 2026-12-19。源码标签为 `macos-v0.3.1`，应用 Info.plist 的 `CukControlSourceRevision` 保存对应完整提交号。既有 v0.3.0 发行和本地旧 v0.3.1 标签保留。

## 更新内容

- 依据 GB 1002—2024 图 1 更新折叠插脚标称间距、宽度与方向，保留真实开孔、槽底、槽壁与铰轴的独立结构。
- 监测、充电模式和展开预览共用三维实例，模型与周围端口、详情、曲线通过同一进度连续过渡。
- Metal 静态按需绘制，屏幕纹理复用当前页面目标，窗口关闭时解除界面及图形资源引用。
- 综合曲线按功率、电压、电流分别缓存纵轴，保留原有指标、端口筛选与历史采样。
- 更新中英文 README、源码导航、真实运行截图及短时性能记录，整理历史临时工作树与过期发行包。

## 构建与实机记录

macOS 27.2.1、Apple M5、Swift 6.4.2，SwiftPM 单作业／单编译线程 Universal Release 编译报告耗时 79.27 秒，完整任务耗时 85.83 秒，退出码 0。arm64+x86_64 应用签名身份为 `FrsetDev`，`codesign --verify --deep --strict` 通过。安装路径为 `/Applications/CukControl.app`，Apple Developer ID 公证状态为未公证。

连接 CUKTECH 10 Ultra 固件 `2.1.2_0079`，已观察四口读数、实时概览、三个页面、实体旋转、插脚开合及综合曲线。窗口关闭与重新打开期间进程和 BLE 会话保持运行。

同一 Universal 进程的短时被动采样如下，CPU 各组为 31 个有效区间。

| 状态 | 观测跨度 | CPU 平均／P95／峰值 | RSS | Physical Footprint／进程峰值 |
| --- | --- | --- | --- | --- |
| 窗口关闭 | 35 秒 | 0.64%／1.1%／1.2% | 12.66–17.86 MiB | 264 MB／410 MB |
| 重开监测窗口后静置 | 34 秒 | 4.09%／6.2%／7.1% | 52.36–56.17 MiB | 334–343 MB／469 MB |

RSS 由 `ps` 取得，Physical Footprint 沿用 `footprint` 的 MB 单位。完整原始数据、线程与资源归属记录见[工程与运行记录](../../../20-源码实现/macOS/工程与测试.md)。

## 实际限制与待验收项目

- 槽位、轴位、包胶分界与局部曲率属于模型估算，尚无实物量测。
- 动画快速反向的连续视觉效果、插脚细部和最终交互体验待用户验收。
- 本轮 BLE 观察包含已连接会话及实时读数，带载三指标范围和真实供电控制仍沿用既有实机记录。
- x86_64 切片已构建，Intel 真机运行未知。
- GPU／Metal 帧数、能耗及后台唤醒数未知，关闭状态的部分图形分配仍待驱动归因。
- 原厂其他屏幕页面的精确视觉资料仍有缺项，现有虚拟页面不标称 1∶1 复刻。

## 下载

- [正式 Release](https://github.com/sxyq/CukControl/releases/tag/macos-v0.3.1)
- [DMG](https://github.com/sxyq/CukControl/releases/download/macos-v0.3.1/CukControl-0.3.1-mac.dmg)
- [ZIP](https://github.com/sxyq/CukControl/releases/download/macos-v0.3.1/CukControl-0.3.1-mac.zip)
- [SHA-256](https://github.com/sxyq/CukControl/releases/download/macos-v0.3.1/CukControl-0.3.1-mac.sha256)
