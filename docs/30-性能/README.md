# macOS 性能记录

CukControl 0.3.1。按源码修订和进程号查找样本，窗口、设备负载与采样区间分别记录。

- [当前性能基线](当前性能基线.md)：最新本地 Release 与现有被动采样。
- [优化及对照记录](性能优化记录.md)：12 月 19–22 日的历史构建、长时运行、短时采样及关窗数据。
- [多版本运行原始 CSV](原始数据/runtime-performance-0.3.1.csv)
- [e9cb009 长时运行原始 CSV](原始数据/runtime-sample-e9cb009-2026-12-21.csv)

## 指标范围

CPU 为 `top`／`ps` 返回的进程 CPU；RSS 为 `ps` 常驻集；Physical Footprint 为 macOS `footprint` 工具的进程物理占用，按记录中原生单位保存；Peak Physical Footprint 为其进程峰值字段。各列独立采集，不将 RSS 当作总内存。CSV 中缺失字段保持空白。GPU 利用、渲染提交、能耗、温度及 BLE 采样频率没有记录时标为未知。
