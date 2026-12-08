# `HTTPRequest`

源码：[HTTPTransport.swift:7–21](../../../../../../../src/macos/Sources/CuktechCore/Account/HTTPTransport.swift#L7-L21)

一次 HTTP 请求。故意不用 URLRequest 直接当接口，是为了让单测能塞假 transport。

## 属性
- `url`
- `method`
- `headers`
- `body`
- `timeout`

## 实现入口
- [init(url:method:headers:body:timeout:)](init-url-method-headers-body-timeout.md#sym-httptransport-httprequest-init-url-method-headers-body-timeout-initializer-sig1)
