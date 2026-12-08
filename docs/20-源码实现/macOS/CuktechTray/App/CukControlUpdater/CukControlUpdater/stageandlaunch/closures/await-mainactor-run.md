<a id="sym-cukcontrolupdater-cukcontrolupdater-stageandlaunch-closure-await-mainactor-run-closure-sig1"></a>
# `await mainactor run`

**源码：** [CukControlUpdater.swift:99–99](../../../../../../../../../src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#L99-L99)
**行为：** 在主线程终止旧 app。输入参数：无。返回值与错误：Void。实现流程：NSApp.terminate(nil)。调用关系：stageAndLaunch 创建；被调 NSApp.terminate。状态与副作用：启动退出流程。并发及生命周期：MainActor 同步闭包。边界条件：仅交接后运行。算法及性能：O(1)。需求及验证证据：R-14；未验证：本轮未执行测试或构建。
