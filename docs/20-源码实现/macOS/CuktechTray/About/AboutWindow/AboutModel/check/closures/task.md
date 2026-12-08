<a id="sym-aboutwindow-aboutmodel-check-closure-task-closure-sig1"></a>
# `task`

**源码：** [AboutWindow.swift:149–164](../../../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L149-L164)
**触发：** 视图任务启动时。<br>
**行为：** 后台等待更新结果。输入参数：无。返回值与错误：Void；查询错误以 Outcome 返回。实现流程：await latestMacRelease，再进入 MainActor.run。调用关系：由 check 创建；调用 UpdateChecker.latestMacRelease 与同父 MainActor 闭包。状态与副作用：最终写 model.state。并发及生命周期：任务未保存、不随窗关闭取消。边界条件：重复 check 在开始处被忽略。算法及性能：网络主导。需求及验证证据：R-14；未验证：本轮未执行测试或构建。捕获值：self；触发条件：用户按钮；输入输出：无/Void；状态变化：checking→结果。
**子闭包：** [await-mainactor-run](task-await-mainactor-run.md#sym-aboutwindow-aboutmodel-check-closure-task-closure-await-mainactor-run-closure-sig1)
