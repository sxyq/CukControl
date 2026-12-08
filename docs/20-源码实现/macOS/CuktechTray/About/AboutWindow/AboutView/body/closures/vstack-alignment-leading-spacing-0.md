<a id="sym-aboutwindow-aboutview-body-closure-vstack-alignment-leading-spacing-0-closure-sig1"></a>
# `vstack alignment leading spacing 0`

**源码：** [AboutWindow.swift:183–217](../../../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L183-L217)
**行为：** 组装 About 视图。输入参数：无。返回值与错误：View。实现流程：组合标题、状态行和按钮区。调用关系：SwiftUI ViewBuilder 动态求值；调用 AboutView.statusRow/ pill。状态与副作用：构造视图，无网络动作。并发及生命周期：SwiftUI 主线程呈现；由 model 更新重算。边界条件：statusRow 条件显示。算法及性能：固定子项 O(1)。需求及验证证据：R-01/R-14/R-17；无 UI 测试；未验证：本轮未执行测试或构建。捕获值：model、installingUpdate；触发条件：SwiftUI 求值；输入输出：无/View；状态变化：无。
**子闭包：** [hstack-alignment-top-spacing-12](gnment-leading-spacing-0-hstack-alignment-top-sp.md#sym-aboutwindow-aboutview-body-closure-vstack-alignment-leading-spacing-0-closure-hstack-alignment-top-spacing-12-closure-sig1)
**子闭包：** [hstack-spacing-8](gnment-leading-spacing-0-hstack-spacing-8.md#sym-aboutwindow-aboutview-body-closure-vstack-alignment-leading-spacing-0-closure-hstack-spacing-8-closure-sig1)
