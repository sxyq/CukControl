# `HTTPTransport.swift`

源码：`src/macos/Sources/CuktechCore/Account/HTTPTransport.swift`

需求 R-02。XiaomiClient 通过 HTTPTransport 发送扫码登录及云请求；默认实现为 URLSessionTransport，测试 FakeTransport 仅实现协议。传输层无 Actor，网络由 URLSession 异步执行。

## 类型
- [RedirectBlocker](RedirectBlocker/README.md)
- [HTTPResponse](HTTPResponse/README.md)
- [URLSessionTransport](URLSessionTransport/README.md)
- [HTTPRequest](HTTPRequest/README.md)
