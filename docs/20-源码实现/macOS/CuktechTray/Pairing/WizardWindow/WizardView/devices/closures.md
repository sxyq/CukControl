# `WizardView.devices.closure@vstack-alignment-leading-spacing-14.closure@foreach-model-devices-filter-iscuktech-id-did` 的简单闭包

<a id="sym-wizardwindow-wizardview-devices-closure-vstack-alignment-leading-spacing-14-closure-foreach-model-devices-filter-iscuktech-id-did-closure-button-closure-sig1"></a>
### `button`

**源码：** [WizardWindow.swift:364–364](../../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L364-L364)
**触发：** SwiftUI 在用户激活对应按钮时调用 action。<br>
**行为：** 用户选中账号设备时调用 model.pick(device) 校验并保存配对信息。
**捕获：** 读取 model。

<a id="sym-wizardwindow-wizardview-devices-closure-vstack-alignment-leading-spacing-14-closure-foreach-model-devices-filter-iscuktech-id-did-closure-button-model-pick-device-label-closure-hstack-spacing-12-closure-vstack-alignment-leading-spacing-5-closure-sig1"></a>
### `vstack alignment leading spacing 5`

**源码：** [WizardWindow.swift:367–370](../../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L367-L370)
**触发：** SwiftUI 按 ForEach 当前元素生成或更新对应行。<br>
**行为：** 显示设备名称及 MAC；MAC 为空时以型号替代。
**捕获：** 当前行元素 device；设备选择由独立 Button action 触发。

<a id="sym-wizardwindow-wizardview-devices-closure-vstack-alignment-leading-spacing-14-closure-button-model-begi-closure-sig1"></a>
### `button model begi`

**源码：** [WizardWindow.swift:379–379](../../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L379-L379)
**触发：** SwiftUI 在用户激活对应按钮时调用 action。<br>
**行为：** 用户选择更换账号时重新启动扫码登录。
**捕获：** 读取 model。
