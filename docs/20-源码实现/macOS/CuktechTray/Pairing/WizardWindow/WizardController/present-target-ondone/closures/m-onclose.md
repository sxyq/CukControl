<a id="sym-wizardwindow-wizardcontroller-present-target-ondone-closure-m-onclose-closure-sig1"></a>
# `m onclose`

**源码：** [WizardWindow.swift:438–438](../../../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L438-L438)
**触发：** WizardModel.close() 调用 onClose 时触发。<br>
**行为：** 模型关闭向导时以弱引用收起当前 NSWindow。
**捕获：** [weak self] 捕获 WizardController。
