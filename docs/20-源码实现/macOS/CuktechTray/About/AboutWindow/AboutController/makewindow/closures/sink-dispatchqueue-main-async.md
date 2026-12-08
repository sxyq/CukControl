<a id="sym-aboutwindow-aboutcontroller-makewindow-closure-sink-closure-dispatchqueue-main-async-closure-sig1"></a>
# `dispatchqueue main async`

**源码：** [AboutWindow.swift:363–363](../../../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L363-L363)
**行为：** 等待 SwiftUI 完成新布局后再适配窗口。
**捕获：** weak self；触发条件：sink 收到 state；输入输出：无/Void；状态变化：窗口 frame 可能改变。
