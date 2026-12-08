<a id="sym-cukcontrolapp-cukcontrolapp-body-closure-window-buildinfo-appname-id-monitor-closure-sig1"></a>
# `window buildinfo appname id monitor`

**源码：** [CukControlApp.swift:111–116](../../../../../../../../../src/macos/Sources/CuktechTray/App/CukControlApp.swift#L111-L116)
**行为：** 构造监测窗口根视图。输入参数：无。返回值与错误：View。实现流程：创建 LaunchDashboard、最小宽度、尺寸 view 与透明背景。调用关系：SwiftUI Window builder；调用 LaunchDashboard.init 与 MonitorWindowSizing。状态与副作用：无业务副作用。并发及生命周期：系统窗口创建时调用。边界条件：controller 未就绪时 dashboard 空置。算法及性能：O(1)。需求及验证证据：R-01；未验证：本轮未执行测试或构建。
