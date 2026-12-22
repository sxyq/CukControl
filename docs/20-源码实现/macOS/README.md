# macOS 源码实现

应用版本 0.3.1；本目录映射仓库 `main` 当前源码，更新时间 2026-12-22。Dashboard 入口见[面板源码说明](CuktechTray/Dashboard/README.md)，当前安装和运行状态见[工程与发行记录](工程与测试.md)。

本目录逐文件说明 `src/macos/Sources/` 中 46 个产品 Swift 文件：Core 20 个、BLE 3 个、Tray 23 个；并覆盖 `scripts/macos/make-icon.swift`。当前行号见 Swift 源码及下方索引表。

## 模块文档

- [CuktechCore](CuktechCore/README.md)：账号、设备模型、协议、密码学、历史采集及日志。
- [CuktechBle](CuktechBle/README.md)：扫描、CoreBluetooth 连接与认证会话。
- [CuktechTray](CuktechTray/README.md)：应用入口、设备管理、监测面板、曲线、采集报告和设置。
- [工程与测试](工程与测试.md)：SwiftPM、既有测试源码、资源、构建与发行脚本。
- [需求与源码映射](../需求与源码映射.md)：R-01 至 R-17 的正式入口。
- [当前任务](当前任务.md)：当前源码实现与用户验收状态。

46 个产品源码文件均有导航页，类型与主要实现体沿原目录维护。本次源码实现体数量与具体行号以刷新后的索引 CSV 为准；完整身份、调用关系、文档锚点见[函数技术说明索引](../../00-总览/数据表/函数技术说明索引.csv)。

## 一致性索引

- [源码与文档映射](../../00-总览/数据表/源码与文档映射.csv)
- [macOS 符号清单](../../00-总览/数据表/macOS-符号清单.csv)
- [函数技术说明索引](../../00-总览/数据表/函数技术说明索引.csv)
- [需求与实现映射](../../00-总览/数据表/需求与实现映射.csv)
- [验证与待办台账](../../00-总览/数据表/验证与待办台账.csv)

索引由 [function_index.py](../../../tools/indexing/function_index.py) 生成；`--check-links` 会列出 Markdown 相对链接中缺少的目标。本轮表格源码修订标为 `+working-tree`，因为安装源码尚有未提交差异。框架回调及动态调用在源码页说明。
