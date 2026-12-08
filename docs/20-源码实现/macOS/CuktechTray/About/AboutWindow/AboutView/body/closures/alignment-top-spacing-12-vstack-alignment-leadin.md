<a id="sym-aboutwindow-aboutview-body-closure-vstack-alignment-leading-spacing-0-closure-hstack-alignment-top-spacing-12-closure-vstack-alignment-leading-spacing-3-closure-sig1"></a>
# `vstack alignment leading spacing 3`

**源码：** [AboutWindow.swift:188–198](../../../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L188-L198)
**行为：** 显示产品名、版本、副标题。输入参数：无。返回值与错误：View。实现流程：创建 3 个 Text。调用关系：SwiftUI ViewBuilder；读取 BuildInfo。状态与副作用：无。并发及生命周期：呈现时执行。边界条件：版本静态值。算法及性能：O(1)。需求及验证证据：R-14；无 UI 测试；未验证：本轮未执行测试或构建。捕获值：BuildInfo；触发条件：body 求值；输入输出：无/View；状态变化：无。
