<a id="sym-xiaomiclient-xiaomiclient-looksble-method-sig1"></a>
# `XiaomiClient.looksBle(_:)`

**签名：** `static func looksBle(_ dev: JSONValue) -> Bool`<br>
**源码：** [XiaomiClient.swift:687–693](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L687-L693)

**职责：** 依据 model/name/extra 提示词判 BLE。
**结果：** 拼字段并小写；bleHints 查包含关系。
**状态 / 副作用：** 临时文本。
**边界：** did 不参与；缺字段空串。

## 闭包
[简单闭包锚点](looksble/closures.md)
- [return-blehints-contains](looksble/closures/return-blehints-contains.md#sym-xiaomiclient-xiaomiclient-looksble-closure-return-blehints-contains-closure-sig1)

## 相关实现
- 调用者：[XiaomiClient.collectDevices(region:homes:)](collectdevices-region-homes.md#sym-xiaomiclient-xiaomiclient-collectdevices-region-homes-method-sig1)
- 被调者：[XiaomiClient.looksBle(_:).closure@map](looksble/closures.md#sym-xiaomiclient-xiaomiclient-looksble-closure-map-closure-sig1)
- 被调者：[XiaomiClient.looksBle(_:).closure@return-blehints-contains](looksble/closures/return-blehints-contains.md#sym-xiaomiclient-xiaomiclient-looksble-closure-return-blehints-contains-closure-sig1)

**测试：** [testIsCuktechAndLooksBle · XiaomiClientTests.swift](../../../../../../../src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift)
