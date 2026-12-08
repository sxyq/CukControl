<a id="sym-xiaomiclient-xiaomiclient-savesession-to-method-sig1"></a>
# `XiaomiClient.saveSession(to:)`

**签名：** `public func saveSession(to url: URL) throws`<br>
**源码：** [XiaomiClient.swift:588–609](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L588-L609)

**职责：** 以 POSIX 权限保存会话。
**状态 / 副作用：** 文件创建/权限/写入和日志。
**边界：** 文件错误传播；会话内容明文。
**并发：** 同步 actor 隔离实现。

```mermaid
flowchart TD
    N0["组 JSON"]
    N1["数字 userId 存数值"]
    N2["创建并设目录 0700"]
    N3["原子写"]
    N4["文件设 0600"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 相关实现
- 被调者：[XiaomiClient.log(_:)](log.md#sym-xiaomiclient-xiaomiclient-log-method-sig1)

**测试：** [testSessionRoundTrip · XiaomiClientTests.swift](../../../../../../../src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift)
