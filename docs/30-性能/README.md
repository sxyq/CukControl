# macOS 性能记录

CukControl 0.3.1。按源码修订和进程号查找样本，窗口、设备负载与采样区间分别记录。

- [当前性能基线](当前性能基线.md)：最新本地 Release 与现有被动采样。
- [38d3e24 被动采样原始 CSV](原始数据/runtime-sample-38d3e24-2026-12-23.csv)：2026-12-23，UTC+08:00，PID 19226，含累计 CPU 秒数。
- [优化及对照记录](性能优化记录.md)：12 月 19–22 日的历史构建、长时运行、短时采样及关窗数据。
- [多版本运行原始 CSV](原始数据/runtime-performance-0.3.1.csv)
- [e9cb009 长时运行原始 CSV](原始数据/runtime-sample-e9cb009-2026-12-21.csv)

## 指标范围

12 月 23 日样本按累计 CPU 时间差计算占用，内存以字节记录。历史样本的 CPU 来自 `top`／`ps`，RSS 来自 `ps`，物理占用来自 macOS `footprint`，保留原生单位。RSS、Physical Footprint 和进程生命周期峰值分列，缺失字段留空。未记录的 GPU 利用、渲染提交、能耗、温度及 BLE 采样频率标为未知。
