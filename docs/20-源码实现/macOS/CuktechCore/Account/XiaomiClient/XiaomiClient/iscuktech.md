<a id="sym-xiaomiclient-xiaomiclient-iscuktech-method-sig1"></a>
# `XiaomiClient.isCuktech(_:)`

**签名：** `static func isCuktech(_ dev: JSONValue) -> Bool`<br>
**源码：** [XiaomiClient.swift:675–685](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L675-L685)

**职责：** 按提示文本或 product ID 识别品牌。
**结果：** 拼 model/name/did/extra 小写文本并匹配 hints；检查三种 PID 字段是否 26126。
**状态 / 副作用：** 临时文本。
**边界：** 任一匹配即 true；字段缺失为空。

## 闭包
[简单闭包锚点](iscuktech/closures.md)
- [if-cuktechhints-contains-where](iscuktech/closures/if-cuktechhints-contains-where.md#sym-xiaomiclient-xiaomiclient-iscuktech-closure-if-cuktechhints-contains-where-closure-sig1)

## 相关实现
- 调用者：[XiaomiClient.collectDevices(region:homes:)](collectdevices-region-homes.md#sym-xiaomiclient-xiaomiclient-collectdevices-region-homes-method-sig1)
- 被调者：[XiaomiClient.isCuktech(_:).closure@if-cuktechhints-contains-where](iscuktech/closures/if-cuktechhints-contains-where.md#sym-xiaomiclient-xiaomiclient-iscuktech-closure-if-cuktechhints-contains-where-closure-sig1)
- 被调者：[XiaomiClient.isCuktech(_:).closure@map](iscuktech/closures.md#sym-xiaomiclient-xiaomiclient-iscuktech-closure-map-closure-sig1)
