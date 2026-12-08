<a id="sym-logfile-logfile-recordcompressionfailure-for-at-method-sig1"></a>
# `LogFile.recordCompressionFailure(for:at:)`

**签名：** `private func recordCompressionFailure(for key: String, at now: Date)`<br>
**源码：** [LogFile.swift:136–141](../../../../../../../src/macos/Sources/CuktechCore/App/LogFile.swift#L136-L141)

**职责：** 记录失败次数和下一次允许尝试时间。
**状态 / 副作用：** 修改 retryStates。
**边界：** 状态以规范化 source 路径为 key。

```mermaid
flowchart TD
    N0["读取或创建 RetryState"]
    N1["失败数最多 3"]
    N2["第 3 次后延迟 60 秒，否则 1 秒"]
    N3["写回静态字典"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[LogFile.compress(_:to:)](compress-to.md#sym-logfile-logfile-compress-to-method-sig1)
