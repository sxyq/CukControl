<a id="sym-powerchartview-powerchartview-legendbutton-port-color-method-sig1"></a>
# `PowerChartView.legendButton(_:port:color:)`

**签名：** `private func legendButton(_ title: String, port: Int?, color: Color) -> some View`<br>
**源码：** [PowerChartView.swift:146](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#L146)

**职责：** 生成“全部”及单端口图例，显示当前绘制端口的选中样式。
**状态 / 副作用：** 点击统一调用 onSelectPort(port)，由外部保存 focusedPort。
**边界：** port 为 nil 选择全部，为 1...4 选择单口；重复点击同一端口保留该选择。辅助功能标签为“显示…曲线”。

## 闭包
- [let-enabled-port-map](legendbutton-port-color/closures/let-enabled-port-map.md#sym-powerchartview-powerchartview-legendbutton-port-color-closure-let-enabled-port-map-closure-sig1)
- [return-button](legendbutton-port-color/closures/return-button.md#sym-powerchartview-powerchartview-legendbutton-port-color-closure-return-button-closure-sig1)
- [label](legendbutton-port-color/closures/label.md#sym-powerchartview-powerchartview-legendbutton-port-color-closure-label-closure-sig1)

## 相关实现
- 调用者：[PowerChartView.body](body.md#sym-powerchartview-powerchartview-body-getter-sig1)
- 被调者：[PowerChartView.legendButton(_:port:color:).closure@label](legendbutton-port-color/closures/label.md#sym-powerchartview-powerchartview-legendbutton-port-color-closure-label-closure-sig1)
- 被调者：[PowerChartView.legendButton(_:port:color:).closure@let-enabled-port-map](legendbutton-port-color/closures/let-enabled-port-map.md#sym-powerchartview-powerchartview-legendbutton-port-color-closure-let-enabled-port-map-closure-sig1)
- 被调者：[PowerChartView.legendButton(_:port:color:).closure@return-button](legendbutton-port-color/closures/return-button.md#sym-powerchartview-powerchartview-legendbutton-port-color-closure-return-button-closure-sig1)
