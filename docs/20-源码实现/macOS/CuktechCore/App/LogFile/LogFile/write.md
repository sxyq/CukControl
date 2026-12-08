<a id="sym-logfile-logfile-write-method-sig1"></a>
# `LogFile.write(_:)`

**签名：** `public func write(_ line: String)`<br>
**源码：** [LogFile.swift:20–23](../../../../../../../src/macos/Sources/CuktechCore/App/LogFile.swift#L20-L23)

**职责：** 异步加入一行带 ISO-8601 时间戳的日志。
**状态 / 副作用：** 写文件的工作异步执行。
**边界：** 调用立即返回；队列顺序串行。

```mermaid
flowchart TD
    N0["捕获调用时 Date"]
    N1["排入单例串行 utility 队列"]
    N2["格式化并调用 append"]
    N0 --> N1
    N1 --> N2
```

## 闭包
[简单闭包锚点](write/closures.md)

## 相关实现
- 调用者：[LogFile.writeWithinLimit(_:)](writewithinlimit.md#sym-logfile-logfile-writewithinlimit-method-sig1)
- 被调者：[LogFile.append(_:)](append.md#sym-logfile-logfile-append-method-sig1)
- 被调者：[LogFile.write(_:).closure@self-queue-async](write/closures.md#sym-logfile-logfile-write-closure-self-queue-async-closure-sig1)

```mermaid
flowchart LR
    N0["LogFile.writeWithinLimit(_:)"]
    N0 --> THIS
    N1["LogFile.append(_:)"]
    THIS --> N1
    THIS["LogFile.write(_:)"]
```
