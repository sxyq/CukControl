# ChartDownsampler

当前版本 0.3.1，对应源码标签 `macos-v0.3.1`，更新于 2026-12-19。

源码位于 `src/macos/Sources/CuktechCore/History/ChartDownsampler.swift`，调用方为 `PowerChartView.plot`。实现保留 M4 的桶首、桶尾、最小值与最大值。

| 入口及行号 | 当前行为 |
| --- | --- |
| `downsample`，11–56 | 先确认输入顺序，必要时排序；桶数为 `floor(plotWidth / 2)`，每连续段独立处理，短段保留原读数；最后排序并去重 |
| `uniqueByTime`，58–74 | 仅在时间、端口和 segment 均相同时合并，保留较大数值，相同数值保留较新 sequence |
| `isOrdered`，76–82 | 线性确认时间、端口、连续段、序列的排列 |
| `ordered`，84–89 | 给出上述稳定比较顺序 |

当前参数使用绘图区逻辑点宽度，每两个逻辑点一个桶。Retina 物理像素转换没有单独接入。隐藏端口在调用方跳过显示抽稀，历史采样继续保留。

Release 编译已通过。密集带载数据的抽稀耗时与峰谷视觉效果尚无本轮实测，相关运行记录见[工程与运行记录](../../../../../40-开发维护/工程运行记录.md)。
