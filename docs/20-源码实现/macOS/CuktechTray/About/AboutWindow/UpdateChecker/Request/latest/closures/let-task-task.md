<a id="sym-aboutwindow-updatechecker-request-latest-closure-let-task-task-closure-sig1"></a>
# `let task task`

**源码：** [AboutWindow.swift:34–34](../../../../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L34-L34)
**触发：** 视图任务启动时。<br>
**行为：** 启动共享 release 请求。输入参数：无。返回值与错误：Outcome，任务不抛错。实现流程：调用 fetchLatestMacRelease。调用关系：由 Request.latest 建立，调用 fetchLatestMacRelease 的 Symbol_ID。状态与副作用：新建网络任务。并发及生命周期：actor 持有 Task 至完成。边界条件：失败由 Outcome.failed 表达。算法及性能：由 fetchLatestMacRelease 决定。需求及验证证据：R-14；无直接测试；未验证：本轮未执行测试或构建。捕获值：无；触发条件：pending 为空；输入输出：无输入/Outcome；状态变化：写入 pending。
