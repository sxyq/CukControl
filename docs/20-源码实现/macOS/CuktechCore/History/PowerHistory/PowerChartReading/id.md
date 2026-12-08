<a id="sym-powerhistory-powerchartreading-id-getter-sig1"></a>
# `PowerChartReading.id`

**签名：** `public var id: ID { get }`<br>
**源码：** [PowerHistory.swift:51–51](../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L51-L51)

**职责：** 组合端口和时间作标识。
**结果：** 返回 ID(port,time)。
**状态 / 副作用：** 构造值。
**边界：** 时间为 uptime 秒。
