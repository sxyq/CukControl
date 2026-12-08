<a id="sym-logfile-logfile-compress-to-method-sig1"></a>
# `LogFile.compress(_:to:)`

**签名：** `private func compress(_ source: URL, to archive: URL) -> Bool`<br>
**源码：** [LogFile.swift:74–134](../../../../../../../src/macos/Sources/CuktechCore/App/LogFile.swift#L74-L134)

**职责：** 通过 /usr/bin/gzip 压缩旧日志并轮换归档。
**结果：** 按 path 重试时间节流；建唯一临时文件；运行 gzip -c；等待至多 2 秒；超时终止并异步清理；成功则替换/移动 archive、删除 source 并清重试/容量状态。
**状态 / 副作用：** 启动子进程，读写/替换/删除文件及修改静态重试状态。
**边界：** 启动/压缩/文件错误返回 false；超时后台继续 wait/cleanup；stderr 丢弃。

```mermaid
flowchart TD
    N0["按 path 重试时间节流"]
    N1["建唯一临时文件"]
    N2["运行 gzip -c"]
    N3["等待至多 2 秒"]
    N4["超时终止并异步清理"]
    N5["成功则替换/移动 archive、删除 source 并清重试/容量状态"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 闭包
- [process-terminationhandler](compress-to/closures/process-terminationhandler.md#sym-logfile-logfile-compress-to-closure-process-terminationhandler-closure-sig1)
- [dispatchqueue-global-qos-utility-async](compress-to/closures/dispatchqueue-global-qos-utility-async.md#sym-logfile-logfile-compress-to-closure-dispatchqueue-global-qos-utility-async-closure-sig1)

## 相关实现
- 调用者：[LogFile.append(_:)](append.md#sym-logfile-logfile-append-method-sig1)
- 被调者：[LogFile.compress(_:to:).closure@dispatchqueue-global-qos-utility-async](compress-to/closures/dispatchqueue-global-qos-utility-async.md#sym-logfile-logfile-compress-to-closure-dispatchqueue-global-qos-utility-async-closure-sig1)
- 被调者：[LogFile.compress(_:to:).closure@process-terminationhandler](compress-to/closures/process-terminationhandler.md#sym-logfile-logfile-compress-to-closure-process-terminationhandler-closure-sig1)
- 被调者：[LogFile.recordCompressionFailure(for:at:)](recordcompressionfailure-for-at.md#sym-logfile-logfile-recordcompressionfailure-for-at-method-sig1)

```mermaid
flowchart LR
    N0["LogFile.append(_:)"]
    N0 --> THIS
    N1["LogFile.recordCompressionFailure(for:at:)"]
    THIS --> N1
    THIS["LogFile.compress(_:to:)"]
```
