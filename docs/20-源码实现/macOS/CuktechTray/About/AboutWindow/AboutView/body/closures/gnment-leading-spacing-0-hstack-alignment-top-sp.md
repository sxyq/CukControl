<a id="sym-aboutwindow-aboutview-body-closure-vstack-alignment-leading-spacing-0-closure-hstack-alignment-top-spacing-12-closure-sig1"></a>
# `hstack alignment top spacing 12`

**源码：** [AboutWindow.swift:184–200](../../../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L184-L200)
**行为：** 排列应用图标和产品信息。输入参数：无。返回值与错误：View。实现流程：图标加名称/版本/副标题。调用关系：SwiftUI ViewBuilder；读取 BuildInfo 与 NSApp。状态与副作用：无。并发及生命周期：呈现时执行。边界条件：副标题直接来自 BuildInfo。算法及性能：O(1)。需求及验证证据：R-17；无 UI 测试；未验证：本轮未执行测试或构建。捕获值：BuildInfo/NSApp；触发条件：body 求值；输入输出：无/View；状态变化：无。
**子闭包：** [vstack-alignment-leading-spacing-3](alignment-top-spacing-12-vstack-alignment-leadin.md#sym-aboutwindow-aboutview-body-closure-vstack-alignment-leading-spacing-0-closure-hstack-alignment-top-spacing-12-closure-vstack-alignment-leading-spacing-3-closure-sig1)
