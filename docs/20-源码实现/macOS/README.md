# macOS 源码实现

本目录逐文件说明 `src/macos/Sources/` 中 41 个产品 Swift 文件：Core 18 个、BLE 3 个、Tray 20 个；并覆盖 `scripts/macos/make-icon.swift` 的实现体。符号与实现体数量由当前 Swift 源码解析生成，版本见[符号清单](../../00-总览/数据表/macOS-符号清单.csv)。

## 模块文档

- [CuktechCore](CuktechCore/README.md)：账号、设备模型、协议、密码学、历史采集及日志。
- [CuktechBle](CuktechBle/README.md)：扫描、CoreBluetooth 连接与认证会话。
- [CuktechTray](CuktechTray/README.md)：应用入口、设备管理、监测面板、曲线、采集报告和设置。
- [工程与测试](工程与测试.md)：SwiftPM、11 个测试文件、资源及构建发行脚本。
- [需求与源码映射](../需求与源码映射.md)：R-01 至 R-17 的正式入口。

每个源码文件有独立 Markdown 页面；页面内按类型、属性和实现体展开。函数级身份和文档锚点见[函数技术说明索引](../../00-总览/数据表/函数技术说明索引.csv)。

## 一致性索引

- [源码与文档映射](../../00-总览/数据表/源码与文档映射.csv)
- [macOS 符号清单](../../00-总览/数据表/macOS-符号清单.csv)
- [函数技术说明索引](../../00-总览/数据表/函数技术说明索引.csv)
- [需求与实现映射](../../00-总览/数据表/需求与实现映射.csv)
- [验证与待办台账](../../00-总览/数据表/验证与待办台账.csv)

索引由 [function_index.py](../../../tools/indexing/function_index.py) 更新；`--check` 核对源码覆盖、函数锚点与本地 Markdown 链接。调用 ID 仅收录同文件同类型的唯一名称调用或明确类型限定调用；框架回调及动态路径在源码页说明。源码修订取最近修改索引源码、测试或脚本的 Git 提交；这些路径存在工作树改动时标为 `+working-tree`。
