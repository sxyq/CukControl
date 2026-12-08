<a id="sym-models-portslot-apply-at-method-sig1"></a>
# `PortSlot.apply(_:at:)`

**签名：** `public mutating func apply(_ d: PortData, at: Date = Date())`<br>
**源码：** [Models.swift:107–116](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#L107-L116)

**职责：** 用端口应答更新快照槽位及采样时刻。

**流程：** 设置已读、idle、V/A/W/state/code 与 sampledAt。
**状态 / 副作用：** 修改当前值实例。
**边界：** 不验证 PortData 数值范围。
**并发：** 同步值修改，无 Actor。
