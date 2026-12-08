<a id="sym-logfile-logfile-filesize-method-sig1"></a>
# `LogFile.fileSize(_:)`

**签名：** `private func fileSize(_ file: URL) -> Int?`<br>
**源码：** [LogFile.swift:67–72](../../../../../../../src/macos/Sources/CuktechCore/App/LogFile.swift#L67-L72)

**职责：** 读取文件属性大小。
**结果：** 文件不存在返回 0；否则读取 attributes.size 并转 Int。
**状态 / 副作用：** 文件属性读取。
**边界：** 属性读取或 NSNumber 缺失返回 nil。

## 相关实现
- 调用者：[LogFile.append(_:)](append.md#sym-logfile-logfile-append-method-sig1)
- 调用者：[LogFile.writeWithinLimit(_:)](writewithinlimit.md#sym-logfile-logfile-writewithinlimit-method-sig1)

```mermaid
flowchart LR
    N0["LogFile.append(_:)"]
    N0 --> THIS
    N1["LogFile.writeWithinLimit(_:)"]
    N1 --> THIS
    THIS["LogFile.fileSize(_:)"]
```
