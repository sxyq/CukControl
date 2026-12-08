<a id="sym-xiaomiclient-xiaomiclient-loadsession-from-method-sig1"></a>
# `XiaomiClient.loadSession(from:)`

**签名：** `public func loadSession(from url: URL) throws`<br>
**源码：** [XiaomiClient.swift:611–625](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L611-L625)

**职责：** 读取 JSON 会话并恢复字段。
**状态 / 副作用：** 文件读取与 actor 状态更新。
**边界：** I/O/JSON 错误传播；非法 region 不写入。
**并发：** 同步 actor 隔离实现。

```mermaid
flowchart TD
    N0["读文件、解析对象"]
    N1["按别名取凭据"]
    N2["限定 region"]
    N3["location 清空并记日志"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 被调者：[XiaomiClient.firstNonEmpty(_:_:)](firstnonempty.md#sym-xiaomiclient-xiaomiclient-firstnonempty-method-sig1)
- 被调者：[XiaomiClient.log(_:)](log.md#sym-xiaomiclient-xiaomiclient-log-method-sig1)

```mermaid
flowchart LR
    N0["XiaomiClient.firstNonEmpty(_:_:)"]
    THIS --> N0
    N1["XiaomiClient.log(_:)"]
    THIS --> N1
    THIS["XiaomiClient.loadSession(from:)"]
```

**测试：** [testSessionRoundTrip · XiaomiClientTests.swift](../../../../../../../src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift)
