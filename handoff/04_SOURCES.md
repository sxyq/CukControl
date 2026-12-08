# 权威资料索引

当前事实以本地读取的源码整改分支及完整 SHA 为准；handoff 分支不作为源码基线。当前 GitHub 授权仅限推送提交，本表链接仅作静态导航，不在本任务中访问。

| 资料 | 路径 | 用途 |
|---|---|---|
| 项目约束 | `AGENTS.md`（源码整改分支） | 正式边界、存储、来源与构建 |
| 产品需求 | `docs/10-需求/产品需求索引.md` | R-01~R-17 |
| 系统架构 | `docs/00-总览/工程架构.md` | 目录、职责和数据流 |
| 需求与函数 | `docs/20-源码实现/需求与源码映射.md` | 需求到实际代码映射 |
| 六份工程表 | `docs/00-总览/数据表/` | 符号、人工审阅、需求映射与验证 |
| 实测协议 | `docs/20-源码实现/协议/control-protocol.md` | 设备操作与回读 |
| 协议调研 | `docs/20-源码实现/协议/protocol-research.md` | 登录、广播、认证及 MIoT |
| 正式 macOS 源码 | `src/macos/Sources/` | 实际逐文件阅读 |
| 测试 | `src/macos/Tests/` | XCTest 和边界测试 |
| 构建 | `src/macos/Package.swift`、`scripts/macos/` | 本地与发布 |
| CI 配置 | `.github/workflows/macos.yml` | 仅历史资料；本任务未读取或触发 |
| Windows 对照 | `src/windows/` | 仅作实际协议/行为对照，不改正式源码 |
| 静态审计原基线 | [fdf2e6e](https://github.com/sxyq/CukControl/commit/fdf2e6eac2e533c5a0a45529ffbbd4ad47682853) | 问题证据固定到原版本 |
| 当前核查基线 | [5e90e12](https://github.com/sxyq/CukControl/commit/5e90e122733d67d296ff87eb7fa59f6201951ec0) | 最新 delta |
| 历史 macOS CI 与 Universal 交付 | [47603317199](https://github.com/sxyq/CukControl/actions/runs/47603317199) | 源码 SHA `ab00ef826250dcb2dad09125d5d60fb1ce546302`；macOS 107 项、Linux 103 项全通过，不代表当前源码；artifact [15967838379](https://github.com/sxyq/CukControl/actions/runs/47603317199/artifacts/15967838379) |
| 整改分支最新已推送提交 | `fix/macos-correctness-audit-full-2026-12-06` | `a085e9d1859954a6d5981bd50ccd678b1a823c67`；本次提交只更新正式审阅、验证和索引记录；对应最新 Swift 源码 SHA `ac1d3c4ae2bc6f5b8014efd73b81544279a10c92`；Git push 输出为 `757a7bc..a085e9d`，未读取远端 |
| 当前逐函数证据台账 | `docs/00-总览/数据表/函数审阅台账.csv`（整改分支） | 1,628 个当前 macOS 实现体：1,498 `REVIEWED_OK`、29 `FIXED`、100 `NEEDS_VERIFICATION`、1 `NEEDS_MEASUREMENT`；另有历史 `STALE` 与 `DELETED` 行 |
| 当前本地 Universal 验证 | `docs/00-总览/数据表/验证与待办台账.csv`（整改分支） | SHA `ac1d3c4` 的本地 arm64+x86_64 Release 构建通过；未组装、安装或启动 App |
| 当前验证台账 | `docs/00-总览/数据表/验证与待办台账.csv`、`docs/30-测试/验证说明.md`（整改分支） | XCTest、运行 UI、真机及性能仍有未完成项 |
| 全量源码审阅摘要 | `docs/40-修改记录/macOS/CukControl-函数审阅.md`（整改分支） | 问题、源码依据与待运行事项 |

本地记录的旧 CI run `47603317199` 实际对应源码 SHA `ab00ef826250dcb2dad09125d5d60fb1ce546302`；它不是 `628d98e`、`39b0130` 或后续手工文档提交的验证结果。本轮不读取 GitHub 或运行 Actions。

局部记录：[源码覆盖](macos-audit/source-review/README.md)、[缺陷清单](macos-audit/defects/README.md)、[构建验证](macos-audit/build-validation/README.md)、[性能](macos-audit/performance/README.md)、[执行提示词](macos-audit/execution/README.md)。
