<a id="sym-logfile-logfile-append-method-sig1"></a>
# `LogFile.append(_:)`

**签名：** `private func append(_ data: Data)`<br>
**源码：** [LogFile.swift:27–45](../../../../../../../src/macos/Sources/CuktechCore/App/LogFile.swift#L27-L45)

**职责：** 执行日志轮转、压缩与写入。
**状态 / 副作用：** 文件移动/压缩/删除/写入与容量提示。
**边界：** 压缩失败时仍尝试限额写入；串行队列内调用。

```mermaid
flowchart TD
    N0["若旧文件存在先压缩"]
    N1["读当前大小"]
    N2["超 1 MiB 且旧文件不存在时移动为 .1 并尝试 gzip"]
    N3["最后写入当前文件"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[LogFile.write(_:)](write.md#sym-logfile-logfile-write-method-sig1)
- 被调者：[LogFile.compress(_:to:)](compress-to.md#sym-logfile-logfile-compress-to-method-sig1)
- 被调者：[LogFile.fileSize(_:)](filesize.md#sym-logfile-logfile-filesize-method-sig1)
- 被调者：[LogFile.writeWithinLimit(_:)](writewithinlimit.md#sym-logfile-logfile-writewithinlimit-method-sig1)

```mermaid
flowchart LR
    N0["LogFile.write(_:)"]
    N0 --> THIS
    N1["LogFile.compress(_:to:)"]
    THIS --> N1
    N2["LogFile.fileSize(_:)"]
    THIS --> N2
    N3["LogFile.writeWithinLimit(_:)"]
    THIS --> N3
    THIS["LogFile.append(_:)"]
```
