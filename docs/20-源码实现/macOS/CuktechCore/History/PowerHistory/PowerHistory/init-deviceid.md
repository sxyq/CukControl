<a id="sym-powerhistory-powerhistory-init-deviceid-initializer-sig1"></a>
# `PowerHistory.init(deviceID:)`

**签名：** `public init(deviceID: String? = nil)`<br>
**源码：** [PowerHistory.swift:122](../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L122)

**职责：** 将四口历史绑定到可选设备标识。`record(_:)` 区分实测、未更新、共用计量及断点，按端口独立维护时间。
