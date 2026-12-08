<a id="sym-wizardwindow-wizardview-body-closure-sheet-ispresented-manual-closure-vstack-alignment-leading-spacing-18-closure-hstack-closure-button-closure-sig1"></a>
# `button`

**源码：** [WizardWindow.swift:276–279](../../../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L276-L279)
**触发：** SwiftUI 在用户激活对应按钮时调用 action。<br>
**行为：** 提交手动凭据；仅在模型进入 done 后关闭 sheet。
**捕获：** 读取 model 与 manual 状态。
