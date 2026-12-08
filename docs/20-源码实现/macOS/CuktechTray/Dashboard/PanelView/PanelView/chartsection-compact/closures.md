# `PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack` 的简单闭包

<a id="sym-panelview-panelview-chartsection-compact-closure-vstack-alignment-leading-spacing-compact-8-16-closure-hstack-closure-picker-selection-binding-get-model-closure-sig1"></a>
### `picker selection binding get model`

**源码：** [PanelView.swift:428–428](../../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L428-L428)
**触发：** Picker 读取当前选择时。<br>
**行为：** 读取 model.chartSeconds 作为当前选中时长。

<a id="sym-panelview-panelview-chartsection-compact-closure-vstack-alignment-leading-spacing-compact-8-16-closure-hstack-closure-picker-selection-binding-get-model-chartseconds-set-model-closure-sig1"></a>
### `picker selection binding get model chartseconds set model`

**源码：** [PanelView.swift:428–428](../../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L428-L428)
**触发：** 用户选择新时长时。<br>
**行为：** 将用户选定的秒数传给 model.setChartSeconds(_:).

<a id="sym-panelview-panelview-chartsection-compact-closure-vstack-alignment-leading-spacing-compact-8-16-closure-hstack-closure-picker-selection-binding-get-model-chartseconds-set-model-setchartseconds-0-closure-sig1"></a>
### `picker selection binding get model chartseconds set model setchartseconds 0`

**源码：** [PanelView.swift:428–430](../../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L428-L430)
**触发：** 用户选择新时长时。<br>
**行为：** 将用户选定的秒数传给 model.setChartSeconds(_:).
**子闭包：** [foreach-panelmodel-spanchoices-id-self](closures.md#sym-panelview-panelview-chartsection-compact-closure-vstack-alignment-leading-spacing-compact-8-16-closure-hstack-closure-picker-selection-binding-get-model-chartseconds-set-model-setchartseconds-0-closure-foreach-panelmodel-spanchoices-id-self-closure-sig1)

<a id="sym-panelview-panelview-chartsection-compact-closure-vstack-alignment-leading-spacing-compact-8-16-closure-hstack-closure-picker-selection-binding-get-model-chartseconds-set-model-setchartseconds-0-closure-foreach-panelmodel-spanchoices-id-self-closure-sig1"></a>
### `foreach panelmodel spanchoices id self`

**源码：** [PanelView.swift:429–429](../../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L429-L429)
**触发：** Picker 构造选项时。<br>
**行为：** 把 PanelModel.spanChoices 映射为 Picker 选项，标签由 spanLabel(_:) 生成。
