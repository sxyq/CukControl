<a id="sym-cukcontrolapp-appdelegate-applicationshouldterminate-closure-task-closure-sig1"></a>
# `task`

**源码：** [CukControlApp.swift:68–71](../../../../../../../../../src/macos/Sources/CuktechTray/App/CukControlApp.swift#L68-L71)
**触发：** 视图任务启动时。<br>
**行为：** 完成退出前清理。输入参数：无。返回值与错误：Void。实现流程：await controller.shutdown；reply true。调用关系：由委托方法创建；调用 TrayController.shutdown。状态与副作用：关闭设备与日志资源。并发及生命周期：MainActor task；边界条件：task 完成前系统保持 terminateLater。算法及性能：由 shutdown 决定。需求及验证证据：R-01/R-11；未验证：本轮未执行测试或构建。
