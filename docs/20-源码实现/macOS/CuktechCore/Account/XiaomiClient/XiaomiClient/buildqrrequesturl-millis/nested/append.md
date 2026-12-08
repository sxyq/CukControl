<a id="sym-xiaomiclient-xiaomiclient-buildqrrequesturl-millis-append-nested-function-sig1"></a>
# `XiaomiClient.buildQrRequestURL(millis:).append(_:_:)`

**签名：** `func append(_ name: String, _ value: String)`<br>
**源码：** [XiaomiClient.swift:199–201](../../../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L199-L201)

**职责：** 追加查询项。
**结果：** 按问号状态选 ?/&，编码 name/value 后拼接。
**状态 / 副作用：** 捕获并更新外层 url。
**边界：** 顺序由调用点决定。
**并发：** 同步 actor 隔离实现。

**测试：** [testLoginThenListDevices · XiaomiClientTests.swift](../../../../../../../../../src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift)
