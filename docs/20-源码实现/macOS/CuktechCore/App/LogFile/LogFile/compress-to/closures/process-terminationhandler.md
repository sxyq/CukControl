<a id="sym-logfile-logfile-compress-to-closure-process-terminationhandler-closure-sig1"></a>
# `process terminationhandler`

**源码：** [LogFile.swift:92–92](../../../../../../../../../src/macos/Sources/CuktechCore/App/LogFile.swift#L92-L92)
**触发：** 父实现体检查 24 位 hex 字符串时。<br>
**行为：** 在 gzip 子进程终止时发出等待信号。
**捕获：** 由父闭包调用提供的当前元素；无可变捕获。
