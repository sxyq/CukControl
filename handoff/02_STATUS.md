# 当前工作状态

最近远端核查：2026-12-09。以下为版本化快照，不是实时监控。新任务开始前核对实际 Git 状态。

## 1. 分支、版本及范围

| 对象 | 当前已核实事实 |
|---|---|
| 正式 main | [`1c018e05`](https://github.com/sxyq/CukControl/commit/1c018e05ae5971cacb8d46f28deb58be9340e1e5)，品牌及双语 README 改版 |
| 交接 handoff-docs | 更新前 [`68593a62`](https://github.com/sxyq/CukControl/commit/68593a6206d7a1c2ab24fd6ef4f1f9f1a560692c)；与 main 的共同祖先为当前 main，独有 27 个文件（15 Markdown、12 PNG），均在 handoff/，无独有产品源码 |
| 当前索引源码修订 | `5ce95d67116dd8ab943c62da124c6caaa9387a89`（函数技术说明索引字段，不等于主分支 HEAD） |
| 当前公开发行 | [v0.3.0](https://github.com/sxyq/CukControl/releases/tag/v0.3.0)，DMG 和 ZIP 两个实际资产 |
| 平台 | main 仅维护 macOS；Core18、BLE3、Tray20，共41个正式 Swift 文件 |
| 本地分支与工作区 | 本轮未读取本机；旧 `handoff`、整改分支、旧 Windows 历史分支只作历史记录，不认定仍存在 |
| 可见性 | 仓库公开，main 与 handoff-docs 均公开；分支隔离不是保密措施 |

## 2. 正式文档与源码索引

[文档拆分提交 dcbbc733](https://github.com/sxyq/CukControl/commit/dcbbc733e00d756230423015da8cfafe90ba0c79) 已进入 main。现行五张 CSV，逐文件、逐类型、逐实现体文档，复杂闭包独立说明。

- 直接逐段读取并解析当前正式 [函数技术说明索引](https://github.com/sxyq/CukControl/blob/1c018e05ae5971cacb8d46f28deb58be9340e1e5/docs/00-%E6%80%BB%E8%A7%88/%E6%95%B0%E6%8D%AE%E8%A1%A8/%E5%87%BD%E6%95%B0%E6%8A%80%E6%9C%AF%E8%AF%B4%E6%98%8E%E7%B4%A2%E5%BC%95.csv)：1,672 条、1,672 个唯一 symbol_id、格式异常 0。模块 Core355、BLE236、Tray1078、构建脚本3；生产源码实现体 1,669 条。813 条闭包。全部 `DOCUMENTED`，全部 `NOT_REVIEWED`。
- 正式验证台账记录 1,672/1,672 实现锚点齐全。上一轮执行报告另称 1,716 个技术 Markdown、总行数29,191、最长154行、586个 Mermaid 图及 5,480 个链接无失效目标；这些是前次报告数据，本轮未重新渲染或逐图审查。
- 旧审阅记录仍保留，但不能把历史审核通过率迁移到当前版本。原六表和函数审阅台账不再是现行入口；当前 CSV 的 NOT_REVIEWED 是实际记录状态，不证明旧审阅工作从未发生。须按版本、完整身份、指纹和原始证据进行对账。
- 当前验证台账包含23项 Python 索引回归定义：22条 PASS，新用例 `test_one_source_maps_to_multiple_function_documents` 仍为 NOT_RUN_IN_THIS_TASK；与上一轮“23/23通过”的执行汇报冲突，需核验实际日志并更新正式表。当前表含107项 XCTest 定义，未把本轮文档操作标为运行通过。
- 旧版本1,638/1,648等审阅数量均仅属对应历史版本；详见 [源代码审阅历史](macos-audit/source-review/README.md)。

## 3. 发行、测试与运行证据

[正式发行说明](https://github.com/sxyq/CukControl/blob/1c018e05ae5971cacb8d46f28deb58be9340e1e5/docs/90-%E5%8E%86%E5%8F%B2%E5%BD%92%E6%A1%A3/%E5%8F%91%E8%A1%8C%E8%AF%B4%E6%98%8E/macOS/release-0.3.0.md) 报告 macOS107项、Linux103项、Universal、组装签名、自测和 ZIP 通过。已核查 [Actions run 47891935299](https://github.com/sxyq/CukControl/actions/runs/47891935299) 实际状态 completed/success，Linux、Universal 构建、release asset 三个 job 成功；head_sha 为 `bdb282ef80d41a2f0b19fb05f0c4da81dcc00505`。

该 run 与当前 main 无共同祖先（GitHub compare 返回404）；分别读取完整树，比对 src/macos、scripts/macos、workflow 的 blob 发现 23 路径差异，含 15 个产品 Swift 文件、5 个测试 Swift 文件。不能把历史发行 CI 或本地隔离演示作为当前 main 的完整验证。保留旧构建、性能、隔离 UI 证据并标版本。普通控制器窗口、真实 BLE、更新安装端到端及当前性能仍需对应版本证据；实际设备写入须授权。

## 4. 品牌与 README

[改版提交](https://github.com/sxyq/CukControl/commit/1c018e05ae5971cacb8d46f28deb58be9340e1e5) 已进入 main：双语 README、深浅色1600×700 SVG 头图、1280×640社交预览SVG及维护说明，共6文件；未改 Swift 或应用图标。该次48个相对链接验证通过。实际 GitHub 网页深浅色渲染、最新真实截图及社交分享设置尚未验收。社交 PNG 曾在对话中交付，仓库现行素材以 SVG 为准；社交设置没有启用证据。详见 [产品展示专题](product-presentation/README.md)。

## 5. 当前重点

优先处理旧人工审阅证据与现行 NOT_REVIEWED 的对账，确认当前正式源版本测试；另补全品牌展示验收。以 [05_TASKS](05_TASKS.md) 为唯一当前任务状态入口，不重做已有文档拆分、历史性能实验或全部旧源码审核。

本次为交接更新与远端只读核查，未重新构建、运行测试、触发 CI、操作 BLE 或发布。旧交接正文与历史证据保留于 [更新前快照](https://github.com/sxyq/CukControl/tree/68593a6206d7a1c2ab24fd6ef4f1f9f1a560692c/handoff) 及 macOS 各三级历史页。
