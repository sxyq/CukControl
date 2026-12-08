# `CaptureTraceView.swift`

源码：`src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift`

## 数据与报告语义
本文件含单口 CaptureTraceView、四口 CapturePortReportView，以及私有指标和缺测区间类型。单口 init 读取 CaptureAccumulator.samples 与 cumulativeOutput()；二者均只覆盖保留数组。曲线横轴是 CaptureSample.t（相对首样本的秒数），悬停取最近真实样本；相邻样本间隔超过 1.5 秒时画灰带并断段，积分返回 nil 的区间也增加 segment。空载点保留，实测空载区间计入 observedSeconds，但不增加输出 Wh、mAh 与 effectiveSeconds。
四口报告的 window 为 selectedRecord.startedAt...endedAt。CaptureReportPort.build 按设备地址、端口与时间重叠挑选记录，所选记录优先，其他记录排序并去重重叠时段；积分区间裁切到报告时窗，缺测分段，累计值在报告点间携带。完整单记录落入完整查询区间时 totals 可用 CaptureAccumulator 全程累计字段；局部范围以保留样本重算。样本截断后的区间显示未保留时长，不从曲线样本反推统计。详情表和单记录 CSV 同样只含保留样本。
单位：W 功率、V 电压、A 电流、Wh 输出能量、mAh 输出电量；mAh 按 A·s/3.6 换算，不表示电池侧容量。完整全程累计数值与最多 7200 个保留样本属于不同统计范围。
## 逐项实现记录

## 类型
- [TraceGap](TraceGap/README.md)
- [CapturePortReportView](CapturePortReportView/README.md)
- [CaptureTraceView](CaptureTraceView/README.md)
- [CaptureMetric](CaptureMetric/README.md)
