# `HTTPResponse`

源码：[HTTPTransport.swift:25–49](../../../../../../../src/macos/Sources/CuktechCore/Account/HTTPTransport.swift#L25-L49)

一次 HTTP 响应。**不自动跟随 302**：小米登录要逐跳读 Set-Cookie 拿 serviceToken， 跟丢了就再也拿不到，所以这里把 Location 原样交回调用方自己走。

## 属性
- `status`
- `headers`
- `body`
- `cookies`
- `location`

## 实现入口
- [init(status:headers:body:cookies:location:)](init-status-headers-body-cookies-location.md#sym-httptransport-httpresponse-init-status-headers-body-cookies-location-initializer-sig1)
- [cookie(_:)](cookie.md#sym-httptransport-httpresponse-cookie-method-sig1)
- [header(_:)](header.md#sym-httptransport-httpresponse-header-method-sig1)
