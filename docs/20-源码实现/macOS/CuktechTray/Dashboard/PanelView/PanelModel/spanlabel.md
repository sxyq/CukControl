<a id="sym-panelview-panelmodel-spanlabel-method-sig1"></a>
# `PanelModel.spanLabel(_:)`

**签名：** `static func spanLabel(_ seconds: Int) -> String`<br>
**源码：** [PanelView.swift:196–196](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L196-L196)

**职责：** 将图表时长秒数转为“分钟”标签。
**结果：** String。

**流程：** 整数除以 60 并插入文案。
**边界：** 输入按分钟预设。

## 相关实现
- 调用者：[PanelView.chartSection(compact:)](../PanelView/chartsection-compact.md#sym-panelview-panelview-chartsection-compact-method-sig1)
- 调用者：[PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16](../PanelView/chartsection-compact/closures/vstack-alignment-leading-spacing-compact-8-16.md#sym-panelview-panelview-chartsection-compact-closure-vstack-alignment-leading-spacing-compact-8-16-closure-sig1)
- 调用者：[PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack](../PanelView/chartsection-compact/closures/ing-spacing-compact-8-16-hstack.md#sym-panelview-panelview-chartsection-compact-closure-vstack-alignment-leading-spacing-compact-8-16-closure-hstack-closure-sig1)
- 调用者：[PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack.closure@picker-selection-binding-get-model-chartseconds-set-model-setchartseconds-0](../PanelView/chartsection-compact/closures.md#sym-panelview-panelview-chartsection-compact-closure-vstack-alignment-leading-spacing-compact-8-16-closure-hstack-closure-picker-selection-binding-get-model-chartseconds-set-model-setchartseconds-0-closure-sig1)
- 调用者：[PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack.closure@picker-selection-binding-get-model-chartseconds-set-model-setchartseconds-0.closure@foreach-panelmodel-spanchoices-id-self](../PanelView/chartsection-compact/closures.md#sym-panelview-panelview-chartsection-compact-closure-vstack-alignment-leading-spacing-compact-8-16-closure-hstack-closure-picker-selection-binding-get-model-chartseconds-set-model-setchartseconds-0-closure-foreach-panelmodel-spanchoices-id-self-closure-sig1)
