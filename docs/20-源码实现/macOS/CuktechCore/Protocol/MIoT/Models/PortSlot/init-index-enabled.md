<a id="sym-models-portslot-init-index-enabled-initializer-sig1"></a>
# `PortSlot.init(index:enabled:)`

**签名：** `public init(index: Int, enabled: Bool = true)`<br>
**源码：** [Models.swift:85–95](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#L85-L95)

**职责：** 建立未读取端口状态。
**结果：** PortSlot；不抛错。；CSV 返回语义：Void (implicit)

**流程：** 保存 index/enabled；hasData=false、idle=true，V/A/W/state/code=0，sampledAt=nil。
**状态 / 副作用：** 只初始化值。
**边界：** 未验证 index 范围。
**并发：** 同步值类型，无 Actor，Sendable。
