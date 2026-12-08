<a id="sym-powerchartview-powerchartview-hassharedhistory-getter-sig1"></a>
# `PowerChartView.hasSharedHistory`

**签名：** `private var hasSharedHistory: Bool { get }`<br>
**源码：** [PowerChartView.swift:59–59](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#L59-L59)

**职责：** 暴露 projection 的共享历史标记，供端口焦点逻辑使用。
**结果：** Bool。

**流程：** 直接返回 projection.hasSharedHistory。 源码定位 L59–L59：<code>private var hasSharedHistory: Bool { projection.hasSharedHistory }</code>
**边界：** 由投影来源决定。
