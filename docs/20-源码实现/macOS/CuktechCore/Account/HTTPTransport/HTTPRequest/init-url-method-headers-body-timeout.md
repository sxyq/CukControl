<a id="sym-httptransport-httprequest-init-url-method-headers-body-timeout-initializer-sig1"></a>
# `HTTPRequest.init(url:method:headers:body:timeout:)`

**签名：** `public init(url: URL, method: String = "GET", headers: [String: String] = [:], body: Data? = nil, timeout: TimeInterval = 30)`<br>
**源码：** [HTTPTransport.swift:14–20](../../../../../../../src/macos/Sources/CuktechCore/Account/HTTPTransport.swift#L14-L20)

**职责：** 创建 HTTP 请求值。
**结果：** 返回赋值后的 HTTPRequest；不抛错。；CSV 返回语义：Void (implicit)

**流程：** 依序将五个入参赋给同名属性。
**状态 / 副作用：** 只初始化值。
**边界：** 不检查 URL、超时或 header。
**并发：** 同步 Sendable 值类型，无 Actor。
