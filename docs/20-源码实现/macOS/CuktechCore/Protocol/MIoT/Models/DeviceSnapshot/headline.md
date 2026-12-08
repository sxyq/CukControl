<a id="sym-models-devicesnapshot-headline-getter-sig1"></a>
# `DeviceSnapshot.headline`

**签名：** `public var headline: String { get }`<br>
**源码：** [Models.swift:218–224](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#L218-L224)

**职责：** 组装设备连接状态摘要。
**结果：** 断连返回 status；连接则返回已连接/固件/总输出组合。；CSV 返回语义：Void (implicit)

**流程：** 先检查 connected；再按序追加非空固件和总输出并以中点连接。
**状态 / 副作用：** 分配数组与字符串。
**边界：** firmware nil/空串时省略。
