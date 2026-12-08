<a id="sym-httptransport-httpresponse-header-method-sig1"></a>
# `HTTPResponse.header(_:)`

**签名：** `public func header(_ name: String) -> String?`<br>
**源码：** [HTTPTransport.swift:46–48](../../../../../../../src/macos/Sources/CuktechCore/Account/HTTPTransport.swift#L46-L48)

**职责：** 按小写字段名读取响应头。
**结果：** 返回字典值或 nil；不抛错。；CSV 返回语义：String?

**流程：** lowercased 后以字典下标取值。
**边界：** 只按小写 key 查表。
