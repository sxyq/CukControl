<a id="sym-powerchartview-powerchartview-legendbutton-port-color-method-sig1"></a>
# `PowerChartView.legendButton(_:port:color:)`

**签名：** `private func legendButton(_ title: String, port: Int?, color: Color) -> some View`<br>
**源码：** [PowerChartView.swift:137–162](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#L137-L162)

**职责：** 生成单端口或全端口图例，并切换曲线显示集合。
**状态 / 副作用：** 点击时写 visiblePorts；全端口分支调用 onSelectPort。
**边界：** 逐个关闭后允许空集合，plot 显示空状态；port 参数使用 1 基显示编号。

## 闭包
- [let-enabled-port-map](legendbutton-port-color/closures/let-enabled-port-map.md#sym-powerchartview-powerchartview-legendbutton-port-color-closure-let-enabled-port-map-closure-sig1)
- [return-button](legendbutton-port-color/closures/return-button.md#sym-powerchartview-powerchartview-legendbutton-port-color-closure-return-button-closure-sig1)
- [label](legendbutton-port-color/closures/label.md#sym-powerchartview-powerchartview-legendbutton-port-color-closure-label-closure-sig1)

## 相关实现
- 调用者：[PowerChartView.body](body.md#sym-powerchartview-powerchartview-body-getter-sig1)
- 被调者：[PowerChartView.legendButton(_:port:color:).closure@label](legendbutton-port-color/closures/label.md#sym-powerchartview-powerchartview-legendbutton-port-color-closure-label-closure-sig1)
- 被调者：[PowerChartView.legendButton(_:port:color:).closure@let-enabled-port-map](legendbutton-port-color/closures/let-enabled-port-map.md#sym-powerchartview-powerchartview-legendbutton-port-color-closure-let-enabled-port-map-closure-sig1)
- 被调者：[PowerChartView.legendButton(_:port:color:).closure@return-button](legendbutton-port-color/closures/return-button.md#sym-powerchartview-powerchartview-legendbutton-port-color-closure-return-button-closure-sig1)
