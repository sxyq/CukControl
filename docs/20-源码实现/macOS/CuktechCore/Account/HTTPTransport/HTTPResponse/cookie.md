<a id="sym-httptransport-httpresponse-cookie-method-sig1"></a>
# `HTTPResponse.cookie(_:)`

**签名：** `public func cookie(_ name: String) -> String?`<br>
**源码：** [HTTPTransport.swift:42–44](../../../../../../../src/macos/Sources/CuktechCore/Account/HTTPTransport.swift#L42-L44)

**职责：** 按 Cookie 名取最后出现的值。
**结果：** 返回最后匹配的 value 或 nil；不抛错。；CSV 返回语义：String?

**流程：** 在 cookies 中 last(where:) 查找，再读 value。
**边界：** 重复名取末项；大小写敏感。

## 闭包
[简单闭包锚点](cookie/closures.md)

## 相关实现
- 被调者：[HTTPResponse.cookie(_:).closure@cookies-last](cookie/closures.md#sym-httptransport-httpresponse-cookie-closure-cookies-last-closure-sig1)
