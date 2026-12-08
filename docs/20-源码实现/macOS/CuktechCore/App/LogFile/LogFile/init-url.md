<a id="sym-logfile-logfile-init-url-initializer-sig1"></a>
# `LogFile.init(url:)`

**签名：** `public init(url: URL)`<br>
**源码：** [LogFile.swift:16–18](../../../../../../../src/macos/Sources/CuktechCore/App/LogFile.swift#L16-L18)

**职责：** 保存日志目标 URL。
**结果：** 赋值给不可变实例属性。
**状态 / 副作用：** 只初始化路径。
**边界：** 不检查目录或文件；O(1)。
