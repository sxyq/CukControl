# CukControl 独立对话交接入口

更新日期：2026-12-09。正式产品以 [main](https://github.com/sxyq/CukControl/tree/main) 为准，交接资料只维护于 [handoff-docs](https://github.com/sxyq/CukControl/tree/handoff-docs/handoff) 的 `handoff/`。两个分支长期保留，交接不得合并入 main；不从交接分支的源码快照开始开发。

**仓库公开，交接分支也公开。** 不提交真实凭据、设备标识、会话、用户配置、私有采集数据或未脱敏日志、截图。需要保密的资料在本地或独立私有仓库保管。

## 一级：全局恢复

- [00 新对话开启提示词](00_START.md)
- [01 项目背景](01_PROJECT.md)
- [02 当前工作状态](02_STATUS.md)
- [03 已确认决策与约束](03_DECISIONS.md)
- [04 权威资料索引](04_SOURCES.md)
- [05 任务清单](05_TASKS.md)
- [06 交接维护规范](06_MAINTENANCE.md)

## 二级：工作专题

- [macOS 源码审阅与验收](macos-audit/README.md)：逐函数状态、历史缺陷、验证及性能证据。
- [产品品牌与 README](product-presentation/README.md)：品牌素材、首页、截图与社交分享。

## 三级：具体工作

按专题进入局部记录。先读一级状态和任务，再查当前源码、五张数据表及对应专题；交接不能替代源码审阅。历史原文和旧任务状态见 [2026-12-08 交接快照](https://github.com/sxyq/CukControl/tree/68593a6206d7a1c2ab24fd6ef4f1f9f1a560692c/handoff)；不重复堆积旧全局报告。

每次独立任务完成或状态变化后就地更新相关文档和稳定任务 ID。授权范围内可核查远端并读回本次提交；默认不构建、启动、控制真机或发布，不覆盖他人工作。
