<a id="sym-modeselectioncards-modeselectioncards-option-selected-method-sig1"></a>
# `ModeSelectionCards.option(_:selected:)`

**签名：** `private func option(_ mode: (value: Int, name: String, hint: String), selected: Bool) -> some View`<br>
**源码：** [ModeSelectionCards.swift:32–62](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#L32-L62)

**职责：** 按钮调用 `model.setScene(mode.value)`。选中标记依据已连接设备回读的模式值；没有连接或命令执行中禁用。`options` 使用最小 172 pt 的自适应列，列距 8 pt。
