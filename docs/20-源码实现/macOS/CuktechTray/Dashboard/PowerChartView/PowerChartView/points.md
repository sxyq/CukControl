<a id="sym-powerchartview-powerchartview-points-getter-sig1"></a>
# `PowerChartView.points`

**签名：** `private var points: [PowerPoint] { get }`<br>
**源码：** [PowerChartView.swift:57–57](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#L57-L57)

**职责：** 暴露 projection 中供选时游标使用的跨端口 PowerPoint 序列。
**结果：** [PowerPoint]。

**流程：** 直接返回 projection.points。 源码定位 L57–L57：<code>private var points: [PowerPoint] { projection.points }</code>
**边界：** 有效期随 PowerChartView 初始化时取得的 projection。
