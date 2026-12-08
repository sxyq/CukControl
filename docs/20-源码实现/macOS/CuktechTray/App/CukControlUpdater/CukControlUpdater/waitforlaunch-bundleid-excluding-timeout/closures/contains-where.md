<a id="sym-cukcontrolupdater-cukcontrolupdater-waitforlaunch-bundleid-excluding-timeout-closure-contains-where-closure-sig1"></a>
# `contains where`

**源码：** [CukControlUpdater.swift:213–215](../../../../../../../../../src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#L213-L215)
**行为：** 匹配新 app 进程。输入参数：候选运行 app。返回值与错误：bundle id 相同、pid 不同且 bundleURL 等于 target 时 true。实现流程：三条件与运算。调用关系：where 谓词由 waitForLaunch 调用；读取 NSRunningApplication 属性。状态与副作用：只读。并发及生命周期：同步谓词。边界条件：忽略 helper PID。算法及性能：O(1) 每进程。需求及验证证据：R-14；未验证：本轮未执行测试或构建。
