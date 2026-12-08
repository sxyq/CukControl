<a id="sym-xiaomiclient-xiaomiclient-extractdevicelist-method-sig1"></a>
# `XiaomiClient.extractDeviceList(_:)`

**签名：** `static func extractDeviceList(_ response: JSONValue) -> [JSONValue]`<br>
**源码：** [XiaomiClient.swift:668–673](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L668-L673)

**职责：** 从响应取设备数组。
**结果：** 先 device_info，再 list，否则空数组。
**边界：** 值非数组时继续后备键。

## 相关实现
- 调用者：[XiaomiClient.collectDevices(region:homes:)](collectdevices-region-homes.md#sym-xiaomiclient-xiaomiclient-collectdevices-region-homes-method-sig1)
