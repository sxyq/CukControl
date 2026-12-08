<a id="sym-aboutwindow-aboutcontroller-makewindow-closure-sink-closure-sig1"></a>
# `sink`

**源码：** [AboutWindow.swift:361–364](../../../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L361-L364)
**行为：** 模型状态变化后调整窗口高度。输入参数：新 State。返回值与错误：Void。
**捕获：** weak self；触发条件：model.state 发布；输入输出：State/Void；状态变化：窗口尺寸可能更新。
**子闭包：** [dispatchqueue-main-async](sink-dispatchqueue-main-async.md#sym-aboutwindow-aboutcontroller-makewindow-closure-sink-closure-dispatchqueue-main-async-closure-sig1)
