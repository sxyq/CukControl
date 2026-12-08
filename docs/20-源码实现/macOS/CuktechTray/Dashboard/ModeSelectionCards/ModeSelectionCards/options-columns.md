<a id="sym-modeselectioncards-modeselectioncards-options-columns-method-sig1"></a>
# `ModeSelectionCards.options(columns:)`

**签名：** `private func options(columns: Int) -> some View`<br>
**源码：** [ModeSelectionCards.swift:30–38](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#L30-L38)

**职责：** 按传入列数构造 SceneMode.all 网格。
**状态 / 副作用：** 只读 model。
**边界：** 当前调用仅传 4 或 2。

```mermaid
flowchart TD
    N0["创建 columns 个 flexible GridItem"]
    N1["ForEach 带索引 ID"]
    N2["计算 selected"]
    N3["调用 option"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
- [lazyvgrid-columns-array-repeating-griditem-flexible-spacing-0-count-columns-spacing-0](options-columns/closures/lazyvgrid-columns-array-repeating-griditem-flexi.md#sym-modeselectioncards-modeselectioncards-options-columns-closure-lazyvgrid-columns-array-repeating-griditem-flexible-spacing-0-count-columns-spacing-0-closure-sig1)

## 相关实现
- 调用者：[ModeSelectionCards.body](body.md#sym-modeselectioncards-modeselectioncards-body-getter-sig1)
- 被调者：[ModeSelectionCards.option(_:selected:index:columns:)](option-selected-index-columns.md#sym-modeselectioncards-modeselectioncards-option-selected-index-columns-method-sig1)
- 被调者：[ModeSelectionCards.options(columns:).closure@lazyvgrid-columns-array-repeating-griditem-flexible-spacing-0-count-columns-spacing-0](options-columns/closures/lazyvgrid-columns-array-repeating-griditem-flexi.md#sym-modeselectioncards-modeselectioncards-options-columns-closure-lazyvgrid-columns-array-repeating-griditem-flexible-spacing-0-count-columns-spacing-0-closure-sig1)

```mermaid
flowchart LR
    N0["ModeSelectionCards.body"]
    N0 --> THIS
    N1["ModeSelectionCards.option(_:selected:index:columns:)"]
    THIS --> N1
    THIS["ModeSelectionCards.options(columns:)"]
```
