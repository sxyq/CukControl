# 当前工作状态

本文件为全局快照，不是持续运行监控；远端读写仅按当前对话授权执行。

## 2026-12-08 分支状态

| 对象 | 当前用途与内容 |
|---|---|
| `main` | 唯一公开分支；81 个 macOS 源码、构建文件与正式文档，当前作者为 `sxyq` |
| `handoff` | 本机交接分支；仅保留 `handoff/` 下27份资料，不推送 |
| `fix/macos-correctness-audit-full-2026-12-06` | 本地审计分支；保留 macOS 修复、测试与记录，也含旧项目 Windows 历史内容，不推送 |
| `wattkin-local-history` | 本地旧项目历史分支；保留多位上游作者的原始记录 |
| `origin` | 仅发布 `main` |
| `upstream` | 原项目的外部远端，不属于用户仓库 |

原始审计记录仍按下方历史快照保留；后续核对以当前本机分支为准。

## 2026-12-07 当前状态

| 对象 | 版本/状态 |
|---|---|
| 整改源码分支 | `fix/macos-correctness-audit-full-2026-12-06`；当前 Swift 源码 SHA `7b7c531c955d495f414646ddd0707ff4f63199d3`；源码与索引记录提交 `040b17356e459127aff171da1c9ba37be0ef2a91` 已推送 |
| 主要源码提交 | `b4d02ca`、`6b91958`、`ab00ef8`、`5230f54`、`628d98e`、`39b0130`、`faa4f1f`、`7672ffc`、`78e1e7e`、`7c5a363`、`1b92e70`、`8ad117f`、`a314de8`、`757a7bc`、`6d191cb`、`ac1d3c4`、`a085e9d` |
| handoff | H1 `e050738` 已推送；本轮后续只提交 `handoff/`，不触碰工作树中的用户未跟踪目录 `src/macos/` |
| 源码覆盖 | 当前正式 Swift 文件41个（Core18、BLE3、Tray20）；1,638个 macOS 实现体：`REVIEWED_OK` 1,516、`FIXED` 28、`NEEDS_VERIFICATION` 93、`NEEDS_MEASUREMENT` 1、`NOT_REVIEWED` 0。818个闭包：805/7/6/0；详细状态见 [MAC-001](macos-audit/source-review/README.md) |
| 原95项待运行类别 | 原分类仍为50项真实BLE/协议、21项窗口/导出、18项XCTest、5项账号/发布服务、1项公开HTTP；当前台账有93条 `NEEDS_VERIFICATION` 实现体与1条 `NEEDS_MEASUREMENT`，记录见 MAC-001/MAC-012 |
| 历史索引 | 精确历史版本 `7c5a363` 有1,610个实现体、501条待核实和387个旧未读闭包；其历史分类仍在 [MAC-001](macos-audit/source-review/README.md)。当前归档 CSV 为768条数据、重复身份0；最后两次索引生成均新增0条 |
| 索引 | CodeGraph符号 macOS 2,805、Windows 2,392；活动审阅台账2,612行、需求映射228行；22项索引回归通过 |
| 本地构建 | Swift 源码 `7b7c531` 的 Debug `CukControl` 构建退出0，任务19.615秒、CPU18.130秒、平均0.924核、等待子进程最大RSS427,098,112 B；任务树内存未知 |
| Universal | Swift 源码 `7b7c531` 的 Release `CukControl` 构建退出0，任务45.455秒、CPU63.228秒、平均1.391核、等待子进程最大RSS716,783,616 B（非任务树峰值）；`lipo`确认 arm64 与 x86_64，二进制13,908,408 B。未组装、签名或安装Release App |
| 本地 XCTest | `BLOCKED`；最终源码运行 `swift test` 于13.489秒因 `unable to resolve module dependency: XCTest` 退出；本机无Xcode.app或XCTest.framework，18项用例未运行；SwiftPM产品可在CommandLineTools编译 |
| 性能优化 | Release基准来自 Swift 源码 `7b7c531`，二进制1,413,000 B、SHA-256 `ddd01f7caf312fadc2c5124501176ce54d6f4361b44d3edb9e58c55de638d914`；29项、1次预热/5次计时×3轮，输出等价断言全部通过。完整报告构造无提速结论；原始数据与RSS见 [MAC-012](macos-audit/performance/README.md) 和源码验证台账 |
| 隔离 UI | Debug隔离演示已实际运行：四种模式及选中态、四端口、经典平面、浅深色、实时曲线、四口报告、采样明细和CSV导出；725行CSV含四口各181条。窗口有效宽度655 px；正常控制器窗口和真实设备仍未验证 |
| 历史 CI | run `47603317199` 实际源码 SHA 是 `ab00ef826250dcb2dad09125d5d60fb1ce546302`；macOS 107 项、Linux 103 项和 Universal 交付通过，不能作为 `39b0130` 的 CI 结果 |
| 历史 UI | 旧记录 UI-001~039 的 PASS/PARTIAL 结果属于当时安装版本；最终源码的窗口状态、四种选择态、报告、CSV及图表刷新尚未运行验收 |
| 真机 BLE | 之前固件 `2.1.2_0079` 的只读连接曾读取四口；最后记录蓝牙 `state=0, authorization=0`，当前没有实时读数，本轮未发设备写入 |
| Windows | 正式源码未改；本轮生成前后 Windows 符号表内容一致 |
| 本轮总状态 | 17个唯一任务ID：DONE 3、REVIEW 12、BLOCKED 2；XCTest、外部发布服务与BLE设备验证仍未完成 |

