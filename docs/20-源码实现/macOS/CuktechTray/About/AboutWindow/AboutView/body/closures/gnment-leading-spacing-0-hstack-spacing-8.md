<a id="sym-aboutwindow-aboutview-body-closure-vstack-alignment-leading-spacing-0-closure-hstack-spacing-8-closure-sig1"></a>
# `hstack spacing 8`

**源码：** [AboutWindow.swift:209–216](../../../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L209-L216)
**行为：** 排列仓库和更新按钮。输入参数：无。返回值与错误：View。实现流程：两个 pill 与 Spacer。调用关系：SwiftUI ViewBuilder；调用两个紧邻动作闭包。状态与副作用：由按钮动作决定。并发及生命周期：按钮闭包随视图持有。边界条件：无。算法及性能：O(1)。需求及验证证据：R-14；无 UI 测试；未验证：本轮未执行测试或构建。捕获值：model、URL；触发条件：body 求值；输入输出：无/View；状态变化：无。
**子闭包：** [pill-github-prominent-false](../closures.md#sym-aboutwindow-aboutview-body-closure-vstack-alignment-leading-spacing-0-closure-hstack-spacing-8-closure-pill-github-prominent-false-closure-sig1)
**子闭包：** [pill-checkingtitle-prominent-false](../closures.md#sym-aboutwindow-aboutview-body-closure-vstack-alignment-leading-spacing-0-closure-hstack-spacing-8-closure-pill-checkingtitle-prominent-false-closure-sig1)
