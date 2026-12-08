<a id="sym-aboutwindow-updatechecker-request-latest-method-sig1"></a>
# `UpdateChecker.Request.latest()`

**签名：** `func latest() async -> Outcome`<br>
**源码：** [AboutWindow.swift:32–39](../../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L32-L39)

**职责：** 合并同时到来的 release 查询。
**结果：** 返回 task 的 Outcome；不抛错。

**流程：** 复用 pending；否则建 task 调静态抓取，保存、await、清空 pending。
**状态 / 副作用：** 只改 pending 并发起网络任务。
**边界：** 请求完成后 pending 归 nil；task 不抛错。
**并发：** actor 隔离；一个在途 task 由 actor 强持有至完成。

## 闭包
- [let-task-task](latest/closures/let-task-task.md#sym-aboutwindow-updatechecker-request-latest-closure-let-task-task-closure-sig1)

## 相关实现
- 被调者：[UpdateChecker.Request.latest().closure@let-task-task](latest/closures/let-task-task.md#sym-aboutwindow-updatechecker-request-latest-closure-let-task-task-closure-sig1)
- 被调者：[UpdateChecker.fetchLatestMacRelease()](../fetchlatestmacrelease.md#sym-aboutwindow-updatechecker-fetchlatestmacrelease-method-sig1)
