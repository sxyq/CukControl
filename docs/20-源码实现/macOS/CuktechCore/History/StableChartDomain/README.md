# StableChartDomain

当前版本 0.3.1，对应源码标签 `macos-v0.3.1`，更新于 2026-12-19。

源码位于 `src/macos/Sources/CuktechCore/History/StableChartDomain.swift`。此类型计算候选纵轴，稳定计时由 `PanelModel.chartAxis` 维护。

| 入口及行号 | 当前行为 |
| --- | --- |
| `init(values:minimumRange:)`，8–18 | 接收有限且非负数值，计算真实最小值和最大值 |
| `init(tracks:ports:window:minimumRange:reading:)`，20–37 | 仅扫描所选端口和时间窗口，单端口优先采用正值下界 |
| 私有初始化，39–68 | 使用数据跨度、中心值的 6% 和最小跨度三者最大值，添加 12% 留白并取整 |
| `niceStep`，70–73 | 采用 1、2、2.5、5、10 乘以十进数量级 |

`PanelView.swift` 的 `chartAxis` 从 210 行开始，按 `LiveMetric` 分别保存功率、电压、电流状态。新范围超出现有边界立即采用，收缩跨度须达到现范围的 80% 以内并稳定 8 秒。普通刷新保留已经开始的收缩计时。

Release 编译及综合模式三个绘图区已观察。带载高低功率切换的最终刻度行为待用户验收，原始运行记录见[工程与运行记录](../../../../../40-开发维护/工程运行记录.md)。
