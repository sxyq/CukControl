<a id="sym-cukcontrolapp-cukcontrolapp-body-closure-commands-closure-commandgroup-replacing-appinfo-closure-button-buildinfo-appname-closure-sig1"></a>
# `button buildinfo appname`

**源码：** [CukControlApp.swift:124–126](../../../../../../../../../src/macos/Sources/CuktechTray/App/CukControlApp.swift#L124-L126)
**行为：** 显示 About。输入参数：无。返回值与错误：Void。实现流程：controller 非 nil 时调用 show。调用关系：Button 动作；调用 AboutController.show。状态与副作用：开窗。并发及生命周期：主线程交互。边界条件：controller nil 时无动作。算法及性能：O(1)。需求及验证证据：R-01/R-14；未验证：本轮未执行测试或构建。