整改与验收状态见 [05 任务清单](05_TASKS.md)、[全量审阅执行记录](macos-audit/execution/2026-12-06-full-audit.md) 及各三级专题记录。

## 2026-12-05 历史快照

该快照记录的是本轮开始前的状态，不能作为当前分支状态。

| 对象 | 版本/状态 |
|---|---|
| 上一轮完整源码阅读基线 | fdf2e6eac2e533c5a0a45529ffbbd4ad47682853 |
| 本次核查 main | 5e90e122733d67d296ff87eb7fa59f6201951ec0 |
| main 增量 | 1 个提交：fix: embed charger display in glass surface |
| 整改分支 | 尚未创建/执行；建议 fix/macos-correctness-audit，由实际执行者基于届时最新源码建立 |
| 交接分支 | handoff；本轮只新增 handoff/ 文档 |
| 静态审查 | 上一轮 38 个正式 Swift 文件正文、5 份测试、SwiftPM、3 个构建打包脚本、macOS CI；未建立逐实现体审阅证据 |
| 最新 Linux CI | 77 个测试、7 个失败断言（2 个失败测试用例） |
| 最新 macOS CI | 81 个测试、7 个失败断言（同两例）；4 个 BLE 广播解析测试通过 |
| Universal 正式构建、App 组装签名、启动与截图 | 最新 CI 因前置 swift test 失败跳过 |
| 本地 XCTest、实际窗口、真实 BLE 控制及性能测量 | 本轮未验证 |
| Windows 源码 | 本轮未修改、未做全量审核 |

最新 CI：[run 47537429015](https://github.com/sxyq/CukControl/actions/runs/47537429015)，[Linux job](https://github.com/sxyq/CukControl/actions/runs/47537429015/job/145727883444)，[macOS job](https://github.com/sxyq/CukControl/actions/runs/47537429015/job/145727883757)。已读取两份日志，失败集中在 CaptureTests.testCsvExport 和 testResultFormatting，不能未经需求复核即修改预期值。

最新增量只涉及 ChargerSceneView.swift、macos-function-index.csv、requirements-to-code.md、product-requirements.md；最新材质调整没有证明之前发现的其他缺陷已修复。上一轮发现的问题登记为待整改或待协议/运行确认，不宣称在新版本复现了全部问题。

下一步：锁定最新源码与本地状态 → 逐函数审计台账 → 修复核心 P0 → 数据、持久化和 UI P1 → 完整测试/双架构/真实设备验证 → 性能量测。具体问题与证据见 [macOS 专题](macos-audit/README.md)。

本轮没有执行源码修改、编译、设备控制、发布或性能测试。不能将交接建立视作产品验收。
