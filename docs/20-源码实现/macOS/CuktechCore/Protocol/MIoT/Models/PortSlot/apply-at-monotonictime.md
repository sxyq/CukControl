<a id="sym-models-portslot-apply-at-monotonictime-method-sig1"></a>
# `PortSlot.apply(_:at:monotonicTime:)`

**签名：** `public mutating func apply(_ d: PortData, at: Date = Date(), monotonicTime: Double = ProcessInfo.processInfo.systemUptime)`<br>
**源码：** [Models.swift:108–118](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#L108-L118)

**职责：** 同步空闲状态、读数、协议状态及编码并标记已有数据。`sampledAt` 保存显示用时间，`sampledUptime` 保存单调采样时间，供读数合并时判断先后。
