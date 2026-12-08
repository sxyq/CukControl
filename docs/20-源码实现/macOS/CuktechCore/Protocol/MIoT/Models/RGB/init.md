<a id="sym-models-rgb-init-initializer-sig1"></a>
# `RGB.init(_:_:_:)`

**签名：** `public init(_ r: Int, _ g: Int, _ b: Int)`<br>
**源码：** [Models.swift:9–13](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#L9-L13)

**职责：** 建立归一化 sRGB 值。
**结果：** RGB；不抛错。；CSV 返回语义：Void (implicit)

**流程：** 各分量转 Double 并除以 255。
**状态 / 副作用：** 只建值。
**边界：** 超界值不夹限。
**并发：** 同步值类型、无 Actor、Sendable。
