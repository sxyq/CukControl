<a id="sym-powerhistory-powerhistory-now-getter-sig1"></a>
# `PowerHistory.now`

**签名：** `public static var now: Double { get }`<br>
**源码：** [PowerHistory.swift:83–83](../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L83-L83)

**职责：** 读取当前系统单调时钟。
**结果：** ProcessInfo.systemUptime。
**状态 / 副作用：** 只读系统值。
**边界：** 单位秒。

**测试：** [testDemo · PowerHistoryTests.swift](../../../../../../../src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift)
