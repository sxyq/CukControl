# `WizardView.login.closure@timelineview-periodic-from-now-by-1` 的简单闭包

<a id="sym-wizardwindow-wizardview-login-closure-timelineview-periodic-from-now-by-1-closure-let-expired-model-qrexpiresat-map-closure-sig1"></a>
### `let expired model qrexpiresat map`

**源码：** [WizardWindow.swift:332–332](../../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L332-L332)
**触发：** TimelineView 周期闭包重算状态时，qrExpiresAt 非 nil 才调用 map。<br>
**行为：** 比较 qrExpiresAt 与当前 Timeline 日期，计算 expired。
**捕获：** 读取 context.date。

<a id="sym-wizardwindow-wizardview-login-closure-timelineview-periodic-from-now-by-1-closure-vstack-spacing-14-closure-vstack-spacing-12-closure-sig1"></a>
### `vstack spacing 12`

**源码：** [WizardWindow.swift:340–343](../../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L340-L343)
**触发：** TimelineView 每秒提供一次周期 context 并重建内容。<br>
**行为：** 二维码缺失或过期时显示图标、过期标题和重试提示。
**捕获：** 读取 model、context 及该闭包内的 expired/image 状态。

<a id="sym-wizardwindow-wizardview-login-closure-timelineview-periodic-from-now-by-1-closure-vstack-spacing-14-closure-button-model-beginl-closure-sig1"></a>
### `button model beginl`

**源码：** [WizardWindow.swift:354–354](../../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L354-L354)
**触发：** SwiftUI 在用户激活对应按钮时调用 action。<br>
**行为：** 用户重试时重新申请米家二维码。
**捕获：** 读取 model。
