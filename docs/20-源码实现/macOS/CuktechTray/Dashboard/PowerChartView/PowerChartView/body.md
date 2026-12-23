<a id="sym-powerchartview-powerchartview-body-getter-sig1"></a>
# `PowerChartView.body`

**签名：** `var body: some View { get }`<br>
**源码：** [PowerChartView.swift:106–117](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#L106-L117)

**职责：** 激活且滚动可见时创建 `PowerChartContent`，首次也允许测量高度；离屏或未激活时用等高透明区域占位，避免滚动内容跳动。
