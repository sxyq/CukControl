# macOS 源码整改与验收（专题）

当前主任务：MAC-001~MAC-013。原静态审计基线 fdf2e6eac2e533c5a0a45529ffbbd4ad47682853；最近核查 5e90e122733d67d296ff87eb7fa59f6201951ec0。后者新增屏幕玻璃材质修改，所有问题必须以执行时最新源码复核，不把历史审计当成最终正确性证明。

## 三级工作入口
| 局部工作 | 记录 |
|---|---|
| 文件与实现体阅读覆盖（MAC-001） | [source-review/README.md](source-review/README.md) |
| 逐项缺陷及验收（MAC-002~009） | [defects/README.md](defects/README.md) |
| 现有测试失败、构建和验收（MAC-004/009~011/013） | [build-validation/README.md](build-validation/README.md) |
| 性能与资源（MAC-012） | [performance/README.md](performance/README.md) |
| Codex 实际执行指令 | [execution/README.md](execution/README.md) |

维护规则：只在 handoff 分支更新此专题。每项问题用稳定 AUD ID 记录，新增问题继续编号；原判断如被证伪，保留原证据、说明原因和新证据。正式需求和源码修复在实际工程分支，不放本分支。
