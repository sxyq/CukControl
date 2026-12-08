<a id="sym-httptransport-urlsessiontransport-init-initializer-sig1"></a>
# `URLSessionTransport.init()`

**签名：** `public init()`<br>
**源码：** [HTTPTransport.swift:60–68](../../../../../../../src/macos/Sources/CuktechCore/Account/HTTPTransport.swift#L60-L68)

**职责：** 创建关闭自动 Cookie 与缓存、禁止重定向跟随的临时 URLSession。
**结果：** URLSessionTransport；不抛错。；CSV 返回语义：Void (implicit)
**状态 / 副作用：** 分配网络会话和委托。
**边界：** 请求 30 秒、资源 60 秒。
**并发：** 非 Actor；类型声明 @unchecked Sendable；请求经 URLSession 异步执行。

```mermaid
flowchart TD
    N0["创建 ephemeral 配置"]
    N1["设置 Cookie/cache/request/resource 超时"]
    N2["建立 session 并设 delegate"]
    N0 --> N1
    N1 --> N2
```
