<a id="sym-aboutwindow-aboutmodel-check-closure-task-closure-await-mainactor-run-closure-sig1"></a>
# `await mainactor run`

**源码：** [AboutWindow.swift:151–163](../../../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L151-L163)
**行为：** 在主 actor 发布查询结果。输入参数：无。返回值与错误：Void。实现流程：按 found/failed 分支比较版本并赋 state。调用关系：由 check 的 Task 调用；被调 UpdateChecker.isNewer。状态与副作用：写 @Published state。并发及生命周期：MainActor 隔离。边界条件：release 不新于本机时 upToDate。算法及性能：O(版本段数)。需求及验证证据：R-14；未验证：本轮未执行测试或构建。捕获值：self、result；触发条件：查询完成；输入输出：无/Void；状态变化：发布结果。
