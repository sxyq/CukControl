# macOS 源码整改与验收

当前正式 main 基线：[`1c018e05`](https://github.com/sxyq/CukControl/commit/1c018e05ae5971cacb8d46f28deb58be9340e1e5)；当前五表以主分支为准。2026-12-06~07 的历史整改记录对应各自 SHA，不代表现行 main 已全部通过。最新状态及任务分别见 [02_STATUS](../02_STATUS.md)、[05_TASKS](../05_TASKS.md)。

## 三级入口

| 局部工作 | 记录 |
|---|---|
| 实现体覆盖、审阅证据对账（MAC-001/017/018） | [source-review/README.md](source-review/README.md) |
| 缺陷及验收（MAC-002~009） | [defects/README.md](defects/README.md) |
| 测试、构建和验收（MAC-004/009~011/013） | [build-validation/README.md](build-validation/README.md) |
| 性能与资源（MAC-012） | [performance/README.md](performance/README.md) |
| 当前执行指令 | [execution/README.md](execution/README.md) |
| 原始全量审阅执行记录 | [2026-12-06~07历史记录](execution/2026-12-06-full-audit.md) |
| 隔离 UI 历史截图 | [screenshots/](screenshots/) |

只有证据匹配才关闭缺陷。新增 AUD ID 不复用旧编号。已证实的历史修复不重复实施；当前代码、真机、测试与性能分别验证。正式技术文档和源码修改不放交接分支。
