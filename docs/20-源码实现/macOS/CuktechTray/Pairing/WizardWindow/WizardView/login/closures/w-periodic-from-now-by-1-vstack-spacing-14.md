<a id="sym-wizardwindow-wizardview-login-closure-timelineview-periodic-from-now-by-1-closure-vstack-spacing-14-closure-sig1"></a>
# `vstack spacing 14`

**源码：** [WizardWindow.swift:333–356](../../../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L333-L356)
**触发：** TimelineView 每秒提供一次周期 context 并重建内容。<br>
**行为：** 有效时显示二维码；否则显示过期占位和重新生成入口。
**捕获：** 读取 model、context 及该闭包内的 expired/image 状态。
**子闭包：** [vstack-spacing-12](../closures.md#sym-wizardwindow-wizardview-login-closure-timelineview-periodic-from-now-by-1-closure-vstack-spacing-14-closure-vstack-spacing-12-closure-sig1)
**子闭包：** [button-model-beginl](../closures.md#sym-wizardwindow-wizardview-login-closure-timelineview-periodic-from-now-by-1-closure-vstack-spacing-14-closure-button-model-beginl-closure-sig1)
