<a id="sym-panelview-panelmodel-spanlabel-method-sig1"></a>
# `PanelModel.spanLabel(_:)`

**签名：** `static func spanLabel(_ seconds: Int) -> String`<br>
**源码：** [PanelView.swift:307](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L307)

**职责：** 将图表时长秒数转为“分钟”标签。
**结果：** String。

**流程：** 整数除以 60 并插入文案。
**边界：** 输入按分钟预设。

## 相关实现
- 调用者：[PanelView.chartSection(compact:active:)](../PanelView/chartsection-compact-active.md#sym-panelview-panelview-chartsection-compact-active-method-sig1)
