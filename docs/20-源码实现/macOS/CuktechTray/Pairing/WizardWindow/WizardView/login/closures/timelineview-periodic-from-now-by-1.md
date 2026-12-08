<a id="sym-wizardwindow-wizardview-login-closure-timelineview-periodic-from-now-by-1-closure-sig1"></a>
# `timelineview periodic from now by 1`

**源码：** [WizardWindow.swift:331–357](../../../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L331-L357)
**触发：** TimelineView 每秒提供一次周期 context 并重建内容。<br>
**行为：** 每秒更新二维码有效期，并切换有效码与过期提示。
**捕获：** 读取 model、context 及该闭包内的 expired/image 状态。
**子闭包：** [let-expired-model-qrexpiresat-map](../closures.md#sym-wizardwindow-wizardview-login-closure-timelineview-periodic-from-now-by-1-closure-let-expired-model-qrexpiresat-map-closure-sig1)
**子闭包：** [vstack-spacing-14](w-periodic-from-now-by-1-vstack-spacing-14.md#sym-wizardwindow-wizardview-login-closure-timelineview-periodic-from-now-by-1-closure-vstack-spacing-14-closure-sig1)
