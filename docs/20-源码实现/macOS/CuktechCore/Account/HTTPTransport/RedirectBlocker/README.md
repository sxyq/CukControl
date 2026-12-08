# `RedirectBlocker`

源码：[HTTPTransport.swift:111–119](../../../../../../../src/macos/Sources/CuktechCore/Account/HTTPTransport.swift#L111-L119)

关掉 URLSession 的自动重定向（返回 nil 表示「别跟，把响应原样给我」）。

## 实现入口
- [urlSession(_:task:willPerformHTTPRedirection:newRequest:completionHandler:)](urlsession-task-willperformhttpredirection-newrequest-completionhandler.md#sym-httptransport-redirectblocker-urlsession-task-willperformhttpredirection-newrequest-completionhandler-method-sig1)
