<a id="sym-httptransport-urlsessiontransport-send-method-sig1"></a>
# `URLSessionTransport.send(_:)`

**签名：** `public func send(_ request: HTTPRequest) async throws -> HTTPResponse`<br>
**源码：** [HTTPTransport.swift:74–107](../../../../../../../src/macos/Sources/CuktechCore/Account/HTTPTransport.swift#L74-L107)

**职责：** 发送 HTTPRequest 并将 Foundation 响应转为 HTTPResponse。
**结果：** HTTPResponse；URLSession 网络错误原样抛出。；CSV 返回语义：HTTPResponse
**状态 / 副作用：** 网络 I/O，缓存响应字节。
**边界：** 非 HTTPURLResponse 返回 0 状态及空头；不判业务状态码。
**并发：** async，无 Actor；URLSession 负责网络执行。

```mermaid
flowchart TD
    N0["构造 URLRequest 并复制字段"]
    N1["await data(for:)"]
    N2["非 HTTP 响应回 status 0"]
    N3["HTTP 头名小写化并合并同名值"]
    N4["取 Cookie、Location"]
    N5["构造响应"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 闭包
[简单闭包锚点](send/closures.md)

## 相关实现
- 被调者：[URLSessionTransport.send(_:).closure@map](send/closures.md#sym-httptransport-urlsessiontransport-send-closure-map-closure-sig1)
