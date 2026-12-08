# macOS 源码整改与验收（专题）

当前主任务：HANDOFF-001、MAC-001~MAC-016。源码 SHA `520bc09f19a0e4545ac96612076c5f181eb47a56` 已推送到用户仓库整改分支；本次 handoff 证据与12张截图更新在 `handoff` 分支。Windows正式源码未改，未运行 CI/Actions、未创建 PR、未发布 Release。最新状态见 [执行记录](execution/2026-12-06-full-audit.md) 的最终收尾段。

## 三级工作入口
| 局部工作 | 记录 |
|---|---|
| 文件与实现体阅读覆盖（MAC-001） | [source-review/README.md](source-review/README.md) |
| 逐项缺陷及验收（MAC-002~009） | [defects/README.md](defects/README.md) |
| 现有测试失败、构建和验收（MAC-004/009~011/013） | [build-validation/README.md](build-validation/README.md) |
| 性能与资源（MAC-012） | [performance/README.md](performance/README.md) |
| Codex 实际执行指令 | [execution/README.md](execution/README.md) |
| 2026-12-06 实际执行与任务状态 | [execution/2026-12-06-full-audit.md](execution/2026-12-06-full-audit.md) |

维护规则：只在 handoff 分支更新此专题。每项问题用稳定 AUD ID 记录，新增问题继续编号；原判断如被证伪，保留原证据、说明原因和新证据。正式需求和源码修复在实际工程分支，不放本分支。
