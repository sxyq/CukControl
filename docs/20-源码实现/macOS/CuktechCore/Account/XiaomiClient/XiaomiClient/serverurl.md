<a id="sym-xiaomiclient-xiaomiclient-serverurl-method-sig1"></a>
# `XiaomiClient.serverURL(_:)`

**签名：** `public static func serverURL(_ region: String) -> String`<br>
**源码：** [XiaomiClient.swift:107–109](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L107-L109)

**职责：** 生成区域 API 根地址。
**结果：** cn 返回固定域名，否则插入 region 子域。
**边界：** 不校验 region；O(n)。

## 相关实现
- 调用者：[XiaomiClient.callApi(region:path:dataJson:)](callapi-region-path-datajson.md#sym-xiaomiclient-xiaomiclient-callapi-region-path-datajson-method-sig1)
