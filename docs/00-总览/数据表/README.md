# 工程索引表

本目录保存当前源码与需求的六张表。符号清单、源码—文档映射、需求映射和函数台账由仓库根目录的 `tools/indexing/function_index.py` 生成；验证表只记录实际执行结果。

| 表 | 内容 |
|---|---|
| [macOS-符号清单.csv](macOS-符号清单.csv) | 当前 Swift 类型、函数、方法、属性、闭包及代码位置 |
| [Windows-符号清单.csv](Windows-符号清单.csv) | 当前 Windows NativeAOT、库、平台适配与安装器符号 |
| [函数审阅台账.csv](函数审阅台账.csv) | 当前源码实现体与审阅状态；新生成项目默认为 `NOT_REVIEWED` |
| [需求与实现映射.csv](需求与实现映射.csv) | R-01 至 R-17 与当前源码符号的对应 |
| [源码与文档映射.csv](源码与文档映射.csv) | 正式源码模块、架构文档、构建入口和现有测试入口 |
| [验证与待办台账.csv](验证与待办台账.csv) | 当前实际运行过的工具与结果，由维护者按结果更新 |

从仓库根目录首次初始化 CodeGraph，再同步源码并生成表：

```sh
codegraph init -y .
codegraph sync .
python3 tools/indexing/function_index.py
```

索引回归命令为 `python3 -m unittest discover -s tools/indexing/tests -p 'test_*.py'`；本地 Markdown 链接检查命令为 `python3 tools/indexing/function_index.py --check-links`。

历史快照不作为当前表格输入；原有 [2026-12-05 macOS 符号快照](../../90-历史归档/索引/macos-function-index-2026-12-05.csv)仅供追溯。
