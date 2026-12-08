<a id="sym-models-devicesnapshot-init-initializer-sig1"></a>
# `DeviceSnapshot.init()`

**签名：** `public init()`<br>
**源码：** [Models.swift:130–130](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#L130-L130)

**职责：** 建立默认未连接快照。
**结果：** DeviceSnapshot；不抛错。；CSV 返回语义：Void (implicit)

**流程：** 采用属性默认值并建立四个 PortSlot。
**状态 / 副作用：** 分配四项数组与 Date。
**边界：** 默认 status 为未连接。
**并发：** 同步值类型，无 Actor，Sendable。
