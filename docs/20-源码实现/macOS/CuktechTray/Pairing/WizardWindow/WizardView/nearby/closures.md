# `WizardView.nearby.closure@vstack-alignment-leading-spacing-13.closure@hstack` 的简单闭包

<a id="sym-wizardwindow-wizardview-nearby-closure-vstack-alignment-leading-spacing-13-closure-hstack-closure-button-closure-sig1"></a>
### `button`

**源码：** [WizardWindow.swift:307–307](../../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L307-L307)
**触发：** SwiftUI 在用户激活对应按钮时调用 action。<br>
**行为：** 用户激活重新扫描按钮时调用 model.rescan()。
**捕获：** 读取 model。

<a id="sym-wizardwindow-wizardview-nearby-closure-vstack-alignment-leading-spacing-13-closure-hstack-closure-button-model-rescan-label-closure-sig1"></a>
### `button model rescan label`

**源码：** [WizardWindow.swift:307–307](../../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L307-L307)
**行为：** 为重新扫描按钮生成 arrow.clockwise 图标。

<a id="sym-wizardwindow-wizardview-nearby-closure-vstack-alignment-leading-spacing-13-closure-foreach-chargers-closure-hstack-spacing-12-closure-vstack-alignment-leading-spacing-5-closure-sig1"></a>
### `vstack alignment leading spacing 5`

**源码：** [WizardWindow.swift:317–320](../../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L317-L320)
**触发：** SwiftUI 按 ForEach 当前元素生成或更新对应行。<br>
**行为：** 显示广播名称，空名称回退到 CUKTECH 10 Ultra，并展示 MAC。
**捕获：** 当前行元素 device；设备选择由独立 Button action 触发。
