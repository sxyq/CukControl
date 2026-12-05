# 权威资料索引

项目源码资料必须显式读取 main 或实际整改分支；本交接分支可能继承旧源码。链接以 main 为导航，严谨引用时用实际读取的完整 commit SHA。

| 资料 | 路径 | 用途 |
|---|---|---|
| 项目约束 | [AGENTS.md](https://github.com/sxyq/CukControl/blob/main/AGENTS.md) | 正式边界、存储、来源与构建 |
| 产品需求 | [product-requirements.md](https://github.com/sxyq/CukControl/blob/main/docs/requirements/product-requirements.md) | R-01~R-17 |
| 系统架构 | [system-overview.md](https://github.com/sxyq/CukControl/blob/main/docs/architecture/system-overview.md) | 目录、职责和数据流 |
| 需求与函数 | [requirements-to-code.md](https://github.com/sxyq/CukControl/blob/main/docs/implementation/requirements-to-code.md) | 需求到实际代码映射 |
| 函数索引 | [macos-function-index.csv](https://github.com/sxyq/CukControl/blob/main/docs/implementation/macos-function-index.csv) | 导航与覆盖检查，不是审阅证据 |
| 实测协议 | [control-protocol.md](https://github.com/sxyq/CukControl/blob/main/docs/protocol/control-protocol.md) | 设备操作与回读 |
| 协议调研 | [protocol-research.md](https://github.com/sxyq/CukControl/blob/main/docs/protocol/protocol-research.md) | 登录、广播、认证及 MIoT |
| 正式 Mac 源码 | [mac/Sources](https://github.com/sxyq/CukControl/tree/main/mac/Sources) | 实际逐文件阅读 |
| 测试 | [mac/Tests](https://github.com/sxyq/CukControl/tree/main/mac/Tests) | 全量 XCTest 和边界测试 |
| 构建 | [Package.swift](https://github.com/sxyq/CukControl/blob/main/mac/Package.swift)、[mac/scripts](https://github.com/sxyq/CukControl/tree/main/mac/scripts)、[build_and_run.sh](https://github.com/sxyq/CukControl/blob/main/script/build_and_run.sh) | 本地与发布 |
| CI | [macos.yml](https://github.com/sxyq/CukControl/blob/main/.github/workflows/macos.yml) | 测试和交付 |
| Windows 对照 | [src/windows](https://github.com/sxyq/CukControl/tree/main/src/windows) | 仅作实际协议/行为对照，不擅改 |
| 静态审计原基线 | [fdf2e6e](https://github.com/sxyq/CukControl/commit/fdf2e6eac2e533c5a0a45529ffbbd4ad47682853) | 问题证据固定到原版本 |
| 当前核查基线 | [5e90e12](https://github.com/sxyq/CukControl/commit/5e90e122733d67d296ff87eb7fa59f6201951ec0) | 最新 delta |
| CI 实际失败日志 | [47537429015](https://github.com/sxyq/CukControl/actions/runs/47537429015) | 两平台七个失败断言 |

局部记录：[源码覆盖](macos-audit/source-review/README.md)、[缺陷清单](macos-audit/defects/README.md)、[构建验证](macos-audit/build-validation/README.md)、[性能](macos-audit/performance/README.md)、[执行提示词](macos-audit/execution/README.md)。
