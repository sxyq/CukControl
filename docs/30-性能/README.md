# macOS 性能记录

版本 0.3.1；文档更新于 2026-12-22。最新安装样本对应生产源码提交 `3253972cb23539cf00e11a1f830435d78254e18f`，PID `27455`。窗口显示、模型状态与 BLE 状态在该短样本中未知；CSV 保留逐点数据及可得条件。

- [当前性能基线](当前性能基线.md)：最新本地 Release 与现有被动采样。
- [优化及对照记录](性能优化记录.md)：源码提交、实际变化、长时样本与未测指标。
- [本轮运行原始 CSV](原始数据/runtime-performance-0.3.1.csv)
- [较早长时运行原始 CSV](原始数据/runtime-sample-e9cb009-2026-12-21.csv)

## 指标范围

CPU 为 `top`／`ps` 返回的进程 CPU；RSS 为 `ps` 常驻集；Physical Footprint 为 macOS `footprint` 工具的进程物理占用，按记录中原生单位保存；Peak Physical Footprint 为其进程峰值字段。各列独立采集，不将 RSS 当作总内存。CSV 中缺失字段保持空白。GPU 利用、渲染提交、能耗、温度及 BLE 采样频率没有记录时标为未知。
