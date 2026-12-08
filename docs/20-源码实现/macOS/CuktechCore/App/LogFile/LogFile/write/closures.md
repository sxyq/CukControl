# `LogFile.write(_:)` 的简单闭包

<a id="sym-logfile-logfile-write-closure-self-queue-async-closure-sig1"></a>
### `self queue async`

**源码：** [LogFile.swift:22–22](../../../../../../../../src/macos/Sources/CuktechCore/App/LogFile.swift#L22-L22)
**触发：** 父实现体检查 24 位 hex 字符串时。<br>
**行为：** 在串行队列格式化并追加单行。
**捕获：** 由父闭包调用提供的当前元素；无可变捕获。
