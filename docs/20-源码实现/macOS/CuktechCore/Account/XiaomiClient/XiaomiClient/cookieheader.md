<a id="sym-xiaomiclient-xiaomiclient-cookieheader-method-sig1"></a>
# `XiaomiClient.cookieHeader()`

**签名：** `private func cookieHeader() -> String`<br>
**源码：** [XiaomiClient.swift:182–187](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L182-L187)

**职责：** 构造固定顺序 Cookie 头。
**结果：** 读 userId/serviceToken，缺失按空串，拼协议字段。
**状态 / 副作用：** 只读 actor 状态。
**边界：** 不转义字段值。
**并发：** 同步 actor 隔离实现。

## 相关实现
- 调用者：[XiaomiClient.callApi(region:path:dataJson:)](callapi-region-path-datajson.md#sym-xiaomiclient-xiaomiclient-callapi-region-path-datajson-method-sig1)
