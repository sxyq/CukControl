<a id="sym-httptransport-httpresponse-init-status-headers-body-cookies-location-initializer-sig1"></a>
# `HTTPResponse.init(status:headers:body:cookies:location:)`

**签名：** `public init(status: Int, headers: [String: String], body: Data, cookies: [(name: String, value: String)] = [], location: String? = nil)`<br>
**源码：** [HTTPTransport.swift:33–40](../../../../../../../src/macos/Sources/CuktechCore/Account/HTTPTransport.swift#L33-L40)

**职责：** 构造 HTTP 响应值，保留 Cookie 顺序与 Location。
**结果：** 返回 HTTPResponse；不抛错。；CSV 返回语义：Void (implicit)

**流程：** 逐字段赋值。
**状态 / 副作用：** 只初始化值。
**边界：** 不在此处归一化 headers。
**并发：** 同步 Sendable 值类型，无 Actor。
