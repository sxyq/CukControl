<a id="sym-logfile-logfile-compress-to-closure-dispatchqueue-global-qos-utility-async-closure-sig1"></a>
# `dispatchqueue global qos utility async`

**源码：** [LogFile.swift:104–108](../../../../../../../../../src/macos/Sources/CuktechCore/App/LogFile.swift#L104-L108)
**触发：** 父实现体检查 24 位 hex 字符串时。<br>
**行为：** 在超时后等待 gzip 进程退出并清理临时资源。
**捕获：** 由父闭包调用提供的当前元素；无可变捕获。
