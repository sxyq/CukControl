<a id="sym-logfile-logfile-writewithinlimit-method-sig1"></a>
# `LogFile.writeWithinLimit(_:)`

**签名：** `private func writeWithinLimit(_ data: Data)`<br>
**源码：** [LogFile.swift:47–65](../../../../../../../src/macos/Sources/CuktechCore/App/LogFile.swift#L47-L65)

**职责：** 检查当前日志容量后追加或原子创建。
**状态 / 副作用：** 文件 I/O，容量首次溢出时向 stderr 输出提示。
**边界：** 读写错误以 try? 或 guard 忽略；文件大小超限不写入。

```mermaid
flowchart TD
    N0["文件大小不可读或追加将超 1 MiB 时拒写并按路径只提示一次"]
    N1["现存文件 seek end/write/close"]
    N2["否则建目录并原子写"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[LogFile.append(_:)](append.md#sym-logfile-logfile-append-method-sig1)
- 被调者：[LogFile.fileSize(_:)](filesize.md#sym-logfile-logfile-filesize-method-sig1)
- 被调者：[LogFile.write(_:)](write.md#sym-logfile-logfile-write-method-sig1)

```mermaid
flowchart LR
    N0["LogFile.append(_:)"]
    N0 --> THIS
    N1["LogFile.fileSize(_:)"]
    THIS --> N1
    N2["LogFile.write(_:)"]
    THIS --> N2
    THIS["LogFile.writeWithinLimit(_:)"]
```
