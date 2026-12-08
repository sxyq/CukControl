<a id="sym-logfile-logfile-flush-method-sig1"></a>
# `LogFile.flush()`

**签名：** `public func flush()`<br>
**源码：** [LogFile.swift:25–25](../../../../../../../src/macos/Sources/CuktechCore/App/LogFile.swift#L25-L25)

**职责：** 等待此前所有队列任务执行结束。

**流程：** 调用串行队列 sync 执行空闭包。
**状态 / 副作用：** 阻塞调用线程。
**边界：** 只等待队列，不执行 fsync；同步调用。

## 闭包
[简单闭包锚点](flush/closures.md)

## 相关实现
- 被调者：[LogFile.flush().closure@public-func-flush-self-queue-sync](flush/closures.md#sym-logfile-logfile-flush-closure-public-func-flush-self-queue-sync-closure-sig1)
