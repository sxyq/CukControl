# `PowerChartView`

源码：[PowerChartView.swift:39](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#L39)

`focusedPort` 为 nil 时显示全部端口，否则显示对应单口；图例通过 `onSelectPort` 将选择交回 PanelView。孤立采样段由 plot 绘制圆点。

## 属性
- `model`
- `compact`
- `focusedPort`
- `onSelectPort`
- `projection`
- `readingOrder`
- `availablePorts`
- `portNames`
- `seconds`
- `connected`
- `now`
- `wallClockOffset`
- `shownPorts`
- `points`
- `tracks`
- `axis`
- `selectedTime`
- `metric`
- `selectedRange`
- `selected`
- `body`
- `plot`

## 实现入口
- [shownPorts](shownports.md#sym-powerchartview-powerchartview-shownports-getter-sig1)
- [points](points.md#sym-powerchartview-powerchartview-points-getter-sig1)
- [tracks](tracks.md#sym-powerchartview-powerchartview-tracks-getter-sig1)
- [axis](axis.md#sym-powerchartview-powerchartview-axis-getter-sig1)
- [init(model:compact:focusedPort:onSelectPort:)](init-model-compact-focusedport-onselectport.md#sym-powerchartview-powerchartview-init-model-compact-focusedport-onselectport-initializer-sig1)
- [selected](selected.md#sym-powerchartview-powerchartview-selected-getter-sig1)
- [selectedReading(port:)](selectedreading-port.md#sym-powerchartview-powerchartview-selectedreading-port-method-sig1)
- [body](body.md#sym-powerchartview-powerchartview-body-getter-sig1)
- [metricButton(_:)](metricbutton.md#sym-powerchartview-powerchartview-metricbutton-method-sig1)
- [legendButton(_:port:color:)](legendbutton-port-color.md#sym-powerchartview-powerchartview-legendbutton-port-color-method-sig1)
- [plot](plot.md#sym-powerchartview-powerchartview-plot-getter-sig1)
