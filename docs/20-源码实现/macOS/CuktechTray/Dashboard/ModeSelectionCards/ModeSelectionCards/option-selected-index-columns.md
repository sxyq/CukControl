<a id="sym-modeselectioncards-modeselectioncards-option-selected-index-columns-method-sig1"></a>
# `ModeSelectionCards.option(_:selected:index:columns:)`

**签名：** `private func option(_ mode: (value: Int, name: String, hint: String), selected: Bool, index: Int, columns: Int) -> some View`<br>
**源码：** [ModeSelectionCards.swift:40–96](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#L40-L96)

**职责：** 构造单模式卡及选中指示、网格分隔线和无障碍文案。
**状态 / 副作用：** 按钮将 mode.value 写入模型回调；不直接改 snapshot。
**边界：** 断连或 model.busy 时禁用；卡片排列由 columns 控制。

```mermaid
flowchart TD
    N0["计算行数"]
    N1["按钮 action 调 model.setScene"]
    N2["绘制 ModeIcon、名称、hint"]
    N3["选中时勾选、底色与边框"]
    N4["按索引绘列/行分隔线"]
    N5["设置 disabled 与 accessibility"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 闭包
- [return-button](option-selected-index-columns/closures/return-button.md#sym-modeselectioncards-modeselectioncards-option-selected-index-columns-closure-return-button-closure-sig1)
- [return-button-model-setscene-mode-value-label](option-selected-index-columns/closures/return-button-model-setscene-mode-value-label.md#sym-modeselectioncards-modeselectioncards-option-selected-index-columns-closure-return-button-model-setscene-mode-value-label-closure-sig1)

## 相关实现
- 调用者：[ModeSelectionCards.options(columns:)](options-columns.md#sym-modeselectioncards-modeselectioncards-options-columns-method-sig1)
- 被调者：[ModeSelectionCards.option(_:selected:index:columns:).closure@return-button](option-selected-index-columns/closures/return-button.md#sym-modeselectioncards-modeselectioncards-option-selected-index-columns-closure-return-button-closure-sig1)
- 被调者：[ModeSelectionCards.option(_:selected:index:columns:).closure@return-button-model-setscene-mode-value-label](option-selected-index-columns/closures/return-button-model-setscene-mode-value-label.md#sym-modeselectioncards-modeselectioncards-option-selected-index-columns-closure-return-button-model-setscene-mode-value-label-closure-sig1)
