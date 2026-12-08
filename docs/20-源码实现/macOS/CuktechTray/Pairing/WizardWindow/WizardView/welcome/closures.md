# `WizardView.welcome.closure@vstack-alignment-leading-spacing-20` 的简单闭包

<a id="sym-wizardwindow-wizardview-welcome-closure-vstack-alignment-leading-spacing-20-closure-button-closure-sig1"></a>
### `button`

**源码：** [WizardWindow.swift:293–293](../../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L293-L293)
**触发：** SwiftUI 在用户激活对应按钮时调用 action。<br>
**行为：** 用户激活扫码按钮时调用 model.beginLogin()。
**捕获：** 读取 model。

<a id="sym-wizardwindow-wizardview-welcome-closure-vstack-alignment-leading-spacing-20-closure-button-model-beginlogin-label-closure-sig1"></a>
### `button model beginlogin label`

**源码：** [WizardWindow.swift:293–295](../../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L293-L295)
**触发：** SwiftUI 构建扫码按钮 label 时调用。<br>
**行为：** 显示扫码配对文字和二维码图标，并填满按钮宽度。
**捕获：** 固定文字和 SF Symbol；无业务状态捕获。
